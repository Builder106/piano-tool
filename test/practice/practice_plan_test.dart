import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/audio/tone_synthesizer.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/data/settings_repository.dart';
import 'package:piano_tool/models/audio_models.dart';
import 'package:piano_tool/models/engine_models.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/paper_staff.dart';
import 'package:piano_tool/practice/practice_screen.dart';
import 'package:piano_tool/practice/practice_setup.dart';
import 'package:piano_tool/practice/stage_controller.dart';
import 'package:piano_tool/practice/words.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Silent implements AudioTonePlayer {
  @override
  Future<void> open() async {}
  @override
  Future<void> playWav(Uint8List wavBytes) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}

PitchEvent _key(int midi) => PitchEvent(
  frequency: 1,
  confidence: 1,
  midiNote: midi,
  timestamp: 0,
  volume: 0.8,
  struck: true,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProviderContainer harness({
    AppSettings settings = const AppSettings(
      inputSource: PracticeInputSource.touch,
    ),
  }) {
    final container = ProviderContainer(
      overrides: [
        levelRepositoryProvider.overrideWith(
          (ref) => SynchronousFuture(LevelRepository()),
        ),
        audioSynthesizerProvider.overrideWithValue(
          AudioSynthesizer(player: _Silent()),
        ),
        settingsProvider.overrideWith(
          () => SettingsNotifier(initialSettings: settings),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('a plan lays out bars, speed and mode, and begins with them', () async {
    final c = harness();
    final practice = c.read(stageControllerProvider('stage_1').notifier);
    practice.prepare(
      const PracticePlan(bars: (1, 2), speed: 0.75, mode: PracticeMode.waiting),
    );
    var ui = c.read(stageControllerProvider('stage_1'));
    expect(ui.chosenBars, (1, 2));
    expect(ui.speed, 0.75);
    expect(ui.isWaitingMode, isTrue);
    expect(ui.loopRange, isNull, reason: 'nothing plays until Start');

    await practice.begin();
    ui = c.read(stageControllerProvider('stage_1'));
    expect(ui.loopRange, (1, 2));
    expect(ui.status, StageEngineStatus.playing);

    practice.stopLoop();
    expect(c.read(stageControllerProvider('stage_1')).chosenBars, isNull);
    practice.stop();
  });

  test('opening a piece again puts the last visit away', () async {
    final c = harness();
    final practice = c.read(stageControllerProvider('stage_1').notifier);
    practice.prepare(
      const PracticePlan(bars: (0, 0), speed: 0.5, mode: PracticeMode.waiting),
    );
    await practice.begin();
    practice.onPitch(_key(60));
    practice.stop();
    practice.prepare();
    final ui = c.read(stageControllerProvider('stage_1'));
    expect(ui.chosenBars, isNull);
    expect(ui.loopRange, isNull);
    expect(ui.speed, 1);
    expect(ui.isWaitingMode, isFalse);
    expect(ui.noteStates, everyElement(NoteState.upcoming));
  });

  test(
    'a repeated bar starts clean, and so does the whole piece after',
    () async {
      final c = harness();
      final practice = c.read(stageControllerProvider('stage_1').notifier);
      practice.prepare(
        const PracticePlan(bars: (0, 0), mode: PracticeMode.waiting),
      );
      await practice.begin();
      bool played(NoteState s) =>
          s != NoteState.upcoming && s != NoteState.active;
      List<NoteState> states() =>
          c.read(stageControllerProvider('stage_1')).noteStates;

      practice.onPitch(_key(60));
      practice.onPitch(_key(62));
      expect(states().where(played), hasLength(2));
      practice.onPitch(_key(64));
      practice.onPitch(_key(65));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(states().where(played), isEmpty, reason: 'second time round');

      practice.onPitch(_key(60));
      practice.stopLoop();
      await practice.begin();
      expect(states().where(played), isEmpty, reason: 'the whole piece');
      practice.stop();
    },
  );

  test('the first bar tapped is picked, the next stretches the range', () {
    expect(pickBar(null, 2), (2, 2));
    expect(pickBar((2, 2), 4), (2, 4));
    expect(pickBar((2, 2), 0), (0, 2));
  });

  test('the click stays off while the microphone listens', () {
    const on = AppSettings(
      metronomeEnabled: true,
      inputSource: PracticeInputSource.microphone,
    );
    expect(on.toStageEngineConfig().metronomeEnabled, isFalse);
    expect(
      on
          .copyWith(inputSource: PracticeInputSource.touch)
          .toStageEngineConfig()
          .metronomeEnabled,
      isTrue,
    );
  });

  test('a quick eighth-note beat gets as much time as a quarter', () {
    const settings = AppSettings();
    final quarters = settings.toStageEngineConfig();
    final eighths = settings.toStageEngineConfig(beatUnit: 8);
    expect(eighths.perfectWindow, quarters.perfectWindow * 2);
  });

  test('count-in and click are remembered', () async {
    final c = harness();
    final settings = c.read(settingsProvider.notifier);
    await settings.setCountIn(true);
    await settings.setMetronome(true);
    final saved = await SettingsRepository().read();
    expect(saved.countInEnabled, isTrue);
    expect(saved.metronomeEnabled, isTrue);
  });

  test('quick notes are written wide enough to stay apart', () {
    LevelNote at(double beat) => LevelNote(
      midiNote: 60,
      startBeat: beat,
      durationBeats: 0.25,
      measureIndex: 0,
      beatIndex: 0,
    );
    expect(closestNotes([at(0), at(1), at(2)]), 1);
    expect(closestNotes([at(1.5), at(0), at(1.5), at(1.25)]), 0.25);
    expect(closestNotes([]), 1);
    const area = Rect.fromLTWH(0, 0, 800, 400);
    final plain = StaffLayout.fit(area);
    final quick = StaffLayout.fit(area, closest: 0.25);
    // A note head is about 1.2 staff spaces wide.
    expect(plain.pxPerBeat, greaterThan(plain.space * 1.2));
    expect(quick.pxPerBeat * 0.25, greaterThan(quick.space * 1.2));
  });

  test('passes and waits are put in plain words', () {
    expect(passWords(right: 3, total: 4, clean: 0), contains('3 of 4'));
    expect(passWords(right: 4, total: 4, clean: 2), contains('Twice in a row'));
    expect(
      waitingWords(
        const WaitingHint(
          targetBeat: 0,
          targetMidiNotes: [62],
          targetFingers: [2],
          heardWrongMidiNote: 65,
          hintText: '',
        ),
        fingers: true,
      ),
      'That was F. Play D with finger 2.',
    );
    expect(barsName((0, 0)), 'bar 1');
    expect(barsName((0, 1)), 'bars 1 and 2');
    expect(barsName((0, 3)), 'bars 1 to 4');
  });

  testWidgets('bars are picked, repeated, and left from the page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = harness();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: PracticeScreen(stageId: 'stage_1')),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Set up'));
    await tester.pump();
    await tester.tap(find.text('Wait for me'));
    await tester.pump();
    final practice = c.read(stageControllerProvider('stage_1').notifier);
    practice.chooseBars((0, 0));
    await tester.pump();
    await tester.tap(find.text('Start').first);
    await tester.pump();

    for (var pass = 0; pass < 2; pass++) {
      for (final midi in [60, 62, 64, 65]) {
        practice.onPitch(_key(midi));
        await tester.pump();
      }
    }
    await tester.pump();
    expect(find.text('Twice in a row. Ready for the whole piece.'), findsOne);
    await tester.tap(find.text('Play the whole piece'));
    await tester.pump();
    expect(c.read(stageControllerProvider('stage_1')).loopRange, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
