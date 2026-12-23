import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/audio/tone_synthesizer.dart';
import 'package:piano_tool/data/level_repository.dart';
import 'package:piano_tool/models/audio_models.dart';
import 'package:piano_tool/models/level_models.dart';
import 'package:piano_tool/practice/stage_controller.dart';
import 'package:piano_tool/services/midi_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ProviderContainer createHarness() => ProviderContainer(
    overrides: [
      levelRepositoryProvider.overrideWith(
        (ref) => SynchronousFuture(LevelRepository()),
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

  test('demonstrateActivity plays the authored demonstration range', () async {
    final container = createHarness();
    addTearDown(container.dispose);

    const stageId = 'stage_beginner_two_bar_phrase';
    final controller = container.read(
      stageControllerProvider(stageId).notifier,
    );

    expect(controller.currentStage?.id, stageId);
    expect(controller.currentStage?.objective, isNotNull);

    await controller.demonstrateActivity();
    final during = container.read(stageControllerProvider(stageId));
    expect(during.isDemonstrating, isTrue);
    expect(during.isMicrophoneSuspended, isTrue);
    expect(during.speed, 1.0);

    controller.stopDemonstration();
    final after = container.read(stageControllerProvider(stageId));
    expect(after.isDemonstrating, isFalse);
    expect(after.isMicrophoneSuspended, isFalse);
  });

  test(
    'demonstratePhrase honors custom speed and restores it on stop',
    () async {
      final container = createHarness();
      addTearDown(container.dispose);

      const stageId = 'stage_beginner_middle_c';
      final controller = container.read(
        stageControllerProvider(stageId).notifier,
      );
      controller.setSpeed(1.25);

      await controller.demonstratePhrase(
        startMeasure: 0,
        endMeasure: 0,
        speed: 0.5,
      );
      expect(container.read(stageControllerProvider(stageId)).speed, 0.5);

      controller.stopDemonstration();
      expect(container.read(stageControllerProvider(stageId)).speed, 1.25);
    },
  );

  test(
    'applyStageFallback switches mode, speed, and range and reverts cleanly',
    () {
      final container = createHarness();
      addTearDown(container.dispose);

      const stageId = 'stage_beginner_cde';
      final controller = container.read(
        stageControllerProvider(stageId).notifier,
      );
      expect(controller.practiceMode, PracticeMode.timed);
      expect(container.read(stageControllerProvider(stageId)).speed, 1.0);
      expect(
        container.read(stageControllerProvider(stageId)).loopRange,
        isNull,
      );

      controller.applyStageFallback();
      final assisted = container.read(stageControllerProvider(stageId));
      expect(assisted.practiceMode, PracticeMode.waiting);
      expect(assisted.speed, 0.75);
      expect(assisted.loopRange, (0, 0));
      expect(assisted.isAssistanceActive, isTrue);

      controller.revertAssistance();
      final reverted = container.read(stageControllerProvider(stageId));
      expect(reverted.practiceMode, PracticeMode.timed);
      expect(reverted.speed, 1.0);
      expect(reverted.loopRange, isNull);
      expect(reverted.isAssistanceActive, isFalse);
    },
  );
}
