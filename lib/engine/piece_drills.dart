import '../models/level_models.dart';

/// A validated piece-to-drill link resolved against the stage catalog.
class ResolvedDrillLink {
  const ResolvedDrillLink({
    required this.link,
    required this.drillStage,
    required this.isUnlocked,
    required this.isCompleted,
    this.unmetPrerequisiteIds = const [],
    this.progress,
  });

  /// Authored link metadata attached to the parent piece.
  final DrillLink link;

  /// Existing [StageModel] reused as the short drill exercise.
  final StageModel drillStage;

  /// Whether all prerequisites for [drillStage] are completed.
  final bool isUnlocked;

  /// Whether the learner has already completed [drillStage].
  final bool isCompleted;

  /// Unmet prerequisite stage IDs for [drillStage].
  final List<String> unmetPrerequisiteIds;

  /// Saved progress for [drillStage], if any.
  final StageProgress? progress;

  String get drillStageId => drillStage.id;
  String get label => link.label;
  String get reason => link.reason;

  /// Optional 0-indexed inclusive measure range inside [drillStage].
  (int, int)? get measureRange => link.measureRange;

  /// Whether this drill covers the entire [drillStage].
  bool get isFullExerciseDrill => link.measureRange == null;
}

/// Resolved short drills attached to a single piece.
///
/// Imported pieces are kept distinct and never receive inferred or attached
/// drills through this evaluator.
class PieceDrills {
  const PieceDrills({
    required this.piece,
    required this.isImported,
    required this.drills,
  });

  final StageModel piece;
  final bool isImported;
  final List<ResolvedDrillLink> drills;

  bool get hasDrills => drills.isNotEmpty;

  /// Best drill to suggest first: the first unlocked incomplete drill,
  /// otherwise the first unlocked drill, otherwise the first drill, or null.
  ResolvedDrillLink? get primaryDrill {
    if (drills.isEmpty) return null;
    for (final drill in drills) {
      if (drill.isUnlocked && !drill.isCompleted) return drill;
    }
    for (final drill in drills) {
      if (drill.isUnlocked) return drill;
    }
    return drills.first;
  }
}

/// Return target captured when a learner opens a linked drill from a piece.
class DrillReturnTarget {
  const DrillReturnTarget({
    required this.pieceStageId,
    required this.pieceTitle,
    required this.drillStageId,
    required this.drillLabel,
    this.drillStartMeasure,
    this.drillEndMeasure,
    this.returnStartMeasure,
    this.returnEndMeasure,
  });

  final String pieceStageId;
  final String pieceTitle;
  final String drillStageId;
  final String drillLabel;

  /// Optional 0-indexed inclusive measure range inside the drill stage.
  final int? drillStartMeasure;
  final int? drillEndMeasure;

  /// Optional 0-indexed inclusive measure range to restore on the parent piece.
  /// Null returns the learner to the full piece.
  final int? returnStartMeasure;
  final int? returnEndMeasure;

  /// Optional targeted measure range inside the drill stage.
  (int, int)? get drillMeasureRange =>
      (drillStartMeasure != null && drillEndMeasure != null)
      ? (drillStartMeasure!, drillEndMeasure!)
      : null;

  (int, int)? get returnLoopRange =>
      (returnStartMeasure != null && returnEndMeasure != null)
      ? (returnStartMeasure!, returnEndMeasure!)
      : null;

  /// Whether returning restores the full piece rather than a looped excerpt.
  bool get isFullPieceReturn => returnLoopRange == null;

  /// Concise learner-facing action label for returning to the parent piece.
  String get returnActionLabel => 'Back to $pieceTitle';

  /// Whether this return target applies to [stageId].
  bool isForDrill(String stageId) => drillStageId == stageId;
}

/// Pure domain evaluator for authored piece-to-drill links and return targets.
///
/// Reuses existing [StageModel] entries instead of introducing a separate drill
/// catalog or genre browser, and keeps imported pieces distinct.
class PieceDrillsEvaluator {
  const PieceDrillsEvaluator._();

