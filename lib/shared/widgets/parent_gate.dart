import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Arithmetic parent gate for sensitive settings. Resolves to true when a
/// grown-up answers correctly. Children aged 3-9 rarely solve two-digit sums.
Future<bool> showParentGate(BuildContext context) async {
  final passed = await showDialog<bool>(context: context, builder: (_) => const _ParentGateDialog());
  return passed ?? false;
}

/// Owns its text controller, so the controller is disposed only after the dialog's closing
/// animation has finished (disposing it earlier crashes the closing frames).
class _ParentGateDialog extends StatefulWidget {
  const _ParentGateDialog();

  @override
  State<_ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<_ParentGateDialog> {
  final _controller = TextEditingController();
  late final int _a;
  late final int _b;
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _a = 6 + rng.nextInt(6);
    _b = 7 + rng.nextInt(6);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    if (int.tryParse(_controller.text.trim()) == _a + _b) {
      Navigator.pop(context, true);
    } else {
      _controller.clear();
      setState(() => _wrong = true);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Grown-ups only'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What is $_a + $_b?'),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              onSubmitted: (_) => _check(),
            ),
            if (_wrong)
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
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: _check, child: const Text('Continue')),
        ],
      );
}
