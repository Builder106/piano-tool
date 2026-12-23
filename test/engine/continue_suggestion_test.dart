import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/data/progress_repository.dart';
import 'package:piano_tool/engine/continue_suggestion.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

StageModel _stage({
  required String id,
  required String title,
  required int order,
  int tempo = 80,
  int totalMeasures = 4,
  List<String> prerequisites = const [],
  bool twoHands = false,
}) {
  final measures = <LevelMeasure>[
    for (var m = 0; m < totalMeasures; m++)
      LevelMeasure(
        index: m,
        startBeat: m * 4.0,
        beatsPerMeasure: 4,
        notes: [
          LevelNote(
            midiNote: 60 + m,
            startBeat: m * 4.0,
            durationBeats: 1,
            measureIndex: m,
            beatIndex: 0,
            voiceIndex: 0,
          ),
          if (twoHands)
            LevelNote(
              midiNote: 48 + m,
              startBeat: m * 4.0,
              durationBeats: 1,
              measureIndex: m,
              beatIndex: 0,
              voiceIndex: 1,
            ),
        ],
      ),
  ];

  return StageModel(
    id: id,
    title: title,
    description: 'Test stage $title',
    difficulty: Difficulty.beginner,
    order: order,
    prerequisites: prerequisites,
    level: LevelModel(
      id: 'level_$id',
      title: title,
      description: 'Test level',
      tempo: tempo,
      beatsPerMeasure: 4,
      totalMeasures: totalMeasures,
      measures: measures,
    ),
  );
}

