import 'dart:convert';

import '../../../core/storage/local_store.dart';
import '../../lessons/data/lesson_models.dart';
import 'learner_models.dart';

/// Reads and writes [LearnerState] on the device. A backend sync repository
/// joins this in Milestone 2.
class LearnerRepository {
  final LocalStore _store;
  LearnerRepository(this._store);

  /// Loads stored data. Missing or corrupt data yields an empty state rather
  /// than crashing a child's session.
  Future<LearnerState> load() async {
    final raw = await _store.read();
    if (raw == null) return const LearnerState.empty();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return LearnerState(
        status: LearnerStatus.ready,
        ownerId: j['ownerId'] as String?,
        consent: j['consent'] == null
            ? null
            : Consent.fromJson(Map<String, dynamic>.from(j['consent'] as Map)),
        child: j['child'] == null
            ? null
            : ChildProfile.fromJson(Map<String, dynamic>.from(j['child'] as Map)),
        children: _children(j),
        attempts: _attempts(j['attempts']),
        skills: _skills(j['skills']),
        perChild: {
          for (final e in (j['perChild'] as Map? ?? {}).entries)
            e.key as String: ChildData(
              attempts: _attempts((e.value as Map)['attempts']),
              skills: _skills((e.value as Map)['skills']),
            ),
        },
        outbox: (j['outbox'] as List? ?? [])
            .map((e) => OutboxEvent.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        muted: j['muted'] as bool? ?? false,
      );
    } catch (_) {
      return const LearnerState.empty();
    }
  }

  /// Data saved before several children were supported has no list: start it from the one child.
  List<ChildProfile> _children(Map<String, dynamic> j) {
    final list = (j['children'] as List? ?? [])
        .map((e) => ChildProfile.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final c = j['child'];
    if (c != null) {
      final active = ChildProfile.fromJson(Map<String, dynamic>.from(c as Map));
      if (!list.any((x) => x.id == active.id)) list.add(active);
    }
    return list;
  }

  List<LessonAttempt> _attempts(Object? raw) => (raw as List? ?? [])
      .map((e) => LessonAttempt.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();

  Map<String, SkillState> _skills(Object? raw) => {
        for (final e in (raw as Map? ?? {}).entries)
          e.key as String: SkillState.fromJson(Map<String, dynamic>.from(e.value as Map)),
      };

  Future<void> save(LearnerState s) => _store.write(jsonEncode({
        'ownerId': s.ownerId,
        'consent': s.consent?.toJson(),
        'child': s.child?.toJson(),
        'children': s.children.map((c) => c.toJson()).toList(),
        'perChild': s.perChild.map((id, d) => MapEntry(id, {
              'attempts': d.attempts.map((a) => a.toJson()).toList(),
              'skills': d.skills.map((k, v) => MapEntry(k, v.toJson())),
            })),
        'attempts': s.attempts.map((a) => a.toJson()).toList(),
        'skills': s.skills.map((k, v) => MapEntry(k, v.toJson())),
        'outbox': s.outbox.map((e) => e.toJson()).toList(),
        'muted': s.muted,
      }));

  Future<void> clear() => _store.clear();
}
