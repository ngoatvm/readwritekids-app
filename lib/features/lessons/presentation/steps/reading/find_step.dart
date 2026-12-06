import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/audio/audio_service.dart';
import '../../../../../core/providers/core_providers.dart';
import '../../../../../shared/widgets/big_button.dart';
import '../../../../../shared/widgets/glyph_button.dart';
import '../../../../../shared/widgets/progress_dots.dart';
import '../../../../../shared/widgets/prompt_bubble.dart';
import '../../../../../shared/widgets/screen_body.dart';
import '../../../data/reading.dart';
import '../step_support.dart';

/// Reading step: Ollie says a word and the child finds it among three written words.
/// The prompt is spoken when each round starts. "Hear it again" is free.
/// Rules: after 2 errors in a round the right word glows (a hint).
class FindStep extends ConsumerStatefulWidget {
  final ReadingLesson lesson;
  final ReadingCues cues;
  final StepDone onDone;
  const FindStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<FindStep> createState() => _FindStepState();
}

class _FindStepState extends ConsumerState<FindStep> with Later {
  final _tally = StepTally();
  late final AudioService _audio = ref.read(audioServiceProvider);
  late final List<FindRound> _rounds = widget.lesson.findRounds;
  int _round = 0;
  int _roundErrors = 0;
  bool _ok = false;
  late List<String> _opts = _shuffled();

  List<String> _shuffled() => [..._rounds[_round].opts]..shuffle();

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
            _round++;
            _opts = _shuffled();
          });
        }
      });
    } else {
      _tally.errors++;
      final n = _roundErrors + 1;
      setState(() => _roundErrors = n);
      if (n == 2) {
        _tally.hints++;
        _audio.say(widget.cues.findHint);
      } else {
        _audio.say(widget.cues.tryAgain);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _rounds[_round];
    final cue = findCue(r.word);
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(cue)),
      BigButton('🔊 Hear it again', kind: BigButtonKind.secondary, onPressed: () => _audio.say(cue)),
      Wrap(spacing: 14, runSpacing: 14, alignment: WrapAlignment.center, children: [
        for (final w in _opts)
          GlyphButton(
            label: 'Word $w',
            size: 132,
            height: 104,
            glow: _roundErrors >= 2 && w == r.word && !_ok,
            correct: _ok && w == r.word,
            onTap: () => _pick(w),
            child: Text(w, style: glyphStyle.copyWith(fontSize: 46)),
          ),
      ]),
      ProgressDots(total: _rounds.length, at: _round),
    ]);
  }
}
