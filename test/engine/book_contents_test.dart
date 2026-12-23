import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/data/progress_repository.dart';
import 'package:piano_tool/engine/book_contents.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

StageProgress _completed(String stageId, {double bestAccuracy = 0.95}) {
  return StageProgress(
    stageId: stageId,
    bestAccuracy: bestAccuracy,
    bestScore: 100,
    attempts: 1,
    completed: true,
    unlocked: true,
  );
}

LevelModel _stubLevel(String id, {String title = 'Stub'}) {
  return LevelModel(
    id: id,
    title: title,
    description: '',
    tempo: 80,
    beatsPerMeasure: 4,
    totalMeasures: 1,
    measures: const [
      LevelMeasure(
        index: 0,
        startBeat: 0,
        beatsPerMeasure: 4,
        notes: [
          LevelNote(
            midiNote: 60,
            startBeat: 0,
            durationBeats: 4,
            measureIndex: 0,
            beatIndex: 0,
          ),
        ],
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('BookContentsEvaluator.defaultBooksFor', () {
    test('groups built-in stages into beginner and repertoire books', () {
      final repo = LevelRepository();
      final books = BookContentsEvaluator.defaultBooksFor(repo.getAllStages());

      expect(books.map((b) => b.id).toList(), [
        BookContentsEvaluator.beginnerBookId,
        BookContentsEvaluator.repertoireBookId,
      ]);
      expect(books[0].stageIds, [
        'stage_beginner_middle_c',
        'stage_beginner_cde',
        'stage_beginner_rest',
        'stage_beginner_half_note',
        'stage_beginner_two_bar_phrase',
      ]);
      expect(books[1].stageIds, ['stage_1', 'stage_2', 'stage_3']);
      expect(books.every((b) => !b.isImported), isTrue);
    });

    test(
      'keeps imported pieces in a separate book preserving newest-first order',
      () {
        final repo = LevelRepository();
        repo.addImportedLevel(_stubLevel('imp_old', title: 'Old Song'));
        repo.addImportedLevel(_stubLevel('imp_new', title: 'New Song'));

        final books = BookContentsEvaluator.defaultBooksFor(
          repo.getAllStages(),
          isImported: (s) => repo.isImportedLevel(s.level.id),
        );

        expect(books.map((b) => b.id).toList(), [
          BookContentsEvaluator.beginnerBookId,
          BookContentsEvaluator.repertoireBookId,
          BookContentsEvaluator.importedBookId,
        ]);
        final imported = books.last;
        expect(imported.isImported, isTrue);
        expect(imported.stageIds, ['imported_imp_new', 'imported_imp_old']);
      },
    );
  });

  group('BookContentsEvaluator.evaluateAll', () {
    test(
      'fresh learner sees middle C up next and cross-book prerequisite on repertoire',
      () {
        final stages = LevelRepository().getAllStages();
        final books = BookContentsEvaluator.evaluateAll(
          stages: stages,
          progress: const {},
        );

        final beginner = books[0];
        expect(beginner.totalCount, 5);
        expect(beginner.completedCount, 0);
        expect(beginner.availableCount, 1);
        expect(beginner.lockedCount, 4);
        expect(beginner.isCompleted, isFalse);
        expect(beginner.completionRatio, 0.0);
        expect(beginner.nextActivity?.stage.id, 'stage_beginner_middle_c');
        expect(beginner.nextActivity?.statusLabel, 'Up next');
        expect(
          beginner.nextActivity?.objective,
          beginner.entries.first.stage.objective,
        );
        expect(beginner.entries[1].isLocked, isTrue);
        expect(beginner.entries[1].statusLabel, 'After Middle C');

        final repertoire = books[1];
        expect(repertoire.nextActivity, isNull);
        expect(repertoire.entries.first.stage.id, 'stage_1');
        expect(repertoire.entries.first.isLocked, isTrue);
        expect(repertoire.entries.first.unmetPrerequisiteIds, [
          'stage_beginner_two_bar_phrase',
        ]);
        expect(repertoire.entries.first.unmetPrerequisiteTitles, [
          'Two-Bar Phrase',
        ]);
        expect(repertoire.entries.first.statusLabel, 'After Two-Bar Phrase');
      },
    );

    test('completing beginner book unlocks stage_1 as next in repertoire', () {
      final stages = LevelRepository().getAllStages();
      final progress = {
        'stage_beginner_middle_c': _completed(
          'stage_beginner_middle_c',
          bestAccuracy: 0.94,
        ),
        'stage_beginner_cde': _completed('stage_beginner_cde'),
        'stage_beginner_rest': _completed('stage_beginner_rest'),
        'stage_beginner_half_note': _completed('stage_beginner_half_note'),
        'stage_beginner_two_bar_phrase': _completed(
          'stage_beginner_two_bar_phrase',
        ),
      };

      final books = BookContentsEvaluator.evaluateAll(
        stages: stages,
        progress: progress,
      );

      final beginner = books[0];
      expect(beginner.isCompleted, isTrue);
      expect(beginner.completionRatio, 1.0);
      expect(beginner.nextActivity, isNull);
      expect(beginner.entries.first.statusLabel, 'Completed. Best 94%');

      final repertoire = books[1];
      expect(repertoire.nextActivity?.stage.id, 'stage_1');
      expect(repertoire.entries[0].state, LessonEntryState.next);
      expect(repertoire.entries[1].state, LessonEntryState.locked);
      expect(repertoire.entries[1].statusLabel, 'After C Major Scale');
    });

    test(
      'marks first unlocked stage as next and remaining unlocked stages as available',
      () {
        final root = StageModel(
          id: 's_root',
          title: 'Root',
          description: '',
          difficulty: Difficulty.beginner,
          level: _stubLevel('l_root'),
          order: 1,
        );
        final branchA = StageModel(
          id: 's_a',
          title: 'Branch A',
          description: '',
          difficulty: Difficulty.beginner,
          level: _stubLevel('l_a'),
          order: 2,
          prerequisites: const ['s_root'],
        );
        final branchB = StageModel(
          id: 's_b',
          title: 'Branch B',
          description: '',
          difficulty: Difficulty.beginner,
          level: _stubLevel('l_b'),
          order: 3,
          prerequisites: const ['s_root'],
        );
        final locked = StageModel(
          id: 's_locked',
          title: 'Finale',
          description: '',
          difficulty: Difficulty.beginner,
          level: _stubLevel('l_locked'),
          order: 4,
          prerequisites: const ['s_a', 's_b'],
        );

        const book = BookDefinition(
          id: 'book_branch',
          title: 'Branching Book',
          description: '',
          order: 1,
          stageIds: ['s_root', 's_a', 's_b', 's_locked'],
        );

        final contents = BookContentsEvaluator.evaluate(
          book: book,
          allStages: [locked, branchB, root, branchA],
          progress: {'s_root': _completed('s_root')},
        );

        expect(contents.entries.map((e) => e.state).toList(), [
          LessonEntryState.completed,
          LessonEntryState.next,
          LessonEntryState.available,
          LessonEntryState.locked,
        ]);
        expect(contents.entries.map((e) => e.position).toList(), [1, 2, 3, 4]);
        expect(contents.nextActivity?.stage.id, 's_a');
        expect(contents.entries[2].statusLabel, 'Available');
        expect(contents.entries[3].statusLabel, 'After Branch A, Branch B');
        expect(contents.completedCount, 1);
        expect(contents.availableCount, 2);
        expect(contents.lockedCount, 1);
      },
    );

    test('falls back cleanly when a prerequisite stage ID is missing', () {
      final orphan = StageModel(
        id: 's_orphan',
        title: 'Orphan',
        description: '',
        difficulty: Difficulty.beginner,
        level: _stubLevel('l_orphan'),
        order: 1,
        prerequisites: const ['missing_stage'],
      );
      const book = BookDefinition(
        id: 'book_orphan',
        title: 'Orphan Book',
        description: '',
        order: 1,
        stageIds: ['s_orphan', 'does_not_exist'],
      );

      final contents = BookContentsEvaluator.evaluate(
        book: book,
        allStages: [orphan],
        progress: const {},
      );

      expect(contents.totalCount, 1);
      expect(contents.entries.first.isLocked, isTrue);
      expect(contents.entries.first.unmetPrerequisiteTitles, ['missing_stage']);
      expect(contents.entries.first.statusLabel, 'After missing_stage');
    });

    test('handles an empty book safely', () {
      const book = BookDefinition(
        id: 'book_empty',
        title: 'Empty',
        description: '',
        order: 1,
        stageIds: [],
      );

      final contents = BookContentsEvaluator.evaluate(
        book: book,
        allStages: const [],
        progress: const {},
      );

      expect(contents.totalCount, 0);
      expect(contents.nextActivity, isNull);
      expect(contents.isCompleted, isFalse);
      expect(contents.completionRatio, 0.0);
      expect(contents.shortContents(), isEmpty);
    });
  });

  group('BookContents.shortContents', () {
    test('defaults to completed and available entries only', () {
      final stages = LevelRepository().getAllStages();
      final beginner = BookContentsEvaluator.evaluateAll(
        stages: stages,
        progress: {
          'stage_beginner_middle_c': _completed('stage_beginner_middle_c'),
        },
      ).first;

      final short = beginner.shortContents();
      expect(short.map((e) => e.stage.id).toList(), [
        'stage_beginner_middle_c',
        'stage_beginner_cde',
      ]);

      final withLocked = beginner.shortContents(includeLocked: true);
      expect(withLocked.length, 5);
    });

    test(
      'bounds long completed+available lists around nextActivity with prior completed context',
      () {
        final stages = [
          for (var i = 0; i < 6; i++)
            StageModel(
              id: 's_$i',
              title: 'Lesson ${i + 1}',
              description: '',
              difficulty: Difficulty.beginner,
              level: _stubLevel('l_$i'),
              order: i + 1,
            ),
        ];
        final progress = {
          's_0': _completed('s_0'),
          's_1': _completed('s_1'),
          's_2': _completed('s_2'),
        };
        final book = BookDefinition(
          id: 'book_long',
          title: 'Long Book',
          description: '',
          order: 1,
          stageIds: [for (final s in stages) s.id],
        );

        final contents = BookContentsEvaluator.evaluate(
          book: book,
          allStages: stages,
          progress: progress,
        );

        final short = contents.shortContents(maxEntries: 3);
        expect(short.map((e) => e.stage.id).toList(), ['s_2', 's_3', 's_4']);
        expect(short.map((e) => e.state).toList(), [
          LessonEntryState.completed,
          LessonEntryState.next,
          LessonEntryState.available,
        ]);

        expect(contents.shortContents(maxEntries: 0), isEmpty);
      },
    );

    test('anchors at the end when all entries are completed', () {
      final stages = [
        for (var i = 0; i < 5; i++)
          StageModel(
            id: 's_$i',
            title: 'Lesson ${i + 1}',
            description: '',
            difficulty: Difficulty.beginner,
            level: _stubLevel('l_$i'),
            order: i + 1,
          ),
      ];
      final book = BookDefinition(
        id: 'book_done',
        title: 'Done Book',
        description: '',
        order: 1,
        stageIds: [for (final s in stages) s.id],
      );
      final contents = BookContentsEvaluator.evaluate(
        book: book,
        allStages: stages,
        progress: {for (final s in stages) s.id: _completed(s.id)},
      );

      final short = contents.shortContents(maxEntries: 3);
      expect(short.map((e) => e.stage.id).toList(), ['s_2', 's_3', 's_4']);
    });
  });

  group('Book contents Riverpod providers', () {
    test(
      'expose books, single book lookup, and current next activity',
      () async {
        final progressRepo = ProgressRepository();
        await progressRepo.record(
          stageId: 'stage_beginner_middle_c',
          accuracy: 0.95,
          score: 100,
        );

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final books = await container.read(allBookContentsProvider.future);
        expect(books.length, 2);

        final beginner = await container.read(
          bookContentsProvider(BookContentsEvaluator.beginnerBookId).future,
        );
        expect(beginner, isNotNull);
        expect(beginner!.completedCount, 1);
        expect(beginner.nextActivity?.stage.id, 'stage_beginner_cde');

        final missing = await container.read(
          bookContentsProvider('does_not_exist').future,
        );
        expect(missing, isNull);

        final nextActivity = await container.read(
          currentBookNextActivityProvider.future,
        );
        expect(nextActivity?.stage.id, 'stage_beginner_cde');
      },
    );

    test(
      'currentBookNextActivityProvider moves across books on completion',
      () async {
        final progressRepo = ProgressRepository();
        for (final id in const [
          'stage_beginner_middle_c',
          'stage_beginner_cde',
          'stage_beginner_rest',
          'stage_beginner_half_note',
          'stage_beginner_two_bar_phrase',
        ]) {
          await progressRepo.record(stageId: id, accuracy: 0.95, score: 100);
        }

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final nextActivity = await container.read(
          currentBookNextActivityProvider.future,
        );
        expect(nextActivity?.stage.id, 'stage_1');
      },
    );
  });
}
