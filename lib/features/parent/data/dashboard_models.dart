import '../../lessons/data/lesson_models.dart';

class DashboardSkill {
  final String skillId;
  final String title;
  final String strand;
  final SkillLevel level;
  final bool reviewDue;

  const DashboardSkill({
    required this.skillId,
    required this.title,
    required this.strand,
    required this.level,
    required this.reviewDue,
  });
}

class DashboardAttempt {
  final String lessonId;
  final DateTime finishedAt;
  final Outcome outcome;

  const DashboardAttempt({required this.lessonId, required this.finishedAt, required this.outcome});
}

/// What the grown-ups area shows. [fromServer] is false when it was built from the copy on
/// this device (offline, or signed out).
class DashboardData {
  final bool fromServer;
  final int attemptCount;
  final DateTime? lastActivity;
  final List<DashboardSkill> skills;
  final List<DashboardAttempt> recent;

  const DashboardData({
    required this.fromServer,
    required this.attemptCount,
    required this.lastActivity,
    required this.skills,
    required this.recent,
  });

  List<DashboardSkill> get goingWell =>
      skills.where((s) => s.level == SkillLevel.secure || s.level == SkillLevel.consolidating).toList();

  List<DashboardSkill> get needsPractice => skills.where((s) => s.level == SkillLevel.developing).toList();

  List<DashboardSkill> get dueForReview => skills.where((s) => s.reviewDue).toList();
}

/// Display name for a lesson id.
String lessonName(String lessonId) =>
    lessonId.startsWith('letter-') ? 'Letter ${lessonId.substring(7).toUpperCase()}' : lessonId;

/// Readable title for a skill id when the server's title is not available (offline).
String localSkillTitle(String id) {
  final parts = id.split('-');
  if (parts.length == 3 && parts[0] == 'letter') {
    final l = parts[2];
    switch (parts[1]) {
      case 'recognition':
        return 'Recognise ${l.toUpperCase()} and ${l.toLowerCase()}';
      case 'sound':
        return 'Say the sound for ${l.toLowerCase()}';
      case 'formation':
        return 'Write ${l.toUpperCase()} and ${l.toLowerCase()}';
    }
  }
  return id.replaceAll('-', ' ');
}

String localSkillStrand(String id) {
  if (id.startsWith('letter-recognition')) return 'alphabet-knowledge';
  if (id.startsWith('letter-sound')) return 'letter-sounds';
  if (id.startsWith('letter-formation')) return 'handwriting';
  return 'unknown';
}
