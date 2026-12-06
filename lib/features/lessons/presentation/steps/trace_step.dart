import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/audio_service.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/progress_dots.dart';
import '../../../../shared/widgets/prompt_bubble.dart';
import '../../../../shared/widgets/screen_body.dart';
import '../../application/tracing.dart';
import '../../data/letters.dart';
import 'step_support.dart';


/// Step 5: trace the capital, then the small letter, with a finger.
/// Rule: after 2 missed attempts at a stroke, an animated dot shows the path
/// and the tolerance widens.
class TraceStep extends ConsumerStatefulWidget {
  final LetterLesson lesson;
  final LessonCues cues;
  final StepDone onDone;
  const TraceStep({super.key, required this.lesson, required this.cues, required this.onDone});

  @override
  ConsumerState<TraceStep> createState() => _TraceStepState();
}

class _TraceStepState extends ConsumerState<TraceStep>
    with Later, SingleTickerProviderStateMixin {
  late final List<LetterForm> _forms = [letterForms[widget.lesson.upper]!, letterForms[widget.lesson.lower]!];
  final _tally = StepTally();
  late final AudioService _audio = ref.read(audioServiceProvider);
  late final AnimationController _demo = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );
  int _formIdx = 0;
  int _strokeIdx = 0;
  int _fails = 0;
  List<Offset> _live = [];
  bool _finished = false;

  LetterForm get _form => _forms[_formIdx];
  bool get _strokeActive => _strokeIdx < _form.strokes.length;
  bool get _helping => _fails >= 2;

  @override
  void dispose() {
    _demo.dispose();
    super.dispose();
  }

  void _syncDemo(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    if (_helping && _strokeActive && !reduce) {
      if (!_demo.isAnimating) _demo.repeat();
    } else {
      _demo.stop();
    }
  }

  Offset _local(Offset p, double size) =>
      Offset(p.dx / size * 100, p.dy / size * 100);

  void _end() {
    final user = _live;
    setState(() => _live = []);
    if (user.length < 3 || !_strokeActive) return;
    final tol = _helping ? 15.0 : 10.0;
    final stroke = _form.strokes[_strokeIdx];
    if (strokeMatches(stroke, user, tol)) {
      _tally.items++;
      _fails = 0;
      if (_strokeIdx + 1 < _form.strokes.length) {
        setState(() => _strokeIdx++);
        return;
      }
      _audio.say(widget.cues.traceDone);
      setState(() => _strokeIdx = _form.strokes.length);
      if (_formIdx + 1 < _forms.length) {
        later(const Duration(milliseconds: 900), () {
          setState(() {
            _formIdx++;
            _strokeIdx = 0;
          });
        });
      } else {
        _finished = true;
        later(const Duration(milliseconds: 1200),
            () => widget.onDone(_tally.result));
      }
    } else {
      _tally.errors++;
      final n = _fails + 1;
      setState(() => _fails = n);
      if (n == 2) {
        _tally.hints++;
        _audio.say(widget.cues.traceHelp);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncDemo(context);
    final width = MediaQuery.of(context).size.width;
    final size = math.min(width - 36, 380.0);
    return ScreenBody(center: true, children: [
      fullWidth(PromptBubble(
          _formIdx == 0 ? widget.cues.traceUpper : widget.cues.traceLower)),
      Semantics(
        label: 'Tracing area for ${_formIdx == 0 ? 'capital ${widget.lesson.upper}' : 'small ${widget.lesson.lower}'}',
        // Raw pointer events: no touch-slop delay, and the eager recognizer
        // stops the surrounding list from scrolling while a child draws.
        child: RawGestureDetector(
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
              EagerGestureRecognizer.new,
              (_) {},
            ),
          },
          child: Listener(
            onPointerDown: (e) {
              if (_finished || !_strokeActive) return;
              setState(() => _live = [_local(e.localPosition, size)]);
            },
            onPointerMove: (e) {
              if (_live.isEmpty) return;
              setState(() => _live = [..._live, _local(e.localPosition, size)]);
            },
            onPointerUp: (_) => _end(),
            onPointerCancel: (_) => _end(),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radius),
                boxShadow: const [
                  BoxShadow(color: AppColors.shadow, offset: Offset(0, 6)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                child: AnimatedBuilder(
                  animation: _demo,
                  builder: (_, __) => CustomPaint(
                    painter: _TracePainter(
                      form: _form,
                      strokeIdx: _strokeIdx,
                      live: _live,
                      demoT: _helping && _strokeActive && _demo.isAnimating
                          ? _demo.value
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ProgressDots(total: _forms.length, at: _formIdx),
    ]);
  }
}

class _TracePainter extends CustomPainter {
  final LetterForm form;
  final int strokeIdx;
  final List<Offset> live;
  final double? demoT;

  _TracePainter({
    required this.form,
    required this.strokeIdx,
    required this.live,
    required this.demoT,
  });

  void _dotted(Canvas canvas, Path path, Paint paint, double gap) {
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d <= m.length; d += gap) {
        final t = m.getTangentForOffset(d);
        if (t != null) {
          canvas.drawCircle(t.position, paint.strokeWidth / 2, paint);
        }
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final w = 9 * s;
    final guide = Paint()
      ..color = AppColors.guide
      ..strokeWidth = w;
    final current = Paint()
      ..color = const Color(0xFF9DB4F2)
      ..strokeWidth = w;
    final done = Paint()
      ..color = AppColors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final user = Paint()
      ..color = AppColors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (var i = 0; i < form.strokes.length; i++) {
      final p = strokePath(form.strokes[i], s);
      if (i < strokeIdx) {
        canvas.drawPath(p, done);
      } else if (i == strokeIdx) {
        _dotted(canvas, p, current, 12 * s);
      } else {
        _dotted(canvas, p, guide, 13 * s);
      }
    }

    if (strokeIdx < form.strokes.length) {
      final stroke = form.strokes[strokeIdx];
      final start = stroke.first * s;
      canvas.drawCircle(start, 4.5 * s, Paint()..color = AppColors.yellow);
      canvas.drawCircle(
        start,
        4.5 * s,
        Paint()
          ..color = AppColors.blueDeep
          ..style = PaintingStyle.stroke
          ..strokeWidth = s,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '${strokeIdx + 1}',
          style: TextStyle(
            fontSize: 6 * s,
            fontWeight: FontWeight.w700,
            color: AppColors.blueDeep,
            fontFamily: AppTheme.fontFamily,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, start - Offset(tp.width / 2, tp.height / 2));

      if (demoT != null) {
        final metrics = strokePath(stroke, s).computeMetrics().toList();
        if (metrics.isNotEmpty) {
          final m = metrics.first;
          final t = m.getTangentForOffset(m.length * demoT!);
          if (t != null) {
            canvas.drawCircle(t.position, 3.5 * s, Paint()..color = AppColors.teal);
          }
        }
      }
    }

    if (live.length > 1) canvas.drawPath(strokePath(live, s), user);
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}
