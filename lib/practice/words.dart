import '../models/engine_models.dart';
import 'keys.dart';

export '../engine/results_observation.dart' show barsName;

/// "full speed", "three-quarter speed", "half speed", or the percentage.
String speedName(double speed) => switch ((speed * 100).round()) {
  100 => 'full speed',
  75 => 'three-quarter speed',
  50 => 'half speed',
  final p => '$p% speed',
};

/// "C", "C and E", "C, E and G".
String listNotes(List<int> midis) {
  final names = [for (final m in midis) noteName(m)];
  if (names.length <= 1) return names.join();
  return '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
}

String capitalised(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

/// What to say while the piece waits for a note.
String waitingWords(WaitingHint hint, {required bool fingers}) {
  final wanted = listNotes(hint.targetMidiNotes);
  final finger = hint.targetFingers.length == 1
      ? hint.targetFingers.single
      : null;
  final play = fingers && finger != null
      ? 'Play $wanted with finger $finger.'
      : 'Play $wanted.';
  return switch (hint.heardWrongMidiNote) {
    // The right letter in the wrong octave is worth saying as such.
    final heard? when hint.targetMidiNotes.any((m) => m % 12 == heard % 12) =>
      'That was another ${noteName(heard)}. Try the circled one.',
    final heard? => 'That was ${noteName(heard)}. $play',
    null => play,
  };
}

/// What to say after a pass over the repeated bars. [clean] counts the passes
/// in a row with every note right.
String passWords({
  required int right,
  required int total,
  required int clean,
}) => switch ((right == total, clean)) {
  (true, 1) => 'Every note. Once more like that.',
  (true, _) => '${_times(clean)} in a row. Ready for the whole piece.',
  (false, _) => '$right of $total that time. Keep going.',
};

String _times(int n) => switch (n) {
  2 => 'Twice',
  3 => 'Three times',
  _ => '$n times',
};
