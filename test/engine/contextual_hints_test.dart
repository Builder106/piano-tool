import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/engine/contextual_hints.dart';
import 'package:piano_tool/engine/stage_engine.dart';
import 'package:piano_tool/models/level_models.dart';

void main() {
  group('ContextualHintsEvaluator', () {
    test('isValidFinger accepts only 1..5', () {
      for (var f = 1; f <= 5; f++) {
        expect(ContextualHintsEvaluator.isValidFinger(f), isTrue);
      }
      expect(ContextualHintsEvaluator.isValidFinger(null), isFalse);
      expect(ContextualHintsEvaluator.isValidFinger(0), isFalse);
      expect(ContextualHintsEvaluator.isValidFinger(-1), isFalse);
      expect(ContextualHintsEvaluator.isValidFinger(6), isFalse);
    });

    test('surfaces authored fingering, hand position, and explanation', () {
      final repo = LevelRepository();
      final stage = repo.getStage('stage_1')!;

      final hints = ContextualHintsEvaluator.evaluateStage(
        stage: stage,
        hintsVisible: true,
      );

      expect(hints.isVisible, isTrue);
      expect(hints.isImported, isFalse);
      expect(hints.hasAuthoredFingering, isTrue);
      expect(hints.hasHandPositionGuidance, isTrue);
      expect(hints.hasExplanation, isTrue);
      expect(hints.hasAnyAuthoredHint, isTrue);
      expect(hints.hasVisibleHints, isTrue);
      expect(hints.handPosition, isNotNull);
      expect(hints.explanation, isNotNull);

      // Standard right-hand C major scale ascending/descending fingering
      expect(
        [for (var i = 0; i < 16; i++) hints.fingerForNote(i)],
        [1, 2, 3, 1, 2, 3, 4, 5, 5, 4, 3, 2, 1, 3, 2, 1],
      );
    });

    test(
      'hiding hints suppresses visible content while keeping availability flags',
      () {
        final repo = LevelRepository();
        final stage = repo.getStage('stage_2')!;

        final hidden = ContextualHintsEvaluator.evaluateStage(
          stage: stage,
          hintsVisible: false,
        );

        expect(hidden.isVisible, isFalse);
        expect(hidden.hasAuthoredFingering, isTrue);
        expect(hidden.hasHandPositionGuidance, isTrue);
        expect(hidden.hasExplanation, isTrue);
        expect(hidden.hasAnyAuthoredHint, isTrue);
        expect(hidden.hasVisibleHints, isFalse);
        expect(hidden.handPosition, isNull);
        expect(hidden.explanation, isNull);
        expect(hidden.noteFingers, isEmpty);
        expect(hidden.fingerForNote(0), isNull);
      },
    );

    test('never assigns finger numbers to rests or invalid values', () {
      const notes = [
        LevelNote(
          midiNote: 60,
          startBeat: 0,
          durationBeats: 1,
          measureIndex: 0,
          beatIndex: 0,
          finger: 1,
        ),
        LevelNote(
          midiNote: 0,
          startBeat: 1,
          durationBeats: 1,
          measureIndex: 0,
          beatIndex: 1,
          isRest: true,
          finger: 2,
        ),
        LevelNote(
          midiNote: 62,
          startBeat: 2,
          durationBeats: 1,
          measureIndex: 0,
          beatIndex: 2,
          finger: 0,
        ),
        LevelNote(
          midiNote: 64,
          startBeat: 3,
          durationBeats: 1,
          measureIndex: 0,
          beatIndex: 3,
          finger: 6,
        ),
      ];

      final hints = ContextualHintsEvaluator.evaluate(
        notes: notes,
        hintsVisible: true,
      );

      expect(hints.noteFingers, {0: 1});
      expect(hints.fingerForNote(1), isNull);
      expect(hints.fingerForNote(2), isNull);
      expect(hints.fingerForNote(3), isNull);
    });

    test('filters authored fingerings by active hand selection', () {
      const notes = [
        LevelNote(
          midiNote: 60,
          startBeat: 0,
          durationBeats: 1,
          measureIndex: 0,
          beatIndex: 0,
          voiceIndex: 0,
          finger: 1,
        ),
        LevelNote(
          midiNote: 48,
          startBeat: 0,
          durationBeats: 1,
          measureIndex: 0,
          beatIndex: 0,
          voiceIndex: 1,
          finger: 5,
        ),
      ];

      final rightOnly = ContextualHintsEvaluator.evaluate(
        notes: notes,
        hintsVisible: true,
        handSelection: HandSelection.right,
      );
      expect(rightOnly.noteFingers, {0: 1});

      final leftOnly = ContextualHintsEvaluator.evaluate(
        notes: notes,
        hintsVisible: true,
        handSelection: HandSelection.left,
      );
      expect(leftOnly.noteFingers, {1: 5});

      final both = ContextualHintsEvaluator.evaluate(
        notes: notes,
        hintsVisible: true,
        handSelection: HandSelection.both,
      );
      expect(both.noteFingers, {0: 1, 1: 5});
    });

    test('never infers or surfaces fingering for imported pieces', () {
      final repo = LevelRepository();
      final scaleLevel = repo.getStage('stage_1')!.level;
      final importedLevel = scaleLevel.copyWith(
        id: 'imported_c_major',
        title: 'Imported C Major',
      );
      repo.addImportedLevel(importedLevel);
      final importedStage = repo.getStage('imported_imported_c_major')!;

      final hints = ContextualHintsEvaluator.evaluateStage(
        stage: importedStage,
        hintsVisible: true,
      );

      expect(hints.isImported, isTrue);
      expect(hints.hasAuthoredFingering, isFalse);
      expect(hints.hasHandPositionGuidance, isFalse);
      expect(hints.hasExplanation, isFalse);
      expect(hints.hasAnyAuthoredHint, isFalse);
      expect(hints.hasVisibleHints, isFalse);
      expect(hints.noteFingers, isEmpty);
      expect(hints.handPosition, isNull);
      expect(hints.explanation, isNull);

      // Even unauthored imported pitches matching C major stay empty.
      final pitchOnlyLevel = LevelModel(
        id: 'pitch_only',
        title: 'Imported Melody',
        description: 'No authored fingers',
        tempo: 90,
        beatsPerMeasure: 4,
        totalMeasures: 1,
        measures: [
          const LevelMeasure(
            index: 0,
            startBeat: 0,
            beatsPerMeasure: 4,
            notes: [
              LevelNote(
                midiNote: 60,
                startBeat: 0,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 0,
              ),
              LevelNote(
                midiNote: 62,
                startBeat: 1,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 1,
              ),
              LevelNote(
                midiNote: 64,
                startBeat: 2,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 2,
              ),
              LevelNote(
                midiNote: 65,
                startBeat: 3,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 3,
              ),
            ],
          ),
        ],
      );
      repo.addImportedLevel(pitchOnlyLevel);
      final pitchOnlyHints = ContextualHintsEvaluator.evaluateStage(
        stage: repo.getStage('imported_pitch_only')!,
        hintsVisible: true,
      );
      expect(pitchOnlyHints.isImported, isTrue);
      expect(pitchOnlyHints.hasAuthoredFingering, isFalse);
      expect(pitchOnlyHints.noteFingers, isEmpty);
    });

    test('normalizes whitespace-only guidance fields to null', () {
      final hints = ContextualHintsEvaluator.evaluate(
        notes: const [],
        stageHint: const StageHint(handPosition: '   ', explanation: '\n\t'),
        hintsVisible: true,
      );

      expect(hints.hasHandPositionGuidance, isFalse);
      expect(hints.hasExplanation, isFalse);
      expect(hints.handPosition, isNull);
      expect(hints.explanation, isNull);
      expect(hints.hasAnyAuthoredHint, isFalse);
    });
  });

  group('Built-in authored hints and fingering', () {
    test(
      'beginner stages, scale, and Ode to Joy have valid authored fingers and guidance',
      () {
        final repo = LevelRepository();
        const fingeredStageIds = [
          'stage_beginner_middle_c',
          'stage_beginner_cde',
          'stage_beginner_rest',
          'stage_beginner_half_note',
          'stage_beginner_two_bar_phrase',
          'stage_1',
          'stage_2',
        ];

        for (final id in fingeredStageIds) {
          final stage = repo.getStage(id)!;
          expect(stage.hint?.handPosition, isNotNull, reason: id);
          expect(stage.hint?.explanation, isNotNull, reason: id);

          final notes = [for (final m in stage.level.measures) ...m.notes];
          for (final note in notes) {
            if (note.isRest) {
              expect(note.finger, isNull, reason: '$id rest note');
            } else {
              expect(
                ContextualHintsEvaluator.isValidFinger(note.finger),
                isTrue,
                reason: '$id midi ${note.midiNote}',
              );
            }
          }
        }
      },
    );

    test('stage_3 keeps fingering optional while authoring guidance', () {
      final stage = LevelRepository().getStage('stage_3')!;
      final hints = ContextualHintsEvaluator.evaluateStage(
        stage: stage,
        hintsVisible: true,
      );

      expect(hints.hasAuthoredFingering, isFalse);
      expect(hints.noteFingers, isEmpty);
      expect(hints.hasHandPositionGuidance, isTrue);
      expect(hints.hasExplanation, isTrue);
    });

    test(
      'JSON round-trip preserves finger and hint and tolerates legacy JSON',
      () {
        final stage = LevelRepository().getStage('stage_beginner_middle_c')!;
        final encoded =
            jsonDecode(jsonEncode(stage.toJson())) as Map<String, dynamic>;
        final decoded = StageModel.fromJson(encoded);

        expect(decoded.hint, stage.hint);
        expect(decoded.level.measures.first.notes.first.finger, 1);

        final legacyStageJson = Map<String, dynamic>.from(encoded)
          ..remove('hint');
        final legacyDecoded = StageModel.fromJson(legacyStageJson);
        expect(legacyDecoded.hint, isNull);

        final noteJson = Map<String, dynamic>.from(
          stage.level.measures.first.notes.first.toJson(),
        )..remove('finger');
        expect(LevelNote.fromJson(noteJson).finger, isNull);
      },
    );
  });

  group('WaitingHint targetFingers', () {
    test('carries authored finger numbers without altering pitch hintText', () {
      final level = LevelRepository().getStage('stage_beginner_cde')!.level;
      final engine = StageEngine(
        level: level,
        practiceMode: PracticeMode.waiting,
      );
      addTearDown(engine.dispose);

      engine.start();
      final hint = engine.state.waitingHint;
      expect(hint, isNotNull);
      expect(hint!.targetMidiNotes, [60]);
      expect(hint.targetFingers, [1]);
      expect(hint.hintText, 'Play C4 (Middle C)');
    });
  });
}
