import '../../../core/audio/audio_service.dart';
import 'lesson_models.dart';
import 'lessons.dart';
import 'letters.dart';

/// Reading lessons: blending letter sounds into words, using only letters already taught.
/// Listed in the backend curriculum (skill-map-v1.json) with the same ids and step ids.
/// Every word comes from that skill's decodable list in the skill map.
///
/// KEEP IN SYNC with web/src/lib/reading.ts: same words, pictures and wording.
///
/// REVIEW STATUS: DRAFT, pending literacy specialist sign-off (words, pictures, task design).
class BlendRound {
  final String word;

  /// The first choice is the right answer. The step shuffles them.
  final List<String> choices;
  BlendRound(this.word, List<String> others) : choices = [word, ...others];
}

class FindRound {
  final String word;

  /// The first option is the right answer. The step shuffles them.
  final List<String> opts;
  FindRound(this.word, List<String> others) : opts = [word, ...others];
}

class ReadingLesson extends WordLesson {
  @override
  final String id;

  /// Lower case, used in sentences: "Start reading two-sound words".
  final String name;

  /// Short text on the Journey node and Home card.
  final String badge;
  final String skill;
  final List<String> steps;
  @override
  final List<String> modelWords;
  final List<BlendRound> blendRounds;
  final List<FindRound> findRounds;

  ReadingLesson({
    required this.id,
    required this.name,
    required this.badge,
    required this.skill,
    required this.steps,
    required this.modelWords,
    required this.blendRounds,
    required this.findRounds,
  });

  @override
  List<String> get skillIds => [skill];
}

/// Pictures for the blending step. Draft: each must be checked for a clear, single meaning.
const Map<String, String> wordPictures = {
  'tap': '🚰',
  'pin': '📌',
  'pan': '🍳',
  'nap': '😴',
  'dog': '🐶',
  'cat': '🐱',
  'cap': '🧢',
  'pig': '🐷',
};

final List<ReadingLesson> readingLessons = [
  ReadingLesson(
    id: 'read-vc',
    name: 'reading two-sound words',
    badge: 'at',
    skill: 'bd-blend-vc',
    steps: const ['welcome', 'model', 'find'],
    modelWords: const ['at', 'in'],
    blendRounds: const [],
    findRounds: [
      FindRound('at', ['it', 'an']),
      FindRound('in', ['an', 'is']),
      FindRound('it', ['at', 'is']),
      FindRound('an', ['in', 'as']),
    ],
  ),
  ReadingLesson(
    id: 'read-cvc-1',
    name: 'reading three-sound words',
    badge: 'sat',
    skill: 'bd-blend-cvc-1',
    steps: const ['welcome', 'model', 'blend', 'find'],
    modelWords: const ['sat', 'pin'],
    blendRounds: [
      BlendRound('tap', ['pin', 'pan']),
      BlendRound('pin', ['nap', 'tap']),
      BlendRound('pan', ['tap', 'nap']),
      BlendRound('nap', ['pan', 'pin']),
    ],
    findRounds: [
      FindRound('sit', ['sat', 'pit']),
      FindRound('tin', ['pin', 'tan']),
      FindRound('pat', ['pit', 'tap']),
      FindRound('nip', ['nap', 'pin']),
    ],
  ),
  ReadingLesson(
    id: 'read-cvc-2',
    name: 'reading more three-sound words',
    badge: 'dog',
    skill: 'bd-blend-cvc-2',
    steps: const ['welcome', 'model', 'blend', 'find'],
    modelWords: const ['mat', 'dog'],
    blendRounds: [
      BlendRound('dog', ['cat', 'pig']),
      BlendRound('cat', ['cap', 'dog']),
      BlendRound('cap', ['pig', 'cat']),
      BlendRound('pig', ['dog', 'cap']),
    ],
    findRounds: [
      FindRound('mop', ['map', 'top']),
      FindRound('kid', ['kit', 'did']),
      FindRound('got', ['pot', 'not']),
      FindRound('dim', ['dig', 'did']),
    ],
  ),
];

/// What text-to-speech says for one letter's sound (the same as in the letter lessons).
String soundOf(String letter) {
  for (final l in letterLessons) {
    if (l.lower == letter) return l.soundSpeak;
  }
  return letter;
}

/// Everything a reading lesson says. [Cue.text] is the caption and the text-to-speech fallback.
class ReadingCues implements WordCues {
  const ReadingCues();
  @override
  final Cue welcome = const Cue('reading.welcome', "Hello! I'm Ollie the owl. Today we will read some words!");
  @override
  final Cue modelIntro =
      const Cue('reading.modelIntro', 'Listen to Ollie read. Tap each word to hear its sounds, then the whole word.');
  @override
  final Cue modelDone = const Cue('reading.modelDone', 'Say the sounds, then say them fast. That is reading!');
  final Cue blendIntro = const Cue('reading.blendIntro', 'Tap each letter to hear its sound. Then find the picture.');
  final Cue blendWrong = const Cue('reading.blendWrong', 'Nearly! Say the sounds again.');
  final Cue findHint = const Cue('reading.findHint', 'Here is a hint. Look at the glowing word!');
  final Cue tryAgain = const Cue('tryAgain', "Nearly! Let's look again.");
  final Cue good = const Cue('good', 'Yes! Well done!');
  final Cue celebrate = const Cue('reading.celebrate', 'You read some words! Well done!');
}

/// Sounds, then the word: "s - a - t ... sat!"
Cue modelCue(String word) {
  final letters = word.split('');
  return Cue('model-$word', '${letters.join(' - ')} ... $word!',
      speak: '${letters.map(soundOf).join('. ')}. $word.');
}

Cue soundCue(String letter) => Cue('sound-$letter', letter, speak: soundOf(letter));

/// "Find the word" prompt for one round.
Cue findCue(String word) => Cue('find-$word', 'Find the word "$word".', speak: 'Find the word. $word.');

String readingWellDone(Outcome outcome) => outcome == Outcome.secure
    ? 'Great reading! More words are coming soon.'
    : "Let's read these words again tomorrow. A little practice goes a long way.";
