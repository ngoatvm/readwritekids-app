import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/application/auth_controller.dart';
import '../../learner/application/learner_controller.dart';
import '../../lessons/data/lesson_models.dart';
import '../../sync/application/sync_controller.dart';
import '../data/dashboard_models.dart';

/// Progress for the grown-ups area. Uses the server's view when it can be reached, otherwise
/// the copy saved on this device, so the screen always has something to show.
final dashboardProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  // Refresh after each sync.
  ref.watch(syncControllerProvider.select((s) => s.lastSyncedAt));
  final learner = ref.read(learnerControllerProvider);
  final child = learner.child;
  if (child == null) throw StateError('No child profile');

  if (ref.read(authControllerProvider).status == AuthStatus.authenticated) {
    try {
      final p = await ref.read(syncRepositoryProvider).progress(child.id);
      return DashboardData(
        fromServer: true,
        attemptCount: p.attemptCount,
        lastActivity: p.lastActivityAt,
        skills: [
          for (final s in p.skills)
            DashboardSkill(
              skillId: s.skillId,
              title: s.title,
              strand: s.strand,
              level: s.skillLevel,
              reviewDue: s.reviewDue,
            ),
        ],
        recent: [
          for (final a in p.recentAttempts)
            DashboardAttempt(
              lessonId: a.lessonId,
              finishedAt: a.finishedAt,
              outcome: a.outcome == 'secure' ? Outcome.secure : Outcome.developing,
            ),
        ],
      );
    } on ApiException {
      // Fall through to the local copy.
    }
  }

  final now = DateTime.now();
  final attempts = [...learner.attempts]..sort((a, b) => b.finishedAt.compareTo(a.finishedAt));
  return DashboardData(
    fromServer: false,
    attemptCount: learner.attempts.length,
    lastActivity: attempts.isEmpty ? null : attempts.first.finishedAt,
    skills: [
      for (final s in learner.skills.values)
        DashboardSkill(
          skillId: s.skillId,
          title: localSkillTitle(s.skillId),
          strand: localSkillStrand(s.skillId),
          level: s.level,
          reviewDue: !s.nextReview.isAfter(now),
        ),
    ],
    recent: [
      for (final a in attempts.take(10))
        DashboardAttempt(lessonId: a.lessonId, finishedAt: a.finishedAt, outcome: a.outcome),
    ],
  );
});
