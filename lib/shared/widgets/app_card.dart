import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// White rounded card with the soft app shadow.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        boxShadow: const [BoxShadow(color: AppColors.shadow, offset: Offset(0, 6))],
      ),
      // A transparent Material lets list tiles and switches inside the card paint their ink
      // splashes above the card's background.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
