import 'dart:math' as math;
import 'dart:ui';

/// Letter shapes live in a 100x100 box. Lowercase a is the single-storey form (circle + stem).
typedef Stroke = List<Offset>;

class LetterForm {
  const LetterForm(this.id, this.strokes);
  final String id;
  final List<Stroke> strokes;
}

List<Offset> resample(List<Offset> pts, int n) {
  final lens = <double>[0];
  for (var i = 1; i < pts.length; i++) {
    lens.add(lens[i - 1] + (pts[i] - pts[i - 1]).distance);
  }
  final total = lens.last;
  final out = <Offset>[];
  var j = 1;
  for (var k = 0; k < n; k++) {
    final target = total * k / (n - 1);
    while (j < pts.length - 1 && lens[j] < target) {
      j++;
    }
    final seg = (lens[j] - lens[j - 1]) == 0 ? 1.0 : lens[j] - lens[j - 1];
    final t = (target - lens[j - 1]) / seg;
    out.add(Offset(
      pts[j - 1].dx + (pts[j].dx - pts[j - 1].dx) * t,
      pts[j - 1].dy + (pts[j].dy - pts[j - 1].dy) * t,
    ));
  }
  return out;
}

List<Offset> _arc(double cx, double cy, double r, double fromDeg, double toDeg, {int steps = 24}) {
  return [
    for (var i = 0; i <= steps; i++)
      () {
        final th = (fromDeg + (toDeg - fromDeg) * i / steps) * math.pi / 180;
        return Offset(cx + r * math.cos(th), cy - r * math.sin(th));
      }(),
  ];
}

Stroke _line(double x1, double y1, double x2, double y2) => [Offset(x1, y1), Offset(x2, y2)];

Stroke _pts(List<double> xy) => [for (var i = 0; i < xy.length; i += 2) Offset(xy[i], xy[i + 1])];

/// Letter shapes, keyed by the letter. Small letters sit on the same baseline as a (y 81-88)
/// and p drops below it. KEEP IN SYNC with LETTER_FORMS in web/src/lib/tracing.ts (identical
/// coordinates). Stroke order and starting points are a draft for literacy specialist review.
final Map<String, LetterForm> letterForms = {
  'A': LetterForm('A', [_line(50, 12, 15, 88), _line(50, 12, 85, 88), _line(31, 62, 69, 62)]),
  // Single-storey lowercase a (circle + stem), as taught in SA schools.
  'a': LetterForm('a', [_arc(45, 55, 26, 45, 405), _line(71, 29, 71, 81)]),
  // S: round anticlockwise over the top to the middle, then clockwise to the bottom.
  'S': LetterForm('S', [
    [..._arc(50, 31, 19, 30, 270), ..._arc(50, 69, 19, 90, -150)],
  ]),
  's': LetterForm('s', [
    [..._arc(50, 47, 11, 30, 270), ..._arc(50, 69, 11, 90, -150)],
  ]),
  'T': LetterForm('T', [_line(50, 12, 50, 88), _line(20, 12, 80, 12)]),
  't': LetterForm('t', [_pts([45, 14, 45, 78, 48, 85, 55, 88, 63, 86]), _line(30, 36, 62, 36)]),
  'P': LetterForm('P', [
    _line(28, 12, 28, 88),
    [const Offset(28, 12), ..._arc(52, 32, 20, 90, -90), const Offset(28, 52)],
  ]),
  'p': LetterForm('p', [_line(32, 30, 32, 96), _arc(50, 52, 20, 180, -180)]),
  'I': LetterForm('I', [_line(50, 12, 50, 88), _line(30, 12, 70, 12), _line(30, 88, 70, 88)]),
  'i': LetterForm('i', [_line(50, 40, 50, 82), _line(50, 20, 50, 27)]),
  'N': LetterForm('N', [_line(24, 12, 24, 88), _line(24, 12, 76, 88), _line(76, 88, 76, 12)]),
  'n': LetterForm('n', [
    _line(32, 36, 32, 82),
    _pts([32, 52, 36, 42, 44, 37, 54, 36, 62, 39, 67, 46, 68, 55, 68, 82]),
  ]),
  // Letter set 2
  'M': LetterForm('M', [_line(24, 88, 24, 12), _line(24, 12, 50, 60), _line(50, 60, 76, 12), _line(76, 12, 76, 88)]),
  'm': LetterForm('m', [
    _line(24, 36, 24, 82),
    _pts([24, 50, 28, 41, 34, 37, 41, 38, 46, 44, 48, 52, 48, 82]),
    _pts([48, 52, 52, 42, 58, 37, 65, 38, 70, 44, 72, 52, 72, 82]),
  ]),
  'D': LetterForm('D', [
    _line(26, 12, 26, 88),
    [const Offset(26, 12), ..._arc(50, 50, 38, 90, -90), const Offset(26, 88)],
  ]),
  // Single-storey d: the circle of a, then a tall stem from the top.
  'd': LetterForm('d', [_arc(45, 55, 26, 45, 405), _line(71, 12, 71, 81)]),
  'G': LetterForm('G', [_arc(50, 50, 38, 40, 360), _line(88, 52, 64, 52)]),
  // Single-storey g: the circle of a, then a stem that drops below the line and hooks left.
  'g': LetterForm('g', [_arc(45, 55, 26, 45, 405), _pts([71, 29, 71, 90, 66, 97, 55, 99, 40, 96])]),
  'O': LetterForm('O', [_arc(50, 50, 38, 90, 450)]),
  'o': LetterForm('o', [_arc(50, 58, 23, 90, 450)]),
  'C': LetterForm('C', [_arc(50, 50, 38, 40, 320)]),
  'c': LetterForm('c', [_arc(50, 58, 23, 40, 320)]),
  'K': LetterForm('K', [_line(26, 12, 26, 88), _line(76, 12, 26, 56), _line(40, 44, 78, 88)]),
  'k': LetterForm('k', [_line(30, 12, 30, 82), _line(66, 40, 30, 64), _line(44, 56, 68, 82)]),
};

Path strokePath(List<Offset> pts, [double scale = 1]) {
  final p = Path()..moveTo(pts.first.dx * scale, pts.first.dy * scale);
  for (final o in pts.skip(1)) {
    p.lineTo(o.dx * scale, o.dy * scale);
  }
  return p;
}

/// Generous check: starts near the start, covers >= 80% of waypoints, roughly follows direction.
bool strokeMatches(List<Offset> target, List<Offset> user, double tol) {
  if (user.length < 3) return false;
  final way = resample(target, 20);
  if ((user.first - way.first).distance > tol * 1.8) return false;
  var covered = 0;
  var lastIdx = -1;
  var backwards = 0;
  for (final w in way) {
    final idx = user.indexWhere((u) => (u - w).distance <= tol);
    if (idx >= 0) {
      covered++;
      if (idx < lastIdx - 2) backwards++;
      lastIdx = math.max(lastIdx, idx);
    }
  }
  return covered / way.length >= 0.8 && backwards <= 2;
}
