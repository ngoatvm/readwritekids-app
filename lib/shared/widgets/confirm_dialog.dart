import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Asks a yes/no question. Resolves to true only when the grown-up confirms.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(cancelLabel)),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Asks the grown-up to type their password. Resolves to null if cancelled.
Future<String?> passwordDialog(BuildContext context, {required String title, required String message}) async {
  final result = await showDialog<String>(
    context: context,
    builder: (_) => _PasswordDialog(title: title, message: message),
  );
  return (result == null || result.isEmpty) ? null : result;
}

/// Owns its text controller, so the controller is disposed only after the dialog's closing
/// animation has finished (disposing it earlier crashes the closing frames).
class _PasswordDialog extends StatefulWidget {
  final String title;
  final String message;
  const _PasswordDialog({required this.title, required this.message});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              obscureText: true,
              autofocus: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text('Delete everything'),
          ),
        ],
      );
}
