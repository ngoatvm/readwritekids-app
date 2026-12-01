import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Arithmetic parent gate for sensitive settings. Resolves to true when a
/// grown-up answers correctly. Children aged 3-9 rarely solve two-digit sums.
Future<bool> showParentGate(BuildContext context) async {
  final rng = Random();
  final a = 6 + rng.nextInt(6);
  final b = 7 + rng.nextInt(6);
  final controller = TextEditingController();
  var wrong = false;
  final passed = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('Grown-ups only'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What is $a + $b?'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
            ),
            if (wrong)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'That is not right. Please try again.',
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (int.tryParse(controller.text.trim()) == a + b) {
                Navigator.pop(ctx, true);
              } else {
                controller.clear();
                setState(() => wrong = true);
              }
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  return passed ?? false;
}
