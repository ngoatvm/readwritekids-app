// Mirrors web/src/lib/adaptive.test.ts. Same rules as the backend.
import 'package:flutter_test/flutter_test.dart';
import 'package:readwrite_kids/features/lessons/application/adaptive.dart';
import 'package:readwrite_kids/features/lessons/data/lesson_models.dart';

StepResult _s(String id, int items, [int errors = 0, int hints = 0]) => StepResult(stepId: id, items: items, errors: errors, hints: hints);
LessonAttempt _a(String lessonId, List<StepResult> steps) => LessonAttempt(
      id: 'a', lessonId: lessonId, childId: 'c', startedAt: DateTime.utc(2026, 12, 1, 10),
      finishedAt: DateTime.utc(2026, 12, 1, 10, 5), steps: steps, outcome: Outcome.secure,
    );

void main() {
  test('secure needs 80% accuracy and at most 2 hints', () {
    expect(lessonOutcome('letter-a', [_s('identify', 4, 1)]), Outcome.secure);
    expect(lessonOutcome('letter-a', [_s('identify', 3, 1)]), Outcome.developing);
    expect(lessonOutcome('letter-a', [_s('identify', 5, 0, 3)]), Outcome.developing);
  });

  test('listening-only steps give no evidence', () {
    expect(lessonOutcome('letter-a', [_s('welcome', 0), _s('hear', 0)]), Outcome.developing);
    expect(applyAttempt({}, _a('letter-a', [_s('meet', 0)])), isEmpty);
  });

  test('each step counts for its own lesson skills only', () {
    final s = applyAttempt({}, _a('letter-k', [_s('identify', 3), _s('word', 1, 3)]));
    expect(s.keys.toList()..sort(), ['letter-recognition-K', 'letter-sound-k']);
    expect(s['letter-sound-k']!.level, SkillLevel.developing);
  });

  test('the pop game scores each letter on its own', () {
    final s = applyAttempt({}, _a('play-letters', [_s('pop-m', 5), _s('pop-d', 5, 3, 1)]));
    expect(s['letter-recognition-M']!.level, SkillLevel.consolidating);
    expect(s['letter-recognition-D']!.level, SkillLevel.developing);
  });

  test('review spacing: 1, 3, 7, 21 days; secure from stage 3; reset when not secure', () {
    final now = DateTime.utc(2026, 12, 1);
    int days(SkillState s) => s.nextReview.difference(now).inDays;
    var s = updateSkill(null, 'x', Outcome.secure, now);
    expect([s.stage, s.level, days(s)], [1, SkillLevel.consolidating, 1]);
    s = updateSkill(s, 'x', Outcome.secure, now);
    expect([s.stage, days(s)], [2, 3]);
    s = updateSkill(s, 'x', Outcome.secure, now);
    expect([s.stage, s.level, days(s)], [3, SkillLevel.secure, 7]);
    s = updateSkill(s, 'x', Outcome.secure, now);
    expect([s.stage, days(s)], [4, 21]);
    s = updateSkill(s, 'x', Outcome.developing, now);
    expect([s.stage, s.level, days(s)], [0, SkillLevel.developing, 1]);
  });
}
