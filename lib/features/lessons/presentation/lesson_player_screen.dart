import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/ids.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/prompt_bubble.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/application/learner_controller.dart';
import '../application/adaptive.dart';
import '../data/lesson_models.dart';
import '../data/letter_a_content.dart';
import 'steps/hear_step.dart';
import 'steps/identify_step.dart';
import 'steps/meet_step.dart';
import 'steps/play_step.dart';
import 'steps/step_support.dart';
import 'steps/trace_step.dart';
import 'steps/welcome_step.dart';
import 'steps/word_step.dart';

typedef _StepBuilder = Widget Function(StepDone onDone);

/// Lesson player: runs the Letter A steps in order, then saves the result
/// through the learner controller.
class LessonPlayerScreen extends ConsumerStatefulWidget {
  const LessonPlayerScreen({super.key});

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends ConsumerState<LessonPlayerScreen> {
  static final List<(String, _StepBuilder)> _steps = [
    ('welcome', (d) => WelcomeStep(onDone: d)),
    ('meet', (d) => MeetStep(onDone: d)),
    ('hear', (d) => HearStep(onDone: d)),
    ('identify', (d) => IdentifyStep(onDone: d)),
    ('trace', (d) => TraceStep(onDone: d)),
    ('word', (d) => WordStep(onDone: d)),
    ('play', (d) => PlayStep(onDone: d)),
  ];

  final DateTime _startedAt = DateTime.now().toUtc();
  final List<StepResult> _results = [];
  int _idx = 0;

  bool get _finished => _idx >= _steps.length;

  void _complete(StepOutput r) {
    setState(() {
      _results.add(StepResult(
        stepId: _steps[_idx].$1,
        items: r.items,
        errors: r.errors,
        hints: r.hints,
      ));
      _idx++;
    });
  }

  Future<void> _confirmExit() async {
    final stop = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Take a break?'),
        content: const Text('Your progress for this lesson will not be saved yet.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep going')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Stop for now')),
        ],
      ),
    );
    if (stop == true && mounted) context.pop();
  }

  Future<void> _save() async {
    final child = ref.read(learnerControllerProvider).child;
    if (child == null) return;
    await ref.read(learnerControllerProvider.notifier).recordAttempt(
          LessonAttempt(
            id: newId(),
            lessonId: letterAId,
            childId: child.id,
            startedAt: _startedAt,
            finishedAt: DateTime.now().toUtc(),
            steps: List.of(_results),
            outcome: lessonOutcome(_results),
          ),
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _idx.clamp(0, _steps.length) / _steps.length;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 18, 4),
              child: Row(children: [
                IconButton.filled(
                  tooltip: 'Stop for now',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.blueDeep,
                    minimumSize: const Size(52, 52),
                  ),
                  onPressed: _confirmExit,
                  icon: const Icon(Icons.close),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Semantics(
                    label: 'Lesson progress',
                    value: '$_idx of ${_steps.length}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 16,
                        color: AppColors.green,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: _finished
                  ? _Celebrate(outcome: lessonOutcome(_results), onSave: _save)
                  : KeyedSubtree(
                      key: ValueKey(_idx),
                      child: _steps[_idx].$2(_complete),
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Celebrate extends StatelessWidget {
  final Outcome outcome;
  final VoidCallback onSave;
  const _Celebrate({required this.outcome, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return ScreenBody(center: true, children: [
      fullWidth(const PromptBubble(Cues.celebrate)),
      Semantics(
        label: 'Three stars for finishing the lesson',
        child: const ExcludeSemantics(
            child: Text('⭐⭐⭐', style: TextStyle(fontSize: 56))),
      ),
      Text(
        outcome == Outcome.secure ? wellDoneSecure : wellDoneDeveloping,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      BigButton('Save and go home', large: true, onPressed: onSave),
    ]);
  }
}
