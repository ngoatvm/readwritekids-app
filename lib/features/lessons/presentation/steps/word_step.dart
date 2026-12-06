import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/big_button.dart';
import '../../../../shared/widgets/glyph_button.dart';
import '../../../../shared/widgets/prompt_bubble.dart';
import '../../../../shared/widgets/screen_body.dart';
import '../../data/letters.dart';
import 'step_support.dart';

/// Step 6: connect the letter to the reviewed example word.
/// Picture-based sound task only. No word building or decoding.
class WordStep extends ConsumerStatefulWidget {
  final LetterLesson lesson;
  final LessonCues cues;
  final StepDone onDone;
  const WordStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<WordStep> createState() => _WordStepState();
}

class _WordStepState extends ConsumerState<WordStep> with Later {
  final _tally = StepTally();
  late final AudioService _audio = ref.read(audioServiceProvider);
  late final List<WordChoice> _choices = [...widget.lesson.wordChoices]..shuffle();
  bool _ask = false;
  int _errors = 0;
  bool _ok = false;

  void _pick(bool correct) {
    if (_ok) return;
    if (correct) {
      _tally.items++;
      setState(() => _ok = true);
      _audio.say(widget.cues.good);
      later(const Duration(milliseconds: 1100), () => widget.onDone(_tally.result));
    } else {
      _tally.errors++;
      final n = _errors + 1;
      setState(() => _errors = n);
      if (n == 2) _tally.hints++;
      _audio.say(widget.cues.wordWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ask) {
      return ScreenBody(center: true, children: [
        fullWidth(PromptBubble(widget.cues.wordIntro)),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
          child: ExcludeSemantics(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.lesson.exampleWord.emoji, style: const TextStyle(fontSize: 80)),
              Text('${widget.lesson.upper}${widget.lesson.lower}', style: glyphStyle),
              Text(widget.lesson.exampleWord.word,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
        BigButton('Next ▶',
            large: true, onPressed: () => setState(() => _ask = true)),
      ]);
    }
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(widget.cues.wordAsk)),
      Wrap(
        spacing: 14,
        runSpacing: 14,
        alignment: WrapAlignment.center,
        children: [
          for (final c in _choices)
            GlyphButton(
              label: c.word,
              glow: _errors >= 2 && c.correct && !_ok,
              correct: _ok && c.correct,
              onTap: () => _pick(c.correct),
              child: Text(c.emoji, style: const TextStyle(fontSize: 52)),
            ),
        ],
      ),
    ]);
  }
}
