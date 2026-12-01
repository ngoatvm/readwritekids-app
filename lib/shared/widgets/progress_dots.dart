import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Row of dots showing position in a short sequence. Decorative: hidden from
/// screen readers (the lesson progress bar carries the semantics).
class ProgressDots extends StatelessWidget {
  final int total;
  final int at;

  const ProgressDots({super.key, required this.total, required this.at});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++)
            Container(
              width: 16,
              height: 16,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < at
                    ? AppColors.green
                    : (i == at ? AppColors.yellow : AppColors.guide),
                border:
                    i == at ? Border.all(color: AppColors.blueDeep, width: 2) : null,
              ),
            ),
        ],
      ),
    );
  }
}
