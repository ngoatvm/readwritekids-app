import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Round badge showing the child's avatar emoji.
class AvatarBadge extends StatelessWidget {
  final String emoji;
  const AvatarBadge(this.emoji, {super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 76,
        height: 76,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.shadow, offset: Offset(0, 4))],
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 42)),
      ),
    );
  }
}
