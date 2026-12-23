import '../models/level_models.dart';

/// Availability state of a stage-backed lesson entry inside a method book.
enum LessonEntryState {
  /// The learner has already cleared this stage.
  completed,

  /// The first unlocked, uncompleted stage in learning order.
  next,

  /// Unlocked and uncompleted, ready to practise after the current next activity.
  available,

  /// Blocked by one or more unmet prerequisite stages.
  locked;

  bool get isCompleted => this == completed;
  bool get isNext => this == next;
  bool get isAvailable => this == next || this == available;
  bool get isUnlocked => this != locked;
  bool get isLocked => this == locked;
}

/// Immutable descriptor grouping existing stages into a method book.
///
/// Reuses existing [StageModel] IDs and prerequisites rather than introducing
/// a separate lesson-step model.
class BookDefinition {
  const BookDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.order,
    required this.stageIds,
    this.isImported = false,
  });

  final String id;
  final String title;
  final String description;
  final int order;
  final List<String> stageIds;
  final bool isImported;
}

/// One existing [StageModel] placed inside a book's contents list.
class BookLessonEntry {
  const BookLessonEntry({
    required this.stage,
    required this.state,
    required this.position,
    this.progress,
    this.unmetPrerequisiteIds = const [],
    this.unmetPrerequisiteTitles = const [],
  });

  /// Underlying stage reused directly for practice, objectives, demos, and fallbacks.
  final StageModel stage;

  /// Evaluated state inside its book.
  final LessonEntryState state;

  /// 1-indexed position inside the book's ordered contents.
  final int position;

  /// Saved progress for [stage], if any.
  final StageProgress? progress;

  /// Prerequisite stage IDs that are not yet completed.
  final List<String> unmetPrerequisiteIds;

  /// Human-readable titles (falling back to IDs) for [unmetPrerequisiteIds].
  final List<String> unmetPrerequisiteTitles;

  bool get isCompleted => state.isCompleted;
  bool get isNext => state.isNext;
  bool get isAvailable => state.isAvailable;
  bool get isUnlocked => state.isUnlocked;
  bool get isLocked => state.isLocked;

  /// Optional authored objective reused directly from [stage].
  String? get objective => stage.objective;

  /// Short learner-facing status summary for this entry.
  String get statusLabel => switch (state) {
    LessonEntryState.completed =>
      'Completed. Best ${((progress?.bestAccuracy ?? 0) * 100).round()}%',
    LessonEntryState.next => 'Up next',
    LessonEntryState.available => 'Available',
    LessonEntryState.locked =>
      unmetPrerequisiteTitles.isEmpty
          ? 'Locked'
          : 'After ${unmetPrerequisiteTitles.join(', ')}',
  };
}

/// Evaluated contents view for a single method book.
class BookContents {
  const BookContents({
    required this.book,
    required this.entries,
    required this.nextActivity,
  });

  /// Default maximum number of entries returned by [shortContents].
  static const int defaultShortContentsLimit = 5;

  final BookDefinition book;

  /// Every lesson entry in the book, in learning order.
  final List<BookLessonEntry> entries;

  /// First unlocked, uncompleted entry in the book, or null when none remain.
  final BookLessonEntry? nextActivity;

  List<BookLessonEntry> get completedEntries =>
      entries.where((e) => e.isCompleted).toList(growable: false);

  List<BookLessonEntry> get availableEntries =>
      entries.where((e) => e.isAvailable).toList(growable: false);

  List<BookLessonEntry> get lockedEntries =>
      entries.where((e) => e.isLocked).toList(growable: false);

  int get totalCount => entries.length;
  int get completedCount => entries.where((e) => e.isCompleted).length;
  int get availableCount => entries.where((e) => e.isAvailable).length;
  int get lockedCount => entries.where((e) => e.isLocked).length;

  bool get isCompleted => entries.isNotEmpty && completedCount == totalCount;

  double get completionRatio =>
      entries.isEmpty ? 0.0 : completedCount / totalCount;

  /// Returns a bounded, ordered slice of the book's contents for concise
  /// display inside a book view.
  ///
  /// By default includes only completed and available entries (`includeLocked: false`)
  /// so learners see what they have finished, the next activity, and what is
  /// ready now. When more entries exist than [maxEntries], keeps a window
  /// anchored on [nextActivity] (with the most recent completed entry before
  /// it when space allows) while preserving learning order.
  List<BookLessonEntry> shortContents({
    int maxEntries = defaultShortContentsLimit,
    bool includeLocked = false,
  }) {
    if (maxEntries <= 0 || entries.isEmpty) return const [];

    final pool = includeLocked
        ? entries
        : entries.where((e) => e.isCompleted || e.isAvailable).toList();
    if (pool.isEmpty) return const [];
    if (pool.length <= maxEntries) return List.unmodifiable(pool);

    final anchorIndex = _anchorIndex(pool);
    // Keep at least one completed entry immediately before nextActivity when available.
    var start = anchorIndex > 0 ? anchorIndex - 1 : 0;
    var end = start + maxEntries;
    if (end > pool.length) {
      end = pool.length;
      start = end - maxEntries;
    }
    return List.unmodifiable(pool.sublist(start, end));
  }

