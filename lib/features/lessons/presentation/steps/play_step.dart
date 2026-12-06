import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../shared/widgets/glyph_button.dart';
import '../../../../shared/widgets/prompt_bubble.dart';
import '../../../../shared/widgets/screen_body.dart';
import '../../data/letters.dart';
import 'step_support.dart';

typedef _Tile = ({int id, String l});

/// Step 7: reinforcement game. Pop every capital and small letter. No timer, no lives.
class PlayStep extends ConsumerStatefulWidget {
  final LetterLesson lesson;
  final LessonCues cues;
  final StepDone onDone;
  const PlayStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<PlayStep> createState() => _PlayStepState();
}

class _PlayStepState extends ConsumerState<PlayStep> with Later {
  late final String _u = widget.lesson.upper;
  late final String _s = widget.lesson.lower;
  late final List<String> _targets = [_u, _s, _u, _s, _u];

  final _tally = StepTally();
  late final AudioService _audio = ref.read(audioServiceProvider);
  late final List<_Tile> _tiles = () {
    final all = [..._targets, ...widget.lesson.playOthers];
    return <_Tile>[for (var i = 0; i < all.length; i++) (id: i, l: all[i])]
      ..shuffle();
  }();
  final Set<int> _popped = {};
  int? _shake;
  int? _glow;

  bool _isTarget(String l) => l == _u || l == _s;

  void _tap(_Tile t) {
    if (_popped.contains(t.id)) return;
    if (_isTarget(t.l)) {
      _tally.items++;
      setState(() {
        _popped.add(t.id);
        _glow = null;
      });
      if (_popped.length == _targets.length) {
        _audio.say(widget.cues.playDone);
        later(const Duration(milliseconds: 1300),
            () => widget.onDone(_tally.result));
      } else {
        _audio.say(widget.cues.pop);
      }
    } else {
      _tally.errors++;
      setState(() => _shake = t.id);
      _audio.say(widget.cues.playWrong);
      Timer(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _shake = null);
      });
      // After every 3 errors, make one remaining target letter glow.
      if (_tally.errors % 3 == 0) {
        _tally.hints++;
        final left =
            _tiles.where((x) => _isTarget(x.l) && !_popped.contains(x.id));
        if (left.isNotEmpty) setState(() => _glow = left.first.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(widget.cues.playIntro)),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          for (final t in _tiles)
            AnimatedSlide(
              duration: reduce ? Duration.zero : const Duration(milliseconds: 120),
              offset: _shake == t.id ? const Offset(0.08, 0) : Offset.zero,
              child: GlyphButton(
                label:
                    '${t.l == t.l.toUpperCase() ? 'Capital' : 'Small'} ${t.l}${_popped.contains(t.id) ? ', popped' : ''}',
                size: 76,
                glow: _glow == t.id,
                correct: _popped.contains(t.id),
                onTap: () => _tap(t),
                child: Text(_popped.contains(t.id) ? '✨' : t.l,
                    style: glyphStyle.copyWith(fontSize: 36)),
              ),
            ),
        ],
      ),
      Text('${_popped.length} of ${_targets.length} found',
          style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}
