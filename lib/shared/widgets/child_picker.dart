import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../features/learner/application/learner_controller.dart';

/// Row of the account's children. Choosing one makes them the active learner.
class ChildPicker extends ConsumerWidget {
  const ChildPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(learnerControllerProvider.select((s) => s.children));
    final activeId = ref.watch(learnerControllerProvider.select((s) => s.child?.id));
    return Wrap(spacing: 10, runSpacing: 10, children: [
      for (final c in children)
        Semantics(
          button: true,
          selected: c.id == activeId,
          label: c.nickname,
          child: ChoiceChip(
            avatar: ExcludeSemantics(child: Text(c.avatar, style: const TextStyle(fontSize: 26))),
            label: Text(c.nickname),
            selected: c.id == activeId,
            onSelected: (_) => ref.read(learnerControllerProvider.notifier).switchChild(c.id),
            labelStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: c.id == activeId ? Colors.white : AppColors.blueDeep,
            ),
            selectedColor: AppColors.blue,
            showCheckmark: false,
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            side: const BorderSide(color: AppColors.blue, width: 3),
            shape: const StadiumBorder(),
          ),
        ),
    ]);
  }
}
