import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/screen_body.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: ScreenBody(
        center: true,
        padding: const EdgeInsets.fromLTRB(18, 60, 18, 24),
        children: [
          const ExcludeSemantics(child: Text('🦉📚', style: TextStyle(fontSize: 80))),
          Text('ReadWrite Kids', style: t.headlineMedium),
          Text(
            'Learn to read and write, one little step at a time.',
            textAlign: TextAlign.center,
            style: t.bodyLarge,
          ),
          BigButton('Create a grown-up account', large: true, onPressed: () => context.go('/register')),
          BigButton('I already have an account', kind: BigButtonKind.secondary, onPressed: () => context.go('/login')),
          Text('A parent or caregiver sets things up first.', style: t.bodySmall),
        ],
      ),
    );
  }
}
