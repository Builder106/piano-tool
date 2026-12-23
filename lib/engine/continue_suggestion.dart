import '../models/level_models.dart';

/// The kind of activity recommended for the learner's next Continue action.
enum ContinueActivityKind {
  /// First attempt at an unplayed piece.
  firstRun,

  /// Focused drill on a phrase with recent errors.
  practicePhrase,

  /// Full-piece run stepping up from a previously cleared slower tempo.
  buildTempo,

  /// Full-piece run at the piece's target tempo.
  fullRunAtTempo,

  /// Advance to the next unlocked piece after reaching target tempo.
  nextPiece,
}

/// One deterministic Continue suggestion paired with a measurable session goal.
class ContinueSuggestion {
  const ContinueSuggestion({
    required this.stageId,
    required this.kind,
    required this.title,
    required this.reason,
    required this.sessionGoal,
    this.measureRange,
    required this.targetTempo,
    required this.targetSpeed,
    required this.mode,
    required this.hand,
    required this.goalAccuracy,
    required this.goalPasses,
  });

  /// Stage ID to launch. Equal to the current stage except for [ContinueActivityKind.nextPiece].
  final String stageId;

  /// Category of suggested practice activity.
  final ContinueActivityKind kind;

  /// Concise label describing the suggested activity.
  final String title;

  /// Short explanation citing the recent phrase errors or successful tempo.
  final String reason;

  /// Measurable goal for this session (scope, repetitions, BPM, and accuracy).
  final String sessionGoal;

  /// Optional 0-indexed inclusive measure range for a phrase drill.
  /// Null means the full piece.
  final (int, int)? measureRange;

  /// Recommended effective tempo in BPM.
  final int targetTempo;

  /// Speed multiplier relative to the target stage's authored tempo.
  final double targetSpeed;

  /// Practice mode for the suggested activity.
  final PracticeMode mode;

  /// Hand selection for the suggested activity.
  final HandSelection hand;

  /// Minimum accuracy (0.0–1.0) required to meet the session goal.
  final double goalAccuracy;

  /// Number of qualifying passes required to meet the session goal.
  final int goalPasses;

  /// Whether this suggestion focuses on a sub-range of measures.
  bool get isPhraseDrill => measureRange != null;

  /// Whether this suggestion targets the piece's full authored tempo.
  bool get isTargetTempoGoal => targetSpeed >= 1.0 - 1e-6;
}

/// Evaluates recent phrase errors and successful tempos to suggest one
/// deterministic Continue activity with a measurable session goal.
class ContinueSuggestionEvaluator {
  const ContinueSuggestionEvaluator._();

  /// Accuracy required to treat an attempt as successful / clearing the goal.
  static const double passingAccuracyThreshold = 0.9;

  /// Accuracy target used for polish runs when no further piece is unlocked.
  static const double polishAccuracyThreshold = 0.95;

  /// Number of most recent attempts inspected for recurring phrase errors.
  static const int recentAttemptWindow = 3;

  /// Minimum number of recent attempts containing an error in a measure to
  /// treat that measure as a recurring phrase error.
  static const int recurringErrorThreshold = 2;

  /// Standard speed multipliers used when stepping tempo down or up.
  static const List<double> speedLadder = [0.5, 0.75, 1.0];

  /// Minimum speed multiplier recommended.
  static const double minSpeed = 0.5;

  /// Maximum speed multiplier recommended.
  static const double maxSpeed = 1.0;

