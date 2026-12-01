import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum BigButtonKind { primary, secondary, danger }

/// Large, rounded, high-contrast button for children and caregivers.
class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final BigButtonKind kind;
  final bool large;

  const BigButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.kind = BigButtonKind.primary,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = switch (kind) {
      BigButtonKind.primary => AppColors.blue,
      BigButtonKind.secondary => Colors.white,
      BigButtonKind.danger => AppColors.danger,
    };
    final fg = kind == BigButtonKind.secondary ? AppColors.blueDeep : Colors.white;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: large ? 72 : AppTheme.minTouch,
        minWidth: 140,
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: large ? 40 : 28, vertical: 14),
          shape: StadiumBorder(
            side: kind == BigButtonKind.secondary
                ? const BorderSide(color: AppColors.blue, width: 3)
                : BorderSide.none,
          ),
          textStyle: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: large ? 22 : 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
