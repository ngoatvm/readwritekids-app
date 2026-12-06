import 'package:flutter/material.dart';

import '../../../../shared/widgets/big_button.dart';
import '../../../../shared/widgets/prompt_bubble.dart';
import '../../../../shared/widgets/screen_body.dart';
import '../../data/letters.dart';
import 'step_support.dart';

/// Step 1: welcome and introduction.
class WelcomeStep extends StatelessWidget {
  final LetterLesson lesson;
  final LessonCues cues;
  final StepDone onDone;
  const WelcomeStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(cues.welcome)),
      const ExcludeSemantics(child: Text('🦉', style: TextStyle(fontSize: 96))),
      BigButton("Let's go ▶",
          large: true, onPressed: () => onDone(const StepOutput())),
    ]);
  }
}