  /// Derives one deterministic [ContinueSuggestion] for [stage] based on its
  /// recorded [progress], optional [allStages], and [allProgress].
  static ContinueSuggestion evaluate({
    required StageModel stage,
    StageProgress? progress,
    List<StageModel> allStages = const [],
    Map<String, StageProgress> allProgress = const {},
  }) {
    final levelTempo = stage.level.tempo > 0 ? stage.level.tempo : 1;
    final totalMeasures = stage.level.totalMeasures;
    final history = progress?.history ?? const <AttemptRecord>[];
    final latest = history.isNotEmpty ? history.last : null;
    final hand = _preferredHand(stage, latest);

    // Rule 1: No recorded attempt history yet.
    if (progress == null || history.isEmpty) {
      if (progress?.targetTempoReady == true) {
        return _suggestAfterMastery(
          stage: stage,
          levelTempo: levelTempo,
          hand: hand,
          allStages: allStages,
          allProgress: allProgress,
        );
      }
      if (progress?.completed == true) {
        return _fullRunSuggestion(
          stageId: stage.id,
          title: 'Play at target tempo',
          reason: 'Completed previously; confirm at $levelTempo BPM.',
          targetTempo: levelTempo,
          levelTempo: levelTempo,
          hand: hand,
          goalAccuracy: passingAccuracyThreshold,
          scopeLabel: 'the full piece',
        );
      }
      return ContinueSuggestion(
        stageId: stage.id,
        kind: ContinueActivityKind.firstRun,
        title: 'First playthrough',
        reason: 'Start with a steady read-through of ${stage.title}.',
        sessionGoal: _formatGoal(
          scope: 'the full piece',
          passes: 1,
          tempo: levelTempo,
          accuracy: passingAccuracyThreshold,
        ),
        measureRange: null,
        targetTempo: levelTempo,
        targetSpeed: 1.0,
        mode: PracticeMode.timed,
        hand: hand,
        goalAccuracy: passingAccuracyThreshold,
        goalPasses: 1,
      );
    }

    // Rule 2: Recent phrase errors (latest failed, or recurring bar errors).
    final recentStart = history.length > recentAttemptWindow
        ? history.length - recentAttemptWindow
        : 0;
    final recent = history.sublist(recentStart);
    final latestFailed =
        latest != null &&
        !latest.result.passed &&
        latest.accuracy < passingAccuracyThreshold;
    final focus = _findFocusRange(
      recent: recent,
      latest: latest,
      latestFailed: latestFailed,
      totalMeasures: totalMeasures,
    );

    if (focus != null && (latestFailed || focus.isRecurring)) {
      final chosenTempo = _choosePhraseTempo(
        history: history,
        latest: latest,
        latestFailed: latestFailed,
        levelTempo: levelTempo,
      );
      final chosenSpeed = _clampSpeed(chosenTempo / levelTempo);
      final rangeLabel = _formatRange(focus.range);
      final titleRange = _capitalize(rangeLabel);
      final reason = _formatPhraseReason(focus);

      return ContinueSuggestion(
        stageId: stage.id,
        kind: ContinueActivityKind.practicePhrase,
        title: 'Practise $titleRange',
        reason: reason,
        sessionGoal: _formatGoal(
          scope: rangeLabel,
          passes: 2,
          tempo: chosenTempo,
          accuracy: passingAccuracyThreshold,
        ),
        measureRange: focus.range,
        targetTempo: chosenTempo,
        targetSpeed: chosenSpeed,
        mode: PracticeMode.timed,
        hand: hand,
        goalAccuracy: passingAccuracyThreshold,
        goalPasses: 2,
      );
    }

    if (latestFailed) {
      final stepDownTempo = _stepDownTempo(latest.tempo, levelTempo);
      return ContinueSuggestion(
        stageId: stage.id,
        kind: ContinueActivityKind.buildTempo,
        title: 'Slow down to $stepDownTempo BPM',
        reason:
            'Your last attempt finished at ${(latest.accuracy * 100).round()}%. '
            'Reset at a steadier tempo.',
        sessionGoal: _formatGoal(
          scope: 'the full piece',
          passes: 1,
          tempo: stepDownTempo,
          accuracy: passingAccuracyThreshold,
        ),
        measureRange: null,
        targetTempo: stepDownTempo,
        targetSpeed: _clampSpeed(stepDownTempo / levelTempo),
        mode: PracticeMode.timed,
        hand: hand,
        goalAccuracy: passingAccuracyThreshold,
        goalPasses: 1,
      );
    }

    // Rule 3: Not yet target-tempo ready — build up from highest successful tempo.
    if (!progress.targetTempoReady) {
      final bestFullTempo = _highestSuccessfulTimedTempo(
        history,
        fullExerciseOnly: true,
      );
      if (bestFullTempo != null && bestFullTempo < levelTempo) {
        final nextTempo = _stepUpTempo(bestFullTempo, levelTempo);
        final nextSpeed = _clampSpeed(nextTempo / levelTempo);
        return ContinueSuggestion(
          stageId: stage.id,
          kind: ContinueActivityKind.buildTempo,
          title: nextSpeed >= 1.0 - 1e-6
              ? 'Step up to $nextTempo BPM'
              : 'Build tempo to $nextTempo BPM',
          reason: 'You cleared this piece at $bestFullTempo BPM.',
          sessionGoal: _formatGoal(
            scope: 'the full piece',
            passes: 1,
            tempo: nextTempo,
            accuracy: passingAccuracyThreshold,
          ),
          measureRange: null,
          targetTempo: nextTempo,
          targetSpeed: nextSpeed,
          mode: PracticeMode.timed,
          hand: hand,
          goalAccuracy: passingAccuracyThreshold,
          goalPasses: 1,
        );
      }

      return _fullRunSuggestion(
        stageId: stage.id,
        title: 'Play at target tempo',
        reason: 'Recent practice went well. Try the full piece in time.',
        targetTempo: levelTempo,
        levelTempo: levelTempo,
        hand: hand,
        goalAccuracy: passingAccuracyThreshold,
        scopeLabel: 'the full piece',
      );
    }

    // Rule 4: Target tempo ready and no recent recurring phrase errors.
    return _suggestAfterMastery(
      stage: stage,
      levelTempo: levelTempo,
      hand: hand,
      allStages: allStages,
      allProgress: allProgress,
    );
  }

