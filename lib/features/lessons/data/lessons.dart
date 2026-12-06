import '../../../core/audio/audio_service.dart';
import 'letters.dart';
import 'reading.dart';
import 'writing.dart';

/// A lesson of any kind. Every lesson in teaching order: the letters, then reading, then writing.
/// Each lesson unlocks once the one before it has been practised (lesson_progress.dart). The
/// letter pop game (play_game.dart) is a review game outside this order.
///
/// KEEP IN SYNC with web/src/lib/lessons.ts.
abstract class Lesson {
  String get id;

  /// Skills the lesson gives evidence for, matching the backend curriculum.
  List<String> get skillIds;
}

/// A reading or writing lesson: shares the welcome and model steps.
abstract class WordLesson extends Lesson {
  List<String> get modelWords;
}

/// The cues the shared welcome and model steps need.
abstract class WordCues {
  Cue get welcome;
  Cue get modelIntro;
  Cue get modelDone;
}

T _byId<T extends Lesson>(List<T> list, String id) => list.firstWhere((l) => l.id == id);

/// Teaching order: set 1 letters, first reading and spelling, then set 2 letters and its words.
final List<Lesson> allLessons = [
  ...letterSet1,
  _byId(readingLessons, 'read-vc'),
  _byId(readingLessons, 'read-cvc-1'),
  _byId(writingLessons, 'write-cvc-1'),
  ...letterSet2,
  _byId(readingLessons, 'read-cvc-2'),
  _byId(writingLessons, 'write-cvc-2'),
];

Lesson? lessonById(String? id) {
  for (final l in allLessons) {
    if (l.id == id) return l;
  }
  return null;
}

/// Which step gives evidence for which skill. Listening-only steps give none. Same as the backend.
Map<String, List<String>> stepEvidence(String lessonId) {
  if (lessonId == 'play-letters') {
    return {for (final x in letterLessons) 'pop-${x.lower}': [x.recognitionSkill]};
  }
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
    WritingLesson() => {
        'spell': [l.skill],
      },
    _ => const {},
  };
}

/// "Letter S", "reading two-sound words" or "spelling three-sound words", for use in sentences.
String lessonName(Lesson l) => switch (l) {
      LetterLesson() => 'Letter ${l.upper}',
      ReadingLesson() => l.name,
      WritingLesson() => l.name,
      _ => l.id,
    };

/// Short text for the Journey node and Home card: "Ss", "sat" or a pencil.
String lessonBadge(Lesson l) => switch (l) {
      LetterLesson() => '${l.upper}${l.lower}',
      ReadingLesson() => l.badge,
      WritingLesson() => l.badge,
      _ => l.id,
    };

String capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
