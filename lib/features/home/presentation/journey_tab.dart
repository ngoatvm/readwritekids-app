import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/data/learner_models.dart';
import '../../lessons/application/lesson_progress.dart';
import '../../lessons/data/lessons.dart';
import '../../lessons/data/reading.dart';

/// Learning path: every lesson in teaching order. A lesson opens once the one before it was practised.
class JourneyTab extends StatelessWidget {
  final LearnerState learner;
  final void Function(String lessonId) onStartLesson;
  const JourneyTab({super.key, required this.learner, required this.onStartLesson});

  @override
  Widget build(BuildContext context) {
    final progress = lessonProgress(skillViews(learner.skills));
    final next = nextLesson(progress);
    return ScreenBody(center: true, children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Text('My journey', style: Theme.of(context).textTheme.headlineMedium),
      ),
      for (var i = 0; i < progress.length; i++)
        () {
          final p = progress[i];
          final l = p.lesson;
          final locked = p.status == LessonStatus.locked;
          final name = capitalise(lessonName(l));
          return Transform.translate(
            offset: Offset(i.isEven ? -40 : 40, 0),
            child: _Node(
              label: lessonBadge(l),
              color: locked
                  ? const Color(0xFFC7D0EA)
                  : p.started
                      ? AppColors.green
                      : l is ReadingLesson
                          ? AppColors.teal
                          : AppColors.blue,
              current: l.id == next.lesson.id,
              badge: locked ? '🔒' : (p.started ? '✓' : null),
              onTap: locked ? null : () => onStartLesson(l.id),
              semantics: locked
                  ? '$name. Locked. Finish ${lessonName(progress[i - 1].lesson)} first.'
                  : '$name. Open lesson.',
            ),
          );
        }(),
      Text(
        'More letters and words are on the way. The order is pending specialist review.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ]);
  }
}

class _Node extends StatelessWidget {
  final String label;
  final Color color;
  final bool current;
  final String? badge;
  final VoidCallback? onTap;
  final String semantics;

  const _Node({
    required this.label,
    required this.color,
    required this.semantics,
    this.current = false,
    this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semantics,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: current
                    ? Border.all(color: AppColors.yellow, width: 6)
                    : null,
                boxShadow: const [
                  BoxShadow(color: AppColors.shadow, offset: Offset(0, 5)),
                ],
              ),
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
            ),
            if (badge != null)
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: Text(badge!,
                      style: const TextStyle(fontSize: 17, color: AppColors.green)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
