import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/constants/avatars.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/screen_body.dart';
import '../application/onboarding_providers.dart';
import '../data/onboarding_models.dart';

class ChildSetupScreen extends ConsumerStatefulWidget {
  const ChildSetupScreen({super.key});

  @override
  ConsumerState<ChildSetupScreen> createState() => _ChildSetupScreenState();
}

class _ChildSetupScreenState extends ConsumerState<ChildSetupScreen> {
  final _nickname = TextEditingController();
  String _avatar = kAvatars.first;
  String _age = '5-6';

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  void _next() {
    ref.read(childDraftProvider.notifier).state = ChildDraft(
      nickname: _nickname.text.trim(),
      avatar: _avatar,
      ageBand: _age,
    );
    context.go('/placement');
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final adding = ref.watch(addingChildProvider);
    return Scaffold(
      body: ScreenBody(children: [
        if (adding)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {
                ref.read(addingChildProvider.notifier).state = false;
                context.go('/grown-ups');
              },
              child: const Text('Cancel'),
            ),
          ),
        Text(adding ? 'Add another child' : 'Who is learning?', style: t.headlineMedium),
        Text('Nickname (not the full name)', style: t.titleLarge),
        TextField(
          controller: _nickname,
          maxLength: 20,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        Text('Age', style: t.titleLarge),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final a in kAgeBands)
            ChoiceChip(
              label: Text('$a years'),
              selected: _age == a,
              onSelected: (_) => setState(() => _age = a),
              labelStyle: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _age == a ? Colors.white : AppColors.blueDeep,
              ),
              selectedColor: AppColors.blue,
              checkmarkColor: Colors.white,
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              side: const BorderSide(color: AppColors.blue, width: 3),
              shape: const StadiumBorder(),
            ),
        ]),
        Text('Pick a friend', style: t.titleLarge),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final a in kAvatars)
            Semantics(
              button: true,
              selected: _avatar == a,
              label: 'Avatar $a',
              child: GestureDetector(
                onTap: () => setState(() => _avatar = a),
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _avatar == a ? AppColors.scaffold : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _avatar == a ? AppColors.blue : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: Text(a, style: const TextStyle(fontSize: 38)),
                  ),
                ),
              ),
            ),
        ]),
        BigButton('Next',
            onPressed: _nickname.text.trim().isEmpty ? null : _next),
      ]),
    );
  }
}
