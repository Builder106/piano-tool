import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/data/progress_repository.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/stage_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProviderContainer createHarness({LevelRepository? repository}) =>
      ProviderContainer(
        overrides: [
          levelRepositoryProvider.overrideWith(
            (ref) => SynchronousFuture(repository ?? LevelRepository()),
          ),
        ],
      );

  test(
    'pieceDrillsProvider resolves authored drills and reflects progress',
    () async {
      final container = createHarness();
      addTearDown(container.dispose);

      final progressRepo = container.read(progressRepositoryProvider);
      for (final completedId in [
        'stage_beginner_middle_c',
        'stage_beginner_cde',
        'stage_beginner_rest',
      ]) {
        await progressRepo.record(
          stageId: completedId,
          accuracy: 0.95,
          score: 100,
        );
      }

      final drills = await container.read(
        pieceDrillsProvider('stage_2').future,
      );
      expect(drills, isNotNull);
      expect(drills!.isImported, isFalse);
      expect(drills.hasDrills, isTrue);
      expect(drills.drills.first.drillStageId, 'stage_beginner_cde');
      expect(drills.drills.first.isCompleted, isTrue);
      expect(drills.drills[1].isUnlocked, isTrue);
      expect(drills.drills[2].isUnlocked, isFalse);
      expect(drills.primaryDrill?.drillStageId, 'stage_beginner_half_note');
    },
  );

  test(
    'pieceDrillsProvider returns empty drills for imported pieces',
    () async {
      final repo = LevelRepository();
      repo.addImportedLevel(
        const LevelModel(
          id: 'imported_piece_99',
          title: 'My Imported Song',
          description: 'Audio import',
          tempo: 100,
          beatsPerMeasure: 4,
          totalMeasures: 2,
          measures: [],
        ),
      );
      final container = createHarness(repository: repo);
      addTearDown(container.dispose);

      final drills = await container.read(
        pieceDrillsProvider('imported_imported_piece_99').future,
      );
      expect(drills, isNotNull);
      expect(drills!.isImported, isTrue);
      expect(drills.hasDrills, isFalse);
      expect(drills.drills, isEmpty);
    },
  );

  test(
    'ActiveDrillReturnNotifier tracks drill launch and returns to full piece',
    () {
      final container = createHarness();
      addTearDown(container.dispose);

      final notifier = container.read(activeDrillReturnProvider.notifier);
      final started = notifier.startDrill(
        pieceStageId: 'stage_1',
        drillStageId: 'stage_beginner_cde',
      );

      expect(started, isNotNull);
      expect(started!.pieceStageId, 'stage_1');
      expect(started.pieceTitle, 'C Major Scale');
      expect(started.drillStageId, 'stage_beginner_cde');
      expect(started.drillMeasureRange, (0, 0));
      expect(started.isFullPieceReturn, isTrue);
      expect(started.returnActionLabel, 'Back to C Major Scale');

      expect(
        container.read(drillReturnTargetForStageProvider('stage_beginner_cde')),
        started,
      );
      expect(
        container.read(drillReturnTargetForStageProvider('stage_2')),
        isNull,
      );

      final consumed = notifier.consumeReturnTarget();
      expect(consumed, started);
      expect(container.read(activeDrillReturnProvider), isNull);
      expect(
        container.read(drillReturnTargetForStageProvider('stage_beginner_cde')),
        isNull,
      );
    },
  );

  test('ActiveDrillReturnNotifier rejects unlinked and imported pieces', () {
    final repo = LevelRepository();
    repo.addImportedLevel(
      const LevelModel(
        id: 'imported_piece_1',
        title: 'User Piece',
        description: '',
        tempo: 90,
        beatsPerMeasure: 4,
        totalMeasures: 2,
        measures: [],
      ),
    );
    final container = createHarness(repository: repo);
    addTearDown(container.dispose);

    final notifier = container.read(activeDrillReturnProvider.notifier);
    expect(
      notifier.startDrill(
        pieceStageId: 'stage_1',
        drillStageId: 'stage_beginner_rest',
      ),
      isNull,
    );
    expect(
      notifier.startDrill(
        pieceStageId: 'imported_imported_piece_1',
        drillStageId: 'stage_beginner_cde',
      ),
      isNull,
    );
    expect(container.read(activeDrillReturnProvider), isNull);
  });
}
