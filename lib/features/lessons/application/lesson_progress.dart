import '../data/lesson_models.dart';
import '../data/lessons.dart';
import '../data/letters.dart';

/// Where a child stands on each lesson, and which lesson to do next. Built only from skill
/// states, so it works the same on the child's device and in the grown-ups area (server data).
///
/// KEEP IN SYNC with web/src/lib/lessonProgress.ts.
///
/// Rules (draft, pending literacy specialist review):
/// - Lessons follow the teaching order (letters, then reading). A lesson unlocks once the one
///   before it has been practised at least once.
/// - Next lesson, in order: the first lesson due for review; else the first unlocked lesson not
///   started yet; else the first lesson that needs more practice; else the last lesson.
enum LessonStatus { locked, newLesson, due, practise, goingWell }

class SkillView {
  final SkillLevel level;
  final bool due;
  const SkillView(this.level, this.due);
}

class LessonProgress {
  final Lesson lesson;
  final LessonStatus status;

  /// Skill ids of this lesson that are due for review, and that need more practice.
  final List<String> dueSkills;
  final List<String> developingSkills;
  const LessonProgress(this.lesson, this.status, this.dueSkills, this.developingSkills);

  bool get started => status != LessonStatus.locked && status != LessonStatus.newLesson;
}

enum NextKind { start, practise, repeat, visit }

class NextLesson {
  final Lesson lesson;
  final NextKind kind;

  /// True when it is the very first lesson.
  final bool first;
  const NextLesson(this.lesson, this.kind, this.first);
}

List<LessonProgress> lessonProgress(Map<String, SkillView> skills) {
  final out = <LessonProgress>[];
  var previousStarted = true;
  for (final lesson in allLessons) {
    final known = lesson.skillIds.where(skills.containsKey).toList();
    final dueSkills = known.where((id) => skills[id]!.due).toList();
    final developingSkills = known.where((id) => skills[id]!.level == SkillLevel.developing).toList();
    final started = known.isNotEmpty;
    final status = !started
        ? (previousStarted ? LessonStatus.newLesson : LessonStatus.locked)
        : dueSkills.isNotEmpty
            ? LessonStatus.due
            : developingSkills.isNotEmpty
                ? LessonStatus.practise
                : LessonStatus.goingWell;
    out.add(LessonProgress(lesson, status, dueSkills, developingSkills));
    previousStarted = started;
  }
  return out;
}

NextLesson nextLesson(List<LessonProgress> progress) {
  NextLesson? pick(NextKind kind, bool Function(LessonProgress) test, {bool fromEnd = false}) {
    for (final p in fromEnd ? progress.reversed : progress) {
      if (test(p)) return NextLesson(p.lesson, kind, p.lesson.id == allLessons.first.id);
    }
    return null;
  }

  return pick(NextKind.practise, (p) => p.status == LessonStatus.due) ??
      pick(NextKind.start, (p) => p.status == LessonStatus.newLesson) ??
      pick(NextKind.repeat, (p) => p.status == LessonStatus.practise) ??
      pick(NextKind.visit, (p) => p.status != LessonStatus.locked, fromEnd: true)!;
}

/// The Home card title.
String nextLessonTitle(NextLesson n) {
  final name = lessonName(n.lesson);
  return switch (n.kind) {
    NextKind.start => 'Start $name',
    NextKind.practise => 'Practise $name',
    _ => n.lesson is LetterLesson ? 'Visit $name again' : '${capitalise(name)} again',
  };
}

/// Local skill states as the view these rules need.
Map<String, SkillView> skillViews(Map<String, SkillState> skills, [DateTime? now]) {
  final t = now ?? DateTime.now();
  return {for (final e in skills.entries) e.key: SkillView(e.value.level, !e.value.nextReview.isAfter(t))};
}
