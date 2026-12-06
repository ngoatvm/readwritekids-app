import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/data/learner_models.dart';
import '../../lessons/application/lesson_progress.dart';
import '../../lessons/data/letters.dart';
import '../../lessons/data/reading.dart';
import '../../lessons/data/writing.dart';

/// Stickers for effort and finishing: one per letter practised, a tracing star, a reading star
/// and a spelling star.
/// Nothing is ever taken away.
class RewardsTab extends StatelessWidget {
  final LearnerState learner;
  const RewardsTab({super.key, required this.learner});

  @override
  Widget build(BuildContext context) {
    final progress = lessonProgress(skillViews(learner.skills));
    final letters = progress.where((p) => p.lesson is LetterLesson).toList();
    final anyLetter = letters.any((p) => p.started);
    final anyReading = progress.any((p) => p.lesson is ReadingLesson && p.started);
    final anyWriting = progress.any((p) => p.lesson is WritingLesson && p.started);
    return ScreenBody(children: [
      Text('My stickers', style: Theme.of(context).textTheme.headlineMedium),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.05,
        children: [
          for (final p in letters)
            _Sticker(icon: '🌟', label: 'Letter ${(p.lesson as LetterLesson).upper} explorer', got: p.started),
          _Sticker(icon: '✏️', label: 'Tracing star', got: anyLetter),
          _Sticker(icon: '📖', label: 'Word reader', got: anyReading),
          _Sticker(icon: '🖍️', label: 'Word speller', got: anyWriting),
        ],
      ),
      Text('Stickers are for effort and finishing. Nothing is ever taken away.',
          style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}

class _Sticker extends StatelessWidget {
  final String icon;
  final String label;
  final bool got;

  const _Sticker({required this.icon, required this.label, required this.got});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: got ? 1 : 0.6,
      child: AppCard(
        child: Semantics(
          label: got ? label : 'Locked sticker. Keep learning to earn it.',
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(got ? icon : '❔', style: const TextStyle(fontSize: 48)),
                Text(got ? label : 'Keep learning to earn me',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
