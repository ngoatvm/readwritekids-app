import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readwrite_kids/core/audio/audio_service.dart';
import 'package:readwrite_kids/core/providers/core_providers.dart';
import 'package:readwrite_kids/features/lessons/data/lesson_models.dart';
import 'package:readwrite_kids/features/lessons/data/letters.dart';
import 'package:readwrite_kids/features/lessons/data/play_game.dart';
import 'package:readwrite_kids/features/lessons/data/writing.dart';
import 'package:readwrite_kids/features/lessons/presentation/lesson_player_screen.dart';
import 'package:readwrite_kids/features/lessons/presentation/steps/reading/spell_step.dart';
import 'package:readwrite_kids/features/lessons/presentation/steps/step_support.dart';
import 'package:readwrite_kids/shared/widgets/confirm_dialog.dart';
import 'package:readwrite_kids/shared/widgets/parent_gate.dart';

/// Records what would be spoken, without a real speech engine.
class FakeAudio extends Fake implements AudioService {
  final said = <String>[];
  @override
  set muted(bool value) {}
  @override
  Future<void> say(Cue cue) async => said.add(cue.id);
  @override
  Future<void> stop() async {}
}

Future<FakeAudio> _pump(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(800, 2600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final audio = FakeAudio();
  await t.pumpWidget(ProviderScope(
    overrides: [audioServiceProvider.overrideWithValue(audio)],
    child: MaterialApp(home: Scaffold(body: child)),
  ));
  return audio;
}

/// A button that opens a dialog and keeps what it returned.
class _Opener<T> extends StatelessWidget {
  final Future<T> Function(BuildContext) open;
  final void Function(T) onResult;
  const _Opener(this.open, this.onResult);
  @override
  Widget build(BuildContext context) =>
      Center(child: TextButton(onPressed: () async => onResult(await open(context)), child: const Text('open')));
}

int _gateAnswer(WidgetTester t) {
  final q = t.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? '').firstWhere((s) => s.startsWith('What is'));
  final m = RegExp(r'What is (\d+) \+ (\d+)\?').firstMatch(q)!;
  return int.parse(m[1]!) + int.parse(m[2]!);
}

void main() {
  group('parent gate', () {
    Future<List<bool>> open(WidgetTester t) async {
      final results = <bool>[];
      await _pump(t, _Opener<bool>(showParentGate, results.add));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      return results;
    }

    testWidgets('the right answer lets the grown-up in', (t) async {
      final results = await open(t);
      await t.enterText(find.byType(TextField), '${_gateAnswer(t)}');
      await t.tap(find.text('Continue'));
      await t.pumpAndSettle();
      expect(results, [true]);
      expect(t.takeException(), isNull);
    });

    testWidgets('a wrong answer asks again, then the right answer works', (t) async {
      final results = await open(t);
      await t.enterText(find.byType(TextField), '${_gateAnswer(t) + 1}');
      await t.tap(find.text('Continue'));
      await t.pump();
      expect(find.text('That is not right. Please try again.'), findsOneWidget);
      expect(results, isEmpty);
      await t.enterText(find.byType(TextField), '${_gateAnswer(t)}');
      await t.tap(find.text('Continue'));
      await t.pumpAndSettle();
      expect(results, [true]);
    });

    testWidgets('cancel keeps the grown-ups area closed', (t) async {
      final results = await open(t);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(results, [false]);
      expect(t.takeException(), isNull);
    });
  });

  group('password dialog', () {
    Future<List<String?>> open(WidgetTester t) async {
      final results = <String?>[];
      await _pump(t, _Opener<String?>((c) => passwordDialog(c, title: 'Delete account', message: 'Type your password'), results.add));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      return results;
    }

    // Regression: disposing the text controller before the closing animation ended crashed.
    testWidgets('returns the password and closes without errors', (t) async {
      final results = await open(t);
      await t.enterText(find.byType(TextField), 'secret-123');
      await t.tap(find.text('Delete everything'));
      await t.pumpAndSettle();
      expect(results, ['secret-123']);
      expect(find.byType(AlertDialog), findsNothing);
      expect(t.takeException(), isNull);
    });

    testWidgets('cancel and an empty password return nothing', (t) async {
      final results = await open(t);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete everything'));
      await t.pumpAndSettle();
      expect(results, [null, null]);
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('spelling step: 12 letters right, 2 wrong taps give 1 hint', (t) async {
    final sem = t.ensureSemantics();
    final lesson = writingLessons.firstWhere((l) => l.id == 'write-cvc-1');
    StepOutput? out;
    final audio = await _pump(t, SpellStep(lesson: lesson, cues: const WritingCues(), onDone: (r) => out = r));
    Future<void> tapLetter(String l) async {
      await t.tap(find.bySemanticsLabel('Letter $l'));
      await t.pump();
    }

    final first = lesson.spellRounds.first;
    final wrong = first.tiles.where((x) => !first.word.contains(x)).toList();
    await tapLetter(wrong[0]);
    await tapLetter(wrong[1]);
    expect(audio.said.last, 'model-${first.word}', reason: 'after 2 wrong letters Ollie says the word sound by sound');
    for (final r in lesson.spellRounds) {
      expect(find.text(spellCue(r.word).text), findsOneWidget);
      for (final ch in r.word.split('')) {
        await tapLetter(ch);
      }
      await t.pump(const Duration(milliseconds: 1200));
    }
    expect(lesson.spellRounds.fold<int>(0, (n, r) => n + r.word.length), 12);
    expect([out?.items, out?.errors, out?.hints], [12, 2, 1]);
    sem.dispose();
  });

  testWidgets('letter pop game plays each chosen letter in turn, then celebrates', (t) async {
    final sem = t.ensureSemantics();
    final letters = [for (final id in ['letter-n', 'letter-t', 'letter-a']) letterLessons.firstWhere((l) => l.id == id)];
    await _pump(t, LessonPlayerScreen(lesson: PlayGame(letters)));
    expect(find.text(const PlayCues().welcome.text), findsOneWidget);
    await t.tap(find.text("Let's play ▶"));
    await t.pump();
    for (final l in letters) {
      expect(find.text(LessonCues.of(l).playIntro.text), findsOneWidget, reason: l.id);
      for (var i = 0; i < 5; i++) {
        final next = find.bySemanticsLabel(RegExp('^(Capital ${l.upper}|Small ${l.lower})\$'));
        await t.tap(next.first);
        await t.pump();
      }
      expect(find.text('5 of 5 found'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 1400));
    }
    expect(find.text(playWellDone(Outcome.secure)), findsOneWidget);
    expect(find.text('Save and go home'), findsOneWidget);
    sem.dispose();
  });
}
