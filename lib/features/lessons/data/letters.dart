import '../../../core/audio/audio_service.dart';
import 'lesson_models.dart';
import 'lessons.dart';

/// The letter lessons, in teaching order. Each one uses the same seven steps (welcome, meet,
/// hear, identify, trace, word, play) and is listed in the backend curriculum
/// (skill-map-v1.json) with the same id and step ids, so results sync.
///
/// KEEP IN SYNC with web/src/lib/letters.ts: same letters, words, choices and wording.
///
/// REVIEW STATUS: DRAFT, pending literacy specialist sign-off (order, sounds, words, pictures).
/// In production this comes from the CMS as versioned, reviewed lesson packages.
class WordChoice {
  const WordChoice(this.word, this.emoji, this.correct);
  final String word;
  final String emoji;
  final bool correct;
}

class IdentifyRound {
  const IdentifyRound(this.target, this.opts);
  final String target;
  final List<String> opts;
}

class LetterLesson extends Lesson {
  final String upper;

  /// Spoken for the sound by text-to-speech. A stand-in until recorded en-ZA audio exists.
  final String soundSpeak;
  final WordChoice exampleWord;

  /// The first choice is the right answer. The step shuffles them.
  final List<WordChoice> wordChoices;
  final List<IdentifyRound> identifyRounds;

  /// Letters mixed in with the targets in the pop game.
  final List<String> playOthers;

  LetterLesson(
    this.upper,
    this.soundSpeak,
    (String, String) word,
    List<(String, String)> wrong,
    List<(String, List<String>)> rounds,
    this.playOthers,
  )   : exampleWord = WordChoice(word.$1, word.$2, true),
        wordChoices = [
          WordChoice(word.$1, word.$2, true),
          for (final w in wrong) WordChoice(w.$1, w.$2, false),
        ],
        identifyRounds = [for (final r in rounds) IdentifyRound(r.$1, r.$2)];

  String get lower => upper.toLowerCase();
  @override
  String get id => 'letter-$lower';

  /// Skill ids, matching the backend curriculum.
  String get recognitionSkill => 'letter-recognition-$upper';
  String get soundSkill => 'letter-sound-$lower';
  String get formationSkill => 'letter-formation-$upper';
  @override
  List<String> get skillIds => [recognitionSkill, soundSkill, formationSkill];
}

final List<LetterLesson> letterLessons = [
  LetterLesson('A', 'a', ('apple', '🍎'), [('balloon', '🎈'), ('sun', '☀️')],
      [('A', ['A', 'O', 'T']), ('a', ['o', 'a', 't']), ('A', ['M', 'L', 'A'])],
      ['O', 'o', 'T', 't', 'M', 's', 'L']),
  LetterLesson('S', 'sss', ('sun', '☀️'), [('cat', '🐱'), ('moon', '🌙')],
      [('S', ['S', 'O', 'M']), ('s', ['a', 's', 'm']), ('S', ['T', 'L', 'S'])],
      ['O', 'o', 'T', 't', 'M', 'a', 'L']),
  LetterLesson('T', 't', ('tiger', '🐯'), [('fish', '🐟'), ('moon', '🌙')],
      [('T', ['T', 'L', 'O']), ('t', ['s', 't', 'o']), ('T', ['M', 'A', 'T'])],
      ['O', 'o', 'S', 's', 'M', 'a', 'L']),
  LetterLesson('P', 'p', ('pig', '🐷'), [('cat', '🐱'), ('sun', '☀️')],
      [('P', ['P', 'M', 'O']), ('p', ['s', 'p', 'o']), ('P', ['T', 'L', 'P'])],
      ['O', 'o', 'S', 's', 'M', 'a', 'L']),
  LetterLesson('I', 'i', ('insect', '🐛'), [('dog', '🐶'), ('moon', '🌙')],
      [('I', ['I', 'O', 'S']), ('i', ['a', 'i', 'm']), ('I', ['M', 'A', 'I'])],
      ['O', 'o', 'S', 's', 'M', 'a', 'T']),
  LetterLesson('N', 'nnn', ('nose', '👃'), [('fish', '🐟'), ('hat', '🎩')],
      [('N', ['N', 'O', 'S']), ('n', ['a', 'n', 's']), ('N', ['T', 'P', 'N'])],
      ['O', 'o', 'S', 's', 'P', 'a', 'T']),
  // Letter set 2
  LetterLesson('M', 'mmm', ('moon', '🌙'), [('sun', '☀️'), ('pig', '🐷')],
      [('M', ['M', 'S', 'O']), ('m', ['s', 'm', 'o']), ('M', ['T', 'P', 'M'])],
      ['O', 'o', 'S', 's', 'T', 'a', 'P']),
  LetterLesson('D', 'd', ('dog', '🐶'), [('cat', '🐱'), ('sun', '☀️')],
      [('D', ['D', 'O', 'S']), ('d', ['a', 'd', 's']), ('D', ['T', 'P', 'D'])],
      ['O', 'o', 'S', 's', 'T', 'a', 'M']),
  LetterLesson('G', 'g', ('goat', '🐐'), [('fish', '🐟'), ('moon', '🌙')],
      [('G', ['G', 'T', 'M']), ('g', ['a', 'g', 's']), ('G', ['P', 'S', 'G'])],
      ['O', 'o', 'S', 's', 'T', 'a', 'M']),
  LetterLesson('O', 'o', ('octopus', '🐙'), [('cat', '🐱'), ('sun', '☀️')],
      [('O', ['O', 'S', 'T']), ('o', ['a', 'o', 's']), ('O', ['M', 'P', 'O'])],
      ['S', 's', 'T', 't', 'M', 'a', 'P']),
  LetterLesson('C', 'k', ('cat', '🐱'), [('dog', '🐶'), ('sun', '☀️')],
      [('C', ['C', 'T', 'M']), ('c', ['t', 'c', 'm']), ('C', ['P', 'S', 'C'])],
      ['T', 't', 'S', 's', 'M', 'a', 'P']),
  LetterLesson('K', 'k', ('kite', '🪁'), [('fish', '🐟'), ('moon', '🌙')],
      [('K', ['K', 'T', 'M']), ('k', ['a', 'k', 's']), ('K', ['P', 'S', 'K'])],
      ['T', 't', 'S', 's', 'M', 'a', 'P']),
];

