import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/screen_body.dart';
import '../application/auth_controller.dart';
import 'auth_form_support.dart';

/// Asks for a password reset link. The link opens the web app, where the new password is chosen.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  bool get _valid => _email.text.contains('@');

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_valid || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).forgotPassword(_email.text.trim());
      if (mounted) setState(() => _sent = true);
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
        leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/login')),
      ),
      body: ScreenBody(children: [
        Text('Forgot your password?', style: t.headlineMedium),
        if (!_sent) ...[
          Text('Enter the email you signed up with and we will send a link to choose a new one.', style: t.bodyLarge),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'Email'),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          FormError(_error),
          BigButton(_busy ? 'Sending…' : 'Send reset link', onPressed: _valid && !_busy ? _submit : null),
        ] else ...[
          AppCard(
            child: Text(
              'If there is an account for ${_email.text.trim()}, we have sent a link. '
              'It opens in your browser, where you choose a new password. '
              'The link works once and expires in an hour. Then come back here and sign in.',
              style: t.bodyLarge,
            ),
          ),
          BigButton('Back to sign in', onPressed: () => context.canPop() ? context.pop() : context.go('/login')),
        ],
      ]),
    );
  }
}
