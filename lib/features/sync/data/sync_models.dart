import '../../lessons/data/lesson_models.dart';

/// A skill's state as the server computed it from all of the child's attempts.
class ServerSkill {
  final String skillId;
  final String title;
  final String strand;
  final int stage;
  final String level;
  final DateTime lastPracticed;
  final DateTime nextReview;
  final bool reviewDue;

  const ServerSkill({
    required this.skillId,
    required this.title,
    required this.strand,
    required this.stage,
    required this.level,
    required this.lastPracticed,
    required this.nextReview,
    required this.reviewDue,
  });

  factory ServerSkill.fromJson(Map<String, dynamic> j) => ServerSkill(
        skillId: j['skillId'] as String,
        title: (j['title'] ?? j['skillId']) as String,
        strand: (j['strand'] ?? 'unknown') as String,
        stage: (j['stage'] as num).toInt(),
        level: j['level'] as String,
        lastPracticed: DateTime.parse(j['lastPracticed'] as String),
        nextReview: DateTime.parse(j['nextReview'] as String),
        reviewDue: j['reviewDue'] == true,
      );

  SkillLevel get skillLevel =>
      SkillLevel.values.firstWhere((l) => l.name == level, orElse: () => SkillLevel.developing);

  SkillState toLocal() => SkillState(
        skillId: skillId,
        stage: stage,
        level: skillLevel,
        lastPracticed: lastPracticed,
        nextReview: nextReview,
      );
}

class AttemptSummary {
  final String attemptId;
  final String lessonId;
  final DateTime finishedAt;
  final String outcome;

  const AttemptSummary({
    required this.attemptId,
    required this.lessonId,
    required this.finishedAt,
    required this.outcome,
  });

  factory AttemptSummary.fromJson(Map<String, dynamic> j) => AttemptSummary(
        attemptId: j['attemptId'] as String,
        lessonId: j['lessonId'] as String,
        finishedAt: DateTime.parse(j['finishedAt'] as String),
        outcome: j['outcome'] as String,
      );
}

/// What the grown-ups area shows for a child.
class ProgressResponse {
  final String childId;
  final String curriculumVersion;
  final int attemptCount;
  final DateTime? lastActivityAt;
  final List<ServerSkill> skills;
  final List<AttemptSummary> recentAttempts;

  const ProgressResponse({
    required this.childId,
    required this.curriculumVersion,
    required this.attemptCount,
    required this.lastActivityAt,
    required this.skills,
    required this.recentAttempts,
  });

  factory ProgressResponse.fromJson(Map<String, dynamic> j) => ProgressResponse(
        childId: j['childId'] as String,
        curriculumVersion: (j['curriculumVersion'] ?? '') as String,
        attemptCount: (j['attemptCount'] as num).toInt(),
        lastActivityAt: j['lastActivityAt'] == null ? null : DateTime.parse(j['lastActivityAt'] as String),
        skills: (j['skills'] as List? ?? [])
            .map((e) => ServerSkill.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        recentAttempts: (j['recentAttempts'] as List? ?? [])
            .map((e) => AttemptSummary.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class SyncEventResult {
  final String eventId;
  final String status; // APPLIED | DUPLICATE | REJECTED
  final String? reason;

  const SyncEventResult({required this.eventId, required this.status, this.reason});

  factory SyncEventResult.fromJson(Map<String, dynamic> j) => SyncEventResult(
        eventId: j['eventId'] as String,
        status: j['status'] as String,
        reason: j['reason'] as String?,
      );

  bool get rejected => status == 'REJECTED';
}

class SyncResult {
  final List<SyncEventResult> results;
  final List<ServerSkill> skills;

  const SyncResult({required this.results, required this.skills});

  factory SyncResult.fromJson(Map<String, dynamic> j) => SyncResult(
        results: (j['results'] as List? ?? [])
            .map((e) => SyncEventResult.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        skills: (j['skills'] as List? ?? [])
            .map((e) => ServerSkill.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
