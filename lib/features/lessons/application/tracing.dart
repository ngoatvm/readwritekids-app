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

const LetterForm upperA = LetterForm('A', [
  [Offset(50, 12), Offset(15, 88)],
  [Offset(50, 12), Offset(85, 88)],
  [Offset(31, 62), Offset(69, 62)],
]);

final LetterForm lowerA = LetterForm('a', [
  _arc(45, 55, 26, 45, 405), // anticlockwise circle from top right
  const [Offset(71, 29), Offset(71, 81)], // stem
]);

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
