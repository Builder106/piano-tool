import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/notation.dart';

void main() {
  test('treble steps count from the bottom line', () {
    expect(trebleStep(64), 0); // E4
    expect(trebleStep(60), -2); // middle C, on a ledger line
    expect(trebleStep(71), 4); // B4, the middle line
    expect(trebleStep(77), 8); // F5, the top line
  });

  test('black keys are sharps unless spelt as flats', () {
    expect(trebleStep(61), -2);
    expect(accidentalFor(61), Accidental.sharp);
    expect(trebleStep(61, alter: -1), -1);
    expect(accidentalFor(61, alter: -1), Accidental.flat);
    expect(accidentalFor(62), Accidental.none);
  });

  test('durations map to the nearest written value', () {
    expect(writtenValue(1), (value: NoteValue.quarter, dotted: false));
    expect(writtenValue(3), (value: NoteValue.half, dotted: true));
    expect(writtenValue(0.5), (value: NoteValue.eighth, dotted: false));
    expect(writtenValue(1, beatUnit: 8), (
      value: NoteValue.eighth,
      dotted: false,
    ));
  });

  test('ledger lines and stems', () {
    expect(ledgerSteps(-2), [-2]);
    expect(ledgerSteps(-4), [-2, -4]);
    expect(ledgerSteps(11), [10]);
    expect(ledgerSteps(3), isEmpty);
    expect(stemUp(3), isTrue);
    expect(stemUp(4), isFalse);
  });

  test('a note rings its line, or both lines round its space', () {
    expect(ringingLines(2), [1]);
    expect(ringingLines(3), [1, 2]);
    expect(ringingLines(-2), [0]);
    expect(ringingLines(9), [4]);
  });

  group('engraving', () {
    test('gaps in a bar become rests', () {
      final e = _engrave([_n(64, 1, 1)]);
      expect(
        [for (final x in e) (x.beat, x.isRest, x.written.value)],
        [
          (0.0, true, NoteValue.quarter),
          (1.0, false, NoteValue.quarter),
          (2.0, true, NoteValue.half),
        ],
      );
    });

    test('an empty bar gets one whole-bar rest', () {
      final e = _engrave([_n(64, 0, 4)], bars: 2);
      final rests = e.where((x) => x.isRest).toList();
      expect(rests, hasLength(1));
      expect(rests.single.wholeBar, isTrue);
      expect(rests.single.beat, 4.0);
    });

    test('a note across a barline is tied over it', () {
      final e = _engrave([
        _n(64, 3, 2),
      ], bars: 2).where((x) => !x.isRest).toList();
      expect(
        [for (final x in e) (x.beat, x.tiedToNext, x.tiedFromPrevious)],
        [(3.0, true, false), (4.0, false, true)],
      );
    });

    test('a length with no single value is split and tied', () {
      final e = _engrave([_n(64, 0, 2.5)]).where((x) => !x.isRest).toList();
      expect(
        [for (final x in e) x.written.value],
        [NoteValue.half, NoteValue.eighth],
      );
      expect(e.first.tiedToNext, isTrue);
    });

    test('eighths in the same beat share a beam; across beats they do not', () {
      final e = _engrave([
        _n(64, 0, 0.5),
        _n(65, 0.5, 0.5),
        _n(67, 1.5, 0.5),
        _n(69, 2, 0.5),
      ]).where((x) => !x.isRest).toList();
      expect(e[0].beam, isNotNull);
      expect(e[1].beam, e[0].beam);
      expect(e[2].beam, isNull);
      expect(e[3].beam, isNull);
    });

    test('a grand staff puts low notes on the bass staff', () {
      final e = _engrave([
        _n(72, 0, 4),
        _n(48, 0, 4),
      ], clef: LevelClef.grand).where((x) => !x.isRest).toList();
      expect({for (final x in e) x.midi: x.staff}, {72: 0, 48: 1});
    });

    test('a grand staff follows voices when the level assigns them', () {
      final e = _engrave([
        _n(64, 0, 4),
        _n(62, 0, 4, voice: 1),
      ], clef: LevelClef.grand).where((x) => !x.isRest).toList();
      expect({for (final x in e) x.midi: x.staff}, {64: 0, 62: 1});
    });

    test('bass staff steps count from G2', () {
      expect(staffStep(43, Clef.bass), 0);
      expect(staffStep(57, Clef.bass), 8);
      expect(staffStep(60, Clef.bass), 10);
    });

    test(
      '3/4 bar engraving handles dotted half, rests, barline ties, and beaming',
      () {
        final notes = [
          _nMeter(60, 0, 3, beatsPerMeasure: 3), // bar 0: dotted half
          _nMeter(62, 3, 0.5, beatsPerMeasure: 3), // bar 1: two beamed eighths
          _nMeter(64, 3.5, 0.5, beatsPerMeasure: 3),
          _nMeter(
            65,
            4,
            0.5,
            beatsPerMeasure: 3,
          ), // beat 1: separate beam group
          _nMeter(67, 4.5, 0.5, beatsPerMeasure: 3),
          _nMeter(
            69,
            5,
            2,
            beatsPerMeasure: 3,
          ), // tied across barline at beat 6
        ];
        final e = engrave(
          _levelMeter(notes, beatsPerMeasure: 3, beatUnit: 4, bars: 3),
          notes,
        );

        final bar0Note = e.singleWhere((x) => !x.isRest && x.beat == 0);
        expect(bar0Note.written, (value: NoteValue.half, dotted: true));

        final bar1Eighths = e
            .where((x) => !x.isRest && x.beat >= 3 && x.beat < 5)
            .toList();
        expect(bar1Eighths[0].beam, isNotNull);
        expect(bar1Eighths[1].beam, bar1Eighths[0].beam);
        expect(bar1Eighths[2].beam, isNotNull);
        expect(bar1Eighths[3].beam, bar1Eighths[2].beam);
        expect(bar1Eighths[2].beam, isNot(bar1Eighths[0].beam));

        final tied = e.where((x) => !x.isRest && x.beat >= 5).toList();
        expect(
          [
            for (final x in tied)
              (x.beat, x.beats, x.tiedToNext, x.tiedFromPrevious),
          ],
          [(5.0, 1.0, true, false), (6.0, 1.0, false, true)],
        );

        final rests = e.where((x) => x.isRest).toList();
        expect(
          [for (final r in rests) (r.beat, r.beats, r.written.value)],
          [(7.0, 2.0, NoteValue.half)],
        );
      },
    );

    test('3/4 empty bar gets a whole-bar rest spanning 3 beats', () {
      final notes = [_nMeter(60, 0, 3, beatsPerMeasure: 3)];
      final e = engrave(
        _levelMeter(notes, beatsPerMeasure: 3, beatUnit: 4, bars: 2),
        notes,
      );
      final rest = e.singleWhere((x) => x.isRest);
      expect(rest.wholeBar, isTrue);
      expect(rest.beat, 3.0);
      expect(rest.beats, 3.0);
    });

    test(
      '6/8 beams eighths in groups of three and does not beam across beat 3',
      () {
        final notes = [
          for (var b = 0; b < 6; b++)
            _nMeter(60 + b, b.toDouble(), 1, beatsPerMeasure: 6),
        ];
        final e = engrave(
          _levelMeter(notes, beatsPerMeasure: 6, beatUnit: 8, bars: 1),
          notes,
        ).where((x) => !x.isRest).toList();

        expect(e, hasLength(6));
        for (final x in e) {
          expect(x.written, (value: NoteValue.eighth, dotted: false));
        }
        expect(e[0].beam, isNotNull);
        expect(e[1].beam, e[0].beam);
        expect(e[2].beam, e[0].beam);
        expect(e[3].beam, isNotNull);
        expect(e[4].beam, e[3].beam);
        expect(e[5].beam, e[3].beam);
        expect(e[3].beam, isNot(e[0].beam));
      },
    );

    test(
      '6/8 splits rests at the middle of the bar and supports dotted-quarter values',
      () {
        final notes = [
          _nMeter(
            60,
            0,
            1,
            beatsPerMeasure: 6,
          ), // bar 0: eighth at beat 0, rest beats 1..6
          _nMeter(
            64,
            6,
            3,
            beatsPerMeasure: 6,
          ), // bar 1: dotted quarter at beat 6, rest beats 9..12
        ];
        final e = engrave(
          _levelMeter(notes, beatsPerMeasure: 6, beatUnit: 8, bars: 3),
          notes,
        );

        final bar0Rests = e.where((x) => x.isRest && x.beat < 6).toList();
        expect(
          [for (final r in bar0Rests) (r.beat, r.beats, r.written)],
          [
            (1.0, 2.0, (value: NoteValue.quarter, dotted: false)),
            (3.0, 3.0, (value: NoteValue.quarter, dotted: true)),
          ],
        );

        final bar1Note = e.singleWhere((x) => !x.isRest && x.beat == 6);
        expect(bar1Note.written, (value: NoteValue.quarter, dotted: true));
        final bar1Rest = e.singleWhere(
          (x) => x.isRest && x.beat >= 6 && x.beat < 12,
        );
        expect(bar1Rest.written, (value: NoteValue.quarter, dotted: true));
        expect(bar1Rest.beat, 9.0);

        final bar2Rest = e.singleWhere((x) => x.isRest && x.beat >= 12);
        expect(bar2Rest.wholeBar, isTrue);
        expect(bar2Rest.beat, 12.0);
        expect(bar2Rest.beats, 6.0);
      },
    );

    test('6/8 ties notes across the barline at beat 6', () {
      final notes = [_nMeter(64, 4, 4, beatsPerMeasure: 6)];
      final e = engrave(
        _levelMeter(notes, beatsPerMeasure: 6, beatUnit: 8, bars: 2),
        notes,
      ).where((x) => !x.isRest).toList();

      expect(
        [
          for (final x in e)
            (
              x.beat,
              x.beats,
              x.written.value,
              x.tiedToNext,
              x.tiedFromPrevious,
            ),
        ],
        [
          (4.0, 2.0, NoteValue.quarter, true, false),
          (6.0, 2.0, NoteValue.quarter, false, true),
        ],
      );
    });
  });
}

