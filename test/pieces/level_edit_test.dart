import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/pieces/level_edit.dart';
import 'package:piano_tool/practice/paper_staff.dart';

void main() {
  final level = LevelRepository().getStage('stage_1')!.level;
  final notes = notesOf(level);

  test('writing the same notes back changes nothing that sounds', () {
    final again = LevelEdit.withNotes(level, notes);
    expect(notesOf(again), notes);
  });

  test('a new pitch forgets the old spelling and finger', () {
    final up = LevelEdit.pitched(notes.first, 1);
    expect(up.midiNote, 61);
    expect(up.finger, isNull);
    expect(up.alter, isNull);
    expect(LevelEdit.pitched(up, 500).midiNote, LevelEdit.highest);
  });

  test('a note moved over a bar line belongs to the new bar', () {
    var note = notes[3];
    expect(note.measureIndex, 0);
    note = LevelEdit.moved(level, note, 1);
    final after = LevelEdit.withNotes(level, [note]);
    expect(after.measures[0].notes, isEmpty);
    expect(after.measures[1].notes.single.measureIndex, 1);
    expect(after.measures[1].notes.single.beatIndex, 0);
  });

  test('a note stays inside the piece and keeps some length', () {
    expect(LevelEdit.moved(level, notes.first, -1).startBeat, 0);
    final last = notes.last;
    expect(LevelEdit.moved(level, last, 9).startBeat, last.startBeat);
    expect(LevelEdit.stretched(level, last, 9).durationBeats, 1);
    expect(LevelEdit.stretched(level, last, -9).durationBeats, 0.5);
  });

  test('a note changes hands and back', () {
    final left = LevelEdit.otherHand(notes.first);
    expect(left.voiceIndex, 1);
    expect(LevelEdit.otherHand(left).voiceIndex, 0);
  });
}
