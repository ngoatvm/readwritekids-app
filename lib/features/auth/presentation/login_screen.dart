import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/screen_body.dart';
import '../application/auth_controller.dart';
import 'auth_form_support.dart';

class LoginScreen extends ConsumerStatefulWidget {
  /// True when a signed-out caregiver signs in again from the grown-ups area.
  final bool reauth;
  const LoginScreen({super.key, this.reauth = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  bool get _valid => _email.text.contains('@') && _password.text.isNotEmpty;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_valid || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).login(email: _email.text.trim(), password: _password.text);
      // Signing in from the welcome screen: the router moves on once the session is ready.
      if (widget.reauth && mounted) context.pop();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: BackButton(onPressed: () => widget.reauth ? context.pop() : context.go('/welcome')),
      ),
      body: ScreenBody(children: [
        Text('Welcome back', style: t.headlineMedium),
        Text('Sign in as the parent or caregiver.', style: t.bodyLarge),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(labelText: 'Email'),
          onChanged: (_) => setState(() {}),
        ),
        PasswordField(
          controller: _password,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: _submit,
        ),
        FormError(_error),
        BigButton(_busy ? 'Signing in…' : 'Sign in', onPressed: _valid && !_busy ? _submit : null),
        TextButton(
          onPressed: () => context.push('/forgot-password'),
          child: const Text('Forgot your password?'),
        ),
        if (!widget.reauth)
          TextButton(
            onPressed: () => context.go('/register'),
            child: const Text('New here? Create an account'),
          ),
      ]),
    );
  }
}
