import '../../../core/audio/audio_service.dart';

/// Letter A lesson content. In production this comes from the CMS as a versioned,
/// reviewed lesson package. REVIEW STATUS: DRAFT, pending literacy specialist sign-off.
const letterAId = 'letter-a';
const letterAReviewStatus = 'DRAFT - pending literacy specialist review';
const letterAObjective =
    'Child recognises uppercase A and lowercase a, knows the letter makes the sound /æ/ (as in "apple"), and can form both letters.';

class WordChoice {
  const WordChoice(this.word, this.emoji, this.correct);
  final String word;
  final String emoji;
  final bool correct;
}

const exampleWord = WordChoice('apple', '🍎', true);
const wordChoices = [
  WordChoice('apple', '🍎', true),
  WordChoice('balloon', '🎈', false),
  WordChoice('sun', '☀️', false),
];

// Captions double as the text-to-speech fallback. Replace with recorded en-ZA audio via `src`.
class Cues {
  static const welcome = Cue('welcome', "Hello! I'm Ollie the owl. Today we will learn a new letter!");
  static const meetIntro = Cue('meetIntro', 'Tap each letter to meet it.');
  static const upper = Cue('upper', 'This is capital A.');
  static const lower = Cue('lower', 'This is small a.');
  static const meetDone = Cue('meetDone', 'Great! Capital A and small a are the same letter.');
  static const hearIntro =
      Cue('hearIntro', 'The letter a makes the sound "a", like at the start of apple. Tap to listen.');
  static const sound = Cue('sound', 'a, a, apple', speak: 'a. a. apple.');
  static const hearSay = Cue('hearSay', 'Now you say it: "a"! Tap when you have said it.');
  static const identifyUpper = Cue('identifyA', 'Can you find capital A?');
  static const identifyLower = Cue('identifya', 'Can you find small a?');
  static const identifyHint = Cue('identifyHint', 'Here is a hint. Look at the glowing letter!');
  static const tryAgain = Cue('tryAgain', "Nearly! Let's look again.");
  static const good = Cue('good', 'Yes! Well done!');
  static const traceUpper = Cue('traceUpper', 'Trace capital A. Start at the big dot.');
  static const traceLower = Cue('traceLower', 'Now trace small a. Start at the big dot.');
  static const traceHelp = Cue('traceHelp', 'Watch the dot show the way, then you try.');
  static const traceDone = Cue('traceDone', 'Lovely tracing!');
  static const wordIntro = Cue('wordIntro', 'Apple starts with the sound "a". Apple!', speak: 'Apple. Apple starts with a.');
  static const wordAsk =
      Cue('wordAsk', 'Which picture starts with the sound "a"?', speak: 'Which picture starts with a, a, apple?');
  static const wordWrong = Cue('wordWrong', "That's a different sound. Listen: a, a, apple.", speak: 'a. a. apple.');
  static const playIntro = Cue('playIntro', 'Pop every A and a you can find! There is no hurry.');
  static const playWrong = Cue('playWrong', "That's a different letter. Keep looking for A or a.");
  static const playDone = Cue('playDone', 'You found them all!');
  static const celebrate = Cue('celebrate', 'You learned the letter A! Well done!');
  static const pop = Cue('pop', '', speak: 'Pop!');
}

const wellDoneSecure = 'Great work! Ready for the next letter soon.';
const wellDoneDeveloping = "Let's visit Letter A again tomorrow. A little practice goes a long way.";