/// Letter set 1 (a s t p i n) and set 2 (m d g o c k), for the teaching order in lessons.dart.
final List<LetterLesson> letterSet1 = letterLessons.sublist(0, 6);
final List<LetterLesson> letterSet2 = letterLessons.sublist(6);

String _cap(String w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1);

/// Everything the lesson says. [Cue.text] is the caption and the text-to-speech fallback.
/// Each id names exactly one spoken line, so it is also the recording's file name
/// (see docs/audio/VOICE_RECORDING_BRIEF.md). Lines that differ by letter start with the lesson id.
class LessonCues {
  final Cue welcome, meetIntro, upper, lower, meetDone, hearIntro, sound, hearSay;
  final Cue identifyUpper, identifyLower, identifyHint, tryAgain, good;
  final Cue traceUpper, traceLower, traceHelp, traceDone;
  final Cue wordIntro, wordAsk, wordWrong, playIntro, playWrong, playDone, pop, celebrate;

  LessonCues._({
    required this.welcome,
    required this.meetIntro,
    required this.upper,
    required this.lower,
    required this.meetDone,
    required this.hearIntro,
    required this.sound,
    required this.hearSay,
    required this.identifyUpper,
    required this.identifyLower,
    required this.identifyHint,
    required this.tryAgain,
    required this.good,
    required this.traceUpper,
    required this.traceLower,
    required this.traceHelp,
    required this.traceDone,
    required this.wordIntro,
    required this.wordAsk,
    required this.wordWrong,
    required this.playIntro,
    required this.playWrong,
    required this.playDone,
    required this.pop,
    required this.celebrate,
  });

  factory LessonCues.of(LetterLesson l) {
    final u = l.upper;
    final s = l.lower;
    final say = l.soundSpeak;
    final w = l.exampleWord.word;
    final cw = _cap(w);
    return LessonCues._(
      welcome: const Cue('letters.welcome', "Hello! I'm Ollie the owl. Today we will learn a new letter!"),
      meetIntro: const Cue('letters.meetIntro', 'Tap each letter to meet it.'),
      upper: Cue('${l.id}.upper', 'This is capital $u.'),
      lower: Cue('${l.id}.lower', 'This is small $s.'),
      meetDone: Cue('${l.id}.meetDone', 'Great! Capital $u and small $s are the same letter.'),
      hearIntro: Cue('${l.id}.hearIntro', 'The letter $s makes the sound "$s", like at the start of $w. Tap to listen.'),
      sound: Cue('${l.id}.sound', '$s, $s, $w', speak: '$say. $say. $w.'),
      hearSay: Cue('${l.id}.hearSay', 'Now you say it: "$s"! Tap when you have said it.'),
      identifyUpper: Cue('${l.id}.identifyUpper', 'Can you find capital $u?'),
      identifyLower: Cue('${l.id}.identifyLower', 'Can you find small $s?'),
      identifyHint: const Cue('letters.identifyHint', 'Here is a hint. Look at the glowing letter!'),
      tryAgain: const Cue('tryAgain', "Nearly! Let's look again."),
      good: const Cue('good', 'Yes! Well done!'),
      traceUpper: Cue('${l.id}.traceUpper', 'Trace capital $u. Start at the big dot.'),
      traceLower: Cue('${l.id}.traceLower', 'Now trace small $s. Start at the big dot.'),
      traceHelp: const Cue('letters.traceHelp', 'Watch the dot show the way, then you try.'),
      traceDone: const Cue('letters.traceDone', 'Lovely tracing!'),
      wordIntro: Cue('${l.id}.wordIntro', '$cw starts with the sound "$s". $cw!', speak: '$cw. $cw starts with $say.'),
      wordAsk: Cue('${l.id}.wordAsk', 'Which picture starts with the sound "$s"?',
          speak: 'Which picture starts with $say, $say, $w?'),
      wordWrong: Cue('${l.id}.wordWrong', "That's a different sound. Listen: $s, $s, $w.", speak: '$say. $say. $w.'),
      playIntro: Cue('${l.id}.playIntro', 'Pop every $u and $s you can find! There is no hurry.'),
      playWrong: Cue('${l.id}.playWrong', "That's a different letter. Keep looking for $u or $s."),
      playDone: const Cue('letters.playDone', 'You found them all!'),
      pop: const Cue('pop', '', speak: 'Pop!'),
      celebrate: Cue('${l.id}.celebrate', 'You learned the letter $u! Well done!'),
    );
  }
}

/// Shown after a lesson and on Home.
String wellDoneText(LetterLesson l, Outcome outcome) => outcome == Outcome.secure
    ? 'Great work! Ready for the next letter soon.'
    : "Let's visit Letter ${l.upper} again tomorrow. A little practice goes a long way.";
