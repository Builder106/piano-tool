import '../engine/continue_suggestion.dart';
import '../engine/review_schedule.dart';
import '../models/level_models.dart';
import '../practice/stage_controller.dart' show PracticePlan;
import '../practice/words.dart';

/// What the open page says to do with a piece, in a teacher's words: a note,
/// the button to press, and another way when there is one.
class NextStep {
  const NextStep({
    this.note,
    this.label = 'Start',
    this.plan = const PracticePlan(),
    this.other,
    this.openInstead,
  });

  final String? note;
  final String label;
  final PracticePlan plan;

  /// Plays the whole piece at full speed when the first button does less.
  final String? other;

  /// The next piece to turn to, once this one is learned.
  final ({String stageId, String title})? openInstead;

  factory NextStep.of(
    ContinueSuggestion? suggestion,
    StageProgress? progress,
    DateTime now, {
    List<StageModel> stages = const [],
  }) {
    if (progress != null && ReviewSchedule.isDue(progress, now)) {
      final days = ReviewSchedule.daysSincePlayed(progress, now);
      return NextStep(
        note: days == null || days < 1
            ? 'Play it once more so it stays with you.'
            : 'You last played it ${_ago(days)}. Play it once to keep it.',
        label: 'Play it once',
      );
    }
    if (suggestion == null || progress == null || progress.attempts == 0) {
      return const NextStep();
    }
    final speed = _nearest(suggestion.targetSpeed);
    final plan = PracticePlan(
      bars: suggestion.measureRange,
      speed: speed,
      mode: suggestion.mode,
      hand: suggestion.hand,
    );
    switch (suggestion.kind) {
      case ContinueActivityKind.practicePhrase:
        final range = suggestion.measureRange!;
        final bars = barsName(range);
        final it = range.$1 == range.$2 ? 'it' : 'them';
        final comes = range.$1 == range.$2 ? 'it comes' : 'they come';
        return NextStep(
          note: speed < 1
              ? '${capitalised(bars)} went wrong last time. Repeat $it at '
                    '${speedName(speed)} until $comes out right twice.'
              : '${capitalised(bars)} went wrong last time. Repeat $it until '
                    '$comes out right twice.',
          label: 'Practise $bars',
          plan: plan,
          other: 'Play it all',
        );
      case ContinueActivityKind.buildTempo:
        final last = progress.history.isEmpty ? null : progress.history.last;
        final faster = last?.result.passed ?? true;
        return NextStep(
          note: faster
              ? 'That speed is easy for you now. Try ${speedName(speed)}.'
              : 'Take it at ${speedName(speed)} this time and let it settle.',
          label: 'Play at ${(speed * 100).round()}%',
          plan: plan,
          other: speed < 1 ? 'Play at full speed' : null,
        );
      case ContinueActivityKind.fullRunAtTempo:
        return NextStep(
          note: progress.targetTempoReady
              ? 'You know this one. Play it for the pleasure of it.'
              : 'You are ready to play it all at full speed.',
          label: progress.completed ? 'Play it again' : 'Start',
        );
      case ContinueActivityKind.nextPiece:
        final next = stages
            .where((s) => s.id == suggestion.stageId)
            .firstOrNull;
        return NextStep(
          note: next == null
              ? 'You know this one.'
              : 'You know this one. ${next.title} is next.',
          label: 'Play it again',
          openInstead: next == null
              ? null
              : (stageId: next.id, title: next.title),
        );
      case ContinueActivityKind.firstRun:
        return const NextStep();
    }
  }

  static double _nearest(double speed) => const [
    0.5,
    0.75,
    1.0,
  ].reduce((a, b) => (a - speed).abs() <= (b - speed).abs() ? a : b);

  static String _ago(int days) => switch (days) {
    1 => 'yesterday',
    < 14 => '$days days ago',
    < 60 => '${days ~/ 7} weeks ago',
    _ => 'a while ago',
  };
}