  /// Resolves authored drill links on [piece] against [allStages].
  ///
  /// Imported pieces always return an empty drill list. Missing targets,
  /// self-links, and links pointing to imported stages are skipped.
  static PieceDrills evaluate({
    required StageModel piece,
    required List<StageModel> allStages,
    Map<String, StageProgress> progress = const {},
    bool Function(StageModel stage)? isImported,
  }) {
    final importedCheck =
        isImported ?? (StageModel stage) => stage.id.startsWith('imported_');

    if (importedCheck(piece)) {
      return PieceDrills(piece: piece, isImported: true, drills: const []);
    }

    final stageById = <String, StageModel>{
      for (final stage in allStages) stage.id: stage,
    };

    final resolved = <ResolvedDrillLink>[];
    final seen = <(String, int?, int?)>{};

    for (final rawLink in piece.drillLinks) {
      if (rawLink.drillStageId == piece.id) continue;
      final target = stageById[rawLink.drillStageId];
      if (target == null || importedCheck(target)) continue;

      final normalizedLink = _normalizeLinkRange(rawLink, target.level);
      final dedupeKey = (
        normalizedLink.drillStageId,
        normalizedLink.startMeasure,
        normalizedLink.endMeasure,
      );
      if (!seen.add(dedupeKey)) continue;

      final unmet = target.prerequisites
          .where((prereqId) => progress[prereqId]?.completed != true)
          .toList(growable: false);
      final targetProgress = progress[target.id];

      resolved.add(
        ResolvedDrillLink(
          link: normalizedLink,
          drillStage: target,
          isUnlocked: unmet.isEmpty,
          isCompleted: targetProgress?.completed == true,
          unmetPrerequisiteIds: unmet,
          progress: targetProgress,
        ),
      );
    }

    return PieceDrills(
      piece: piece,
      isImported: false,
      drills: List.unmodifiable(resolved),
    );
  }

  /// Evaluates drill links for every authored (non-imported) stage.
  ///
  /// Imported pieces are intentionally excluded so they remain distinct from
  /// the authored method-book/repertoire flow.
  static List<PieceDrills> evaluateAll({
    required List<StageModel> stages,
    Map<String, StageProgress> progress = const {},
    bool Function(StageModel stage)? isImported,
  }) {
    final importedCheck =
        isImported ?? (StageModel stage) => stage.id.startsWith('imported_');
    return List.unmodifiable([
      for (final stage in stages)
        if (!importedCheck(stage))
          evaluate(
            piece: stage,
            allStages: stages,
            progress: progress,
            isImported: importedCheck,
          ),
    ]);
  }

  /// Builds a [DrillReturnTarget] pointing back to [piece] after practising
  /// [link], or null if the piece is imported, self-linked, or targets a
  /// missing/imported stage.
  static DrillReturnTarget? createReturnTarget({
    required StageModel piece,
    required DrillLink link,
    List<StageModel>? allStages,
    (int, int)? returnLoopRange,
    bool Function(StageModel stage)? isImported,
  }) {
    final importedCheck =
        isImported ?? (StageModel stage) => stage.id.startsWith('imported_');

    if (importedCheck(piece)) return null;
    if (link.drillStageId == piece.id) return null;

    StageModel? target;
    if (allStages != null) {
      target = allStages.cast<StageModel?>().firstWhere(
        (s) => s?.id == link.drillStageId,
        orElse: () => null,
      );
      if (target == null || importedCheck(target)) return null;
    }

    final normalizedDrill = target != null
        ? _clampMeasureRange(link.measureRange, target.level)
        : link.measureRange;
    final normalizedReturn = _clampMeasureRange(returnLoopRange, piece.level);

    return DrillReturnTarget(
      pieceStageId: piece.id,
      pieceTitle: piece.title,
      drillStageId: link.drillStageId,
      drillLabel: link.label,
      drillStartMeasure: normalizedDrill?.$1,
      drillEndMeasure: normalizedDrill?.$2,
      returnStartMeasure: normalizedReturn?.$1,
      returnEndMeasure: normalizedReturn?.$2,
    );
  }

  static DrillLink _normalizeLinkRange(DrillLink link, LevelModel targetLevel) {
    final range = _clampMeasureRange(link.measureRange, targetLevel);
    if (range == null) {
      if (link.startMeasure == null && link.endMeasure == null) return link;
      return link.copyWith(startMeasure: null, endMeasure: null);
    }
    if (range.$1 == link.startMeasure && range.$2 == link.endMeasure) {
      return link;
    }
    return link.copyWith(startMeasure: range.$1, endMeasure: range.$2);
  }

  static (int, int)? _clampMeasureRange((int, int)? range, LevelModel level) {
    if (range == null) return null;
    final total = level.totalMeasures;
    if (total <= 0) return null;
    final start = range.$1.clamp(0, total - 1);
    final end = range.$2.clamp(start, total - 1);
    return (start, end);
  }
}
