import '../../../core/audio/audio_service.dart';
import '../application/lesson_progress.dart';
import 'lesson_models.dart';
import 'lessons.dart';
import 'letters.dart';

/// The letter pop game behind the Play tile: a review game, not a step on the Journey. It uses
/// the pop step of the letter lessons for up to three letters the child has already practised.
/// Listed in the backend curriculum as `play-letters` with one step per letter (`pop-s` ...).
///
/// KEEP IN SYNC with web/src/lib/playGame.ts.
///
/// Rule (draft, pending literacy specialist review): letters due for review first, then letters
/// that need more practice, then the rest, each group in teaching order. At most three.
const playGameId = 'play-letters';
const playLettersMax = 3;

class PlayGame extends Lesson {
  final List<LetterLesson> letters;
  PlayGame(this.letters);

  @override
  String get id => playGameId;

  @override
  List<String> get skillIds => [for (final l in letters) l.recognitionSkill];
}

List<LetterLesson> choosePlayLetters(List<LessonProgress> progress) {
  int order(LessonStatus s) => s == LessonStatus.due ? 0 : (s == LessonStatus.practise ? 1 : 2);
  final started = [
    for (var i = 0; i < progress.length; i++)
      if (progress[i].lesson is LetterLesson && progress[i].started) (p: progress[i], i: i),
  ];
  started.sort((a, b) {
    final c = order(a.p.status) - order(b.p.status);
    return c != 0 ? c : a.i - b.i;
  });
  return [for (final e in started.take(playLettersMax)) e.p.lesson as LetterLesson];
}

/// The game for this child right now, or null before any letter has been practised.
PlayGame? playGameFor(List<LessonProgress> progress) {
  final letters = choosePlayLetters(progress);
  return letters.isEmpty ? null : PlayGame(letters);
}

String popStepId(LetterLesson l) => 'pop-${l.lower}';

class PlayCues {
  const PlayCues();
  final Cue welcome = const Cue('play.welcome', "Let's play the letter pop game! Pop the letters you know.");
  final Cue celebrate = const Cue('play.celebrate', 'Great playing! Well done!');
}

String playWellDone(Outcome outcome) => outcome == Outcome.secure
    ? 'Great playing! Come back and play again soon.'
    : 'Good playing! Playing again helps the letters stick.';