  static ContinueSuggestion _suggestAfterMastery({
    required StageModel stage,
    required int levelTempo,
    required HandSelection hand,
    required List<StageModel> allStages,
    required Map<String, StageProgress> allProgress,
  }) {
    final next = _findNextUnlockedStage(stage, allStages, allProgress);
    if (next != null) {
      final nextTempo = next.level.tempo > 0 ? next.level.tempo : 1;
      final nextHand = _preferredHand(next, null);
      return ContinueSuggestion(
        stageId: next.id,
        kind: ContinueActivityKind.nextPiece,
        title: 'Move on to ${next.title}',
        reason: 'You already reached $levelTempo BPM on ${stage.title}.',
        sessionGoal: _formatGoal(
          scope: next.title,
          passes: 1,
          tempo: nextTempo,
          accuracy: passingAccuracyThreshold,
        ),
        measureRange: null,
        targetTempo: nextTempo,
        targetSpeed: 1.0,
        mode: PracticeMode.timed,
        hand: nextHand,
        goalAccuracy: passingAccuracyThreshold,
        goalPasses: 1,
      );
    }

    return _fullRunSuggestion(
      stageId: stage.id,
      title: 'Polish ${stage.title}',
      reason: 'You reached $levelTempo BPM on ${stage.title}.',
      targetTempo: levelTempo,
      levelTempo: levelTempo,
      hand: hand,
      goalAccuracy: polishAccuracyThreshold,
      scopeLabel: stage.title,
    );
  }

  static ContinueSuggestion _fullRunSuggestion({
    required String stageId,
    required String title,
    required String reason,
    required int targetTempo,
    required int levelTempo,
    required HandSelection hand,
    required double goalAccuracy,
    required String scopeLabel,
  }) {
    return ContinueSuggestion(
      stageId: stageId,
      kind: ContinueActivityKind.fullRunAtTempo,
      title: title,
      reason: reason,
      sessionGoal: _formatGoal(
        scope: scopeLabel,
        passes: 1,
        tempo: targetTempo,
        accuracy: goalAccuracy,
      ),
      measureRange: null,
      targetTempo: targetTempo,
      targetSpeed: _clampSpeed(targetTempo / levelTempo),
      mode: PracticeMode.timed,
      hand: hand,
      goalAccuracy: goalAccuracy,
      goalPasses: 1,
    );
  }

