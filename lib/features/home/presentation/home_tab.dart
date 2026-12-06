import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/data/learner_models.dart';
import '../../lessons/application/lesson_progress.dart';
import '../../lessons/data/lesson_models.dart';
import '../../lessons/data/lessons.dart';
import '../../lessons/data/letters.dart';
import '../../lessons/data/play_game.dart';
import '../../lessons/data/reading.dart';
import '../../lessons/data/writing.dart';
import '../../../shared/widgets/avatar_badge.dart';

class HomeTab extends StatelessWidget {
  final LearnerState learner;
  final void Function(String lessonId) onStartLesson;
  final VoidCallback onOpenJourney;

  const HomeTab({
    super.key,
    required this.learner,
    required this.onStartLesson,
    required this.onOpenJourney,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final child = learner.child!;
    final progress = lessonProgress(skillViews(learner.skills));
    final next = nextLesson(progress);
    final title = nextLessonTitle(next);
    final shown = progress.firstWhere((p) => p.lesson.id == next.lesson.id);
    // Under the card: how the suggested lesson went last time. Nothing for a new lesson.
    final outcome = shown.developingSkills.isNotEmpty ? Outcome.developing : Outcome.secure;
    final suggested = next.lesson;
    final note = next.kind == NextKind.start
        ? null
        : suggested is LetterLesson
            ? wellDoneText(suggested, outcome)
            : suggested is ReadingLesson
                ? readingWellDone(outcome)
                : writingWellDone(outcome);
    NextLesson? nextOfKind(bool Function(Lesson) kind) {
      final mine = progress.where((p) => kind(p.lesson)).toList();
      return mine.any((p) => p.status != LessonStatus.locked) ? nextLesson(mine) : null;
    }

    final nextReading = nextOfKind((l) => l is ReadingLesson);
    final nextWriting = nextOfKind((l) => l is WritingLesson);
    final playGame = playGameFor(progress);

    return ScreenBody(children: [
      Row(children: [
        AvatarBadge(child.avatar),
        const SizedBox(width: 14),
        Expanded(child: Text('Hi ${child.nickname}!', style: t.headlineMedium)),
      ]),
      Semantics(
        button: true,
        label: '$title. About 5 minutes.',
        child: InkWell(
          onTap: () => onStartLesson(next.lesson.id),
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: Container(
            constraints: const BoxConstraints(minHeight: 110),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              boxShadow: const [
                BoxShadow(color: AppColors.shadow, offset: Offset(0, 6)),
              ],
            ),
            child: ExcludeSemantics(
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(lessonBadge(next.lesson),
                      style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blue)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w700)),
                      const Text('About 5 minutes',
                          style: TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                ),
                const Text('▶',
                    style: TextStyle(fontSize: 28, color: AppColors.yellow)),
              ]),
            ),
          ),
        ),
      ),
      if (note != null) Text(note, style: t.bodySmall),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.25,
        children: [
          _Tile('🧩', 'Learn', onOpenJourney, color: AppColors.teal),
          _Tile('📖', 'Read', nextReading == null ? null : () => onStartLesson(nextReading.lesson.id),
              color: nextReading == null ? null : AppColors.teal, note: 'Learn the letters first'),
          _Tile('✏️', 'Write', nextWriting == null ? null : () => onStartLesson(nextWriting.lesson.id),
              color: nextWriting == null ? null : AppColors.teal, note: 'Learn to read words first'),
          _Tile('🎈', 'Play', playGame == null ? null : () => onStartLesson(playGame.id),
              color: playGame == null ? null : AppColors.teal, note: 'Learn a letter first'),
        ],
      ),
    ]);
  }
}

class _Tile extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  /// Shown under a locked tile.
  final String note;

  const _Tile(this.emoji, this.label, this.onTap, {this.color, this.note = 'Soon'});

  @override
  Widget build(BuildContext context) {
    final locked = onTap == null;
    final fg = color != null ? Colors.white : AppColors.textPrimary;
    return Semantics(
      button: true,
      enabled: !locked,
      label: locked ? '$label. $note.' : label,
      child: Opacity(
        opacity: locked ? 0.6 : 1,
        child: Material(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          elevation: 2,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            onTap: onTap,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 38)),
                  Text(label,
                      style: TextStyle(
                          fontSize: 21, fontWeight: FontWeight.w700, color: fg)),
                  if (locked)
                    Text(note,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
