/// Result of a session for a skill or a whole lesson.
enum Outcome { secure, developing }

/// Where a skill sits in the spaced-review schedule.
enum SkillLevel { newSkill, developing, consolidating, secure }

/// What a child did in one lesson step. Listening-only steps have no items.
class StepResult {
  final String stepId;
  final int items; // correct responses
  final int errors;
  final int hints;

  const StepResult({
    required this.stepId,
    this.items = 0,
    this.errors = 0,
    this.hints = 0,
  });

  Map<String, dynamic> toJson() =>
      {'stepId': stepId, 'items': items, 'errors': errors, 'hints': hints};

  factory StepResult.fromJson(Map<String, dynamic> j) => StepResult(
        stepId: j['stepId'] as String,
        items: j['items'] as int,
        errors: j['errors'] as int,
        hints: j['hints'] as int,
      );
}

/// One completed run of a lesson.
class LessonAttempt {
  final String id;
  final String lessonId;
  final String childId;
  final DateTime startedAt;
  final DateTime finishedAt;
  final List<StepResult> steps;
  final Outcome outcome;

  const LessonAttempt({
    required this.id,
    required this.lessonId,
    required this.childId,
    required this.startedAt,
    required this.finishedAt,
    required this.steps,
    required this.outcome,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'lessonId': lessonId,
        'childId': childId,
        'startedAt': startedAt.toUtc().toIso8601String(),
        'finishedAt': finishedAt.toUtc().toIso8601String(),
        'steps': steps.map((s) => s.toJson()).toList(),
        'outcome': outcome.name,
      };

  factory LessonAttempt.fromJson(Map<String, dynamic> j) => LessonAttempt(
        id: j['id'] as String,
        lessonId: j['lessonId'] as String,
        childId: j['childId'] as String,
        startedAt: DateTime.parse(j['startedAt'] as String),
        finishedAt: DateTime.parse(j['finishedAt'] as String),
        steps: (j['steps'] as List)
            .map((e) => StepResult.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        outcome: Outcome.values.byName(j['outcome'] as String),
      );
}

/// Evidence and review schedule for one skill.
class SkillState {
  final String skillId;
  final int stage; // spaced review stage 0..4
  final SkillLevel level;
  final DateTime lastPracticed;
  final DateTime nextReview;

  const SkillState({
    required this.skillId,
    required this.stage,
    required this.level,
    required this.lastPracticed,
    required this.nextReview,
  });

  Map<String, dynamic> toJson() => {
        'skillId': skillId,
        'stage': stage,
        'level': level.name,
        'lastPracticed': lastPracticed.toIso8601String(),
        'nextReview': nextReview.toIso8601String(),
      };

  factory SkillState.fromJson(Map<String, dynamic> j) => SkillState(
        skillId: j['skillId'] as String,
        stage: j['stage'] as int,
        level: SkillLevel.values.byName(j['level'] as String),
        lastPracticed: DateTime.parse(j['lastPracticed'] as String),
        nextReview: DateTime.parse(j['nextReview'] as String),
      );
}
