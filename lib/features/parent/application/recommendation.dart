import '../data/dashboard_models.dart';

/// A plain-language next step for the caregiver, with the reason. Rule-based and explainable.
class Recommendation {
  final String title;
  final String reason;

  /// True when the Letter A lesson is the thing to do next.
  final bool canStartLesson;

  const Recommendation({required this.title, required this.reason, required this.canStartLesson});
}

/// Only Letter A exists today. When more lessons arrive, this picks the next unfinished one.
///
/// Rules, in order:
///  1. No lessons yet: start Letter A.
///  2. Skills due for spaced review: practise them again.
///  3. Skills still developing: repeat with a little extra help.
///  4. Otherwise: going well, nothing needed.
Recommendation recommendNext(DashboardData d) {
  if (d.attemptCount == 0) {
    return const Recommendation(
      title: 'Start Letter A',
      reason: 'A short first lesson: meet the letter, hear its sound, and learn to write it.',
      canStartLesson: true,
    );
  }
  if (d.dueForReview.isNotEmpty) {
    return Recommendation(
      title: 'Practise Letter A again',
      reason: 'Time for a quick review so it sticks: ${_list(d.dueForReview)}.',
      canStartLesson: true,
    );
  }
  if (d.needsPractice.isNotEmpty) {
    return Recommendation(
      title: 'Repeat Letter A with a little help',
      reason: 'More practice will help with: ${_list(d.needsPractice)}.',
      canStartLesson: true,
    );
  }
  return const Recommendation(
    title: 'Letter A is going well',
    reason: 'No practice needed right now. More letters are coming soon.',
    canStartLesson: false,
  );
}

String _list(List<DashboardSkill> skills) => skills.take(3).map((s) => s.title.toLowerCase()).join(', ');

/// Offline things to try at home. Practical and short, tied to what needs practice.
List<String> homePracticeTips(DashboardData d) {
  final tips = <String>[];
  final strands = {for (final s in d.needsPractice) s.strand};
  if (strands.contains('alphabet-knowledge') || d.attemptCount == 0) {
    tips.add('Look for the letter on signs, packaging and books. Point to it and say its name together.');
  }
  if (strands.contains('letter-sounds') || d.attemptCount == 0) {
    tips.add('Play "I spy" with the letter\'s sound: "I spy something that starts with a, a, a."');
  }
  if (strands.contains('handwriting') || d.attemptCount == 0) {
    tips.add('Write the letter big with a finger in sand, flour or on your child\'s back. Start at the top.');
  }
  tips.add('Read a picture book together for ten minutes and talk about the pictures.');
  return tips;
}
