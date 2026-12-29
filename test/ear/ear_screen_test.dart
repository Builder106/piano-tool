import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/audio/tone_synthesizer.dart';
import 'package:piano_tool/data/ear_repository.dart';
import 'package:piano_tool/data/settings_repository.dart';
import 'package:piano_tool/ear/ear_screen.dart';
import 'package:piano_tool/engine/ear_training.dart';
import 'package:piano_tool/practice/keys.dart';
import 'package:piano_tool/services/touch_keys.dart';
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

void main() {
  Future<ProviderContainer> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        audioSynthesizerProvider.overrideWithValue(
          AudioSynthesizer(player: _Silent()),
        ),
        settingsProvider.overrideWith(
          () => SettingsNotifier(
            initialSettings: const AppSettings(
              inputSource: PracticeInputSource.touch,
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: EarScreen(random: math.Random(7))),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  /// The questions the screen will ask, from the same seed.
  List<EarQuestion> asked() =>
      EarTraining(random: math.Random(7)).round(DateTime.now());

  testWidgets('a round is played, marked and remembered', (tester) async {
    final container = await open(tester);
    final keys = container.read(touchKeysProvider);
    final questions = asked();

    Future<void> press(int midi) async {
      keys.press(midi);
      await tester.pump();
      await tester.pump();
    }

    await tester.tap(find.text('Play the notes'));
    await tester.pump();
    expect(find.text('Which came second?'), findsOne);

    for (final (i, q) in questions.indexed) {
      // The first note again is not an answer.
      await press(q.first);
      expect(find.text('Not quite.'), findsNothing);
      if (i == 0) {
        final wrong = q.second == 72 ? 60 : 72;
        await press(wrong == q.first ? 61 : wrong);
        expect(find.text('Not quite.'), findsOne);
      }
      await press(q.second);
      expect(find.text('Yes, ${noteName(q.second)}.'), findsOne);
      await tester.tap(
        find.text(i == questions.length - 1 ? 'See how you did' : 'Next one'),
      );
      await tester.pump();
    }

    expect(find.text('5/6'), findsOne);
    expect(find.textContaining('was the tricky one'), findsOne);
    final memory = await tester.runAsync(
      () => container.read(earRepositoryProvider).read(),
    );
    expect(memory, isNotEmpty);

    await tester.tap(find.text('Another round'));
    await tester.pump();
    expect(find.text('Play the notes'), findsOne);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the second note is circled after three wrong keys', (
    tester,
  ) async {
    final container = await open(tester);
    final keys = container.read(touchKeysProvider);
    final q = asked().first;
    await tester.tap(find.text('Play the notes'));
    await tester.pump();
    for (var i = 0; i < 3; i++) {
      keys.press(61);
      await tester.pump();
      await tester.pump();
    }
    final board = tester.widget<PaperKeyboard>(find.byType(PaperKeyboard));
    expect(board.circled, {q.second});
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a computer keyboard plays the keys', (tester) async {
    final container = await open(tester);
    final heard = <int>[];
    container
        .read(touchKeysProvider)
        .pitchStream
        .listen((e) => heard.add(e.midiNote));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.pump();
    expect(heard, [60, 61, 72]);
    await tester.pumpWidget(const SizedBox());
  });
}
