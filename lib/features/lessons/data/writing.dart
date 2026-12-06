import '../../../core/audio/audio_service.dart';
import 'lesson_models.dart';
import 'lessons.dart';

/// Writing lessons: hear a word, say its sounds, and pick a letter for each sound (spelling).
/// Uses only letters already taught. Listed in the backend curriculum (skill-map-v1.json).
///
/// KEEP IN SYNC with web/src/lib/writing.ts.
///
/// REVIEW STATUS: DRAFT, pending literacy specialist sign-off (words, task design).
class SpellRound {
  final String word;

  /// Letter tiles to choose from: the word's letters plus two others. The step shuffles them.
  final List<String> tiles;
  SpellRound(this.word, List<String> others) : tiles = [...word.split(''), ...others];
}

class WritingLesson extends WordLesson {
  @override
  final String id;

  /// Lower case, used in sentences: "Start spelling three-sound words".
  final String name;
  final String badge;
  final String skill;
  final List<String> steps;
  @override
  final List<String> modelWords;
  final List<SpellRound> spellRounds;

  WritingLesson({
    required this.id,
    required this.name,
    required this.badge,
    required this.skill,
    required this.steps,
    required this.modelWords,
    required this.spellRounds,
  });

  @override
  List<String> get skillIds => [skill];
}

final List<WritingLesson> writingLessons = [
  WritingLesson(
    id: 'write-cvc-1',
    name: 'spelling three-sound words',
    badge: '✏️',
    skill: 'sp-segment-cvc',
    steps: const ['welcome', 'model', 'spell'],
    modelWords: const ['sit'],
    spellRounds: [
      SpellRound('sat', ['p', 'n']),
      SpellRound('pin', ['t', 's']),
      SpellRound('tap', ['s', 'i']),
      SpellRound('pan', ['i', 't']),
    ],
  ),
  WritingLesson(
    id: 'write-cvc-2',
    name: 'spelling more three-sound words',
    badge: '🖍️',
    skill: 'sp-segment-cvc',
    steps: const ['welcome', 'model', 'spell'],
    modelWords: const ['mat'],
    spellRounds: [
      SpellRound('dog', ['a', 't']),
      SpellRound('cat', ['o', 'k']),
      SpellRound('map', ['d', 'i']),
      SpellRound('kid', ['o', 's']),
    ],
  ),
];

/// Everything a writing lesson says. [Cue.text] is the caption and the text-to-speech fallback.
class WritingCues implements WordCues {
  const WritingCues();
  @override
  final Cue welcome = const Cue('writing.welcome', "Hello! I'm Ollie the owl. Today we will spell some words!");
  @override
  final Cue modelIntro = const Cue(
      'writing.modelIntro', 'Listen to the sounds in the word. Each sound gets a letter. Tap the word to hear it.');
  @override
  final Cue modelDone = const Cue(
      'writing.modelDone', 'Say the word, say each sound, and find a letter for each sound. That is spelling!');
  final Cue spellHint = const Cue('writing.spellHint', 'Here is a hint. Look at the glowing letter!');
  final Cue tryAgain = const Cue('writing.tryAgain', 'Nearly! Listen to the sounds again.');
  final Cue good = const Cue('good', 'Yes! Well done!');
  final Cue celebrate = const Cue('writing.celebrate', 'You spelled some words! Well done!');
}

/// "Spell the word" prompt for one round.
Cue spellCue(String word) => Cue('spell-$word', 'Spell the word "$word".', speak: 'Spell the word. $word.');

String writingWellDone(Outcome outcome) => outcome == Outcome.secure
    ? 'Great spelling! More words are coming soon.'
    : "Let's spell these words again tomorrow. A little practice goes a long way.";
