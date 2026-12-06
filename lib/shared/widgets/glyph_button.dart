import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Big tappable card holding a letter, picture or emoji. [glow] pulses it to
/// draw attention (used for hints). [correct] marks a right answer.
class GlyphButton extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback onTap;
  final bool glow;
  final bool correct;
  final double size;

  /// Defaults to [size] (a square). Written words use a wider, shorter card.
  final double? height;

  const GlyphButton({
    super.key,
    required this.label,
    required this.child,
    required this.onTap,
    this.glow = false,
    this.correct = false,
    this.size = 104,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: _Pulse(
            active: glow,
            child: Container(
              width: size,
              height: height ?? size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: correct ? AppColors.greenLight : Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radius),
                border: Border.all(
                  color: correct
                      ? AppColors.green
                      : (glow ? AppColors.yellow : AppColors.blue),
                  width: 4,
                ),
                boxShadow: const [
                  BoxShadow(color: AppColors.shadow, offset: Offset(0, 6)),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Pulse extends StatefulWidget {
  final bool active;
  final Widget child;
  const _Pulse({required this.active, required this.child});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Pulse old) {
    super.didUpdateWidget(old);
    _sync();
  }

  // Honour the system "reduce motion" setting.
  void _sync() {
    final reduce = MediaQuery.of(context).disableAnimations;
    if (widget.active && !reduce) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) =>
          Transform.scale(scale: 1 + 0.08 * sin(_c.value * pi), child: child),
      child: widget.child,
    );
  }
}
