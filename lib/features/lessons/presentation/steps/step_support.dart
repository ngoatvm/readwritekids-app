import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// What a step reports when the child finishes it.
class StepOutput {
  final int items;
  final int errors;
  final int hints;
  const StepOutput({this.items = 0, this.errors = 0, this.hints = 0});
}

typedef StepDone = void Function(StepOutput result);

/// Mutable counters used while a step runs.
class StepTally {
  int items = 0;
  int errors = 0;
  int hints = 0;

  StepOutput get result =>
      StepOutput(items: items, errors: errors, hints: hints);
}

/// Schedules a callback and cancels it if the step goes away first.
mixin Later<T extends StatefulWidget> on State<T> {
  Timer? _timer;

  void later(Duration d, VoidCallback fn) {
    _timer?.cancel();
    _timer = Timer(d, () {
      if (mounted) fn();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Big letter style used on cards and buttons.
const TextStyle glyphStyle = TextStyle(
  fontSize: 56,
  fontWeight: FontWeight.w700,
  color: AppColors.blueDeep,
);

Widget fullWidth(Widget child) => SizedBox(width: double.infinity, child: child);
