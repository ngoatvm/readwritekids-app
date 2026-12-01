import '../data/lesson_models.dart';

/// Transparent, rule-based adaptation. No black-box scoring, no diagnosis.
///  - A skill is "secure" for a session when accuracy >= 80% and hints <= 2.
///  - Secure: advance the review stage and space the next review further out.
///  - Not yet secure: reset to stage 0 and review again tomorrow with extra support.
const List<int> reviewIntervalDays = [1, 3, 7, 21];
const double minAccuracy = 0.8;
const int maxHints = 2;

/// Which lesson steps give evidence for which skill. Listening-only steps give none.
const Map<String, List<String>> stepSkills = {
  'identify': ['letter-recognition-A'],
  'play': ['letter-recognition-A'],
  'word': ['letter-sound-a'],
  'trace': ['letter-formation-A'],
};

double accuracy(List<StepResult> steps) {
  final items = steps.fold<int>(0, (n, s) => n + s.items);
  final errors = steps.fold<int>(0, (n, s) => n + s.errors);
  return items + errors == 0 ? 0 : items / (items + errors);
}

Outcome evaluateSkill(List<StepResult> steps) {
  if (steps.isEmpty) return Outcome.developing;
  final hints = steps.fold<int>(0, (n, s) => n + s.hints);
  return accuracy(steps) >= minAccuracy && hints <= maxHints ? Outcome.secure : Outcome.developing;
}

Map<String, Outcome> skillOutcomes(List<StepResult> steps) {
  final bySkill = <String, List<StepResult>>{};
  for (final s in steps) {
    for (final k in stepSkills[s.stepId] ?? const <String>[]) {
      bySkill.putIfAbsent(k, () => []).add(s);
    }
  }
  return {for (final e in bySkill.entries) e.key: evaluateSkill(e.value)};
}

Outcome lessonOutcome(List<StepResult> steps) {
  final o = skillOutcomes(steps).values;
  return o.isNotEmpty && o.every((x) => x == Outcome.secure) ? Outcome.secure : Outcome.developing;
}

SkillLevel _levelFor(int stage, Outcome outcome) {
  if (outcome == Outcome.developing) return SkillLevel.developing;
  return stage >= 3 ? SkillLevel.secure : SkillLevel.consolidating;
}

SkillState updateSkill(SkillState? prev, String skillId, Outcome outcome, DateTime now) {
  final stage = outcome == Outcome.secure ? ((prev?.stage ?? 0) + 1).clamp(0, reviewIntervalDays.length) : 0;
  final days = reviewIntervalDays[(stage - 1).clamp(0, reviewIntervalDays.length - 1)];
  return SkillState(
    skillId: skillId,
    stage: stage,
    level: _levelFor(stage, outcome),
    lastPracticed: now,
    nextReview: now.add(Duration(days: days)),
  );
}

Map<String, SkillState> applyAttempt(Map<String, SkillState> skills, LessonAttempt attempt, [DateTime? now]) {
  final t = now ?? DateTime.now();
  final next = Map<String, SkillState>.from(skills);
  skillOutcomes(attempt.steps).forEach((id, o) {
    next[id] = updateSkill(skills[id], id, o, t);
  });
  return next;
}

bool isReviewDue(Map<String, SkillState> skills, [DateTime? now]) {
  final t = now ?? DateTime.now();
  return skills.values.any((s) => !s.nextReview.isAfter(t));
}
