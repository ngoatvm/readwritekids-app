import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../shared/widgets/big_button.dart';
import '../../../../shared/widgets/glyph_button.dart';
import '../../../../shared/widgets/prompt_bubble.dart';
import '../../../../shared/widgets/screen_body.dart';
import '../../data/letters.dart';
import 'step_support.dart';

/// Step 2: meet the capital and small letter.
class MeetStep extends ConsumerStatefulWidget {
  final LetterLesson lesson;
  final LessonCues cues;
  final StepDone onDone;
  const MeetStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<MeetStep> createState() => _MeetStepState();
}

class _MeetStepState extends ConsumerState<MeetStep> {
  bool _upper = false;
  bool _lower = false;

  Future<void> _tap(bool upper) async {
    // Finish speaking before updating the prompt so audio is not cut off.
    await ref
        .read(audioServiceProvider)
        .say(upper ? widget.cues.upper : widget.cues.lower);
    if (!mounted) return;
    setState(() => upper ? _upper = true : _lower = true);
  }

  @override
  Widget build(BuildContext context) {
    final both = _upper && _lower;
    Widget card(bool upper, bool seen) => GlyphButton(
          label: upper ? 'Capital ${widget.lesson.upper}' : 'Small ${widget.lesson.lower}',
          size: 150,
          correct: seen,
          onTap: () => _tap(upper),
          child: Text(upper ? widget.lesson.upper : widget.lesson.lower,
              style: glyphStyle.copyWith(fontSize: 96)),
        );
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(both ? widget.cues.meetDone : widget.cues.meetIntro)),
      Row(mainAxisSize: MainAxisSize.min, children: [
        card(true, _upper),
        const SizedBox(width: 16),
        card(false, _lower),
      ]),
      BigButton('Next ▶',
          large: true,
          onPressed: both ? () => widget.onDone(const StepOutput()) : null),
    ]);
  }
}
