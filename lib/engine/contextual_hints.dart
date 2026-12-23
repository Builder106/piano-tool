import '../models/level_models.dart';

/// Visibility-gated view of optional authored contextual hints for a stage.
///
/// Finger numbers, hand-position guidance, and explanations are strictly
/// authored. Imported pieces never receive inferred fingering from pitches
/// alone.
class ContextualHints {
  const ContextualHints({
    required this.isVisible,
    required this.isImported,
    required this.hasAuthoredFingering,
    required this.hasHandPositionGuidance,
    required this.hasExplanation,
    this.handPosition,
    this.explanation,
    this.noteFingers = const {},
  });

  /// Whether the learner currently has contextual hints shown.
  final bool isVisible;

  /// Whether this stage represents an imported piece.
  final bool isImported;

  /// Whether authored finger numbers (1–5) exist for non-rest notes in the
  /// active hand selection. Always false for imported pieces.
  final bool hasAuthoredFingering;

  /// Whether authored hand-position guidance exists for this stage.
  final bool hasHandPositionGuidance;

  /// Whether an authored explanation beside the score exists for this stage.
  final bool hasExplanation;

  /// Visible hand-position guidance, or null when hidden or absent.
  final String? handPosition;

  /// Visible explanation beside the score, or null when hidden or absent.
  final String? explanation;

  /// Visible map from flat note index to authored finger number (1–5).
  /// Empty when hints are hidden, absent, or the piece is imported.
  final Map<int, int> noteFingers;

  /// Whether any authored hint metadata exists on the stage, regardless of
  /// current visibility. Useful for deciding whether to offer a show/hide toggle.
  bool get hasAnyAuthoredHint =>
      hasAuthoredFingering || hasHandPositionGuidance || hasExplanation;

  /// Whether any hint content is currently visible to the learner.
  bool get hasVisibleHints =>
      isVisible &&
      (handPosition != null || explanation != null || noteFingers.isNotEmpty);

  /// Returns the visible authored finger number (1–5) for [noteIndex], or null
  /// when hidden, unauthored, or imported.
  int? fingerForNote(int noteIndex) =>
      isVisible ? noteFingers[noteIndex] : null;
}

/// Pure domain evaluator for optional authored contextual hints and fingering.
class ContextualHintsEvaluator {
  const ContextualHintsEvaluator._();

  /// Valid piano finger numbers are 1 (thumb) through 5 (pinky).
  static bool isValidFinger(int? finger) =>
      finger != null && finger >= 1 && finger <= 5;

  /// Evaluates contextual hints for a stage's notes and optional [stageHint].
  ///
  /// Strictly refuses to infer fingering from pitches alone. When [isImported]
  /// is true, fingerings are never surfaced even if pitches resemble a known
  /// scale or hand position.
  static ContextualHints evaluate({
    required List<LevelNote> notes,
    StageHint? stageHint,
    required bool hintsVisible,
    bool isImported = false,
    HandSelection handSelection = HandSelection.both,
  }) {
    final rawPosition = _nonEmptyOrNull(stageHint?.handPosition);
    final rawExplanation = _nonEmptyOrNull(stageHint?.explanation);

    final authoredFingers = <int, int>{};
    if (!isImported) {
      for (var i = 0; i < notes.length; i++) {
        final note = notes[i];
        if (note.isRest) continue;
        if (!handSelection.matchesNote(note)) continue;
        if (isValidFinger(note.finger)) {
          authoredFingers[i] = note.finger!;
        }
      }
    }

    final hasFingering = authoredFingers.isNotEmpty;
    final hasPosition = !isImported && rawPosition != null;
    final hasExplanation = !isImported && rawExplanation != null;

    return ContextualHints(
      isVisible: hintsVisible,
      isImported: isImported,
      hasAuthoredFingering: hasFingering,
      hasHandPositionGuidance: hasPosition,
      hasExplanation: hasExplanation,
      handPosition: (hintsVisible && hasPosition) ? rawPosition : null,
      explanation: (hintsVisible && hasExplanation) ? rawExplanation : null,
      noteFingers: (hintsVisible && hasFingering)
          ? Map.unmodifiable(authoredFingers)
          : const {},
    );
  }

  /// Convenience wrapper accepting a [StageModel] directly.
  static ContextualHints evaluateStage({
    required StageModel stage,
    required bool hintsVisible,
    bool? isImported,
    HandSelection handSelection = HandSelection.both,
  }) {
    final notes = [
      for (final measure in stage.level.measures) ...measure.notes,
    ];
    return evaluate(
      notes: notes,
      stageHint: stage.hint,
      hintsVisible: hintsVisible,
      isImported: isImported ?? stage.id.startsWith('imported_'),
      handSelection: handSelection,
    );
  }

  static String? _nonEmptyOrNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
