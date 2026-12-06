import 'package:flutter/material.dart';

import '../../../../../shared/widgets/big_button.dart';
import '../../../../../shared/widgets/prompt_bubble.dart';
import '../../../../../shared/widgets/screen_body.dart';
import '../../../data/reading.dart';
import '../step_support.dart';

/// Reading step 1: welcome.
class ReadingWelcomeStep extends StatelessWidget {
  final ReadingLesson lesson;
  final ReadingCues cues;
  final StepDone onDone;
  const ReadingWelcomeStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(cues.welcome)),
      const ExcludeSemantics(child: Text('🦉📖', style: TextStyle(fontSize: 96))),
      BigButton("Let's go ▶", large: true, onPressed: () => onDone(const StepOutput())),
    ]);
  }
}
