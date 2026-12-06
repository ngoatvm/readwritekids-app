// Everything the two apps must agree on, as plain data. The same export is built in TypeScript
// (web/src/lib/parity/lessonContent.ts). parity_test.dart compares this with the committed
// snapshot lesson-content.json, which `npm run parity:update` (in the web app) writes into both
// repositories. If the test fails after an intended change, make the same change in the web app.
import 'package:readwrite_kids/core/audio/audio_service.dart';
import 'package:readwrite_kids/features/lessons/application/lesson_progress.dart';
import 'package:readwrite_kids/features/lessons/application/tracing.dart';
import 'package:readwrite_kids/features/lessons/data/lesson_models.dart';
import 'package:readwrite_kids/features/lessons/data/lessons.dart';
import 'package:readwrite_kids/features/lessons/data/letters.dart';
import 'package:readwrite_kids/features/lessons/data/play_game.dart';
import 'package:readwrite_kids/features/lessons/data/reading.dart';
import 'package:readwrite_kids/features/lessons/data/writing.dart';
import 'package:readwrite_kids/features/parent/application/recommendation.dart';
import 'package:readwrite_kids/features/parent/data/dashboard_models.dart';

String _r(double n) {
  final v = (n * 1000).round() / 1000;
  return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

const _statusName = {
  LessonStatus.locked: 'locked',
  LessonStatus.newLesson: 'new',
  LessonStatus.due: 'due',
  LessonStatus.practise: 'practise',
  LessonStatus.goingWell: 'goingWell',
};

Map<String, Cue> _letterCues(LessonCues c) => {
      'celebrate': c.celebrate, 'good': c.good, 'hearIntro': c.hearIntro, 'hearSay': c.hearSay,
      'identifyHint': c.identifyHint, 'identifyLower': c.identifyLower, 'identifyUpper': c.identifyUpper,
      'lower': c.lower, 'meetDone': c.meetDone, 'meetIntro': c.meetIntro, 'playDone': c.playDone,
      'playIntro': c.playIntro, 'playWrong': c.playWrong, 'pop': c.pop, 'sound': c.sound,
      'traceDone': c.traceDone, 'traceHelp': c.traceHelp, 'traceLower': c.traceLower, 'traceUpper': c.traceUpper,
      'tryAgain': c.tryAgain, 'upper': c.upper, 'welcome': c.welcome, 'wordAsk': c.wordAsk,
      'wordIntro': c.wordIntro, 'wordWrong': c.wordWrong,
    };

Set<String> wordsUsed() => {
      for (final l in readingLessons) ...[...l.modelWords, for (final b in l.blendRounds) ...b.choices, for (final f in l.findRounds) ...f.opts],
      for (final l in writingLessons) ...[...l.modelWords, for (final s in l.spellRounds) s.word],
    };

/// Every spoken line by id. Throws if one id is used for two different lines.
Map<String, List<String?>> allCues() {
  final out = <String, List<String?>>{};
  void reg(Cue c) {
    final v = [c.text, c.speak];
    final p = out[c.id];
    if (p != null && (p[0] != v[0] || p[1] != v[1])) throw StateError('Cue id ${c.id} is used for two different lines');
    out[c.id] = v;
  }

  for (final l in letterLessons) {
    _letterCues(LessonCues.of(l)).values.forEach(reg);
  }
  for (final w in (wordsUsed().toList()..sort())) {
    [modelCue(w), findCue(w), spellCue(w)].forEach(reg);
  }
  for (final l in letterLessons) {
    reg(soundCue(l.lower));
  }
  const rc = ReadingCues();
  [rc.welcome, rc.modelIntro, rc.modelDone, rc.blendIntro, rc.blendWrong, rc.findHint, rc.tryAgain, rc.good, rc.celebrate].forEach(reg);
  const wc = WritingCues();
  [wc.welcome, wc.modelIntro, wc.modelDone, wc.spellHint, wc.tryAgain, wc.good, wc.celebrate].forEach(reg);
  const pc = PlayCues();
  [pc.welcome, pc.celebrate].forEach(reg);
  return out;
}

SkillView _v(String level, [bool due = false]) => SkillView(SkillLevel.values.byName(level), due);
Map<String, SkillView> _letters(String level) => {for (final l in letterLessons) for (final id in l.skillIds) id: _v(level)};
Map<String, SkillView> _set1(String level) => {for (final l in letterSet1) for (final id in l.skillIds) id: _v(level)};

/// Fixed progress scenarios, from a new child to everything going well. Same as the web app.
final Map<String, Map<String, SkillView>> scenarios = {
  'empty': {},
  'aDev': {'letter-recognition-A': _v('developing'), 'letter-sound-a': _v('secure'), 'letter-formation-A': _v('consolidating')},
  'asMixed': {
    for (final id in ['letter-recognition-A', 'letter-sound-a', 'letter-formation-A', 'letter-sound-s', 'letter-formation-S']) id: _v('secure'),
    'letter-recognition-S': _v('consolidating', true),
    'letter-recognition-T': _v('developing'),
  },
  'set1Done': _set1('secure'),
  'set1ReadWrite': {..._set1('secure'), 'bd-blend-vc': _v('secure'), 'bd-blend-cvc-1': _v('consolidating'), 'sp-segment-cvc': _v('secure')},
  'set2Started': {..._set1('secure'), 'bd-blend-vc': _v('secure'), 'bd-blend-cvc-1': _v('secure'), 'sp-segment-cvc': _v('secure'), 'letter-recognition-M': _v('developing')},
  'allLetters': {..._letters('secure'), 'bd-blend-vc': _v('secure'), 'bd-blend-cvc-1': _v('secure'), 'sp-segment-cvc': _v('secure')},
  'cvc2Dev': {..._letters('secure'), 'bd-blend-vc': _v('secure'), 'bd-blend-cvc-1': _v('secure'), 'sp-segment-cvc': _v('secure'), 'bd-blend-cvc-2': _v('developing')},
  'allGood': {..._letters('secure'), 'bd-blend-vc': _v('secure'), 'bd-blend-cvc-1': _v('secure'), 'sp-segment-cvc': _v('secure'), 'bd-blend-cvc-2': _v('secure')},
  'dueMix': {..._letters('secure'), 'letter-sound-k': _v('secure', true), 'letter-recognition-D': _v('developing'), 'bd-blend-vc': _v('secure', true)},
};

Map<String, dynamic> lessonContent() {
  final letters = [
    for (final l in letterLessons)
      {
        'id': l.id,
        'soundSpeak': l.soundSpeak,
        'example': [l.exampleWord.word, l.exampleWord.emoji],
        'choices': [for (final w in l.wordChoices) [w.word, w.emoji, w.correct]],
        'rounds': [for (final x in l.identifyRounds) [x.target, x.opts]],
        'others': l.playOthers,
        'cueIds': {for (final e in _letterCues(LessonCues.of(l)).entries) e.key: e.value.id},
        'wellDone': [wellDoneText(l, Outcome.secure), wellDoneText(l, Outcome.developing)],
      },
  ];
  final reading = [
    for (final l in readingLessons)
      {
        'id': l.id, 'name': l.name, 'badge': l.badge, 'skill': l.skill, 'steps': l.steps, 'model': l.modelWords,
        'blend': [for (final b in l.blendRounds) [b.word, b.choices]],
        'find': [for (final f in l.findRounds) [f.word, f.opts]],
      },
  ];
  final writing = [
    for (final l in writingLessons)
      {
        'id': l.id, 'name': l.name, 'badge': l.badge, 'skill': l.skill, 'steps': l.steps, 'model': l.modelWords,
        'spell': [for (final s in l.spellRounds) [s.word, s.tiles]],
      },
  ];
  final misc = {
    'pictures': wordPictures,
    'sounds': {for (final l in letterLessons) l.lower: soundOf(l.lower)},
    'wellDone': [
      readingWellDone(Outcome.secure), readingWellDone(Outcome.developing), writingWellDone(Outcome.secure),
      writingWellDone(Outcome.developing), playWellDone(Outcome.secure), playWellDone(Outcome.developing),
    ],
    'play': {
      'id': playGameId,
      'evidence': stepEvidence(playGameId),
      'pop': [for (final l in letterLessons) popStepId(l)],
      'name': lessonNameForId(playGameId),
    },
  };
  final order = [
    for (final l in allLessons)
      {'id': l.id, 'name': lessonName(l), 'badge': lessonBadge(l), 'skills': l.skillIds, 'evidence': stepEvidence(l.id), 'idName': lessonNameForId(l.id)},
  ];
  final labels = {for (final id in allLessons.expand((l) => l.skillIds)) id: [localSkillTitle(id), localSkillStrand(id)]};
  final forms = {
    for (final e in letterForms.entries)
      e.key: [for (final s in e.value.strokes) '${s.length}:${resample(s, 12).map((p) => '${_r(p.dx)},${_r(p.dy)}').join(' ')}'],
  };
  final progress = <String, dynamic>{};
  scenarios.forEach((k, sv) {
    final p = lessonProgress(sv);
    final n = nextLesson(p);
    final d = DashboardData(
      fromServer: true,
      attemptCount: sv.isEmpty ? 0 : 3,
      lastActivity: null,
      recent: const [],
      skills: [
        for (final e in sv.entries)
          DashboardSkill(skillId: e.key, title: 'T ${e.key}', strand: localSkillStrand(e.key), level: e.value.level, reviewDue: e.value.due),
      ],
    );
    final rec = recommendNext(d);
    String? kindNext(bool Function(Lesson) f) {
      final m = p.where((x) => f(x.lesson)).toList();
      return m.any((x) => x.status != LessonStatus.locked) ? nextLesson(m).lesson.id : null;
    }

    progress[k] = {
      'statuses': [for (final x in p) '${x.lesson.id}:${_statusName[x.status]}:${x.dueSkills.join('+')}:${x.developingSkills.join('+')}'],
      'next': [n.lesson.id, n.kind.name, n.first, nextLessonTitle(n)],
      'nextReading': kindNext((l) => l is ReadingLesson),
      'nextWriting': kindNext((l) => l is WritingLesson),
      'play': [for (final l in choosePlayLetters(p)) l.id],
      'rec': [rec.title, rec.reason, rec.lessonId],
      'tips': homePracticeTips(d),
    };
  });
  return {
    'letters': letters, 'reading': reading, 'writing': writing, 'cues': allCues(), 'misc': misc,
    'order': order, 'labels': labels, 'forms': forms, 'progress': progress,
  };
}

/// Object keys sorted at every level, as in the snapshot.
Object? canonical(Object? value) {
  if (value is List) return [for (final v in value) canonical(v)];
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    return {for (final k in keys) k: canonical(value[k])};
  }
  return value;
}
