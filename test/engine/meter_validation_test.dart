import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/engine/stage_engine.dart';
import 'package:piano_tool/models/audio_models.dart';
import 'package:piano_tool/models/engine_models.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/notation.dart';
import 'package:piano_tool/practice/stage_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Representative backend-quantized 3/4 waltz JSON (120 quarter-note BPM).
Map<String, dynamic> _quantizedWaltz34Json() => {
  'id': 'imported_waltz_34',
  'title': 'Waltz 3/4',
  'description': 'Imported from audio',
  'tempo': 120,
  'beatsPerMeasure': 3,
  'beatUnit': 4,
  'totalMeasures': 2,
  'clef': 'treble',
  'measures': [
    {
      'index': 0,
      'startBeat': 0.0,
      'beatsPerMeasure': 3,
      'notes': [
        {
          'midiNote': 60,
          'startBeat': 0.0,
          'durationBeats': 1.0,
          'measureIndex': 0,
          'beatIndex': 0,
        },
        {
          'midiNote': 64,
          'startBeat': 1.0,
          'durationBeats': 1.0,
          'measureIndex': 0,
          'beatIndex': 1,
        },
        {
          'midiNote': 67,
          'startBeat': 2.0,
          'durationBeats': 1.0,
          'measureIndex': 0,
          'beatIndex': 2,
        },
      ],
    },
    {
      'index': 1,
      'startBeat': 3.0,
      'beatsPerMeasure': 3,
      'notes': [
        {
          'midiNote': 62,
          'startBeat': 3.0,
          'durationBeats': 1.0,
          'measureIndex': 1,
          'beatIndex': 0,
        },
        {
          'midiNote': 65,
          'startBeat': 4.0,
          'durationBeats': 2.0,
          'measureIndex': 1,
          'beatIndex': 1,
        },
      ],
    },
  ],
};

/// Representative backend-quantized 6/8 jig JSON (auto-detected dotted-quarter
/// 120 BPM scaled to 360 eighth-note BPM).
Map<String, dynamic> _quantizedJig68Json() => {
  'id': 'imported_jig_68',
  'title': 'Jig 6/8',
  'description': 'Imported from audio',
  'tempo': 360,
  'beatsPerMeasure': 6,
  'beatUnit': 8,
  'totalMeasures': 2,
  'clef': 'treble',
  'measures': [
    {
      'index': 0,
      'startBeat': 0.0,
      'beatsPerMeasure': 6,
      'notes': [
        for (var b = 0; b < 6; b++)
          {
            'midiNote': 60 + b,
            'startBeat': b.toDouble(),
            'durationBeats': 1.0,
            'measureIndex': 0,
            'beatIndex': b,
          },
      ],
    },
    {
      'index': 1,
      'startBeat': 6.0,
      'beatsPerMeasure': 6,
      'notes': [
        {
          'midiNote': 72,
          'startBeat': 6.0,
          'durationBeats': 3.0,
          'measureIndex': 1,
          'beatIndex': 0,
        },
      ],
    },
  ],
};

