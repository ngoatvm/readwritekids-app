// Mirrors web/src/lib/lessonProgress.test.ts.
import 'package:flutter_test/flutter_test.dart';
import 'package:readwrite_kids/features/lessons/application/lesson_progress.dart';
import 'package:readwrite_kids/features/lessons/data/lesson_models.dart';
import 'package:readwrite_kids/features/lessons/data/lessons.dart';
import 'package:readwrite_kids/features/lessons/data/play_game.dart';

SkillView _v(SkillLevel level, [bool due = false]) => SkillView(level, due);
Map<String, SkillView> _done(List<String> ids) => {
      for (final l in allLessons.where((l) => ids.contains(l.id)))
        for (final s in l.skillIds) s: _v(SkillLevel.secure),
    };

void main() {
  group('unlocking and the next lesson', () {
    test('a new child starts with Letter A and everything else is locked', () {
      final p = lessonProgress({});
      expect(p.map((x) => x.status).toList(), [LessonStatus.newLesson, for (final _ in allLessons.skip(1)) LessonStatus.locked]);
      expect(nextLessonTitle(nextLesson(p)), 'Start Letter A');
    });

    test('one practice opens the next lesson, even if not yet secure', () {
      final p = lessonProgress({'letter-recognition-A': _v(SkillLevel.developing)});
      expect(p[0].status, LessonStatus.practise);
      expect(p[1].status, LessonStatus.newLesson);
      expect(p[2].status, LessonStatus.locked);
      expect(nextLesson(p).lesson.id, 'letter-s');
    });

    test('a lesson due for review comes before a new one', () {
      final p = lessonProgress({..._done(['letter-a']), 'letter-sound-a': _v(SkillLevel.consolidating, true)});
      expect(nextLesson(p).kind, NextKind.practise);
      expect(nextLesson(p).lesson.id, 'letter-a');
    });

    test('reading opens after letter N, spelling after reading, set 2 after spelling', () {
      const set1 = ['letter-a', 'letter-s', 'letter-t', 'letter-p', 'letter-i', 'letter-n'];
      expect(nextLesson(lessonProgress(_done(set1))).lesson.id, 'read-vc');
      expect(nextLesson(lessonProgress(_done([...set1, 'read-vc', 'read-cvc-1']))).lesson.id, 'write-cvc-1');
      expect(nextLesson(lessonProgress(_done([...set1, 'read-vc', 'read-cvc-1', 'write-cvc-1']))).lesson.id, 'letter-m');
    });

    test('when everything is practised, the first lesson needing practice comes next', () {
      final all = _done([for (final l in allLessons) l.id]);
      expect(nextLesson(lessonProgress(all)).kind, NextKind.visit);
      final p = lessonProgress({...all, 'letter-sound-g': _v(SkillLevel.developing)});
      expect(nextLesson(p).kind, NextKind.repeat);
      expect(nextLesson(p).lesson.id, 'letter-g');
    });
  });

  group('letter pop game', () {
    test('picks due letters first, then letters needing practice, then the rest, at most three', () {
      final p = lessonProgress({
        ..._done(['letter-a', 'letter-s', 'letter-t', 'letter-p']),
        'letter-recognition-P': _v(SkillLevel.consolidating, true),
        'letter-recognition-T': _v(SkillLevel.developing),
      });
      expect([for (final l in choosePlayLetters(p)) l.id], ['letter-p', 'letter-t', 'letter-a']);
    });

    test('has nothing to play before any letter has been practised', () {
      expect(choosePlayLetters(lessonProgress({})), isEmpty);
    });
  });
}
