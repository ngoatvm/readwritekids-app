import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/avatar_badge.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/child_picker.dart';
import '../../../shared/widgets/parent_gate.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/application/learner_controller.dart';

/// The child's profile, with a way into the grown-ups area behind the parent gate.
class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final child = ref.watch(learnerControllerProvider.select((s) => s.child));
    if (child == null) return const SizedBox.shrink();
    final hasSiblings = ref.watch(learnerControllerProvider.select((s) => s.children.length > 1));

    return ScreenBody(children: [
      Row(children: [
        AvatarBadge(child.avatar),
        const SizedBox(width: 14),
        Expanded(child: Text(child.nickname, style: t.headlineMedium)),
      ]),
      if (hasSiblings) const ChildPicker(),
      Text('Progress, settings and account controls are for grown-ups.', style: t.bodySmall),
      BigButton(
        'Grown-ups area',
        kind: BigButtonKind.secondary,
        onPressed: () async {
          final ok = await showParentGate(context);
          if (ok && context.mounted) context.push('/grown-ups');
        },
      ),
    ]);
  }
}
