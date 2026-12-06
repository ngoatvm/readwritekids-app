import '../../lessons/application/lesson_progress.dart';
import '../../lessons/data/lessons.dart';
import '../../lessons/data/letters.dart';
import '../../lessons/data/reading.dart';
import '../../lessons/data/writing.dart';
import '../data/dashboard_models.dart';

/// A plain-language next step for the caregiver, with the reason. Rule-based and explainable,
/// and the same rule the child's Home screen uses (lesson_progress.dart).
///
/// KEEP IN SYNC with web/src/lib/recommendation.ts.
class Recommendation {
  final String title;
  final String reason;

  /// The lesson to start, or null when nothing needs doing right now.
  final String? lessonId;
  const Recommendation({required this.title, required this.reason, required this.lessonId});
}

Map<String, SkillView> _views(DashboardData d) =>
    {for (final s in d.skills) s.skillId: SkillView(s.level, s.reviewDue)};

const _startFirst = 'A short first lesson: meet the letter, hear its sound, and learn to write it.';
const _startLetter = 'The next letter. A short lesson: meet the letter, hear its sound, and learn to write it.';
const _startReading =
    'The next step: putting letter sounds together to read short words, using only letters already learned.';
const _startWriting =
    'The next step: hearing the sounds in a short word and choosing a letter for each one (spelling).';

Recommendation recommendNext(DashboardData d) {
  final progress = lessonProgress(_views(d));
  final n = nextLesson(progress);
  final p = progress.firstWhere((x) => x.lesson.id == n.lesson.id);
  final name = lessonName(n.lesson);
  List<DashboardSkill> of(List<String> ids) => d.skills.where((s) => ids.contains(s.skillId)).toList();
  return switch (n.kind) {
    NextKind.practise => Recommendation(
        title: 'Practise $name again',
        reason: 'Time for a quick review so it sticks: ${_list(of(p.dueSkills))}.',
        lessonId: n.lesson.id,
      ),
    NextKind.start => Recommendation(
        title: 'Start $name',
        reason: n.first
            ? _startFirst
            : n.lesson is LetterLesson
                ? _startLetter
                : n.lesson is ReadingLesson
                    ? _startReading
                    : _startWriting,
        lessonId: n.lesson.id,
      ),
    NextKind.repeat => Recommendation(
        title: 'Repeat $name with a little help',
        reason: 'More practice will help with: ${_list(of(p.developingSkills))}.',
        lessonId: n.lesson.id,
      ),
    NextKind.visit => const Recommendation(
        title: 'Everything so far is going well',
        reason: 'No practice needed right now. More lessons are coming soon.',
        lessonId: null,
      ),
  };
}

String _list(List<DashboardSkill> skills) => skills.take(3).map((s) => s.title.toLowerCase()).join(', ');

/// Offline things to try at home. Practical and short, tied to what needs practice.
List<String> homePracticeTips(DashboardData d) {
  final tips = <String>[];
  final strands = {for (final s in d.needsPractice) s.strand};
  final next = nextLesson(lessonProgress(_views(d))).lesson;
  final sound = next is LetterLesson ? next.lower : 'a';
  if (strands.contains('alphabet-knowledge') || d.attemptCount == 0) {
    tips.add('Look for the letter on signs, packaging and books. Point to it and say its name together.');
  }
  if (strands.contains('letter-sounds') || d.attemptCount == 0) {
    tips.add('Play "I spy" with the letter\'s sound: "I spy something that starts with $sound, $sound, $sound."');
  }
  if (strands.contains('handwriting') || d.attemptCount == 0) {
    tips.add('Write the letter big with a finger in sand, flour or on your child\'s back. Start at the top.');
  }
  if (strands.contains('blending-decoding') || next is ReadingLesson) {
    tips.add('Say the sounds of a short word slowly, like s-a-t, and ask your child to say the whole word.');
  }
  if (strands.contains('spelling') || next is WritingLesson) {
    tips.add('Say a short word like "pin" and ask your child which sounds they hear, then write the letters together.');
  }
  tips.add('Read a picture book together for ten minutes and talk about the pictures.');
  return tips;
}
