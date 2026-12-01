import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/utils/ids.dart';
import '../../auth/data/auth_models.dart';
import '../../lessons/application/adaptive.dart';
import '../../lessons/data/lesson_models.dart';
import '../../sync/application/sync_controller.dart';
import '../../sync/data/sync_models.dart';
import '../../sync/data/sync_repository.dart';
import '../data/learner_models.dart';
import '../data/learner_remote_repository.dart';
import '../data/learner_repository.dart';

final learnerRepositoryProvider = Provider<LearnerRepository>((ref) {
  return LearnerRepository(ref.watch(localStoreProvider));
});

final learnerRemoteRepositoryProvider = Provider<LearnerRemoteRepository>((ref) {
  return LearnerRemoteRepository(ref.watch(apiClientProvider));
});

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository(ref.watch(apiClientProvider));
});

final learnerControllerProvider = StateNotifierProvider<LearnerController, LearnerState>((ref) {
  return LearnerController(ref);
});

/// The child's data on this device, kept in step with the server.
///
/// Lessons only ever read and write the local copy, so learning works offline. Setup
/// (consent, child profile) goes to the server first, and results are uploaded by the
/// sync controller.
class LearnerController extends StateNotifier<LearnerState> {
  final Ref _ref;

  LearnerController(this._ref) : super(const LearnerState.unknown()) {
    _bootstrap();
  }

  LearnerRepository get _repo => _ref.read(learnerRepositoryProvider);
  LearnerRemoteRepository get _remote => _ref.read(learnerRemoteRepositoryProvider);

  /// Restores saved data on launch. Always resolves to `ready` so the app never sticks on splash.
  Future<void> _bootstrap() async {
    final loaded = await _repo.load();
    _ref.read(audioServiceProvider).muted = loaded.muted;
    state = loaded;
  }

  Future<void> _set(LearnerState next) async {
    state = next;
    await _repo.save(next);
  }

  // ── Session ──────────────────────────────────────────────────────────────

  /// Called after sign-in. A different caregiver than last time starts with a clean device.
  Future<void> onSignedIn(Caregiver caregiver) async {
    if (state.ownerId != caregiver.id) {
      await _set(LearnerState(status: LearnerStatus.ready, ownerId: caregiver.id, muted: state.muted));
    }
    await restoreFromServer();
  }

  /// Pulls consent and the children from the server. Offline or failing, it keeps the cache.
  Future<void> restoreFromServer() async {
    try {
      final status = await _remote.consentStatus();
      final children = await _remote.children();
      var next = state;
      final active = status.activeCurrent;
      next = status.hasCurrentConsent && active != null
          ? next.copyWith(consent: Consent(at: active.acceptedAt, version: active.version))
          : next.copyWith(clearConsent: true);
      final ids = {for (final c in children) c.id};
      // Results for children deleted elsewhere can never be uploaded.
      next = next.copyWith(
        children: children,
        outbox: [for (final e in next.outbox) if (ids.contains(e.payload['childId'])) e],
        perChild: {for (final e in next.perChild.entries) if (ids.contains(e.key)) e.key: e.value},
      );
      final local = next.child;
      if (local != null && ids.contains(local.id)) {
        await _set(next.copyWith(child: children.firstWhere((c) => c.id == local.id)));
        return;
      }
      // Deleted elsewhere, or a new device: start from the first child, if any.
      next = next.withoutActiveChild();
      if (children.isNotEmpty) next = await _activate(next, children.first);
      await _set(next);
    } on ApiException {
      // Keep working from the local copy.
    }
  }

  /// Makes [child] the active learner, using parked results or the server's copy.
  Future<LearnerState> _activate(LearnerState s, ChildProfile child) async {
    final parked = Map<String, ChildData>.from(s.perChild);
    var data = parked.remove(child.id);
    // Unsent results mean this device is newer than the server for that child.
    if (data == null || !s.hasUnsent(child.id)) data = await _serverData(child.id) ?? data;
    data ??= const ChildData();
    return s.copyWith(child: child, attempts: data.attempts, skills: data.skills, perChild: parked);
  }

  /// Skill states and a short attempt history from the server, or null when unreachable.
  Future<ChildData?> _serverData(String childId) async {
    try {
      final p = await _ref.read(syncRepositoryProvider).progress(childId);
      return ChildData(
        skills: {for (final k in p.skills) k.skillId: k.toLocal()},
        // Summaries only: enough to show what is finished. Steps stay on the server.
        attempts: [
          for (final a in p.recentAttempts.reversed)
            LessonAttempt(
              id: a.attemptId,
              lessonId: a.lessonId,
              childId: childId,
              startedAt: a.finishedAt,
              finishedAt: a.finishedAt,
              steps: const [],
              outcome: a.outcome == 'secure' ? Outcome.secure : Outcome.developing,
            ),
        ],
      );
    } on ApiException {
      return null;
    }
  }