LevelNote _nMeter(
  int midi,
  double beat,
  double beats, {
  required int beatsPerMeasure,
  int voice = 0,
}) => LevelNote(
  midiNote: midi,
  startBeat: beat,
  durationBeats: beats,
  measureIndex: beat ~/ beatsPerMeasure,
  beatIndex: (beat % beatsPerMeasure).floor(),
  voiceIndex: voice,
);

LevelModel _levelMeter(
  List<LevelNote> notes, {
  required int beatsPerMeasure,
  required int beatUnit,
  int bars = 1,
  LevelClef clef = LevelClef.treble,
}) => LevelModel(
  id: 'fixture_${beatsPerMeasure}_$beatUnit',
  title: 'Fixture $beatsPerMeasure/$beatUnit',
  description: '',
  tempo: 90,
  beatsPerMeasure: beatsPerMeasure,
  beatUnit: beatUnit,
  totalMeasures: bars,
  clef: clef,
  measures: [
    for (var m = 0; m < bars; m++)
      LevelMeasure(
        index: m,
        startBeat: (m * beatsPerMeasure).toDouble(),
        beatsPerMeasure: beatsPerMeasure,
        notes: [
          for (final n in notes)
            if (n.measureIndex == m) n,
        ],
      ),
  ],
);

LevelNote _n(int midi, double beat, double beats, {int voice = 0}) => LevelNote(
  midiNote: midi,
  startBeat: beat,
  durationBeats: beats,
  measureIndex: beat ~/ 4,
  beatIndex: (beat % 4).floor(),
  voiceIndex: voice,
);

LevelModel _level(
  List<LevelNote> notes, {
  int bars = 1,
  LevelClef clef = LevelClef.treble,
}) => LevelModel(
  id: 'fixture',
  title: 'Fixture',
  description: '',
  tempo: 90,
  beatsPerMeasure: 4,
  totalMeasures: bars,
  clef: clef,
  measures: [
    for (var m = 0; m < bars; m++)
      LevelMeasure(
        index: m,
        startBeat: m * 4.0,
        beatsPerMeasure: 4,
        notes: [
          for (final n in notes)
            if (n.measureIndex == m) n,
        ],
      ),
  ],
);

List<Engraved> _engrave(
  List<LevelNote> notes, {
  int bars = 1,
  LevelClef clef = LevelClef.treble,
}) => engrave(_level(notes, bars: bars, clef: clef), notes);
