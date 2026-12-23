import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/audio/tone_synthesizer.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/data/settings_repository.dart';
import 'package:piano_tool/models/audio_models.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/stage_controller.dart';
import 'package:piano_tool/services/midi_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProviderContainer createHarness({
    LevelRepository? repository,
    AppSettings initialSettings = const AppSettings(),
  }) => ProviderContainer(
    overrides: [
      levelRepositoryProvider.overrideWith(
        (ref) => SynchronousFuture(repository ?? LevelRepository()),
      ),
      settingsProvider.overrideWith(
        () => SettingsNotifier(initialSettings: initialSettings),
      ),
      audioGrantedProvider.overrideWith((ref) async => true),
      audioPitchStreamProvider.overrideWith(
        (ref) => const Stream<PitchEvent>.empty(),
      ),
      midiPitchStreamProvider.overrideWith(
        (ref) => const Stream<PitchEvent>.empty(),
      ),
      audioSynthesizerProvider.overrideWithValue(
        AudioSynthesizer(player: SilentAudioTonePlayer()),
      ),
    ],
  );

  test(
    'contextualHintsProvider exposes authored hints and respects toggle',
    () {
      final container = createHarness();
      addTearDown(container.dispose);

      const stageId = 'stage_beginner_cde';
      final initial = container.read(contextualHintsProvider(stageId));
      expect(initial.isVisible, isTrue);
      expect(initial.isImported, isFalse);
      expect(initial.hasAuthoredFingering, isTrue);
      expect(initial.fingerForNote(0), 1);
      expect(initial.handPosition, isNotNull);
      expect(initial.explanation, isNotNull);
      expect(
        container.read(stageContextualHintsVisibleProvider(stageId)),
        isTrue,
      );

      container
          .read(stageControllerProvider(stageId).notifier)
          .toggleContextualHints();

      final hidden = container.read(contextualHintsProvider(stageId));
      expect(hidden.isVisible, isFalse);
      expect(hidden.hasAnyAuthoredHint, isTrue);
      expect(hidden.noteFingers, isEmpty);
      expect(hidden.handPosition, isNull);
      expect(hidden.explanation, isNull);
      expect(
        container.read(stageContextualHintsVisibleProvider(stageId)),
        isFalse,
      );
    },
  );

  test('syncs hint visibility from settingsProvider', () async {
    final container = createHarness();
    addTearDown(container.dispose);

    const stageId = 'stage_1';
    expect(
      container.read(stageContextualHintsVisibleProvider(stageId)),
      isTrue,
    );

    await container
        .read(settingsProvider.notifier)
        .setShowContextualHints(false);

    expect(
      container.read(stageContextualHintsVisibleProvider(stageId)),
      isFalse,
    );
    expect(
      container.read(contextualHintsProvider(stageId)).noteFingers,
      isEmpty,
    );
  });

  test('marks imported stages as imported with no inferred fingering', () {
    final repo = LevelRepository();
    repo.addImportedLevel(
      const LevelModel(
        id: 'user_piece_1',
        title: 'User Piece',
        description: 'Imported audio',
        tempo: 100,
        beatsPerMeasure: 4,
        totalMeasures: 1,
        measures: [
          LevelMeasure(
            index: 0,
            startBeat: 0,
            beatsPerMeasure: 4,
            notes: [
              LevelNote(
                midiNote: 60,
                startBeat: 0,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 0,
              ),
              LevelNote(
                midiNote: 62,
                startBeat: 1,
                durationBeats: 1,
                measureIndex: 0,
                beatIndex: 1,
              ),
            ],
          ),
        ],
      ),
    );
    final container = createHarness(repository: repo);
    addTearDown(container.dispose);

    const stageId = 'imported_user_piece_1';
    final hints = container.read(contextualHintsProvider(stageId));
    expect(hints.isImported, isTrue);
    expect(hints.hasAuthoredFingering, isFalse);
    expect(hints.hasAnyAuthoredHint, isFalse);
    expect(hints.noteFingers, isEmpty);
  });
}
