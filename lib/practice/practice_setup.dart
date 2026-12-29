import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../brand/book_page.dart';
import '../brand/buttons.dart';
import '../brand/choices.dart';
import '../data/settings_repository.dart';
import '../models/level_models.dart';
import '../settings/settings_screen.dart' show startSpeeds;
import 'notation.dart';
import 'paper_staff.dart';
import 'stage_controller.dart';
import 'words.dart';

/// The bars picked after tapping [bar]: a first tap picks one bar, a second
/// stretches the pick to there, and a tap on a lone picked bar lets it go.
(int, int)? pickBar((int, int)? picked, int bar) => switch (picked) {
  null => (bar, bar),
  (final a, final b) when a == b && a == bar => null,
  (final a, final b) when a == b => bar < a ? (bar, a) : (a, bar),
  _ => (bar, bar),
};

/// How to practise this piece: which bars, in time or waiting, how fast, which
/// hand, and what help to have. It takes the place of the music while the
/// piece is not playing.
class PracticeSetup extends ConsumerWidget {
  const PracticeSetup({
    super.key,
    required this.stageId,
    required this.onStart,
    required this.onDone,
  });

  final String stageId;
  final VoidCallback onStart;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(stageControllerProvider(stageId));
    final controller = ref.read(stageControllerProvider(stageId).notifier);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final u = unitOf(context);
    final gap = SizedBox(height: 36 * u);
    final listens = settings.inputSource.usesMicrophone;
    final hints = ui.contextualHints;
    return ListView(
      padding: EdgeInsets.fromLTRB(40 * u, 28 * u, 40 * u, 40 * u),
      children: [
        if (ui.level.totalMeasures > 1) ...[
          const PageHeading('Which bars?'),
          SizedBox(height: 4 * u),
          PageText(switch (ui.chosenBars) {
            null =>
              'The whole piece. Tap a bar to repeat it, then another to '
                  'stretch to there.',
            final bars =>
              '${capitalised(barsName(bars))}, over and over. '
                  'Tap ${bars.$1 == bars.$2 ? 'it again' : 'any bar'} to '
                  'change it.',
          }),
          SizedBox(
            height: (stavesFor(ui.level).length > 1 ? 260 : 190) * u,
            child: PickingStaff(
              level: ui.level,
              notes: ui.notes,
              bars: ui.chosenBars,
              onBar: (bar) =>
                  controller.chooseBars(pickBar(ui.chosenBars, bar)),
            ),
          ),
          if (ui.chosenBars != null)
            Align(
              alignment: Alignment.centerLeft,
              child: PageLink(
                label: 'Play the whole piece',
                onPressed: () => controller.chooseBars(null),
              ),
            ),
          gap,
        ],
        const PageHeading('Should it wait for you?'),
        SizedBox(height: 8 * u),
        Choices<PracticeMode>(
          options: const [
            (PracticeMode.timed, 'Keep the beat'),
            (PracticeMode.waiting, 'Wait for me'),
          ],
          value: ui.practiceMode,
          onChanged: controller.setPracticeMode,
        ),
        SizedBox(height: 8 * u),
        PageText(
          ui.isWaitingMode
              ? 'The music stops at each note until you find it.'
              : 'The music moves on its own and marks each note as you play.',
        ),
        gap,
        if (ui.isTimedMode) ...[
          const PageHeading('How fast?'),
          SizedBox(height: 8 * u),
          Choices<double>(
            options: [for (final (v, label) in startSpeeds) (v, label)],
            value: ui.speed,
            onChanged: controller.setSpeed,
          ),
          SizedBox(height: 8 * u),
          PageText('${ui.effectiveBpm} beats a minute.'),
          gap,
        ],
        if (ui.supportedHands.length > 1) ...[
          const PageHeading('Which hand?'),
          SizedBox(height: 8 * u),
          Choices<HandSelection>(
            options: const [
              (HandSelection.both, 'Both'),
              (HandSelection.right, 'Right'),
              (HandSelection.left, 'Left'),
            ],
            value: ui.handSelection,
            onChanged: controller.setHandSelection,
          ),
          gap,
        ],
        const PageHeading('Any help?'),
        SizedBox(height: 8 * u),
        Switches(
          options: [
            if (ui.isTimedMode)
              (
                label: 'Count me in',
                on: ui.isCountInEnabled,
                onChanged: (on) {
                  controller.setCountIn(on);
                  notifier.setCountIn(on);
                },
              ),
            // The microphone would hear the click and mark it as a note.
            if (ui.isTimedMode && !listens)
              (
                label: 'Click on the beat',
                on: ui.isMetronomeEnabled,
                onChanged: (on) {
                  controller.setMetronome(on);
                  notifier.setMetronome(on);
                },
              ),
            if (hints.hasAuthoredFingering)
              (
                label: 'Finger numbers',
                on: ui.showContextualHints,
                onChanged: notifier.setShowContextualHints,
              ),
          ],
        ),
        if (ui.isTimedMode && listens) ...[
          SizedBox(height: 8 * u),
          const PageText(
            'There is no click while the microphone is on, because it would '
            'hear it.',
          ),
        ],
        gap,
        Wrap(
          spacing: 14 * u,
          runSpacing: 12 * u,
          children: [
            StartButton(label: 'Start', onPressed: onStart),
            QuietButton(label: 'Back to the music', onPressed: onDone),
          ],
        ),
      ],
    );
  }
}