  int _anchorIndex(List<BookLessonEntry> pool) {
    final next = nextActivity;
    if (next != null) {
      final idx = pool.indexWhere((e) => e.stage.id == next.stage.id);
      if (idx != -1) return idx;
    }
    // When every entry is completed (or locked), anchor at the end for completed
    // or start for locked.
    if (pool.every((e) => e.isCompleted)) return pool.length - 1;
    return 0;
  }
}

/// Evaluates method-book contents and next activities by reusing existing
/// [StageModel]s and their prerequisites.
class BookContentsEvaluator {
  const BookContentsEvaluator._();

  static const String beginnerBookId = 'book_beginner_method';
  static const String repertoireBookId = 'book_repertoire';
  static const String importedBookId = 'book_imported';

  /// Groups [stages] into default method books while keeping imported pieces
  /// distinct from authored books.
  static List<BookDefinition> defaultBooksFor(
    List<StageModel> stages, {
    bool Function(StageModel stage)? isImported,
  }) {
    final importedCheck =
        isImported ?? (StageModel stage) => stage.id.startsWith('imported_');

    final beginnerStages = <StageModel>[];
    final repertoireStages = <StageModel>[];
    final importedStages = <StageModel>[];

    for (final stage in stages) {
      if (importedCheck(stage)) {
        importedStages.add(stage);
      } else if (stage.id.startsWith('stage_beginner_')) {
        beginnerStages.add(stage);
      } else {
        repertoireStages.add(stage);
      }
    }

    beginnerStages.sort((a, b) => a.order.compareTo(b.order));
    repertoireStages.sort((a, b) => a.order.compareTo(b.order));

    final books = <BookDefinition>[
      if (beginnerStages.isNotEmpty)
        BookDefinition(
          id: beginnerBookId,
          title: 'Beginner Method Book',
          description:
              'Start with middle C, C-D-E, rests, half notes, and a two-bar phrase.',
          order: 1,
          stageIds: [for (final s in beginnerStages) s.id],
        ),
      if (repertoireStages.isNotEmpty)
        BookDefinition(
          id: repertoireBookId,
          title: 'First Repertoire',
          description:
              'Apply those skills to a scale, a melody, and mixed rhythms.',
          order: 2,
          stageIds: [for (final s in repertoireStages) s.id],
        ),
      if (importedStages.isNotEmpty)
        BookDefinition(
          id: importedBookId,
          title: 'Your Pieces',
          description: 'Imported pieces kept separate from the method books.',
          order: 3,
          // Preserve caller ordering (newest-first from LevelRepository).
          stageIds: [for (final s in importedStages) s.id],
          isImported: true,
        ),
    ];

    return List.unmodifiable(books);
  }

  /// Evaluates a single [book] against [allStages] and saved [progress].
  ///
  /// Uses [allStages] to resolve cross-book prerequisites accurately.
  static BookContents evaluate({
    required BookDefinition book,
    required List<StageModel> allStages,
    required Map<String, StageProgress> progress,
  }) {
    final stageById = <String, StageModel>{
      for (final stage in allStages) stage.id: stage,
    };

    final orderedStages = <StageModel>[];
    final seen = <String>{};
    for (final id in book.stageIds) {
      if (!seen.add(id)) continue;
      final stage = stageById[id];
      if (stage != null) orderedStages.add(stage);
    }

    if (!book.isImported) {
      orderedStages.sort((a, b) => a.order.compareTo(b.order));
    }

    final entries = <BookLessonEntry>[];
    BookLessonEntry? nextActivity;

    for (var i = 0; i < orderedStages.length; i++) {
      final stage = orderedStages[i];
      final stageProgress = progress[stage.id];
      final unmetIds = stage.prerequisites
          .where((prereqId) => progress[prereqId]?.completed != true)
          .toList(growable: false);
      final unmetTitles = [
        for (final prereqId in unmetIds) stageById[prereqId]?.title ?? prereqId,
      ];

      final LessonEntryState state;
      if (stageProgress?.completed == true) {
        state = LessonEntryState.completed;
      } else if (unmetIds.isNotEmpty) {
        state = LessonEntryState.locked;
      } else if (nextActivity == null) {
        state = LessonEntryState.next;
      } else {
        state = LessonEntryState.available;
      }

      final entry = BookLessonEntry(
        stage: stage,
        state: state,
        position: i + 1,
        progress: stageProgress,
        unmetPrerequisiteIds: unmetIds,
        unmetPrerequisiteTitles: List.unmodifiable(unmetTitles),
      );
      entries.add(entry);
      if (state == LessonEntryState.next) {
        nextActivity = entry;
      }
    }

    return BookContents(
      book: book,
      entries: List.unmodifiable(entries),
      nextActivity: nextActivity,
    );
  }

  /// Evaluates every book in order, deriving default books when [books] is omitted.
  static List<BookContents> evaluateAll({
    required List<StageModel> stages,
    required Map<String, StageProgress> progress,
    List<BookDefinition>? books,
    bool Function(StageModel stage)? isImported,
  }) {
    final definitions = [
      ...(books ?? defaultBooksFor(stages, isImported: isImported)),
    ]..sort((a, b) => a.order.compareTo(b.order));
    return List.unmodifiable([
      for (final book in definitions)
        evaluate(book: book, allStages: stages, progress: progress),
    ]);
  }
}
