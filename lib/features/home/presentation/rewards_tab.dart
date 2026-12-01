import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/data/learner_models.dart';

/// Stickers for effort and finishing. Nothing is ever taken away.
class RewardsTab extends StatelessWidget {
  final LearnerState learner;
  const RewardsTab({super.key, required this.learner});

  @override
  Widget build(BuildContext context) {
    final done = learner.letterADone;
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
          _Sticker(icon: '🌟', label: 'Letter A explorer', got: done),
          _Sticker(icon: '✏️', label: 'Tracing star', got: done),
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
