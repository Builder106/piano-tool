import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/notation.dart';

void main() {
  test('getStage finds an imported stage, matching getAllStages', () {
    final repository = LevelRepository();
    const level = LevelModel(
      id: 'imported_1',
      title: 'My Song',
      description: 'Imported from audio',
      tempo: 100,
      beatsPerMeasure: 4,
      totalMeasures: 2,
      measures: [],
    );
    repository.addImportedLevel(level);

    final stage = repository.getStage('imported_imported_1');
    expect(stage, isNotNull);
    expect(stage!.level.id, 'imported_1');
  });

  test('supports bass clef and grand staff level models', () {
    final repository = LevelRepository();
    const bassLevel = LevelModel(
      id: 'bass_1',
      title: 'Bass Journey',
      description: 'Bass clef level',
      tempo: 90,
      beatsPerMeasure: 3,
      beatUnit: 4,
      clef: LevelClef.bass,
      totalMeasures: 2,
      measures: [],
    );
    repository.addImportedLevel(bassLevel);
    expect(repository.getStage('imported_bass_1')?.level.clef, LevelClef.bass);
    expect(repository.getStage('imported_bass_1')?.level.beatsPerMeasure, 3);
    expect(repository.getStage('imported_bass_1')?.level.beatUnit, 4);

    const grandLevel = LevelModel(
      id: 'grand_1',
      title: 'Grand Etude',
      description: 'Grand staff level',
      tempo: 100,
      beatsPerMeasure: 6,
      beatUnit: 8,
      clef: LevelClef.grand,
      totalMeasures: 2,
      measures: [],
    );
    repository.addImportedLevel(grandLevel);
    expect(
      repository.getStage('imported_grand_1')?.level.clef,
      LevelClef.grand,
    );
    expect(repository.getStage('imported_grand_1')?.level.beatsPerMeasure, 6);
    expect(repository.getStage('imported_grand_1')?.level.beatUnit, 8);
  });

  test('getStage returns null for an unknown id', () {
    expect(LevelRepository().getStage('does_not_exist'), isNull);
  });

  test('ships eight built-in stages, in order', () {
    final stages = LevelRepository().getAllStages();
    expect(stages.map((s) => s.id).toList(), [
      'stage_beginner_middle_c',
      'stage_beginner_cde',
      'stage_beginner_rest',
      'stage_beginner_half_note',
      'stage_beginner_two_bar_phrase',
      'stage_1',
      'stage_2',
      'stage_3',
    ]);
    expect(stages.map((s) => s.order).toList(), [1, 2, 3, 4, 5, 6, 7, 8]);
  });

  test('every stage has a level with measures and notes', () {
    for (final stage in LevelRepository().getAllStages()) {
      expect(stage.level.measures, isNotEmpty, reason: stage.id);
      expect(
        stage.level.measures.expand((m) => m.notes),
        isNotEmpty,
        reason: stage.id,
      );
    }
  });

  test('note beats are ordered within each level', () {
    for (final stage in LevelRepository().getAllStages()) {
      final beats = stage.level.measures
          .expand((m) => m.notes)
          .map((n) => n.startBeat)
          .toList();
      final sorted = [...beats]..sort();
      expect(beats, sorted, reason: stage.id);
    }
  });

  // The hosted web app is built without INGESTION_API_TOKEN, so the real
  // ingestion provider fails. The catalog must still load the built-in stages
  // instead of hanging the first screen on a spinner.
  test('loads built-in stages when ingestion is not configured', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final repository = await container
        .read(levelRepositoryProvider.future)
        .timeout(const Duration(seconds: 5));

    expect(repository.getStage('stage_1'), isNotNull);
  });

  group('polyphony detection and MIDI requirement', () {
    test('built-in levels are monophonic', () {
      for (final stage in LevelRepository().getAllStages()) {
        expect(
          stage.level.isPolyphonic,
          isFalse,
          reason: '${stage.id} should be monophonic',
        );
        expect(stage.effectiveRequiresMidi, isFalse);
        expect(stage.inputRequirementLabel, isNull);
      }
    });

    test('detects simultaneous notes starting on the same beat', () {
      const chordLevel = LevelModel(
        id: 'chord',
        title: 'Chord',
        description: '',
        tempo: 120,
        beatsPerMeasure: 4,
        totalMeasures: 1,
        measures: [
          LevelMeasure(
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
                midiNote: 64,
                startBeat: 0,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 0,
              ),
            ],
          ),
        ],
      );

      expect(chordLevel.isPolyphonic, isTrue);

      const stage = StageModel(
        id: 'stage_chord',
        title: 'Chord Stage',
        description: '',
        difficulty: Difficulty.beginner,
        level: chordLevel,
      );

      expect(stage.effectiveRequiresMidi, isTrue);
      expect(stage.inputRequirementLabel, 'Digital piano (MIDI) required');
    });

    test('detects overlapping note durations', () {
      const overlappingLevel = LevelModel(
        id: 'overlap',
        title: 'Overlap',
        description: '',
        tempo: 120,
        beatsPerMeasure: 4,
        totalMeasures: 1,
        measures: [
          LevelMeasure(
            index: 0,
            startBeat: 0,
            beatsPerMeasure: 4,
            notes: [
              LevelNote(
                midiNote: 60,
                startBeat: 0,
                durationBeats: 2, // half note (beats 0..2)
                measureIndex: 0,
                beatIndex: 0,
              ),
              LevelNote(
                midiNote: 64,
                startBeat: 1, // enters while C4 still rings
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 1,
              ),
            ],
          ),
        ],
      );

      expect(overlappingLevel.isPolyphonic, isTrue);
    });

    test('ignores rest entries when evaluating polyphony', () {
      const levelWithRests = LevelModel(
        id: 'rests',
        title: 'Rests',
        description: '',
        tempo: 120,
        beatsPerMeasure: 4,
        totalMeasures: 1,
        measures: [
          LevelMeasure(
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
                midiNote: 0,
                startBeat: 0,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 0,
                isRest: true,
              ),
              LevelNote(
                midiNote: 64,
                startBeat: 1,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 1,
              ),
            ],
          ),
        ],
      );

      expect(levelWithRests.isPolyphonic, isFalse);
    });

    test('explicit requiresMidi flags stage even for monophonic levels', () {
      const monoLevel = LevelModel(
        id: 'mono',
        title: 'Mono',
        description: '',
        tempo: 120,
        beatsPerMeasure: 4,
        totalMeasures: 1,
        measures: [
          LevelMeasure(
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
            ],
          ),
        ],
      );

      const stage = StageModel(
        id: 'stage_midi_required',
        title: 'MIDI Required Stage',
        description: '',
        difficulty: Difficulty.beginner,
        level: monoLevel,
        requiresMidi: true,
      );

      expect(stage.effectiveRequiresMidi, isTrue);
      expect(stage.inputRequirementLabel, 'Digital piano (MIDI) required');
    });

    test('addImportedLevel sets requiresMidi on polyphonic levels', () {
      final repository = LevelRepository();
      const chordLevel = LevelModel(
        id: 'imported_chord',
        title: 'Imported Chord',
        description: '',
        tempo: 120,
        beatsPerMeasure: 4,
        totalMeasures: 1,
        measures: [
          LevelMeasure(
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
                midiNote: 64,
                startBeat: 0,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 0,
              ),
            ],
          ),
        ],
      );

      repository.addImportedLevel(chordLevel);
      final stage = repository.getStage('imported_imported_chord');
      expect(stage, isNotNull);
      expect(stage!.requiresMidi, isTrue);
      expect(stage.effectiveRequiresMidi, isTrue);
      expect(stage.inputRequirementLabel, 'Digital piano (MIDI) required');
    });
  });

  group('beginner method book', () {
    const beginnerIds = [
      'stage_beginner_middle_c',
      'stage_beginner_cde',
      'stage_beginner_rest',
      'stage_beginner_half_note',
      'stage_beginner_two_bar_phrase',
    ];

    test(
      'precedes existing scale and melody with sequential prerequisites',
      () {
        final repo = LevelRepository();
        final middleC = repo.getStage('stage_beginner_middle_c')!;
        final cde = repo.getStage('stage_beginner_cde')!;
        final rest = repo.getStage('stage_beginner_rest')!;
        final halfNote = repo.getStage('stage_beginner_half_note')!;
        final phrase = repo.getStage('stage_beginner_two_bar_phrase')!;
        final scale = repo.getStage('stage_1')!;
        final melody = repo.getStage('stage_2')!;

        expect(middleC.prerequisites, isEmpty);
        expect(cde.prerequisites, ['stage_beginner_middle_c']);
        expect(rest.prerequisites, ['stage_beginner_cde']);
        expect(halfNote.prerequisites, ['stage_beginner_rest']);
        expect(phrase.prerequisites, ['stage_beginner_half_note']);
        expect(scale.prerequisites, ['stage_beginner_two_bar_phrase']);
        expect(melody.prerequisites, ['stage_1']);

        expect(phrase.order, lessThan(scale.order));
        expect(scale.order, lessThan(melody.order));
      },
    );

    test(
      'every beginner activity has objective, demonstration, and fallback',
      () {
        final repo = LevelRepository();
        for (final id in beginnerIds) {
          final stage = repo.getStage(id)!;
          expect(stage.objective, isNotNull, reason: id);
          expect(stage.objective!.trim(), isNotEmpty, reason: id);

          final demo = stage.demonstration;
          expect(demo, isNotNull, reason: id);
          expect(demo!.label.trim(), isNotEmpty, reason: id);
          expect(demo.speed, greaterThan(0), reason: id);
          expect(demo.startMeasure, greaterThanOrEqualTo(0), reason: id);
          expect(
            demo.endMeasure,
            inInclusiveRange(demo.startMeasure, stage.level.totalMeasures - 1),
            reason: id,
          );

          final fallback = stage.fallback;
          expect(fallback, isNotNull, reason: id);
          expect(fallback!.label.trim(), isNotEmpty, reason: id);
          expect(fallback.speed, inInclusiveRange(0.25, 1.0), reason: id);
          final fbRange = fallback.measureRange;
          if (fbRange != null) {
            expect(fbRange.$1, greaterThanOrEqualTo(0), reason: id);
            expect(
              fbRange.$2,
              inInclusiveRange(fbRange.$1, stage.level.totalMeasures - 1),
              reason: id,
            );
          }
        }
      },
    );

    test(
      'teaches middle C, C-D-E, a rest, a half note, and a two-bar phrase',
      () {
        final repo = LevelRepository();

        final middleC = repo.getStage('stage_beginner_middle_c')!.level;
        final middleCNotes = middleC.measures.expand((m) => m.notes).toList();
        expect(middleCNotes.map((n) => n.midiNote).toSet(), {60});
        expect(middleCNotes.every((n) => n.durationBeats == 1), isTrue);

        final cde = repo.getStage('stage_beginner_cde')!.level;
        final cdeNotes = cde.measures.expand((m) => m.notes).toList();
        expect(cdeNotes.map((n) => n.midiNote).toSet(), {60, 62, 64});

        final restLevel = repo.getStage('stage_beginner_rest')!.level;
        final restEntries = restLevel.measures
            .expand((m) => m.notes)
            .where((n) => n.isRest)
            .toList();
        expect(restEntries, isNotEmpty);
        final restPlayable = restLevel.measures
            .expand((m) => m.notes)
            .where((n) => !n.isRest)
            .toList();
        expect(
          engrave(restLevel, restPlayable).where((e) => e.isRest),
          isNotEmpty,
        );

        final halfNoteLevel = repo.getStage('stage_beginner_half_note')!.level;
        final halfNotes = halfNoteLevel.measures
            .expand((m) => m.notes)
            .toList();
        expect(halfNotes.every((n) => n.durationBeats == 2), isTrue);
        expect(
          engrave(halfNoteLevel, halfNotes)
              .where((e) => !e.isRest)
              .every((e) => e.written.value == NoteValue.half),
          isTrue,
        );

        final phrase = repo.getStage('stage_beginner_two_bar_phrase')!.level;
        final phraseNotes = phrase.measures.expand((m) => m.notes).toList();
        expect(phrase.totalMeasures, 2);
        expect(
          phraseNotes.where((n) => !n.isRest).map((n) => n.midiNote).toSet(),
          {60, 62, 64},
        );
        expect(phraseNotes.any((n) => n.isRest), isTrue);
        expect(
          phraseNotes.any((n) => !n.isRest && n.durationBeats == 2),
          isTrue,
        );
      },
    );

    test('all measure notes stay inside their measure boundaries', () {
      for (final stage in LevelRepository().getAllStages()) {
        for (final measure in stage.level.measures) {
          final measureEnd = measure.startBeat + measure.beatsPerMeasure;
          for (final note in measure.notes) {
            expect(
              note.measureIndex,
              measure.index,
              reason: '${stage.id} note measureIndex',
            );
            expect(
              note.startBeat,
              greaterThanOrEqualTo(measure.startBeat),
              reason: '${stage.id} note starts before measure',
            );
            expect(
              note.startBeat + note.durationBeats,
              lessThanOrEqualTo(measureEnd + 1e-6),
              reason: '${stage.id} note overflows measure',
            );
          }
        }
      }
    });

    test(
      'StageModel JSON round-trip preserves lesson metadata and tolerates legacy JSON',
      () {
        final original = LevelRepository().getStage(
          'stage_beginner_two_bar_phrase',
        )!;
        final encoded =
            jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>;
        final decoded = StageModel.fromJson(encoded);
        expect(decoded.objective, original.objective);
        expect(decoded.demonstration, original.demonstration);
        expect(decoded.fallback, original.fallback);

        final legacyJson = Map<String, dynamic>.from(encoded)
          ..remove('objective')
          ..remove('demonstration')
          ..remove('fallback');
        final legacyDecoded = StageModel.fromJson(legacyJson);
        expect(legacyDecoded.objective, isNull);
        expect(legacyDecoded.demonstration, isNull);
        expect(legacyDecoded.fallback, isNull);
      },
    );
  });

  group('piece-to-drill links', () {
    test(
      'every authored drill link references an existing valid built-in stage',
      () {
        final repo = LevelRepository();
        final stages = repo.getAllStages();
        for (final stage in stages) {
          for (final link in stage.drillLinks) {
            expect(link.drillStageId, isNot(stage.id), reason: stage.id);
            final target = repo.getStage(link.drillStageId);
            expect(
              target,
              isNotNull,
              reason: '${stage.id} -> ${link.drillStageId}',
            );
            expect(
              repo.isImportedLevel(target!.level.id),
              isFalse,
              reason: '${stage.id} -> ${link.drillStageId}',
            );
            expect(link.label.trim(), isNotEmpty, reason: stage.id);
            expect(link.reason.trim(), isNotEmpty, reason: stage.id);
            final range = link.measureRange;
            if (range != null) {
              expect(range.$1, greaterThanOrEqualTo(0), reason: stage.id);
              expect(
                range.$2,
                inInclusiveRange(range.$1, target.level.totalMeasures - 1),
                reason: '${stage.id} -> ${link.drillStageId}',
              );
            }
          }
        }
      },
    );

    test('imported stages start with no drill links', () {
      final repo = LevelRepository();
      repo.addImportedLevel(
        const LevelModel(
          id: 'my_import',
          title: 'My Import',
          description: '',
          tempo: 96,
          beatsPerMeasure: 4,
          totalMeasures: 2,
          measures: [],
        ),
      );
      final stage = repo.getStage('imported_my_import')!;
      expect(stage.drillLinks, isEmpty);
    });
  });
}
