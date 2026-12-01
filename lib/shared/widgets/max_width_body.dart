import 'package:flutter/material.dart';

/// Centers its [child] within a comfortable maximum width on large screens
/// (tablets, landscape) so the phone-first layout doesn't stretch. On narrower
/// screens the child passes through unchanged.
class MaxWidthBody extends StatelessWidget {
  final Widget child;

  /// Maximum content width.
  final double maxWidth;

  /// Horizontal alignment of the constrained child within the extra space.
  final Alignment alignment;

  const MaxWidthBody({
    super.key,
    required this.child,
    this.maxWidth = 640,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
