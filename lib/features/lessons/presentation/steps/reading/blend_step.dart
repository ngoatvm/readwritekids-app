import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/audio/audio_service.dart';
import '../../../../../core/providers/core_providers.dart';
import '../../../../../shared/widgets/glyph_button.dart';
import '../../../../../shared/widgets/progress_dots.dart';
import '../../../../../shared/widgets/prompt_bubble.dart';
import '../../../../../shared/widgets/screen_body.dart';
import '../../../data/reading.dart';
import '../step_support.dart';
import 'word_tiles.dart';

/// Reading step: blend the sounds and pick the matching picture.
/// Rules: tapping letters is always allowed and never counts against the child. After 2 wrong
/// pictures in a round, Ollie says the whole word and the right picture glows (a hint).
class BlendStep extends ConsumerStatefulWidget {
  final ReadingLesson lesson;
  final ReadingCues cues;
  final StepDone onDone;
  const BlendStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<BlendStep> createState() => _BlendStepState();
}

class _BlendStepState extends ConsumerState<BlendStep> with Later {
  final _tally = StepTally();
  late final AudioService _audio = ref.read(audioServiceProvider);
  late final List<BlendRound> _rounds = widget.lesson.blendRounds;
  int _round = 0;
  int _roundErrors = 0;
  bool _ok = false;
  final Set<int> _lit = {};
  late List<String> _choices = _shuffled();

  List<String> _shuffled() => [..._rounds[_round].choices]..shuffle();

  void _tapLetter(int i) {
    setState(() => _lit.add(i));
    _audio.say(soundCue(_rounds[_round].word[i]));
  }

  void _pick(String w) {
    if (_ok) return;
    final r = _rounds[_round];
    if (w == r.word) {
      _tally.items++;
      setState(() => _ok = true);
      _audio.say(widget.cues.good);
      later(const Duration(milliseconds: 1100), () {
        if (_round + 1 >= _rounds.length) {
          widget.onDone(_tally.result);
        } else {
          setState(() {
            _ok = false;
            _roundErrors = 0;
            _lit.clear();
            _round++;
            _choices = _shuffled();
          });
        }
      });
    } else {
      _tally.errors++;
      final n = _roundErrors + 1;
      setState(() => _roundErrors = n);
      if (n == 2) {
        _tally.hints++;
        _audio.say(modelCue(r.word));
      } else {
        _audio.say(widget.cues.blendWrong);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _rounds[_round];
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(widget.cues.blendIntro)),
      WordTiles(key: ValueKey(_round), word: r.word, lit: _lit, onTapLetter: _tapLetter),
      Wrap(spacing: 14, runSpacing: 14, alignment: WrapAlignment.center, children: [
        for (final w in _choices)
          GlyphButton(
            label: 'Picture: $w',
            glow: _roundErrors >= 2 && w == r.word && !_ok,
            correct: _ok && w == r.word,
            onTap: () => _pick(w),
            child: Text(wordPictures[w]!, style: const TextStyle(fontSize: 52)),
          ),
      ]),
      ProgressDots(total: _rounds.length, at: _round),
    ]);
  }
}
