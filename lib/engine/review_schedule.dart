import '../models/level_models.dart';

/// When a learned piece is worth playing again, so it is not forgotten.
///
/// The wait grows each time the whole piece is played well on or after the day
/// it was due, and starts over after a full run that went badly. Playing it
/// more often than that does no harm and changes nothing. There is no streak
/// to lose: a piece that is late is simply due.
abstract final class ReviewSchedule {
  /// Days to wait after each successful review in a row.
  static const waits = [1, 3, 7, 14, 30, 60];

  static DateTime _day(DateTime t) {
    final local = t.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static DateTime _after(DateTime day, int step) => DateTime(
    day.year,
    day.month,
    day.day + waits[step.clamp(0, waits.length - 1)],
  );

  /// The day a piece is next due, or null while it is still being learned.
  static DateTime? dueOn(StageProgress progress) {
    if (!progress.completed) return null;
    final runs = [
      for (final a in progress.history)
        if (a.isFullExercise) a,
    ]..sort((a, b) => a.date.compareTo(b.date));

    DateTime? due;
    var step = 0;
    for (final run in runs) {
      final day = _day(run.date);
      if (due == null) {
        // Learning it is the first time it is played well.
        if (run.result.passed) due = _after(day, 0);
      } else if (!run.result.passed) {
        step = 0;
        due = _after(day, 0);
      } else if (!day.isBefore(due)) {
        step++;
        due = _after(day, step);
      }
    }
    if (due != null) return due;
    // Learned before attempts were kept: go by the date it was cleared.
    final learned = progress.completedAt ?? progress.lastAttemptAt;
    return learned == null ? null : _after(_day(learned), 0);
  }

  static bool isDue(StageProgress progress, DateTime now) {
    final due = dueOn(progress);
    return due != null && !_day(now).isBefore(due);
  }

  /// Whole days since the piece was last played, or null if never.
  static int? daysSincePlayed(StageProgress progress, DateTime now) {
    final last = progress.lastAttemptAt;
    if (last == null) return null;
    return (_day(now).difference(_day(last)).inHours / 24).round();
  }
}
