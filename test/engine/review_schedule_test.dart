import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/engine/review_schedule.dart';
import 'package:piano_tool/models/level_models.dart';

AttemptRecord run(DateTime date, {bool passed = true, bool full = true}) =>
    AttemptRecord(
      exercise: 'a',
      startMeasure: full ? null : 0,
      endMeasure: full ? null : 0,
      tempo: 60,
      result: AttemptResult(
        accuracy: passed ? 1 : 0.5,
        score: 0,
        passed: passed,
      ),
      date: date,
    );

StageProgress learned(List<AttemptRecord> history) => StageProgress(
  stageId: 'a',
  completed: true,
  attempts: history.length,
  lastAttemptAt: history.isEmpty ? null : history.last.date,
  history: history,
);

void main() {
  DateTime day(int d, [int hour = 18]) => DateTime(2026, 3, d, hour);

  test('a piece still being learned is never due', () {
    final p = StageProgress(stageId: 'a', history: [run(day(1))]);
    expect(ReviewSchedule.dueOn(p), isNull);
    expect(ReviewSchedule.isDue(p, day(30)), isFalse);
  });

  test('it is due the day after it is learned, whatever the hour', () {
    final p = learned([run(day(1, 23))]);
    expect(ReviewSchedule.isDue(p, day(1, 23)), isFalse);
    expect(ReviewSchedule.isDue(p, day(2, 1)), isTrue);
  });

  test('each good review waits longer than the last', () {
    final history = [run(day(1)), run(day(2)), run(day(5))];
    expect(ReviewSchedule.dueOn(learned(history)), DateTime(2026, 3, 12));
  });

  test('playing it early changes nothing', () {
    final p = learned([run(day(1)), run(day(2)), run(day(3))]);
    expect(ReviewSchedule.dueOn(p), DateTime(2026, 3, 5));
  });

  test('a bad full run starts the waits over; a few bars do not', () {
    final base = [run(day(1)), run(day(2)), run(day(5))];
    expect(
      ReviewSchedule.dueOn(learned([...base, run(day(12), passed: false)])),
      DateTime(2026, 3, 13),
    );
    expect(
      ReviewSchedule.dueOn(
        learned([...base, run(day(12), passed: false, full: false)]),
      ),
      DateTime(2026, 3, 12),
    );
  });

  test('progress saved before attempts were kept still comes back', () {
    final p = StageProgress(
      stageId: 'a',
      completed: true,
      completedAt: day(1),
      lastAttemptAt: day(4),
    );
    expect(ReviewSchedule.dueOn(p), DateTime(2026, 3, 2));
    expect(ReviewSchedule.daysSincePlayed(p, day(9, 1)), 5);
  });
}
