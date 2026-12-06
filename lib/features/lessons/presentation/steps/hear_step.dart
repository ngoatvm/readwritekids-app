import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../shared/widgets/big_button.dart';
import '../../../../shared/widgets/glyph_button.dart';
import '../../../../shared/widgets/prompt_bubble.dart';
import '../../../../shared/widgets/screen_body.dart';
import '../../data/letters.dart';
import 'step_support.dart';

/// Step 3: hear the target sound. No speech recognition: the child says it
/// aloud and taps when done.
class HearStep extends ConsumerStatefulWidget {
  final LetterLesson lesson;
  final LessonCues cues;
  final StepDone onDone;
  const HearStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<HearStep> createState() => _HearStepState();
}

class _HearStepState extends ConsumerState<HearStep> {
  bool _heard = false;
  bool _said = false;

  Future<void> _listen() async {
    await ref.read(audioServiceProvider).say(widget.cues.sound);
    if (mounted) setState(() => _heard = true);
  }

  @override
  Widget build(BuildContext context) {
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(_heard ? widget.cues.hearSay : widget.cues.hearIntro)),
      GlyphButton(
        label: 'Hear the sound ${widget.lesson.lower}, as in ${widget.lesson.exampleWord.word}',
        size: 190,
        onTap: _listen,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(widget.lesson.lower, style: glyphStyle.copyWith(fontSize: 90)),
          const Text('🔊', style: TextStyle(fontSize: 30)),
        ]),
      ),
      if (_heard && !_said)
        BigButton('I said it!', onPressed: () => setState(() => _said = true)),
      if (_said)
        BigButton('Next ▶',
            large: true, onPressed: () => widget.onDone(const StepOutput())),
    ]);
  }
}
