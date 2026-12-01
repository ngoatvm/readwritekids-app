import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/data/learner_models.dart';

/// Learning path. Only Letter A exists in Milestone 1; the rest are locked.
class JourneyTab extends StatelessWidget {
  final LearnerState learner;
  final VoidCallback onStartLesson;

  const JourneyTab({super.key, required this.learner, required this.onStartLesson});

  static const _upcoming = ['Ss', 'Tt', 'Ii', 'Pp', 'Nn'];

  @override
  Widget build(BuildContext context) {
    final done = learner.letterADone;
    return ScreenBody(center: true, children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Text('My journey',
            style: Theme.of(context).textTheme.headlineMedium),
      ),
      Transform.translate(
        offset: const Offset(-40, 0),
        child: _Node(
          label: 'Aa',
          color: done ? AppColors.green : AppColors.blue,
          current: !done,
          badge: done ? '✓' : null,
          onTap: onStartLesson,
          semantics: 'Letter A. Open lesson.',
        ),
      ),
      for (var i = 0; i < _upcoming.length; i++)
        Transform.translate(
          offset: Offset(i.isEven ? 40 : -40, 0),
          child: _Node(
            label: _upcoming[i],
            color: const Color(0xFFC7D0EA),
            badge: '🔒',
            semantics: 'Letter ${_upcoming[i][0]}. Coming soon.',
          ),
        ),
      Text(
        'More letters are on the way. Letter order is pending specialist review.',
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