  static _FocusRange? _findFocusRange({
    required List<AttemptRecord> recent,
    required AttemptRecord? latest,
    required bool latestFailed,
    required int totalMeasures,
  }) {
    final frequency = <int, int>{};
    var hasMissed = false;
    var hasWrongPitch = false;

    for (final attempt in recent) {
      final measures = _errorMeasuresFor(attempt);
      if (measures.isEmpty) continue;
      if (attempt.missedMeasureIndices.isNotEmpty) hasMissed = true;
      if (attempt.wrongPitchMeasureIndices.isNotEmpty) hasWrongPitch = true;
      for (final m in measures) {
        frequency[m] = (frequency[m] ?? 0) + 1;
      }
    }

    // First look for measures that failed in >= recurringErrorThreshold recent attempts.
    final recurring = <int>{
      for (final entry in frequency.entries)
        if (entry.value >= recurringErrorThreshold) entry.key,
    };
    if (recurring.isNotEmpty) {
      final cluster = _bestContiguousCluster(recurring);
      final clamped = _clampRange(cluster, totalMeasures);
      return _FocusRange(
        range: clamped,
        isRecurring: true,
        attemptCount: recent.length,
        hasMissed: hasMissed,
        hasWrongPitch: hasWrongPitch,
      );
    }

    // Otherwise fall back to the latest failed attempt's errors or phrase range.
    if (latestFailed && latest != null) {
      final latestMeasures = _errorMeasuresFor(latest);
      if (latestMeasures.isNotEmpty) {
        final cluster = _bestContiguousCluster(latestMeasures);
        final clamped = _clampRange(cluster, totalMeasures);
        return _FocusRange(
          range: clamped,
          isRecurring: false,
          attemptCount: 1,
          hasMissed: latest.missedMeasureIndices.isNotEmpty,
          hasWrongPitch: latest.wrongPitchMeasureIndices.isNotEmpty,
        );
      }
    }

    return null;
  }

  static Set<int> _errorMeasuresFor(AttemptRecord attempt) {
    final explicit = attempt.errorMeasureIndices;
    if (explicit.isNotEmpty) {
      return explicit.toSet();
    }
    final failed =
        !attempt.result.passed && attempt.accuracy < passingAccuracyThreshold;
    if (failed && attempt.range != null) {
      final (start, end) = attempt.range!;
      return {for (var m = start; m <= end; m++) m};
    }
    return const {};
  }

  static (int, int) _bestContiguousCluster(Set<int> measures) {
    final sorted = measures.toList()..sort();
    var bestStart = sorted.first;
    var bestEnd = sorted.first;
    var bestLen = 1;

    var curStart = sorted.first;
    var curEnd = sorted.first;
    for (var i = 1; i < sorted.length; i++) {
      final m = sorted[i];
      if (m == curEnd + 1) {
        curEnd = m;
      } else {
        final len = curEnd - curStart + 1;
        if (len > bestLen) {
          bestStart = curStart;
          bestEnd = curEnd;
          bestLen = len;
        }
        curStart = m;
        curEnd = m;
      }
    }
    final lastLen = curEnd - curStart + 1;
    if (lastLen > bestLen) {
      bestStart = curStart;
      bestEnd = curEnd;
    }
    return (bestStart, bestEnd);
  }

  static (int, int) _clampRange((int, int) range, int totalMeasures) {
    if (totalMeasures <= 0) return range;
    final start = range.$1.clamp(0, totalMeasures - 1);
    final end = range.$2.clamp(start, totalMeasures - 1);
    return (start, end);
  }

  static int _choosePhraseTempo({
    required List<AttemptRecord> history,
    required AttemptRecord? latest,
    required bool latestFailed,
    required int levelTempo,
  }) {
    final bestTempo = _highestSuccessfulTimedTempo(
      history,
      fullExerciseOnly: false,
    );
    if (bestTempo != null && bestTempo < levelTempo) {
      if (latestFailed && latest != null && latest.tempo <= bestTempo) {
        return _stepDownTempo(latest.tempo, levelTempo);
      }
      return bestTempo;
    }
    if (latestFailed && latest != null) {
      return _stepDownTempo(latest.tempo, levelTempo);
    }
    return _tempoForSpeed(0.75, levelTempo);
  }

