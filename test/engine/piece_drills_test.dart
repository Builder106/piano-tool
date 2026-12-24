import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/engine/piece_drills.dart';
import 'package:piano_tool/models/level_models.dart';

void main() {
  StageModel makeImportedStage({
    required String id,
    List<DrillLink> drillLinks = const [],
  }) => StageModel(
    id: 'imported_$id',
    title: 'Imported $id',
    description: 'User import',
    difficulty: Difficulty.beginner,
    drillLinks: drillLinks,
    level: LevelModel(
      id: id,
      title: 'Imported $id',
      description: 'User import',
      tempo: 96,
      beatsPerMeasure: 4,
      totalMeasures: 2,
      measures: const [],
    ),
  );

  group('DrillLink JSON compatibility', () {
    test('round-trips DrillLink and tolerates legacy StageModel JSON', () {
      final original = LevelRepository().getStage('stage_1')!;
      final encoded =
          jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>;
      final decoded = StageModel.fromJson(encoded);

      expect(decoded.drillLinks, original.drillLinks);
      expect(decoded.drillLinks.first.measureRange, (0, 0));

      final legacyJson = Map<String, dynamic>.from(encoded)
        ..remove('drillLinks');
      final legacyDecoded = StageModel.fromJson(legacyJson);
      expect(legacyDecoded.drillLinks, isEmpty);
    });
  });

  group('PieceDrillsEvaluator.evaluate', () {
    test('resolves authored drills on repertoire and phrase stages', () {
      final repo = LevelRepository();
      final allStages = repo.getAllStages();
      final odeToJoy = repo.getStage('stage_2')!;

      final result = PieceDrillsEvaluator.evaluate(
        piece: odeToJoy,
        allStages: allStages,
        progress: {
          'stage_beginner_cde': const StageProgress(
            stageId: 'stage_beginner_cde',
            completed: true,
          ),
          'stage_beginner_middle_c': const StageProgress(
            stageId: 'stage_beginner_middle_c',
            completed: true,
          ),
          'stage_beginner_rest': const StageProgress(
            stageId: 'stage_beginner_rest',
            completed: true,
          ),
        },
        isImported: (stage) => repo.isImportedLevel(stage.level.id),
      );

      expect(result.isImported, isFalse);
      expect(result.hasDrills, isTrue);
      expect(result.drills.map((d) => d.drillStageId).toList(), [
        'stage_beginner_cde',
        'stage_beginner_half_note',
        'stage_1',
      ]);
      expect(result.drills[0].isCompleted, isTrue);
      expect(result.drills[1].isUnlocked, isTrue);
      expect(result.drills[1].isCompleted, isFalse);
      expect(result.drills[2].isUnlocked, isFalse);
      expect(result.drills[2].unmetPrerequisiteIds, [
        'stage_beginner_two_bar_phrase',
      ]);
      // Picks first unlocked incomplete drill.
      expect(result.primaryDrill?.drillStageId, 'stage_beginner_half_note');
    });

    test('primaryDrill falls back to first unlocked, then first drill', () {
      final repo = LevelRepository();
      final allStages = repo.getAllStages();
      final phrase = repo.getStage('stage_beginner_two_bar_phrase')!;

      final allLocked = PieceDrillsEvaluator.evaluate(
        piece: phrase,
        allStages: allStages,
        isImported: (s) => repo.isImportedLevel(s.level.id),
      );
      expect(allLocked.primaryDrill?.drillStageId, 'stage_beginner_cde');

      final allCompleted = PieceDrillsEvaluator.evaluate(
        piece: phrase,
        allStages: allStages,
        progress: {
          for (final id in [
            'stage_beginner_middle_c',
            'stage_beginner_cde',
            'stage_beginner_rest',
            'stage_beginner_half_note',
          ])
            id: StageProgress(stageId: id, completed: true),
        },
        isImported: (s) => repo.isImportedLevel(s.level.id),
      );
      expect(allCompleted.primaryDrill?.drillStageId, 'stage_beginner_cde');
      expect(allCompleted.primaryDrill?.isCompleted, isTrue);
    });

    test('keeps imported pieces strictly free of drills', () {
      final repo = LevelRepository();
      final imported = makeImportedStage(
        id: 'user_song_1',
        drillLinks: const [
          DrillLink(
            drillStageId: 'stage_beginner_cde',
            label: 'Should not attach',
            reason: 'Imported pieces remain distinct.',
          ),
        ],
      );

      final result = PieceDrillsEvaluator.evaluate(
        piece: imported,
        allStages: [...repo.getAllStages(), imported],
        isImported: (stage) => stage.id.startsWith('imported_'),
      );

      expect(result.isImported, isTrue);
      expect(result.hasDrills, isFalse);
      expect(result.drills, isEmpty);
      expect(result.primaryDrill, isNull);
    });

    test(
      'filters self-links, missing targets, imported targets, and duplicates',
      () {
        final repo = LevelRepository();
        final importedTarget = makeImportedStage(id: 'imp_target');
        final customPiece = repo
            .getStage('stage_1')!
            .copyWith(
              drillLinks: const [
                DrillLink(
                  drillStageId: 'stage_1',
                  label: 'Self link',
                  reason: 'Invalid',
                ),
                DrillLink(
                  drillStageId: 'does_not_exist',
                  label: 'Missing',
                  reason: 'Invalid',
                ),
                DrillLink(
                  drillStageId: 'imported_imp_target',
                  label: 'Imported target',
                  reason: 'Invalid',
                ),
                DrillLink(
                  drillStageId: 'stage_beginner_cde',
                  label: 'First copy',
                  reason: 'Valid',
                  startMeasure: 0,
                  endMeasure: 99,
                ),
                DrillLink(
                  drillStageId: 'stage_beginner_cde',
                  label: 'Duplicate after clamping',
                  reason: 'Should deduplicate',
                  startMeasure: 0,
                  endMeasure: 1,
                ),
              ],
            );

        final result = PieceDrillsEvaluator.evaluate(
          piece: customPiece,
          allStages: [...repo.getAllStages(), importedTarget],
          isImported: (stage) => stage.id.startsWith('imported_'),
        );

        expect(result.drills, hasLength(1));
        expect(result.drills.single.drillStageId, 'stage_beginner_cde');
        expect(result.drills.single.measureRange, (0, 1));
      },
    );

    test('evaluateAll excludes imported pieces', () {
      final repo = LevelRepository();
      repo.addImportedLevel(
        const LevelModel(
          id: 'user_1',
          title: 'User Song',
          description: '',
          tempo: 100,
          beatsPerMeasure: 4,
          totalMeasures: 2,
          measures: [],
        ),
      );

      final all = PieceDrillsEvaluator.evaluateAll(
        stages: repo.getAllStages(),
        isImported: (stage) => repo.isImportedLevel(stage.level.id),
      );

      expect(all.any((pd) => pd.isImported), isFalse);
      expect(all.any((pd) => pd.piece.id == 'imported_user_1'), isFalse);
      expect(all.where((pd) => pd.hasDrills).map((pd) => pd.piece.id), [
        'stage_beginner_two_bar_phrase',
        'stage_1',
        'stage_2',
        'stage_3',
      ]);
    });
  });

  group('PieceDrillsEvaluator.createReturnTarget', () {
    test('creates a full-piece return target with clamped drill range', () {
      final repo = LevelRepository();
      final piece = repo.getStage('stage_1')!;
      final link = piece.drillLinks.first;

      final target = PieceDrillsEvaluator.createReturnTarget(
        piece: piece,
        link: link,
        allStages: repo.getAllStages(),
        isImported: (stage) => repo.isImportedLevel(stage.level.id),
      );

      expect(target, isNotNull);
      expect(target!.pieceStageId, 'stage_1');
      expect(target.pieceTitle, 'C Major Scale');
      expect(target.drillStageId, 'stage_beginner_cde');
      expect(target.drillMeasureRange, (0, 0));
      expect(target.isFullPieceReturn, isTrue);
      expect(target.returnLoopRange, isNull);
      expect(target.returnActionLabel, 'Back to C Major Scale');
      expect(target.isForDrill('stage_beginner_cde'), isTrue);
      expect(target.isForDrill('stage_1'), isFalse);
    });

    test('preserves clamped return loop range when requested', () {
      final repo = LevelRepository();
      final piece = repo.getStage('stage_2')!;
      final link = piece.drillLinks.first;

      final target = PieceDrillsEvaluator.createReturnTarget(
        piece: piece,
        link: link,
        allStages: repo.getAllStages(),
        returnLoopRange: (2, 10),
        isImported: (stage) => repo.isImportedLevel(stage.level.id),
      );

      expect(target, isNotNull);
      expect(target!.isFullPieceReturn, isFalse);
      expect(target.returnLoopRange, (2, 3));
    });

    test('rejects imported pieces, self-links, and unknown drills', () {
      final repo = LevelRepository();
      final allStages = repo.getAllStages();
      final piece = repo.getStage('stage_1')!;
      final imported = makeImportedStage(id: 'imp_1');

      expect(
        PieceDrillsEvaluator.createReturnTarget(
          piece: imported,
          link: piece.drillLinks.first,
          allStages: [...allStages, imported],
          isImported: (stage) => stage.id.startsWith('imported_'),
        ),
        isNull,
      );

      expect(
        PieceDrillsEvaluator.createReturnTarget(
          piece: piece,
          link: const DrillLink(
            drillStageId: 'stage_1',
            label: 'Self',
            reason: 'Invalid',
          ),
          allStages: allStages,
        ),
        isNull,
      );

      expect(
        PieceDrillsEvaluator.createReturnTarget(
          piece: piece,
          link: const DrillLink(
            drillStageId: 'missing',
            label: 'Missing',
            reason: 'Invalid',
          ),
          allStages: allStages,
        ),
        isNull,
      );
    });
  });
}