AttemptRecord _attempt({
  required String stageId,
  required double accuracy,
  required int tempo,
  int? targetTempo = 80,
  double speed = 1.0,
  int? startMeasure,
  int? endMeasure,
  PracticeMode mode = PracticeMode.timed,
  HandSelection hand = HandSelection.both,
  bool isAssisted = false,
  List<int> missedMeasureIndices = const [],
  List<int> wrongPitchMeasureIndices = const [],
  int minuteOffset = 0,
}) {
  final passed = accuracy >= 0.9;
  final full = startMeasure == null || endMeasure == null;
  return AttemptRecord(
    exercise: stageId,
    startMeasure: startMeasure,
    endMeasure: endMeasure,
    hand: hand,
    mode: mode,
    tempo: tempo,
    targetTempo: targetTempo,
    speed: speed,
    isAssisted: isAssisted,
    missedMeasureIndices: missedMeasureIndices,
    wrongPitchMeasureIndices: wrongPitchMeasureIndices,
    date: DateTime.utc(2026, 12, 1, 10, minuteOffset),
    result: AttemptResult(
      accuracy: accuracy,
      score: (accuracy * 1000).round(),
      totalNotes: 16,
      hitNotes: (accuracy * 16).round(),
      missedNotes: ((1 - accuracy) * 16).round(),
      passed: passed,
      completed: full && passed,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ContinueSuggestionEvaluator', () {
    final stage1 = _stage(id: 'stage_1', title: 'C Major Scale', order: 1);
    final stage2 = _stage(
      id: 'stage_2',
      title: 'Ode to Joy',
      order: 2,
      tempo: 100,
      prerequisites: ['stage_1'],
    );
    final stage3 = _stage(
      id: 'stage_3',
      title: 'Two-Hand Study',
      order: 3,
      tempo: 96,
      prerequisites: ['stage_2'],
      twoHands: true,
    );

    test('suggests first playthrough when no attempts exist', () {
      final s = ContinueSuggestionEvaluator.evaluate(stage: stage1);

      expect(s.stageId, 'stage_1');
      expect(s.kind, ContinueActivityKind.firstRun);
      expect(s.measureRange, isNull);
      expect(s.isPhraseDrill, isFalse);
      expect(s.targetTempo, 80);
      expect(s.targetSpeed, closeTo(1.0, 1e-9));
      expect(s.isTargetTempoGoal, isTrue);
      expect(s.goalPasses, 1);
      expect(s.goalAccuracy, closeTo(0.9, 1e-9));
      expect(
        s.sessionGoal,
        'Play the full piece once at 80 BPM with at least 90% accuracy.',
      );
    });

    test(
      'suggests target tempo confirmation for legacy completed stage without history',
      () {
        final s = ContinueSuggestionEvaluator.evaluate(
          stage: stage1,
          progress: const StageProgress(
            stageId: 'stage_1',
            bestAccuracy: 0.94,
            completed: true,
            targetTempoReady: false,
            history: [],
          ),
        );

        expect(s.kind, ContinueActivityKind.fullRunAtTempo);
        expect(s.targetTempo, 80);
        expect(s.isTargetTempoGoal, isTrue);
        expect(s.sessionGoal, contains('80 BPM'));
        expect(s.sessionGoal, contains('90%'));
      },
    );

    test(
      'targets contiguous failed phrase from latest attempt and steps tempo down when no slower pass exists',
      () {
        final s = ContinueSuggestionEvaluator.evaluate(
          stage: stage1,
          progress: StageProgress(
            stageId: 'stage_1',
            attempts: 1,
            history: [
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.65,
                tempo: 80,
                speed: 1.0,
                missedMeasureIndices: [1, 2],
              ),
            ],
          ),
        );

        expect(s.kind, ContinueActivityKind.practicePhrase);
        expect(s.measureRange, (1, 2));
        expect(s.isPhraseDrill, isTrue);
        expect(s.targetTempo, 60);
        expect(s.targetSpeed, closeTo(0.75, 1e-9));
        expect(s.goalPasses, 2);
        expect(s.goalAccuracy, closeTo(0.9, 1e-9));
        expect(s.reason, 'Bars 2–3 had missed notes in your last attempt.');
        expect(
          s.sessionGoal,
          'Play bars 2–3 twice at 60 BPM with at least 90% accuracy.',
        );
      },
    );

    test(
      'reuses highest successful slower tempo for phrase drill after failing target tempo',
      () {
        final s = ContinueSuggestionEvaluator.evaluate(
          stage: stage1,
          progress: StageProgress(
            stageId: 'stage_1',
            attempts: 2,
            history: [
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.94,
                tempo: 60,
                speed: 0.75,
                isAssisted: true,
                minuteOffset: 0,
              ),
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.72,
                tempo: 80,
                speed: 1.0,
                wrongPitchMeasureIndices: [2],
                minuteOffset: 5,
              ),
            ],
          ),
        );

        expect(s.kind, ContinueActivityKind.practicePhrase);
        expect(s.measureRange, (2, 2));
        expect(s.targetTempo, 60);
        expect(s.reason, 'Bar 3 had unexpected pitches in your last attempt.');
        expect(
          s.sessionGoal,
          'Play bar 3 twice at 60 BPM with at least 90% accuracy.',
        );
      },
    );

    test('steps down further when failing at an already slow tempo', () {
      final s = ContinueSuggestionEvaluator.evaluate(
        stage: stage1,
        progress: StageProgress(
          stageId: 'stage_1',
          attempts: 2,
          history: [
            _attempt(
              stageId: 'stage_1',
              accuracy: 0.92,
              tempo: 60,
              speed: 0.75,
              isAssisted: true,
              minuteOffset: 0,
            ),
            _attempt(
              stageId: 'stage_1',
              accuracy: 0.60,
              tempo: 60,
              speed: 0.75,
              startMeasure: 1,
              endMeasure: 1,
              missedMeasureIndices: [1],
              wrongPitchMeasureIndices: [1],
              minuteOffset: 4,
            ),
          ],
        ),
      );

      expect(s.kind, ContinueActivityKind.practicePhrase);
      expect(s.measureRange, (1, 1));
      expect(s.targetTempo, 40);
      expect(s.targetSpeed, closeTo(0.5, 1e-9));
      expect(
        s.reason,
        'Bar 2 had missed notes and unexpected pitches in your last attempt.',
      );
    });

    test(
      'detects recurring bar errors across the last 3 attempts even if latest passed',
      () {
        final s = ContinueSuggestionEvaluator.evaluate(
          stage: stage1,
          progress: StageProgress(
            stageId: 'stage_1',
            attempts: 3,
            targetTempoReady: true,
            history: [
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.7,
                tempo: 80,
                missedMeasureIndices: [2],
                minuteOffset: 0,
              ),
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.75,
                tempo: 80,
                wrongPitchMeasureIndices: [2],
                minuteOffset: 3,
              ),
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.92,
                tempo: 60,
                speed: 0.75,
                isAssisted: true,
                minuteOffset: 6,
              ),
            ],
          ),
        );

        expect(s.kind, ContinueActivityKind.practicePhrase);
        expect(s.measureRange, (2, 2));
        expect(s.targetTempo, 60);
        expect(
          s.reason,
          'Bar 3 had missed notes and unexpected pitches across your last 3 attempts.',
        );
      },
    );

    test(
      'slows down full piece when latest attempt failed with no measure error data',
      () {
        final s = ContinueSuggestionEvaluator.evaluate(
          stage: stage1,
          progress: StageProgress(
            stageId: 'stage_1',
            attempts: 1,
            history: [
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.68,
                tempo: 80,
                speed: 1.0,
              ),
            ],
          ),
        );

        expect(s.kind, ContinueActivityKind.buildTempo);
        expect(s.measureRange, isNull);
        expect(s.targetTempo, 60);
        expect(s.targetSpeed, closeTo(0.75, 1e-9));
        expect(
          s.sessionGoal,
          'Play the full piece once at 60 BPM with at least 90% accuracy.',
        );
      },
    );

    test('steps tempo up from successful slow full run toward target tempo', () {
      final s40 = ContinueSuggestionEvaluator.evaluate(
        stage: stage1,
        progress: StageProgress(
          stageId: 'stage_1',
          attempts: 1,
          completed: true,
          targetTempoReady: false,
          history: [
            _attempt(
              stageId: 'stage_1',
              accuracy: 0.95,
              tempo: 40,
              speed: 0.5,
              isAssisted: true,
            ),
          ],
        ),
      );
      expect(s40.kind, ContinueActivityKind.buildTempo);
      expect(s40.targetTempo, 60);
      expect(s40.targetSpeed, closeTo(0.75, 1e-9));
      expect(s40.isTargetTempoGoal, isFalse);
      expect(s40.reason, 'You cleared this piece at 40 BPM.');

      final s60 = ContinueSuggestionEvaluator.evaluate(
        stage: stage1,
        progress: StageProgress(
          stageId: 'stage_1',
          attempts: 2,
          completed: true,
          targetTempoReady: false,
          history: [
            _attempt(
              stageId: 'stage_1',
              accuracy: 0.95,
              tempo: 60,
              speed: 0.75,
              isAssisted: true,
            ),
            _attempt(
              stageId: 'stage_1',
              accuracy: 1.0,
              tempo: 80,
              speed: 1.0,
              startMeasure: 1,
              endMeasure: 1,
              isAssisted: true,
              minuteOffset: 5,
            ),
          ],
        ),
      );
      // Phrase pass at 80 BPM must not skip stepping up the full piece from 60 BPM.
      expect(s60.kind, ContinueActivityKind.buildTempo);
      expect(s60.targetTempo, 80);
      expect(s60.targetSpeed, closeTo(1.0, 1e-9));
      expect(s60.isTargetTempoGoal, isTrue);
    });

    test(
      'suggests next unlocked piece once target tempo readiness is earned',
      () {
        final s = ContinueSuggestionEvaluator.evaluate(
          stage: stage1,
          progress: StageProgress(
            stageId: 'stage_1',
            attempts: 1,
            completed: true,
            targetTempoReady: true,
            history: [
              _attempt(
                stageId: 'stage_1',
                accuracy: 0.96,
                tempo: 80,
                speed: 1.0,
              ),
            ],
          ),
          allStages: [stage1, stage2, stage3],
          allProgress: {
            'stage_1': const StageProgress(
              stageId: 'stage_1',
              completed: true,
              targetTempoReady: true,
            ),
          },
        );

        expect(s.kind, ContinueActivityKind.nextPiece);
        expect(s.stageId, 'stage_2');
        expect(s.title, 'Move on to Ode to Joy');
        expect(s.targetTempo, 100);
        expect(s.isTargetTempoGoal, isTrue);
        expect(
          s.sessionGoal,
          'Play Ode to Joy once at 100 BPM with at least 90% accuracy.',
        );
      },
    );

    test('suggests 95% polish run when final stage is target-tempo ready', () {
      final s = ContinueSuggestionEvaluator.evaluate(
        stage: stage2,
        progress: StageProgress(
          stageId: 'stage_2',
          completed: true,
          targetTempoReady: true,
          history: [
            _attempt(
              stageId: 'stage_2',
              accuracy: 0.94,
              tempo: 100,
              targetTempo: 100,
            ),
          ],
        ),
        allStages: [stage1, stage2],
      );

      expect(s.kind, ContinueActivityKind.fullRunAtTempo);
      expect(s.stageId, 'stage_2');
      expect(s.goalAccuracy, closeTo(0.95, 1e-9));
      expect(
        s.sessionGoal,
        'Play Ode to Joy once at 100 BPM with at least 95% accuracy.',
      );
    });

    test('preserves hand selection only when supported by the stage', () {
      final supported = ContinueSuggestionEvaluator.evaluate(
        stage: stage3,
        progress: StageProgress(
          stageId: 'stage_3',
          history: [
            _attempt(
              stageId: 'stage_3',
              accuracy: 0.7,
              tempo: 96,
              targetTempo: 96,
              hand: HandSelection.left,
              missedMeasureIndices: [0],
            ),
          ],
        ),
      );
      expect(supported.hand, HandSelection.left);

      final unsupported = ContinueSuggestionEvaluator.evaluate(
        stage: stage1,
        progress: StageProgress(
          stageId: 'stage_1',
          history: [
            _attempt(
              stageId: 'stage_1',
              accuracy: 0.7,
              tempo: 80,
              hand: HandSelection.left,
              missedMeasureIndices: [0],
            ),
          ],
        ),
      );
      expect(unsupported.hand, HandSelection.both);
    });
  });

  group('continueSuggestionProvider', () {
    test(
      'returns null for unknown stage and derives suggestion from progress',
      () async {
        final repo = ProgressRepository();
        await repo.record(
          stageId: 'stage_1',
          accuracy: 0.65,
          score: 200,
          tempo: 80,
          targetTempo: 80,
          missedMeasureIndices: [1, 2],
        );

        final container = ProviderContainer(
          overrides: [
            levelRepositoryProvider.overrideWith(
              (ref) => SynchronousFuture(LevelRepository()),
            ),
            progressRepositoryProvider.overrideWithValue(repo),
          ],
        );
        addTearDown(container.dispose);

        expect(
          await container.read(continueSuggestionProvider('missing').future),
          isNull,
        );

        final suggestion = await container.read(
          continueSuggestionProvider('stage_1').future,
        );
        expect(suggestion, isNotNull);
        expect(suggestion!.kind, ContinueActivityKind.practicePhrase);
        expect(suggestion.measureRange, (1, 2));
        expect(suggestion.sessionGoal, contains('twice'));
      },
    );
  });
}
