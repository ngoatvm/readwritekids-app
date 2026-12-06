import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/audio/audio_service.dart';
import '../../../../../core/providers/core_providers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/widgets/big_button.dart';
import '../../../../../shared/widgets/glyph_button.dart';
import '../../../../../shared/widgets/progress_dots.dart';
import '../../../../../shared/widgets/prompt_bubble.dart';
import '../../../../../shared/widgets/screen_body.dart';
import '../../../data/reading.dart';
import '../../../data/writing.dart';
import '../step_support.dart';

typedef _Tile = ({int id, String l});

/// Writing step: Ollie says a word; the child taps a letter for each sound, in order.
/// Rules: a right letter fills the next box and says its sound. After 2 wrong letters in a
/// round, Ollie says the word sound by sound and the next right letter glows (a hint).
/// "Hear it again" is free.
class SpellStep extends ConsumerStatefulWidget {
  final WritingLesson lesson;
  final WritingCues cues;
  final StepDone onDone;
  const SpellStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<SpellStep> createState() => _SpellStepState();
}

class _SpellStepState extends ConsumerState<SpellStep> with Later {
  final _tally = StepTally();
  late final AudioService _audio = ref.read(audioServiceProvider);
  late final List<SpellRound> _rounds = widget.lesson.spellRounds;
  int _round = 0;
  int _filled = 0;
  int _roundErrors = 0;
  int? _shake;
  final Set<int> _used = {};
  late List<_Tile> _tiles = _shuffled();

  List<_Tile> _shuffled() {
    final t = _rounds[_round].tiles;
    return <_Tile>[for (var i = 0; i < t.length; i++) (id: i, l: t[i])]..shuffle();
  }

  SpellRound get _r => _rounds[_round];
  bool get _done => _filled >= _r.word.length;

  void _tap(_Tile t) {
    if (_done || _used.contains(t.id)) return;
    if (t.l == _r.word[_filled]) {
      _tally.items++;
      setState(() {
        _used.add(t.id);
        _filled++;
      });
      if (!_done) {
        _audio.say(soundCue(t.l));
        return;
      }
      _audio.say(widget.cues.good);
      later(const Duration(milliseconds: 1100), () {
        if (_round + 1 >= _rounds.length) {
          widget.onDone(_tally.result);
        } else {
          setState(() {
            _filled = 0;
            _roundErrors = 0;
            _used.clear();
            _round++;
            _tiles = _shuffled();
          });
        }
      });
    } else {
      _tally.errors++;
      final n = _roundErrors + 1;
      setState(() {
        _roundErrors = n;
        _shake = t.id;
      });
      Timer(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _shake = null);
      });
      if (n == 2) {
        _tally.hints++;
        _audio.say(modelCue(_r.word));
      } else {
        _audio.say(widget.cues.tryAgain);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _r;
    final cue = spellCue(r.word);
    final reduce = MediaQuery.of(context).disableAnimations;
    int? glowId;
    if (_roundErrors >= 2 && !_done) {
      for (final t in _tiles) {
        if (t.l == r.word[_filled] && !_used.contains(t.id)) {
          glowId = t.id;
          break;
        }
      }
    }
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(cue)),
      BigButton('🔊 Hear it again', kind: BigButtonKind.secondary, onPressed: () => _audio.say(cue)),
      Semantics(
        label: 'Spelling: $_filled of ${r.word.length} letters',
        child: ExcludeSemantics(
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < r.word.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Container(
                width: 72,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i < _filled ? AppColors.greenLight : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: i < _filled ? AppColors.green : AppColors.guide, width: 4),
                ),
                child: Text(i < _filled ? r.word[i] : '',
                    style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w700, color: AppColors.blueDeep)),
              ),
            ],
          ]),
        ),
      ),
      Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
        for (final t in _tiles)
          AnimatedSlide(
            duration: reduce ? Duration.zero : const Duration(milliseconds: 120),
            offset: _shake == t.id ? const Offset(0.08, 0) : Offset.zero,
            child: GlyphButton(
              label: 'Letter ${t.l}${_used.contains(t.id) ? ', used' : ''}',
              size: 76,
              glow: glowId == t.id,
              correct: _used.contains(t.id),
              onTap: () => _tap(t),
              child: Text(t.l, style: glyphStyle.copyWith(fontSize: 36)),
            ),
          ),
      ]),
      ProgressDots(total: _rounds.length, at: _round),
    ]);
  }
}
