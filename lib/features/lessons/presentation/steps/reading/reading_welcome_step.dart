import 'package:flutter/material.dart';

import '../../../../../shared/widgets/big_button.dart';
import '../../../../../shared/widgets/prompt_bubble.dart';
import '../../../../../shared/widgets/screen_body.dart';
import '../../../data/lessons.dart';
import '../../../data/writing.dart';
import '../step_support.dart';

/// Reading and writing step 1: welcome.
class ReadingWelcomeStep extends StatelessWidget {
  final WordLesson lesson;
  final WordCues cues;
  final StepDone onDone;
  const ReadingWelcomeStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(cues.welcome)),
      ExcludeSemantics(child: Text(lesson is WritingLesson ? '🦉✏️' : '🦉📖', style: const TextStyle(fontSize: 96))),
      BigButton("Let's go ▶", large: true, onPressed: () => onDone(const StepOutput())),
    ]);
  }
}
