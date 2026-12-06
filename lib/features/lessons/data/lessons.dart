import 'letters.dart';
import 'reading.dart';

/// A lesson of any kind. Every lesson in teaching order: the letters, then reading. Each lesson
/// unlocks once the one before it has been practised (lesson_progress.dart).
///
/// KEEP IN SYNC with web/src/lib/lessons.ts.
abstract class Lesson {
  String get id;

  /// Skills the lesson gives evidence for, matching the backend curriculum.
  List<String> get skillIds;
}

final List<Lesson> allLessons = [...letterLessons, ...readingLessons];

Lesson? lessonById(String? id) {
  for (final l in allLessons) {
    if (l.id == id) return l;
  }
  return null;
}

/// Which step gives evidence for which skill. Listening-only steps give none. Same as the backend.
Map<String, List<String>> stepEvidence(String lessonId) {
  final l = lessonById(lessonId);
  return switch (l) {
    LetterLesson() => {
        'identify': [l.recognitionSkill],
        'play': [l.recognitionSkill],
        'word': [l.soundSkill],
        'trace': [l.formationSkill],
      },
    ReadingLesson() => {
        for (final s in l.steps)
          if (s == 'blend' || s == 'find') s: [l.skill],
      },
    _ => const {},
  };
}

/// "Letter S" or "reading two-sound words", for use in sentences.
String lessonName(Lesson l) => l is LetterLesson ? 'Letter ${l.upper}' : (l as ReadingLesson).name;

/// Short text for the Journey node and Home card: "Ss" or "sat".
String lessonBadge(Lesson l) => l is LetterLesson ? '${l.upper}${l.lower}' : (l as ReadingLesson).badge;

String capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
