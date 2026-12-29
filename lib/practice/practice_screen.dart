import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../brand/buttons.dart';
import '../brand/orientation.dart';
import '../brand/palette.dart';
import '../brand/pencil_loop.dart';
import '../brand/scale.dart';
import '../data/progress_repository.dart';
import '../data/settings_repository.dart';
import '../models/engine_models.dart';
import '../services/midi_service.dart';
import '../services/touch_keys.dart';
import 'input_check.dart';
import 'keys.dart';
import 'notation.dart';
import 'paper_staff.dart';
import 'practice_setup.dart';
import 'results_page.dart';
import 'stage_controller.dart';
import 'words.dart';

/// Makes a piece ready to open: marks, bars and speed from the last visit are
/// put away, and [plan] is laid out instead.
void preparePiece(
  WidgetRef ref,
  String stageId, [
  PracticePlan plan = const PracticePlan(),
]) => ref.read(stageControllerProvider(stageId).notifier).prepare(plan);

/// Opens a piece. The page slides up over the field in a quarter second.
Route<void> practiceRoute({required String stageId}) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondary) =>
        PracticeScreen(stageId: stageId),
    transitionsBuilder: (context, animation, secondary, child) =>
        FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
  );
}

class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key, required this.stageId});

  final String stageId;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  late final StageController _controller;
  late final List<Clef> _clefs;
  late final List<Engraved> _engraved;
  late final double _closest;
  late final (int, int) _keys;
  final bool _onItsSide = LandscapeLock.acquire();
  bool _listening = false;
  bool _cantHear = false;

  // The input check: the first Start on a new setup asks for a C first.
  InputCheck? _check;
  final _checkClock = Stopwatch();
  final _checkSubs = <Object>[];
  Timer? _checkTimer;
  bool _checkSkipped = false;
  bool _heard = false;

  bool _settingUp = false;

  // How the last pass over the repeated bars went.
  StreamSubscription<StageEvent>? _passes;
  ({int right, int total})? _lastPass;
  int _cleanPasses = 0;

  static const _speeds = [1.0, 0.75, 0.5];

  @override
  void initState() {
    super.initState();
    _controller = ref.read(stageControllerProvider(widget.stageId).notifier);
    final ui = ref.read(stageControllerProvider(widget.stageId));
    _clefs = stavesFor(ui.level);
    _engraved = engrave(ui.level, ui.notes);
    _closest = closestNotes(ui.notes);
    _keys = keyRange([for (final n in ui.notes) n.midiNote]);
    _passes = _controller.events.listen((event) {
      event.whenOrNull(
        loopPassCompleted: (_, _, total, right, _, _, _) {
          if (!mounted || total == 0) return;
          setState(() {
            _lastPass = (right: right, total: total);
            _cleanPasses = right == total ? _cleanPasses + 1 : 0;
          });
        },
      );
    });
  }

  @override
  void dispose() {
    if (_onItsSide) LandscapeLock.release();
    _endCheck();
    _passes?.cancel();
    // The controller outlives the route; leave it halted, not playing on.
    _controller.stop(syncEvents: false, notifyState: false);
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _settingUp = false;
      _lastPass = null;
      _cleanPasses = 0;
    });
    if (_controller.isDemonstrating) _controller.stopDemonstration();
    final settings = ref.read(settingsProvider);
    final source = settings.inputSource;
    final midi = ref.read(midiServiceProvider);
    if (source.usesMidi) {
      try {
        await midi.connectSoleWiredDevice();
      } on Object {
        // No MIDI on this platform; the microphone may still do.
      }
    }
    if (source.usesMicrophone && !_listening) {
      bool granted;
      try {
        granted = await ref.read(audioGrantedProvider.future);
      } on Object {
        granted = false;
      }
      if (!mounted) return;
      setState(() {
        _listening = granted;
        _cantHear = !granted && source == PracticeInputSource.microphone;
      });
      if (_cantHear) return;
    }
    if (!mounted) return;
    // Taps on the screen are certain, so there is nothing to check.
    if (source.usesTouch) {
      await _controller.begin();
      return;
    }
    final key = inputCheckKey(source, midi.selectedDevice?.id);
    if (settings.verifiedInput != key && !_checkSkipped) {
      _beginCheck(key, source);
      return;
    }
    await _controller.begin();
  }

  /// Before the first piece on a new setup, ask for a C and say what is
  /// heard instead, so a silent microphone is found before a piece is
  /// marked wrong.
  void _beginCheck(String key, PracticeInputSource source) {
    final check = InputCheck(
      loud: ref.read(settingsProvider).minVolumeThreshold,
    );
    _checkClock
      ..reset()
      ..start();
    double now() => _checkClock.elapsedMicroseconds / 1e6;
    if (source.usesMicrophone) {
      _checkSubs.add(
        ref.listenManual(audioPitchStreamProvider, (_, next) {
          if (next.value case final e?) check.pitch(e, now());
        }),
      );
      _checkSubs.add(
        ref
            .read(audioEngineProvider)
            .levelStream
            .listen((l) => check.level(l, now())),
      );
    }
    if (source.usesMidi) {
      _checkSubs.add(
        ref.listenManual(midiPitchStreamProvider, (_, next) {
          if (next.value case final e?) check.pitch(e, now());
        }),
      );
    }
    _checkTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      check.tick(now());
      if (!mounted) return;
      if (check.hearing == Hearing.heard && !_heard) {
        _passCheck(key);
      } else {
        setState(() {});
      }
    });
    setState(() {
      _check = check;
      _heard = false;
    });
  }

  Future<void> _passCheck(String key) async {
    setState(() => _heard = true);
    _endCheck();
    await ref.read(settingsProvider.notifier).setVerifiedInput(key);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _check = null);
    await _controller.begin();
  }

  /// The microphone was refused: play on the screen instead.
  Future<void> _useScreenKeys() async {
    await ref
        .read(settingsProvider.notifier)
        .setInputSource(PracticeInputSource.touch);
    if (!mounted) return;
    setState(() => _cantHear = false);
    await _start();
  }

  void _skipCheck() {
    _checkSkipped = true;
    _endCheck();
    setState(() => _check = null);
    _controller.begin();
  }

  void _endCheck() {
    _checkTimer?.cancel();
    _checkTimer = null;
    for (final sub in _checkSubs) {
      switch (sub) {
        case ProviderSubscription<Object?>():
          sub.close();
        case StreamSubscription<Object?>():
          sub.cancel();
      }
    }
    _checkSubs.clear();
    _checkClock.stop();
  }

  void _transport(StageUiState ui) {
    switch (ui.status) {
      case StageEngineStatus.playing:
        _controller.pause();
      case StageEngineStatus.paused:
        _controller.resume();
      case StageEngineStatus.completed:
        _controller.replay();
      case StageEngineStatus.idle || StageEngineStatus.stopped:
        _start();
    }
  }

  /// Plays the piece, or the bars picked, so the learner can hear it first.
  void _hear() {
    setState(() {
      _settingUp = false;
      _lastPass = null;
    });
    if (_controller.isDemonstrating) {
      _controller.stopDemonstration();
    } else {
      _controller.demonstratePhrase();
    }
  }

  /// Repeats [first] to [last], counting passes afresh.
  void _repeat(int first, int last) {
    setState(() {
      _lastPass = null;
      _cleanPasses = 0;
    });
    _controller.loopRange(first, last);
  }

  void _wholePiece() {
    setState(() => _lastPass = null);
    _controller.isAssistanceActive
        ? _controller.revertAssistance()
        : _controller.stopLoop();
  }

  /// Takes the help on offer and plays again with it.
  void _slower() {
    _controller.applySlowerSpeed();
    if (_controller.isCompleted) _controller.replay();
  }

  /// The lesson's own easier way in.
  void _easier() {
    _controller.applyStageFallback();
    if (_controller.isCompleted) _controller.replay();
  }

  /// Every note found; now with the beat.
  void _inTime() {
    _controller.setPracticeMode(PracticeMode.timed);
    _controller.replay();
  }

  void _open(String stageId) {
    preparePiece(ref, stageId);
    Navigator.of(context).pushReplacement(practiceRoute(stageId: stageId));
  }

  /// From a warm-up back to the piece it was for.
  void _backToPiece() {
    final target = ref
        .read(activeDrillReturnProvider.notifier)
        .consumeReturnTarget();
    if (target != null) _open(target.pieceStageId);
  }

  void _cycleSpeed(double speed) {
    final i = _speeds.indexWhere((s) => (s - speed).abs() < 0.01);
    _controller.setSpeed(_speeds[(i + 1) % _speeds.length]);
  }

  /// The one line above the music: the most pressing thing to know.
  String? _message(StageUiState ui, PracticeInputSource source) {
    if (_check case final check?) {
      return _heard
          ? 'Heard it. Starting the piece.'
          : 'Play middle C. '
                '${check.message(midi: source == PracticeInputSource.midi)}';
    }
    if (_cantHear) {
      return "The piano can't hear you yet. Allow the microphone, plug in a "
          'digital piano, or play on the keys on the screen.';
    }
    if (ui.isDemonstrating) return 'Listen first, then it is your turn.';
    final playing = ui.status == StageEngineStatus.playing;
    final wrongKey =
        ui.isWaitingMode && ui.waitingHint?.heardWrongMidiNote != null;
    if (_lastPass case final pass? when ui.loopRange != null && !wrongKey) {
      return passWords(
        right: pass.right,
        total: pass.total,
        clean: _cleanPasses,
      );
    }
    if (playing) {
      return switch (ui.waitingHint) {
        final hint? when ui.isWaitingMode => waitingWords(
          hint,
          fingers: ui.showContextualHints,
        ),
        _ => null,
      };
    }
    if (ui.status == StageEngineStatus.paused) return 'Paused.';
    if (ui.chosenBars case final bars?) {
      return '${capitalised(barsName(bars))}, over and over.';
    }
    return ui.contextualHints.handPosition;
  }

  List<Widget> _actions(StageUiState ui, {required bool narrow}) {
    if (_check != null) {
      return [
        if (!_heard)
          FieldAction(label: 'Skip the check', onPressed: _skipCheck),
      ];
    }
    final playing =
        ui.status == StageEngineStatus.playing && !ui.isDemonstrating;
    final repeating = ui.loopRange != null;
    return [
      if (_cantHear)
        FieldAction(label: 'Use screen keys', onPressed: _useScreenKeys),
      if (repeating || ui.isAssistanceActive)
        FieldAction(label: 'Whole piece', onPressed: _wholePiece),
      // Playing keeps to the two controls worth reaching for.
      if (!playing) ...[
        FieldAction(
          label: ui.isDemonstrating ? 'Stop' : 'Hear it',
          onPressed: _hear,
        ),
        FieldAction(
          label: 'Set up',
          onPressed: () {
            if (_controller.isDemonstrating) _controller.stopDemonstration();
            setState(() => _settingUp = !_settingUp);
          },
        ),
      ],
      if (ui.isTimedMode && (playing || !narrow))
        FieldAction(
          label: 'Speed ${(ui.speed * 100).round()}%',
          onPressed: () => _cycleSpeed(ui.speed),
        ),
      FieldAction(
        label: switch (ui.status) {
          _ when ui.isDemonstrating => 'Start',
          StageEngineStatus.playing => 'Pause',
          StageEngineStatus.paused => 'Resume',
          StageEngineStatus.completed => 'Again',
          _ => 'Start',
        },
        onPressed: ui.isDemonstrating ? _start : () => _transport(ui),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.stageId;
    if (_listening) ref.watch(practiceAudioSessionProvider);
    final ui = ref.watch(stageControllerProvider(id));
    final u = unitOf(context);
    final source = ref.watch(settingsProvider.select((s) => s.inputSource));
    final drill = ref.watch(drillReturnTargetForStageProvider(id));
    final showResults =
        ui.status == StageEngineStatus.completed &&
        ui.loopRange == null &&
        !_settingUp;
    final settingUp = _settingUp && ui.status != StageEngineStatus.playing;
    final side = math.max(
      MediaQuery.paddingOf(context).left,
      MediaQuery.paddingOf(context).right,
    );
    final press = source.usesTouch && !ui.isDemonstrating
        ? ref.read(touchKeysProvider).press
        : null;
    return TypingKeys(
      onPress: press,
      child: Material(
        color: Palette.field,
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, box) {
              final keysHeight = (box.maxHeight * 0.3).clamp(120.0, 260.0);
              final narrow = box.maxWidth < 600;
              return Column(
                children: [
                  SizedBox(
                    height: math.max(48, 64 * u),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: (narrow ? 8 : 24) * u,
                      ),
                      child: _Header(
                        title: narrow ? null : ui.level.title,
                        onBack: settingUp
                            ? () => setState(() => _settingUp = false)
                            : () => Navigator.of(context).maybePop(),
                        actions: _actions(ui, narrow: narrow),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Palette.page,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: settingUp
                          ? Align(
                              alignment: Alignment.topCenter,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 900,
                                ),
                                child: PracticeSetup(
                                  stageId: id,
                                  onStart: _start,
                                  onDone: () =>
                                      setState(() => _settingUp = false),
                                ),
                              ),
                            )
                          : showResults
                          ? _results(ui, drill?.pieceTitle)
                          : _Stage(
                              ui: ui,
                              clefs: _clefs,
                              engraved: _engraved,
                              closest: _closest,
                              message: _message(ui, source),
                              action: _pageAction(ui, drill?.pieceTitle),
                              leftInset: side,
                              u: u,
                            ),
                    ),
                  ),
                  // The marked page and the set-up have no use for the keys, and
                  // the room is better spent on them.
                  if (!showResults && !settingUp)
                    SizedBox(
                      height: keysHeight,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12 * u),
                        child: PaperKeyboard(
                          low: _keys.$1,
                          high: _keys.$2,
                          sounding: ui.sounding,
                          next: _check != null
                              ? 60
                              : _waitingFor(ui).isEmpty
                              ? _nextNote(ui)
                              : null,
                          circled: _check != null ? const {} : _waitingFor(ui),
                          onPress: press,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// A way on, written under the line of words when there is one.
  Widget? _pageAction(StageUiState ui, String? pieceTitle) {
    if (_check != null || ui.isDemonstrating) return null;
    if (ui.loopRange != null && _lastPass != null) {
      if (ui.assistanceOffer?.suggestedSpeed case final speed?) {
        return PageLink(label: 'Try ${speedName(speed)}', onPressed: _slower);
      }
      if (_cleanPasses >= 2) {
        return pieceTitle == null
            ? PageLink(label: 'Play the whole piece', onPressed: _wholePiece)
            : PageLink(label: 'Back to $pieceTitle', onPressed: _backToPiece);
      }
    }
    return null;
  }

  Widget _results(StageUiState ui, String? pieceTitle) {
    final mine = [
      for (var i = 0; i < ui.notes.length; i++)
        if (ui.isInHand(i)) i,
    ];
    final summary = RunSummary.of(
      [for (final i in mine) ui.noteStates[i]],
      [for (final i in mine) ui.notes[i].measureIndex],
      noteResults: {for (final (k, i) in mine.indexed) k: ?ui.noteResults[i]},
      currentStageId: widget.stageId,
      waited: ui.isWaitingMode,
    );
    final struggled = summary.right < summary.total * 0.8;
    final fallback = _controller.currentStage?.fallback;
    return ResultsPage(
      summary: summary,
      staff: StaticStaff(
        level: ui.level,
        notes: ui.notes,
        noteStates: ui.noteStates,
        quiet: _quiet(ui),
        fitWhole: true,
      ),
      onPractise: (bar) => _repeat(bar, bar),
      onPractiseRange: _repeat,
      onInTime: _inTime,
      slower: switch (ui.assistanceOffer?.suggestedSpeed) {
        final speed? => (label: 'Try ${speedName(speed)}', onPressed: _slower),
        // The lesson's own easier way, until help is worked out from misses.
        null when struggled && fallback != null && !ui.isAssistanceActive => (
          label: 'An easier way in',
          onPressed: _easier,
        ),
        null => null,
      },
      nextTitle: pieceTitle ?? ui.nextStageTitle,
      isReturn: pieceTitle != null,
      onNextStage: pieceTitle != null
          ? _backToPiece
          : ui.nextStageId != null && _isOpen(ui.nextStageId!)
          ? () => _open(ui.nextStageId!)
          : null,
      onAgain: _controller.replay,
      onDone: () => Navigator.of(context).maybePop(),
    );
  }

  /// Whether the next piece can be opened after this run. Progress is written
  /// as the run ends, so a run good enough to pass counts already.
  bool _isOpen(String stageId) {
    final ui = ref.read(stageControllerProvider(widget.stageId));
    return ui.accuracy >= ProgressRepository.completionThreshold ||
        ui.isWaitingMode;
  }

  static Set<int> _quiet(StageUiState ui) => {
    for (var i = 0; i < ui.notes.length; i++)
      if (!ui.isInHand(i)) i,
  };

  static Set<int> _waitingFor(StageUiState ui) =>
      ui.status == StageEngineStatus.playing && ui.isWaitingMode
      ? {...?ui.waitingHint?.targetMidiNotes}
      : const {};

  static int? _nextNote(StageUiState ui) {
    final idle =
        ui.status == StageEngineStatus.idle ||
        ui.status == StageEngineStatus.stopped;
    final from = idle ? _firstBeat(ui) : ui.currentBeat;
    if (!idle) {
      for (final (i, s) in ui.noteStates.indexed) {
        if (s == NoteState.active) return ui.notes[i].midiNote;
      }
    }
    for (final (i, s) in ui.noteStates.indexed) {
      if ((idle || s == NoteState.upcoming) &&
          ui.isInHand(i) &&
          ui.notes[i].startBeat >= from - 0.01) {
        return ui.notes[i].midiNote;
      }
    }
    return null;
  }
}

/// Back, the piece's name in the middle when there is room, and what can be
/// done now at the right edge.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.actions,
  });

  final String? title;
  final VoidCallback onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final back = FieldAction(label: 'Back', onPressed: onBack);
    final row = Row(mainAxisSize: MainAxisSize.min, children: actions);
    if (title == null) {
      return Row(
        children: [
          back,
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: row,
            ),
          ),
        ],
      );
    }
    return NavigationToolbar(
      leading: Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1,
        child: back,
      ),
      middle: Text(
        title!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: Fonts.ui,
          fontSize: 26 * unitOf(context),
          color: Colors.white,
          fontVariations: const [FontVariation('wght', 800)],
        ),
      ),
      trailing: row,
    );
  }
}

