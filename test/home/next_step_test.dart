import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/data/progress_repository.dart';
import 'package:piano_tool/engine/continue_suggestion.dart';
import 'package:piano_tool/home/home_screen.dart';
import 'package:piano_tool/home/next_step.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/stage_controller.dart';

void main() {
  final stages = LevelRepository().getAllStages();
  final now = DateTime(2026, 3, 10, 12);

  AttemptRecord run(
    String id, {
    required bool passed,
    double speed = 1,
    List<int> missed = const [],
    DateTime? date,
  }) => AttemptRecord(
    exercise: id,
    tempo: 60,
    speed: speed,
    result: AttemptResult(
      accuracy: passed ? 1 : 0.5,
      score: 0,
      totalNotes: 16,
      passed: passed,
      completed: passed,
    ),
    date: date ?? now,
    missedMeasureIndices: missed,
  );

  NextStep step(String id, StageProgress progress) => NextStep.of(
    ContinueSuggestionEvaluator.evaluate(
      stage: stages.firstWhere((s) => s.id == id),
      progress: progress,
      allStages: stages,
      allProgress: {id: progress},
    ),
    progress,
    now,
    stages: stages,
  );

  test('a piece not tried yet just starts', () {
    final s = NextStep.of(null, null, now);
    expect(s.note, isNull);
    expect(s.label, 'Start');
  });

  test('bars that went wrong are practised first', () {
    final s = step(
      'stage_1',
      StageProgress(
        stageId: 'stage_1',
        attempts: 1,
        lastAttemptAt: now,
        history: [
          run('stage_1', passed: false, missed: [1, 1, 1]),
        ],
      ),
    );
    expect(s.plan.bars, isNotNull);
    expect(s.label, startsWith('Practise bar'));
    expect(s.note, contains('went wrong last time'));
    expect(s.other, 'Play it all');
  });

  test('a learned piece comes back when it is due', () {
    final s = step(
      'stage_beginner_middle_c',
      StageProgress(
        stageId: 'stage_beginner_middle_c',
        attempts: 1,
        completed: true,
        lastAttemptAt: DateTime(2026, 3, 1),
        history: [
          run(
            'stage_beginner_middle_c',
            passed: true,
            date: DateTime(2026, 3, 1),
          ),
        ],
      ),
    );
    expect(s.label, 'Play it once');
    expect(s.note, contains('9 days ago'));
  });

  test('no step speaks in percentages of tempo, beats or bpm', () {
    for (final stage in stages) {
      for (final passed in [true, false]) {
        for (final speed in [0.5, 0.75, 1.0]) {
          final s = step(
            stage.id,
            StageProgress(
              stageId: stage.id,
              attempts: 1,
              completed: passed,
              lastAttemptAt: now,
              history: [
                run(stage.id, passed: passed, speed: speed, missed: [0]),
              ],
            ),
          );
          expect('${s.note} ${s.label}', isNot(contains('BPM')));
          expect('${s.note} ${s.label}', isNot(contains('tempo')));
        }
      }
    }
  });

  group('Home', () {
    final learned = {
      for (final id in [
        'stage_beginner_middle_c',
        'stage_beginner_cde',
        'stage_beginner_rest',
        'stage_beginner_half_note',
      ])
        id: StageProgress(
          stageId: id,
          completed: true,
          attempts: 1,
          bestAccuracy: 1,
          lastAttemptAt: DateTime.now(),
        ),
    };

    Future<(ProviderContainer, List<(String, PracticePlan)>)> open(
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final opened = <(String, PracticePlan)>[];
      final container = ProviderContainer(
        overrides: [
          levelRepositoryProvider.overrideWith(
            (ref) async => LevelRepository(),
          ),
          stageProgressProvider.overrideWith((ref) async => learned),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: HomeScreen(
                onOpenPiece: (p, plan) => opened.add((p.stage.id, plan)),
                onListen: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      return (container, opened);
    }

    testWidgets('falls open at the piece up next', (tester) async {
      final (_, opened) = await open(tester);
      expect(find.text('Two-Bar Phrase'), findsNWidgets(2));
      await tester.tap(find.text('Start'));
      expect(opened.single.$1, 'stage_beginner_two_bar_phrase');
    });

    testWidgets('a warm-up remembers the way back', (tester) async {
      final (container, opened) = await open(tester);
      await tester.tap(find.text('Warm up with C, D and E'));
      expect(opened.single.$1, 'stage_beginner_cde');
      expect(
        container.read(activeDrillReturnProvider)?.pieceStageId,
        'stage_beginner_two_bar_phrase',
      );
    });

    testWidgets('names the parts of the book and the ear practice', (
      tester,
    ) async {
      await open(tester);
      expect(find.text('First steps'), findsOne);
      expect(find.text('First pieces'), findsOne);
      expect(find.text('Ear practice'), findsOne);
    });
  });
}
