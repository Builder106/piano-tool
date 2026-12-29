import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:piano_tool/brand/buttons.dart';
import 'package:piano_tool/brand/palette.dart';
import 'package:piano_tool/data/ingestion_repository.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/data/settings_repository.dart';
import 'package:piano_tool/ear/ear_screen.dart';
import 'package:piano_tool/home/home_screen.dart';
import 'package:piano_tool/pieces/add_piece_screen.dart';
import 'package:piano_tool/pieces/import_inputs.dart';
import 'package:piano_tool/pieces/pieces_screen.dart';
import 'package:piano_tool/practice/find_notes.dart';
import 'package:piano_tool/practice/keys.dart';
import 'package:piano_tool/practice/paper_staff.dart';
import 'package:piano_tool/practice/practice_screen.dart';
import 'package:piano_tool/practice/stage_controller.dart';
import 'package:piano_tool/services/midi_service.dart';
import 'package:piano_tool/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/fake_midi_transport.dart';

class _NoInputs implements ImportInputs {
  @override
  Future<File?> pickAudioFile() async => null;
  @override
  Future<bool> startRecording() async => true;
  @override
  Future<Uint8List?> stopRecording() async => Uint8List(0);
  @override
  void dispose() {}
}

Future<void> _font(String family, String path) async {
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

/// Every screen has to fit a phone held either way up. An overflow is a
/// framework error, so a screen that does not fit fails its test.
void main() {
  // A phone's window includes its status and navigation bars, which take
  // height or width away from the app.
  const noBars = FakeViewPadding.zero;
  const barsOnItsSide = FakeViewPadding(top: 28, right: 52);
  const sizes = {
    'a phone upright': (Size(411, 890), noBars),
    'a phone on its side': (Size(890, 411), noBars),
    'a small phone upright': (Size(360, 640), noBars),
    'a phone on its side with system bars': (Size(832, 384), barsOnItsSide),
    'the narrowest phone': (Size(320, 568), noBars),
    'a tablet upright': (Size(768, 1024), noBars),
  };
  final screens = <String, Widget Function()>{
    'home': () => Scaffold(
      body: HomeScreen(
        onOpenPiece: (_, _) {},
        onListen: () {},
        onAddPiece: () async => null,
        onOpenPieces: () {},
        onOpenSettings: () {},
      ),
    ),
    'all pieces': () =>
        PiecesScreen(onOpenPiece: (_) {}, onAddPiece: () async => null),
    'settings': () => const SettingsScreen(),
    'add a piece': () => const AddPieceScreen(),
    'find the notes': () => const FindNotesScreen(stageId: 'stage_1'),
    'practice': () => const PracticeScreen(stageId: 'stage_1'),
    'listen and find': () => const EarScreen(),
  };

  setUpAll(() async {
    await _font(Fonts.ui, 'assets/fonts/AtkinsonHyperlegibleNext.ttf');
    await _font(Fonts.music, 'assets/fonts/Bravura.otf');
  });

  Future<void> show(
    WidgetTester tester,
    String name,
    (Size, FakeViewPadding) window, {
    double text = 1,
    bool sharp = false,
    Widget Function(ProviderContainer)? screen,
  }) async {
    // Small type is a blur of greys at one pixel to the point, which says
    // nothing about its contrast on a real phone.
    final density = sharp ? 3.0 : 1.0;
    tester.view.physicalSize = window.$1 * density;
    tester.view.devicePixelRatio = density;
    tester.view.padding = window.$2;
    tester.view.viewPadding = window.$2;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        settingsProvider.overrideWith(
          () => SettingsNotifier(
            initialSettings: const AppSettings(
              inputSource: PracticeInputSource.touch,
            ),
          ),
        ),
        ingestionRepositoryProvider.overrideWith(
          (ref) async => IngestionRepository(
            client: MockClient((_) async => http.Response('', 404)),
            baseUrl: 'http://test.api',
            prefs: prefs,
          ),
        ),
        importInputsProvider.overrideWith((ref) => _NoInputs()),
        midiServiceProvider.overrideWith(
          (ref) => MidiService(transport: FakeMidiTransport([])),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() => container.read(levelRepositoryProvider.future));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(fontFamily: Fonts.ui),
          home: screen?.call(container) ?? screens[name]!(),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  for (final MapEntry(key: where, value: window) in sizes.entries) {
    for (final name in screens.keys) {
      testWidgets('$name fits $where', (tester) async {
        await show(tester, name, window);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  // Someone who has made their phone's text bigger gets bigger text here too,
  // and it still has to fit.
  for (final name in screens.keys) {
    for (final where in ['the narrowest phone', 'a phone on its side']) {
      testWidgets('$name fits $where with text twice the size', (tester) async {
        await show(tester, name, sizes[where]!, text: 2);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('$name can be read, tapped and named', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, name, sizes['a phone on its side']!, sharp: true);
      // This samples pixels, and on Settings' short lines in wide boxes it
      // picks up the blur at the edge of the letters instead of the letters.
      // palette_test.dart checks the colours themselves.
      if (name != 'settings') {
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      // A piano's black keys are narrower than a button should be, so where
      // there is a keyboard the measure is WCAG's own minimum.
      await expectLater(
        tester,
        meetsGuideline(
          find.byType(PaperKeyboard).evaluate().isEmpty
              ? androidTapTargetGuideline
              : const MinimumTapTargetGuideline(
                  size: Size(24, 24),
                  link: 'https://www.w3.org/TR/WCAG22/#target-size-minimum',
                ),
        ),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Home can be used from a computer keyboard alone', (
    tester,
  ) async {
    var opened = 0;
    await show(
      tester,
      'home',
      sizes['a phone on its side']!,
      screen: (_) => Scaffold(
        body: HomeScreen(onOpenPiece: (_, _) => opened++, onListen: () {}),
      ),
    );
    for (var i = 0; i < 12 && opened == 0; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused?.findAncestorWidgetOfExactType<StartButton>() != null) {
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
      }
    }
    expect(opened, 1);
    await tester.pumpWidget(const SizedBox());
  });

  for (final where in ['the narrowest phone', 'a phone on its side']) {
    for (final text in [1.0, 1.6]) {
      testWidgets('the marked page and set-up fit $where at ${text}x', (
        tester,
      ) async {
        late ProviderContainer container;
        await show(
          tester,
          'practice',
          sizes[where]!,
          text: text,
          screen: (c) {
            container = c;
            return const PracticeScreen(stageId: 'stage_beginner_middle_c');
          },
        );
        await tester.tap(find.text('Set up'));
        await tester.pump();
        expect(find.text('Should it wait for you?'), findsOne);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Back'));
        await tester.pump();

        final practice = container.read(
          stageControllerProvider('stage_beginner_middle_c').notifier,
        );
        practice.prepare(const PracticePlan(speed: 2));
        await practice.begin();
        for (var i = 0; i < 100 && !practice.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pump();
        expect(find.text('0/4'), findsOne);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }

  // Fitting is not enough: the part that matters has to be in view without
  // scrolling. Both of these were cut off on a real phone on its side.
  testWidgets('Find the notes shows its letters above the keys', (
    tester,
  ) async {
    await show(
      tester,
      'find the notes',
      sizes['a phone on its side with system bars']!,
    );
    final keysTop = tester.getTopLeft(find.byType(PaperKeyboard)).dy;
    for (final letter in ['C', 'D', 'E']) {
      expect(tester.getRect(find.text(letter).first).bottom, lessThan(keysTop));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Home keeps the engraved preview on a phone upright', (
    tester,
  ) async {
    await show(tester, 'home', sizes.values.first);
    expect(find.byType(StaticStaff), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Home shows Start without scrolling on a short screen', (
    tester,
  ) async {
    final window = sizes['a phone on its side with system bars']!;
    await show(tester, 'home', window);
    final start = tester.getRect(find.text('Start').first);
    expect(start.bottom, lessThan(window.$1.height));
    expect(find.byType(StaticStaff), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
