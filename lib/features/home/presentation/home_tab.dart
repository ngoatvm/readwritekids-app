import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/data/learner_models.dart';
import '../../lessons/application/adaptive.dart';
import '../../lessons/data/lesson_models.dart';
import '../../lessons/data/letter_a_content.dart';
import '../../../shared/widgets/avatar_badge.dart';

class HomeTab extends StatelessWidget {
  final LearnerState learner;
  final VoidCallback onStartLesson;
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
    final done = learner.letterADone;
    final due = done && isReviewDue(learner.skills);
    final outcome = learner.letterAOutcome;
    final title = !done
        ? 'Start Letter A'
        : due
            ? 'Practise Letter A'
            : 'Visit Letter A again';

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
          onTap: onStartLesson,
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
                  child: const Text('Aa',
                      style: TextStyle(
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
      if (done && outcome != null)
        Text(outcome == Outcome.secure ? wellDoneSecure : wellDoneDeveloping,
            style: t.bodySmall),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.25,
        children: [
          _Tile('🧩', 'Learn', onOpenJourney, color: AppColors.teal),
          const _Tile('📖', 'Read', null),
          const _Tile('✏️', 'Write', null),
          const _Tile('🎈', 'Play', null),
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

  const _Tile(this.emoji, this.label, this.onTap, {this.color});

  @override
  Widget build(BuildContext context) {
    final locked = onTap == null;
    final fg = color != null ? Colors.white : AppColors.textPrimary;
    return Semantics(
      button: true,
      enabled: !locked,
      label: locked ? '$label. Coming soon.' : label,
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
                    const Text('Soon',
                        style: TextStyle(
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
