import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/application/auth_controller.dart';
import '../../learner/application/learner_controller.dart';
import '../../learner/data/learner_models.dart';
import '../data/sync_models.dart';

enum SyncStatus { idle, syncing, error }

class SyncState {
  final SyncStatus status;
  final DateTime? lastSyncedAt;
  final String? error;

  const SyncState({this.status = SyncStatus.idle, this.lastSyncedAt, this.error});
}

final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>((ref) {
  return SyncController(ref);
});

/// Uploads queued lesson results. Never blocks learning: failures only schedule a retry.
class SyncController extends StateNotifier<SyncState> {
  final Ref _ref;
  Timer? _retry;
  int _failures = 0;
  bool _running = false;

  static const _batchSize = 100;

  SyncController(this._ref) : super(const SyncState());

  /// Fire-and-forget trigger used after a lesson, on launch and on resume.
  void syncSoon() => unawaited(syncNow());

  Future<void> syncNow() async {
    if (_running) return;
    final auth = _ref.read(authControllerProvider);
    final learner = _ref.read(learnerControllerProvider);
    if (auth.status != AuthStatus.authenticated || learner.child == null || learner.consent == null) return;
    final pending = learner.outbox.where((e) => !e.synced).toList();
    if (pending.isEmpty) return;
    _running = true;
    _retry?.cancel();
    state = SyncState(status: SyncStatus.syncing, lastSyncedAt: state.lastSyncedAt);
    final controller = _ref.read(learnerControllerProvider.notifier);
    try {
      // Each child's results go to that child's endpoint.
      final byChild = <String, List<OutboxEvent>>{};
      for (final e in pending) {
        byChild.putIfAbsent(e.payload['childId'] as String, () => []).add(e);
      }
      for (final entry in byChild.entries) {
        final childId = entry.key;
        List<ServerSkill>? latest;
        try {
          for (var i = 0; i < entry.value.length; i += _batchSize) {
            final batch = entry.value.sublist(i, min(i + _batchSize, entry.value.length));
            final result = await _ref.read(syncRepositoryProvider).sync(childId, batch);
            // APPLIED and DUPLICATE are stored. REJECTED can never succeed, so it is dropped too.
            await controller.markEventsSynced({for (final r in result.results) r.eventId});
            latest = result.skills;
          }
        } on ApiException catch (e) {
          if (!e.isNotFound) rethrow;
          // That child is gone from the server. Its results can never be stored.
          await controller.dropEventsFor(childId);
          await controller.restoreFromServer();
          continue;
        }
        // Skills computed while uploading would be overwritten, so only replace once nothing is waiting.
        final waiting = _ref.read(learnerControllerProvider).hasUnsent(childId);
        if (latest != null && !waiting) await controller.applyServerSkills(childId, latest);
      }
      _failures = 0;
      state = SyncState(lastSyncedAt: DateTime.now());
    } on ApiException catch (e) {
      await _onFailure(e);
    } catch (_) {
      _scheduleRetry('Could not sync. Will try again.');
    } finally {
      _running = false;
    }
  }

  Future<void> _onFailure(ApiException e) async {
    if (e.isUnauthorized) {
      state = SyncState(
        status: SyncStatus.error,
        lastSyncedAt: state.lastSyncedAt,
        error: 'Sign in again to upload results.',
      );
    } else if (e.code == 'CONSENT_REQUIRED') {
      state = SyncState(
        status: SyncStatus.error,
        lastSyncedAt: state.lastSyncedAt,
        error: 'Consent is needed before results can be uploaded.',
      );
      await _ref.read(learnerControllerProvider.notifier).restoreFromServer();
    } else if (e.isRetryable) {
      _scheduleRetry(e.isOffline ? 'Offline. Results are saved on this device.' : 'Could not sync. Will try again.');
    } else {
      state = SyncState(status: SyncStatus.error, lastSyncedAt: state.lastSyncedAt, error: e.message);
    }
  }

  /// 30 seconds, doubling each failure, at most 5 minutes.
  void _scheduleRetry(String message) {
    _failures++;
    final seconds = min(30 * pow(2, _failures - 1).toInt(), 300);
    state = SyncState(status: SyncStatus.error, lastSyncedAt: state.lastSyncedAt, error: message);
    _retry?.cancel();
    _retry = Timer(Duration(seconds: seconds), syncSoon);
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }
}
