import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../shared/widgets/glyph_button.dart';
import '../../../../shared/widgets/progress_dots.dart';
import '../../../../shared/widgets/prompt_bubble.dart';
import '../../../../shared/widgets/screen_body.dart';
import '../../data/letters.dart';
import 'step_support.dart';


/// Step 4: identify the letter.
/// Rules: after 2 errors in a round the answer glows (a hint); after 3 the
/// round drops to two choices. Errors never cost the child anything.
class IdentifyStep extends ConsumerStatefulWidget {
  final LetterLesson lesson;
  final LessonCues cues;
  final StepDone onDone;
  const IdentifyStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<IdentifyStep> createState() => _IdentifyStepState();
}

class _IdentifyStepState extends ConsumerState<IdentifyStep> with Later {
  late final List<IdentifyRound> _rounds = widget.lesson.identifyRounds;
  final _tally = StepTally();
  late final AudioService _audio = ref.read(audioServiceProvider);
  int _round = 0;
  int _roundErrors = 0;
  bool _ok = false;
  late List<String> _display = _build();

  List<String> _build() {
    final r = _rounds[_round];
    final opts = _roundErrors >= 3
        ? [r.target, r.opts.firstWhere((o) => o != r.target)]
        : [...r.opts];
    return opts..shuffle();
  }

  void _pick(String o) {
    if (_ok) return;
    final r = _rounds[_round];
    if (o == r.target) {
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
            _display = _build();
          });
        }
      });
    } else {
      _tally.errors++;
      final n = _roundErrors + 1;
      setState(() {
        _roundErrors = n;
        if (n == 3) _display = _build();
      });
      if (n == 2) {
        _tally.hints++;
        _audio.say(widget.cues.identifyHint);
      } else {
        _audio.say(widget.cues.tryAgain);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _rounds[_round];
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(r.target == widget.lesson.upper ? widget.cues.identifyUpper : widget.cues.identifyLower)),
      Wrap(
        spacing: 14,
        runSpacing: 14,
        alignment: WrapAlignment.center,
        children: [
          for (final o in _display)
            GlyphButton(
              label: o == o.toUpperCase() ? 'Capital $o' : 'Small $o',
              glow: _roundErrors >= 2 && o == r.target && !_ok,
              correct: _ok && o == r.target,
              onTap: () => _pick(o),
              child: Text(o, style: glyphStyle),
            ),
        ],
      ),
      ProgressDots(total: _rounds.length, at: _round),
    ]);
  }
}
