import 'package:flutter/material.dart';

import 'max_width_body.dart';

/// Scrollable, width-limited page body inside a [SafeArea]. Scrolls on small
/// phones and with large text sizes. Set [center] to centre each child.
class ScreenBody extends StatelessWidget {
  final List<Widget> children;
  final bool center;
  final EdgeInsets padding;

  const ScreenBody({
    super.key,
    required this.children,
    this.center = false,
    this.padding = const EdgeInsets.fromLTRB(18, 20, 18, 24),
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaxWidthBody(
        child: ListView(
          padding: padding,
          children: [
            for (final c in children)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: center ? Center(child: c) : c,
              ),
          ],
        ),
      ),
    );
  }
}