/// Where the music rests before it plays: the first of the bars picked.
double _firstBeat(StageUiState ui) => switch (ui.chosenBars) {
  (final a, _) => ui.level.measures[a].startBeat,
  null => ui.currentBeat < 0 ? 0 : ui.currentBeat,
};

/// The staff on its page, with a line of plain words above when there is
/// something to say.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.ui,
    required this.clefs,
    required this.engraved,
    required this.closest,
    required this.message,
    required this.action,
    required this.leftInset,
    required this.u,
  });

  final StageUiState ui;
  final List<Clef> clefs;
  final List<Engraved> engraved;
  final double closest;
  final String? message;
  final Widget? action;
  final double leftInset;
  final double u;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final area = Offset.zero & box.biggest;
        final layout = StaffLayout.fit(
          area,
          leftInset: leftInset,
          staves: clefs.length,
          closest: closest,
        );
        final idle =
            ui.status == StageEngineStatus.idle ||
            ui.status == StageEngineStatus.stopped;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: PaperStaffPainter(
                level: ui.level,
                clefs: clefs,
                engraved: engraved,
                noteStates: ui.noteStates,
                currentBeat: idle ? _firstBeat(ui) : ui.currentBeat,
                layout: layout,
                bars: ui.loopRange ?? ui.chosenBars,
                fingers: ui.contextualHints.noteFingers,
                quiet: _PracticeScreenState._quiet(ui),
              ),
            ),
            Positioned(
              left: 24 * u + leftInset,
              right: 24 * u,
              top: 14 * u,
              child: ui.isCountingIn && ui.countInBeat != null
                  ? _Count(
                      beat: ui.countInBeat!,
                      of: ui.countInTotalBeats ?? 4,
                      u: u,
                    )
                  : message == null
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            message!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: Fonts.ui,
                              fontSize: 22 * u,
                              height: 1.25,
                              color: Palette.ink,
                              fontVariations: const [
                                FontVariation('wght', 700),
                              ],
                            ),
                          ),
                        ),
                        ?action,
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// The bar counted before the music starts, the beat being counted circled.
class _Count extends StatelessWidget {
  const _Count({required this.beat, required this.of, required this.u});

  final int beat;
  final int of;
  final double u;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Counting in',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= of; i++)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 18 * u),
                child: CustomPaint(
                  foregroundPainter: i == beat
                      ? const LoopAround(grow: Size(26, 8))
                      : null,
                  child: Text(
                    '$i',
                    style: TextStyle(
                      fontFamily: Fonts.ui,
                      fontSize: 40 * u,
                      height: 1.1,
                      color: i <= beat ? Palette.ink : Palette.faint,
                      fontVariations: const [FontVariation('wght', 800)],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