  static int? _highestSuccessfulTimedTempo(
    List<AttemptRecord> history, {
    required bool fullExerciseOnly,
  }) {
    int? best;
    for (final attempt in history) {
      if (attempt.mode != PracticeMode.timed) continue;
      if (fullExerciseOnly && !attempt.isFullExercise) continue;
      final passed =
          attempt.result.passed || attempt.accuracy >= passingAccuracyThreshold;
      if (!passed) continue;
      if (best == null || attempt.tempo > best) {
        best = attempt.tempo;
      }
    }
    return best;
  }

  static int _stepDownTempo(int currentTempo, int levelTempo) {
    final ratio = currentTempo / levelTempo;
    for (final step in speedLadder.reversed) {
      if (step < ratio - 1e-6) {
        return _tempoForSpeed(step, levelTempo);
      }
    }
    return _tempoForSpeed(minSpeed, levelTempo);
  }

  static int _stepUpTempo(int bestTempo, int levelTempo) {
    final ratio = bestTempo / levelTempo;
    for (final step in speedLadder) {
      if (step > ratio + 1e-6) {
        return _tempoForSpeed(step, levelTempo);
      }
    }
    return levelTempo;
  }

  static int _tempoForSpeed(double speed, int levelTempo) {
    final bpm = (levelTempo * speed).round();
    return bpm < 1 ? 1 : bpm;
  }

  static double _clampSpeed(double speed) => speed.clamp(minSpeed, maxSpeed);

  static HandSelection _preferredHand(StageModel stage, AttemptRecord? latest) {
    final supported = stage.level.supportedHands;
    if (latest != null && supported.contains(latest.hand)) {
      return latest.hand;
    }
    if (supported.contains(HandSelection.both)) {
      return HandSelection.both;
    }
    return supported.first;
  }

  static StageModel? _findNextUnlockedStage(
    StageModel current,
    List<StageModel> allStages,
    Map<String, StageProgress> allProgress,
  ) {
    if (allStages.isEmpty) return null;
    final sorted = [...allStages]..sort((a, b) => a.order.compareTo(b.order));
    final currentIdx = sorted.indexWhere((s) => s.id == current.id);
    if (currentIdx == -1) return null;

    for (var i = currentIdx + 1; i < sorted.length; i++) {
      final candidate = sorted[i];
      if (allProgress[candidate.id]?.completed == true) continue;
      final unlocked = candidate.prerequisites.every(
        (id) => id == current.id || allProgress[id]?.completed == true,
      );
      if (unlocked) return candidate;
    }
    return null;
  }

  static String _formatRange((int, int) range) => range.$1 == range.$2
      ? 'bar ${range.$1 + 1}'
      : 'bars ${range.$1 + 1}–${range.$2 + 1}';

  static String _capitalize(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  static String _formatPhraseReason(_FocusRange focus) {
    final rangeLabel = _capitalize(_formatRange(focus.range));
    final detail = switch ((focus.hasMissed, focus.hasWrongPitch)) {
      (true, true) => 'had missed notes and unexpected pitches',
      (true, false) => 'had missed notes',
      (false, true) => 'had unexpected pitches',
      (false, false) => 'had errors',
    };
    if (focus.isRecurring) {
      return '$rangeLabel $detail across your last ${focus.attemptCount} attempts.';
    }
    return '$rangeLabel $detail in your last attempt.';
  }

  static String _formatGoal({
    required String scope,
    required int passes,
    required int tempo,
    required double accuracy,
  }) {
    final passText = switch (passes) {
      1 => 'once',
      2 => 'twice',
      _ => '$passes times',
    };
    final pct = (accuracy * 100).round();
    return 'Play $scope $passText at $tempo BPM with at least $pct% accuracy.';
  }
}

class _FocusRange {
  const _FocusRange({
    required this.range,
    required this.isRecurring,
    required this.attemptCount,
    required this.hasMissed,
    required this.hasWrongPitch,
  });

  final (int, int) range;
  final bool isRecurring;
  final int attemptCount;
  final bool hasMissed;
  final bool hasWrongPitch;
}
