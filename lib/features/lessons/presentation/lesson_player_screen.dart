import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/utils/ids.dart';
import '../../../shared/widgets/big_button.dart';
import '../../../shared/widgets/prompt_bubble.dart';
import '../../../shared/widgets/screen_body.dart';
import '../../learner/application/learner_controller.dart';
import '../application/adaptive.dart';
import '../data/lesson_models.dart';
import '../data/lessons.dart';
import '../data/letters.dart';
import '../data/play_game.dart';
import '../data/reading.dart';
import '../data/writing.dart';
import 'steps/reading/spell_step.dart';
import 'steps/reading/blend_step.dart';
import 'steps/reading/find_step.dart';
import 'steps/reading/model_step.dart';
import 'steps/reading/reading_welcome_step.dart';
import 'steps/hear_step.dart';
import 'steps/identify_step.dart';
import 'steps/meet_step.dart';
import 'steps/play_step.dart';
import 'steps/step_support.dart';
import 'steps/trace_step.dart';
import 'steps/welcome_step.dart';
import 'steps/word_step.dart';

typedef _StepBuilder = Widget Function(StepDone onDone);

/// Lesson player: runs a lesson's steps in order, then saves the result
/// through the learner controller.
class LessonPlayerScreen extends ConsumerStatefulWidget {
  final Lesson lesson;
  const LessonPlayerScreen({super.key, required this.lesson});

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends ConsumerState<LessonPlayerScreen> {
  late final List<(String, _StepBuilder)> _steps = _stepsFor(widget.lesson);
  late final Cue _celebrate = switch (widget.lesson) {
    final LetterLesson l => LessonCues.of(l).celebrate,
    WritingLesson() => const WritingCues().celebrate,
    PlayGame() => const PlayCues().celebrate,
    _ => const ReadingCues().celebrate,
  };

  /// The steps of a lesson, with their content bound in.
  static List<(String, _StepBuilder)> _stepsFor(Lesson lesson) {
    if (lesson is LetterLesson) {
      final c = LessonCues.of(lesson);
      return [
        ('welcome', (d) => WelcomeStep(lesson: lesson, cues: c, onDone: d)),
        ('meet', (d) => MeetStep(lesson: lesson, cues: c, onDone: d)),
        ('hear', (d) => HearStep(lesson: lesson, cues: c, onDone: d)),
        ('identify', (d) => IdentifyStep(lesson: lesson, cues: c, onDone: d)),
        ('trace', (d) => TraceStep(lesson: lesson, cues: c, onDone: d)),
        ('word', (d) => WordStep(lesson: lesson, cues: c, onDone: d)),
        ('play', (d) => PlayStep(lesson: lesson, cues: c, onDone: d)),
      ];
    }
    if (lesson is PlayGame) {
      const c = PlayCues();
      return [
        ('welcome', (d) => _PlayWelcome(cue: c.welcome, onDone: d)),
        for (final l in lesson.letters)
          () {
            final lc = LessonCues.of(l);
            return (popStepId(l), (StepDone d) => PlayStep(lesson: l, cues: lc, onDone: d));
          }(),
      ];
    }
    if (lesson is WritingLesson) {
      const c = WritingCues();
      return [
        for (final id in lesson.steps)
          (
            id,
            switch (id) {
              'welcome' => (d) => ReadingWelcomeStep(lesson: lesson, cues: c, onDone: d),
              'model' => (d) => ModelStep(lesson: lesson, cues: c, onDone: d),
              _ => (d) => SpellStep(lesson: lesson, cues: c, onDone: d),
            },
          ),
      ];
    }
    final r = lesson as ReadingLesson;
    const c = ReadingCues();
    return [
      for (final id in r.steps)
        (
          id,
          switch (id) {
            'welcome' => (d) => ReadingWelcomeStep(lesson: r, cues: c, onDone: d),
            'model' => (d) => ModelStep(lesson: r, cues: c, onDone: d),
            'blend' => (d) => BlendStep(lesson: r, cues: c, onDone: d),
            _ => (d) => FindStep(lesson: r, cues: c, onDone: d),
          },
        ),
    ];
  }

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
            lessonId: widget.lesson.id,
            childId: child.id,
            startedAt: _startedAt,
            finishedAt: DateTime.now().toUtc(),
            steps: List.of(_results),
            outcome: lessonOutcome(widget.lesson.id, _results),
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
                  ? _Celebrate(
                      lesson: widget.lesson,
                      celebrate: _celebrate,
                      outcome: lessonOutcome(widget.lesson.id, _results),
                      onSave: _save,
                    )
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
  final Lesson lesson;
  final Cue celebrate;
  final Outcome outcome;
  final VoidCallback onSave;
  const _Celebrate({required this.lesson, required this.celebrate, required this.outcome, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(celebrate)),
      Semantics(
        label: 'Three stars for finishing the lesson',
        child: const ExcludeSemantics(
            child: Text('⭐⭐⭐', style: TextStyle(fontSize: 56))),
      ),
      Text(
        switch (lesson) {
          final LetterLesson l => wellDoneText(l, outcome),
          WritingLesson() => writingWellDone(outcome),
          PlayGame() => playWellDone(outcome),
          _ => readingWellDone(outcome),
        },
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      BigButton('Save and go home', large: true, onPressed: onSave),
    ]);
  }
}

/// First step of the letter pop game.
class _PlayWelcome extends StatelessWidget {
  final Cue cue;
  final StepDone onDone;
  const _PlayWelcome({required this.cue, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(cue)),
      const ExcludeSemantics(child: Text('🦉🎈', style: TextStyle(fontSize: 96))),
      BigButton("Let's play ▶", large: true, onPressed: () => onDone(const StepOutput())),
    ]);
  }
}
