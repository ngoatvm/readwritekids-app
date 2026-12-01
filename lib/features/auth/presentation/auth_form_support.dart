import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';

/// Turns any error into a friendly sentence for a form.
String friendlyError(Object e) {
  if (e is ApiException) {
    if (e.code == 'EMAIL_TAKEN') return 'There is already an account with this email. Try signing in.';
    if (e.isRateLimited) return 'Too many tries. Please wait a few minutes and try again.';
    return e.message;
  }
  return 'Something went wrong. Please try again.';
}

class FormError extends StatelessWidget {
  final String? message;
  const FormError(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Text(message!, style: const TextStyle(color: AppColors.danger, fontSize: 16)),
    );
  }
}

/// Password field with a show/hide toggle.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;
  final bool newPassword;

  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
    this.newPassword = false,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      onChanged: widget.onChanged,
      textInputAction: widget.textInputAction,
      onSubmitted: (_) => widget.onSubmitted?.call(),
      autofillHints: [widget.newPassword ? AutofillHints.newPassword : AutofillHints.password],
      decoration: InputDecoration(
        labelText: widget.label,
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Show password' : 'Hide password',
          icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}