PitchEvent _strike(int midi, {double timestamp = 0.0}) => PitchEvent(
  frequency: 440.0,
  confidence: 1.0,
  midiNote: midi,
  timestamp: timestamp,
  volume: 1.0,
  struck: true,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('3/4 meter end-to-end validation', () {
    test(
      'quantized JSON deserializes, engraves, counts in, and scores accurately',
      () {
        final level = LevelModel.fromJson(_quantizedWaltz34Json());
        final notes = [for (final m in level.measures) ...m.notes];

        // Notation: bar 1 has quarter + half (no spurious rests).
        final engraved = engrave(level, notes);
        expect(engraved.where((x) => x.isRest), isEmpty);
        final bar1Half = engraved.singleWhere((x) => x.beat == 4.0);
        expect(bar1Half.written, (value: NoteValue.half, dotted: false));

        // Count-in: 3 beats (-3, -2, -1) with downbeat, regular, regular.
        final engine = StageEngine(
          level: level,
          config: const StageEngineConfig(countInEnabled: true),
        );
        addTearDown(engine.dispose);
        final emitted =
            <
              ({
                double beat,
                int measure,
                int beatIn,
                MetronomeBeatType type,
                bool countIn,
              })
            >[];
        engine.events.listen((e) {
          e.whenOrNull(
            beat: (beat, type, measure, beatIn, isCountIn) {
              emitted.add((
                beat: beat,
                measure: measure,
                beatIn: beatIn,
                type: type,
                countIn: isCountIn,
              ));
            },
          );
        });

        engine.start();
        expect(engine.isCountingIn, isTrue);
        expect(engine.state.currentBeat, -3.0);
        expect(engine.countInBeat, 1);
        expect(engine.countInTotalBeats, 3);

        // Input during count-in is ignored.
        engine.processPitchEvent(_strike(60));
        expect(engine.state.hitCount, 0);
        expect(engine.state.missCount, 0);

        // Seek clears both engine getter and state snapshot.
        engine.seekToBeat(0.0);
        expect(engine.isCountingIn, isFalse);
        expect(engine.countInBeat, isNull);
        expect(engine.state.isCountingIn, isFalse);
        expect(engine.state.countInBeat, isNull);

        // Timed scoring across measure 0 and measure 1.
        engine.processPitchEvent(_strike(60)); // perfect at 0.0
        engine.seekToBeat(1.15);
        engine.processPitchEvent(_strike(64)); // good at 1.0
        engine.seekToBeat(2.25);
        engine.processPitchEvent(_strike(67)); // okay at 2.0
        engine.seekToBeat(3.0);
        engine.processPitchEvent(_strike(61)); // wrong pitch for 62 in bar 1
        engine.seekToBeat(4.0);
        engine.processPitchEvent(_strike(65)); // perfect in bar 1

        expect(engine.state.hitCount, 4);
        expect(engine.state.perfectCount, 2);
        expect(engine.state.goodCount, 1);
        expect(engine.state.okayCount, 1);
        expect(engine.state.missCount, 1);
        expect(engine.state.noteResults[3]?.isWrongPitch, isTrue);

        final detail = AttemptDetail.fromResults(
          allNotes: engine.allNotes,
          noteResults: engine.noteResults,
          handSelection: HandSelection.both,
        );
        expect(detail.wrongPitchMeasureIndices, [1]);
        expect(detail.mostMissedMeasure, 1);
      },
    );

    test(
      'loop count-in starting at measure 1 tracks beats 1..3 and marks measureIndex -1',
      () {
        final level = LevelModel.fromJson(_quantizedWaltz34Json());
        final engine = StageEngine(
          level: level,
          config: const StageEngineConfig(countInEnabled: true),
        );
        addTearDown(engine.dispose);
        final beats =
            <({double beat, int measure, int beatIn, bool countIn})>[];
        engine.events.listen((e) {
          e.whenOrNull(
            beat: (beat, _, measure, beatIn, isCountIn) {
              beats.add((
                beat: beat,
                measure: measure,
                beatIn: beatIn,
                countIn: isCountIn,
              ));
            },
          );
        });

        engine.playLoop(3.0, 6.0);
        expect(engine.isCountingIn, isTrue);
        expect(engine.state.currentBeat, 0.0);
        expect(engine.countInBeat, 1);
        expect(engine.countInTotalBeats, 3);
        expect(engine.state.isCountingIn, isTrue);
        expect(engine.state.countInBeat, 1);

        // Pitch events during loop count-in at non-negative beat must be ignored.
        engine.processPitchEvent(_strike(62));
        expect(engine.state.hitCount, 0);
        expect(engine.state.missCount, 0);

        engine.stop();
      },
    );

    test('waiting mode reports 3/4 measure/beat hints without timed score', () {
      final level = LevelModel.fromJson(_quantizedWaltz34Json());
      final engine = StageEngine(
        level: level,
        config: const StageEngineConfig(
          practiceMode: PracticeMode.waiting,
          countInEnabled: true,
        ),
      );
      addTearDown(engine.dispose);

      engine.start();
      expect(engine.isCountingIn, isFalse);
      expect(engine.state.waitingHint?.measureIndex, 0);
      expect(engine.state.waitingHint?.beatIndex, 0);

      for (final midi in [60, 64, 67]) {
        engine.processPitchEvent(_strike(midi));
      }
      expect(engine.state.waitingHint?.measureIndex, 1);
      expect(engine.state.waitingHint?.beatIndex, 0);
      expect(engine.state.score, 0);
      expect(engine.state.hitCount, 3);
    });
  });

  group('6/8 meter end-to-end validation', () {
    test(
      'quantized JSON deserializes, beams in 3s, splits bar 1 rest, counts in 6, and scores',
      () {
        final level = LevelModel.fromJson(_quantizedJig68Json());
        final notes = [for (final m in level.measures) ...m.notes];

        // Notation: bar 0 beams [0,1,2] and [3,4,5]; bar 1 has dotted-quarter + dotted-quarter rest.
        final engraved = engrave(level, notes);
        final bar0 = engraved.where((x) => !x.isRest && x.beat < 6).toList();
        expect(bar0[0].beam, isNotNull);
        expect(bar0[1].beam, bar0[0].beam);
        expect(bar0[2].beam, bar0[0].beam);
        expect(bar0[3].beam, isNotNull);
        expect(bar0[4].beam, bar0[3].beam);
        expect(bar0[5].beam, bar0[3].beam);
        expect(bar0[3].beam, isNot(bar0[0].beam));

        final bar1Rest = engraved.singleWhere((x) => x.isRest);
        expect(bar1Rest.beat, 9.0);
        expect(bar1Rest.written, (value: NoteValue.quarter, dotted: true));

        // Count-in: 6 beats starting at -6.0 with downbeat at beat -6.
        final engine = StageEngine(
          level: level,
          config: const StageEngineConfig(countInEnabled: true),
        );
        addTearDown(engine.dispose);
        final countInBeats =
            <({double beat, MetronomeBeatType type, bool isCountIn})>[];
        engine.onBeat = (beat, type, isCountIn) {
          countInBeats.add((beat: beat, type: type, isCountIn: isCountIn));
        };

        engine.start();
        expect(engine.isCountingIn, isTrue);
        expect(engine.state.currentBeat, -6.0);
        expect(engine.countInBeat, 1);
        expect(engine.countInTotalBeats, 6);
        expect(countInBeats.single.beat, -6.0);
        expect(countInBeats.single.type, MetronomeBeatType.downbeat);
        expect(countInBeats.single.isCountIn, isTrue);

        // Input during count-in is ignored.
        engine.processPitchEvent(_strike(60));
        expect(engine.state.hitCount, 0);

        // Seek to bar 0 and hit all 6 eighths, then miss bar 1 note.
        for (var b = 0; b < 6; b++) {
          engine.seekToBeat(b.toDouble());
          engine.processPitchEvent(_strike(60 + b));
        }
        engine.seekToBeat(6.6); // past miss window of beat 6.0

        expect(engine.state.hitCount, 6);
        expect(engine.state.perfectCount, 6);
        expect(engine.state.missCount, 1);
        expect(engine.state.noteResults[6]?.isMissed, isTrue);

        final detail = AttemptDetail.fromResults(
          allNotes: engine.allNotes,
          noteResults: engine.noteResults,
          handSelection: HandSelection.both,
        );
        expect(detail.missedMeasureIndices, [1]);
        expect(detail.mostMissedMeasure, 1);
        expect(detail.totalNotes, 7);
        expect(detail.hitNotes, 6);
      },
    );

    test(
      'StageController syncs loop count-in at measure 1 for 6/8 and describes it',
      () {
        final level = LevelModel.fromJson(_quantizedJig68Json());
        final repo = LevelRepository()..addImportedLevel(level);
        final stageId = 'imported_${level.id}';
        final container = ProviderContainer(
          overrides: [
            audioGrantedProvider.overrideWith((ref) async => true),
            levelRepositoryProvider.overrideWith(
              (ref) => SynchronousFuture(repo),
            ),
          ],
        );
        addTearDown(container.dispose);

        final ctrl = container.read(stageControllerProvider(stageId).notifier);
        ctrl.setCountIn(true);
        ctrl.loopBar(1);

        final s = container.read(stageControllerProvider(stageId));
        expect(s.isCountingIn, isTrue);
        expect(s.currentBeat, 0.0);
        expect(s.countInBeat, 1);
        expect(s.countInTotalBeats, 6);
        expect(s.accessibleDescription, contains('Count-in: Beat 1 of 6'));

        ctrl.seekTo(6.0);
        final after = container.read(stageControllerProvider(stageId));
        expect(after.isCountingIn, isFalse);
        expect(after.countInBeat, isNull);
        expect(after.accessibleDescription, contains('Measure 2, beat 1'));
      },
    );

    test(
      'repeating a 6/8 bar loop resets results without inheriting prior hits',
      () {
        final level = LevelModel.fromJson(_quantizedJig68Json());
        final engine = StageEngine(level: level);
        addTearDown(engine.dispose);

        engine.playLoop(0.0, 6.0);
        engine.processPitchEvent(_strike(60));
        expect(engine.state.hitCount, 1);
        expect(engine.state.score, greaterThan(0));

        // Restart loop on the same measure: fresh attempt, zero inherited score/hits.
        engine.playLoop(0.0, 6.0);
        expect(engine.state.hitCount, 0);
        expect(engine.state.score, 0);
        expect(engine.state.noteStates[0], NoteState.active);
        expect(engine.state.noteResults.containsKey(0), isFalse);
      },
    );
  });
}
