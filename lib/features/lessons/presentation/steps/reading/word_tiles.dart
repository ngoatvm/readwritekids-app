import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';

/// A word shown as one tile per letter, so each sound can be seen (and tapped).
class WordTiles extends StatelessWidget {
  final String word;
  final Set<int> lit;
  final void Function(int index)? onTapLetter;
  const WordTiles({super.key, required this.word, this.lit = const {}, this.onTapLetter});

  @override
  Widget build(BuildContext context) {
    final letters = word.split('');
    Widget tile(int i) {
      final on = lit.contains(i);
      final box = Container(
        width: 72,
        height: 84,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? AppColors.greenLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? AppColors.green : AppColors.blue, width: 4),
          boxShadow: const [BoxShadow(color: AppColors.shadow, offset: Offset(0, 5))],
        ),
        child: Text(letters[i],
            style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w700, color: AppColors.blueDeep)),
      );
      if (onTapLetter == null) return ExcludeSemantics(child: box);
      return Semantics(
        button: true,
        label: 'Sound ${letters[i]}',
        child: ExcludeSemantics(child: GestureDetector(onTap: () => onTapLetter!(i), child: box)),
      );
    }

    return Semantics(
      label: onTapLetter == null ? null : 'The word $word',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < letters.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          tile(i),
        ],
      ]),
    );
  }
}