  // ── Consent and child profile (server first) ─────────────────────────────

  Future<ConsentStatus> loadConsentStatus() => _remote.consentStatus();

  Future<void> acceptConsent(String version) async {
    await _remote.acceptConsent(version);
    await _set(state.copyWith(consent: Consent(at: DateTime.now().toUtc(), version: version)));
  }

  /// Creates the child on the server. [known] is how many placement letters the child
  /// recognised (0 to 3); it only sets the starting level.
  Future<void> createChild({
    required String nickname,
    required String avatar,
    required String ageBand,
    required int known,
  }) async {
    final child = await _remote.createChild(
      nickname: nickname,
      avatar: avatar,
      ageBand: ageBand,
      startLevel: known >= 3 ? 'letters-some' : 'letters-new',
    );
    final parked = Map<String, ChildData>.from(state.perChild);
    final current = state.child;
    if (current != null) parked[current.id] = ChildData(attempts: state.attempts, skills: state.skills);
    await _set(state.copyWith(
      children: [...state.children.where((c) => c.id != child.id), child],
      perChild: parked,
      child: child,
      attempts: const [],
      skills: const {},
    ));
  }

  /// Makes another child on the account the active learner. Works offline for children already
  /// on this device.
  Future<void> switchChild(String childId) async {
    if (state.child?.id == childId) return;
    final target = state.children.where((c) => c.id == childId).firstOrNull;
    if (target == null) return;
    final current = state.child;
    var next = state;
    if (current != null) {
      next = next.copyWith(perChild: {
        ...next.perChild,
        current.id: ChildData(attempts: state.attempts, skills: state.skills),
      });
    }
    await _set(await _activate(next, target));
  }

  /// Permanently deletes the active child and all their progress, on the server and here, then
  /// moves to another child if there is one.
  Future<void> deleteChild() async {
    final child = state.child;
    if (child == null) return;
    await _remote.deleteChild(child.id);
    final rest = state.children.where((c) => c.id != child.id).toList();
    var next = state.withoutActiveChild().copyWith(
          children: rest,
          outbox: [for (final e in state.outbox) if (e.payload['childId'] != child.id) e],
        );
    if (rest.isNotEmpty) next = await _activate(next, rest.first);
    await _set(next);
  }

  /// Withdraws consent. The app asks again before the child can continue.
  Future<void> revokeConsent() async {
    final status = await _remote.consentStatus();
    final active = status.activeCurrent;
    if (active != null) await _remote.revokeConsent(active.id);
    await _set(state.copyWith(clearConsent: true));
  }

  // ── Lessons and sync ─────────────────────────────────────────────────────

  /// Saves a finished lesson locally, updates skill evidence and queues it for upload.
  Future<void> recordAttempt(LessonAttempt attempt) async {
    await _set(state.copyWith(
      attempts: [...state.attempts, attempt],
      skills: applyAttempt(state.skills, attempt),
      outbox: [
        ...state.outbox,
        OutboxEvent(
          id: newId(),
          type: 'lesson_attempt',
          payload: attempt.toJson(),
          createdAt: DateTime.now().toUtc(),
        ),
      ],
    ));
    _ref.read(syncControllerProvider.notifier).syncSoon();
  }

  Future<void> markEventsSynced(Set<String> eventIds) => _set(state.copyWith(
        outbox: [for (final e in state.outbox) eventIds.contains(e.id) ? e.markSynced() : e],
      ));

  /// The server's skill states are authoritative once everything for that child has been uploaded.
  Future<void> applyServerSkills(String childId, List<ServerSkill> skills) {
    final local = {for (final k in skills) k.skillId: k.toLocal()};
    if (state.child?.id == childId) return _set(state.copyWith(skills: local));
    final parked = state.perChild[childId] ?? const ChildData();
    return _set(state.copyWith(
      perChild: {...state.perChild, childId: ChildData(attempts: parked.attempts, skills: local)},
    ));
  }

  /// Forgets unsent results for a child that no longer exists on the server.
  Future<void> dropEventsFor(String childId) => _set(state.copyWith(
        outbox: [for (final e in state.outbox) if (e.payload['childId'] != childId) e],
      ));

  Future<void> toggleMute() {
    final muted = !state.muted;
    _ref.read(audioServiceProvider).muted = muted;
    return _set(state.copyWith(muted: muted));
  }

  /// Removes everything stored about the child on this device (sign-out, account deletion).
  Future<void> wipeLocal() async {
    _ref.read(audioServiceProvider).muted = false;
    await _repo.clear();
    state = const LearnerState.empty();
  }
}
