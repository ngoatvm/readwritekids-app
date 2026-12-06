import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/providers/core_providers.dart';
import '../../../../../shared/widgets/app_card.dart';
import '../../../../../shared/widgets/big_button.dart';
import '../../../../../shared/widgets/prompt_bubble.dart';
import '../../../../../shared/widgets/screen_body.dart';
import '../../../data/lessons.dart';
import '../../../data/reading.dart';
import '../step_support.dart';
import 'word_tiles.dart';

/// Reading and writing step 2: Ollie models a word sound by sound. Tap a word to hear its sounds,
/// then the word. No evidence.
class ModelStep extends ConsumerStatefulWidget {
  final WordLesson lesson;
  final WordCues cues;
  final StepDone onDone;
  const ModelStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<ModelStep> createState() => _ModelStepState();
}

class _ModelStepState extends ConsumerState<ModelStep> {
  final Set<String> _heard = {};

  Future<void> _hear(String w) async {
    await ref.read(audioServiceProvider).say(modelCue(w));
    if (mounted) setState(() => _heard.add(w));
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.lesson.modelWords.every(_heard.contains);
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(all ? widget.cues.modelDone : widget.cues.modelIntro)),
      for (final w in widget.lesson.modelWords)
        Semantics(
          button: true,
          label: 'Hear $w',
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: () => _hear(w),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  WordTiles(word: w, lit: _heard.contains(w) ? {for (var i = 0; i < w.length; i++) i} : const {}),
                  const SizedBox(width: 12),
                  const Text('🔊', style: TextStyle(fontSize: 30)),
                ]),
              ),
            ),
          ),
        ),
      BigButton('Next ▶', large: true, onPressed: all ? () => widget.onDone(const StepOutput()) : null),
    ]);
  }
}
