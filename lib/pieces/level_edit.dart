import 'dart:math' as math;

import '../models/level_models.dart';

/// Correcting a piece by hand, one note at a time. The notes are the sounding
/// ones in playing order, as `notesOf` lists them; every change gives back a
/// new piece with its bars rebuilt around the notes.
abstract final class LevelEdit {
  /// The shortest step a note can be moved or stretched by: half a beat.
  static const step = 0.5;
  static const lowest = 21;
  static const highest = 108;

  static double _beats(LevelModel level) => level.measures.isEmpty
      ? 0
      : [
          for (final m in level.measures) m.startBeat + m.beatsPerMeasure,
        ].reduce(math.max);

  /// The piece with [notes] written into its bars. A note belongs to the bar
  /// it starts in, whatever bar it was in before.
  static LevelModel withNotes(LevelModel level, List<LevelNote> notes) {
    final measures = [
      for (final m in level.measures)
        m.copyWith(
          notes: [
            for (final n in notes)
              if (n.startBeat >= m.startBeat &&
                  n.startBeat < m.startBeat + m.beatsPerMeasure)
                n.copyWith(
                  measureIndex: m.index,
                  beatIndex: (n.startBeat - m.startBeat).floor(),
                ),
          ]..sort((a, b) => a.startBeat.compareTo(b.startBeat)),
        ),
    ];
    return level.copyWith(measures: measures);
  }

  static LevelNote pitched(LevelNote note, int semitones) => note.copyWith(
    midiNote: (note.midiNote + semitones).clamp(lowest, highest),
    // How it was spelled, and which finger took it, belonged to the old key.
    alter: null,
    finger: null,
  );

  /// Starts [note] earlier or later by [by] beats, keeping it in the piece.
  static LevelNote moved(LevelModel level, LevelNote note, double by) =>
      note.copyWith(
        startBeat: (note.startBeat + by).clamp(
          0,
          math.max(0, _beats(level) - note.durationBeats),
        ),
      );

  /// Holds [note] for longer or less by [by] beats, never past the end.
  static LevelNote stretched(LevelModel level, LevelNote note, double by) {
    final room = _beats(level) - note.startBeat;
    final longest = math.max(room, math.min(step, note.durationBeats));
    return note.copyWith(
      durationBeats: (note.durationBeats + by).clamp(
        math.min(step, note.durationBeats),
        longest,
      ),
    );
  }

  static LevelNote otherHand(LevelNote note) =>
      note.copyWith(voiceIndex: note.voiceIndex > 0 ? 0 : 1);
}
