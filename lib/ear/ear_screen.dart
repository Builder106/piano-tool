import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/tone_synthesizer.dart';
import '../brand/book_page.dart';
import '../brand/buttons.dart';
import '../brand/orientation.dart';
import '../data/ear_repository.dart';
import '../data/settings_repository.dart';
import '../engine/ear_training.dart';
import '../models/audio_models.dart';
import '../practice/find_notes.dart' show NoteLetter;
import '../practice/keys.dart';
import '../practice/results_page.dart' show Grade;
import '../services/midi_service.dart';
import '../services/touch_keys.dart';

Route<void> earRoute() => fadeRoute((_) => const EarScreen());

/// What to say after a wrong key, which is only ever a matter of too high or
/// too low.
String wrongKeyWords(int heard, int wanted) => heard > wanted
    ? 'That was ${noteName(heard)}, a bit high. Listen again.'
    : 'That was ${noteName(heard)}, a bit low. Listen again.';

/// Listen and find: two notes sound, the first is shown, and the learner finds
/// the second on the keyboard. The microphone stays out of it, because the
/// app is the one making the sound.
class EarScreen extends ConsumerStatefulWidget {
  const EarScreen({super.key, this.random});

  final math.Random? random;

  @override
  ConsumerState<EarScreen> createState() => _EarScreenState();
}

class _EarScreenState extends ConsumerState<EarScreen> {
  static const _apart = Duration(milliseconds: 900);

  final bool _onItsSide = LandscapeLock.acquire();
  EarTraining? _training;
  List<EarQuestion> _questions = const [];
  final _sounding = <int>{};
  final _hardest = <EarQuestion>[];
  final _timers = <Timer>[];
  int _at = 0;
  int _firstTime = 0;
  int _wrong = 0;
  int? _lastWrong;
  bool _asked = false;
  bool _found = false;

  bool get _done => _at >= _questions.length && _questions.isNotEmpty;
  EarQuestion get _question => _questions[_at];

  @override
  void initState() {
    super.initState();
    ref.read(earRepositoryProvider).read().then((memory) {
      if (!mounted) return;
      setState(() {
        _training = EarTraining(memory: memory, random: widget.random);
        _questions = _training!.round(DateTime.now());
      });
    });
    ref.listenManual(touchPitchStreamProvider, (_, e) => _hear(e));
    if (ref.read(settingsProvider).inputSource.usesMidi) {
      ref.listenManual(midiPitchStreamProvider, (_, e) => _hear(e));
    }
  }

  @override
  void dispose() {
    if (_onItsSide) LandscapeLock.release();
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  void _later(Duration wait, VoidCallback act) => _timers.add(
    Timer(wait, () {
      if (mounted) act();
    }),
  );

  /// Sounds the two notes. The first key lights as it plays; the second does
  /// not, since finding it is the question.
  void _play() {
    _cancelTimers();
    final q = _question;
    final synth = ref.read(audioSynthesizerProvider);
    unawaited(synth.playNote(midiNote: q.first, durationSeconds: 1.2));
    setState(() {
      _asked = true;
      _sounding
        ..clear()
        ..add(q.first);
    });
    _later(_apart, () {
      unawaited(synth.playNote(midiNote: q.second, durationSeconds: 1.4));
      setState(_sounding.clear);
    });
  }

  void _hear(AsyncValue<PitchEvent> next) {
    final event = next.value;
    if (event == null || !mounted || _training == null) return;
    if (!_asked || _found || _done) return;
    final key = event.midiNote;
    final q = _question;
    // Trying the first note again is part of listening, not a wrong answer.
    if (key == q.first) return;
    if (key != q.second) {
      setState(() {
        _wrong++;
        _lastWrong = key;
      });
      _cancelTimers();
      _later(const Duration(milliseconds: 1100), _play);
      return;
    }
    _cancelTimers();
    _training!.answer(q, firstTime: _wrong == 0, now: DateTime.now());
    unawaited(ref.read(earRepositoryProvider).save(_training!.memory));
    setState(() {
      _found = true;
      _sounding.clear();
      if (_wrong == 0) {
        _firstTime++;
      } else {
        _hardest.add(q);
      }
    });
  }

  void _next() {
    setState(() {
      _at++;
      _asked = false;
      _found = false;
      _wrong = 0;
      _lastWrong = null;
    });
    if (!_done) _play();
  }

  void _again() => setState(() {
    _questions = _training!.round(DateTime.now());
    _at = 0;
    _firstTime = 0;
    _hardest.clear();
    _asked = false;
    _found = false;
    _wrong = 0;
    _lastWrong = null;
  });

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return const BookPage(title: 'Ear practice', child: SizedBox());
    }
    if (_done) return _handedBack(context);
    final u = unitOf(context);
    final q = _question;
    final (heading, words) = switch (_found) {
      true => (
        'Yes, ${noteName(q.second)}.',
        '${noteName(q.first)} to ${noteName(q.second)} is ${q.name}.',
      ),
      false when !_asked => (
        'Two notes will play.',
        'The first is ${noteName(q.first)}. Find the second on the keys.',
      ),
      false when _lastWrong != null => (
        'Not quite.',
        _wrong >= 3
            ? 'It is the circled one. Play it and hear how far it is.'
            : wrongKeyWords(_lastWrong!, q.second),
      ),
      false => (
        'Which came second?',
        'It started on ${noteName(q.first)}. Try the keys until one matches.',
      ),
    };
    return TypingKeys(
      onPress: ref.read(touchKeysProvider).press,
      child: _asking(context, u, q, heading, words),
    );
  }

  Widget _asking(
    BuildContext context,
    double u,
    EarQuestion q,
    String heading,
    String words,
  ) {
    return BookPage(
      title: 'Ear practice',
      wide: true,
      foot: LayoutBuilder(
        builder: (context, box) => SizedBox(
          height: (MediaQuery.sizeOf(context).height * 0.27).clamp(110, 260),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12 * u),
            child: PaperKeyboard(
              low: 60,
              high: 72,
              sounding: _sounding,
              circled: {if (_wrong >= 3 && !_found) q.second},
              found: {if (_found) q.second},
              onPress: ref.read(touchKeysProvider).press,
            ),
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final text = Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeading(heading, size: 48),
              SizedBox(height: 10 * u),
              Semantics(liveRegion: true, child: PageText(words)),
              SizedBox(height: 22 * u),
              Wrap(
                spacing: 14 * u,
                runSpacing: 10 * u,
                children: [
                  if (_found)
                    StartButton(
                      label: _at == _questions.length - 1
                          ? 'See how you did'
                          : 'Next one',
                      onPressed: _next,
                    )
                  else if (_asked)
                    QuietButton(label: 'Hear it again', onPressed: _play)
                  else
                    StartButton(label: 'Play the notes', onPressed: _play),
                ],
              ),
            ],
          );
          final letters = FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NoteLetter(name: noteName(q.first), found: true, u: u),
                SizedBox(width: 20 * u),
                NoteLetter(
                  name: _found ? noteName(q.second) : '?',
                  found: _found,
                  u: u,
                ),
              ],
            ),
          );
          final padding = EdgeInsets.fromLTRB(48 * u, 20 * u, 48 * u, 16 * u);
          if (box.maxWidth < 560) {
            return SingleChildScrollView(
              padding: padding,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    text,
                    SizedBox(height: 24 * u),
                    letters,
                  ],
                ),
              ),
            );
          }
          return Padding(
            padding: padding.copyWith(left: 88 * u),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(child: text),
                  ),
                ),
                SizedBox(width: 24 * u),
                Flexible(child: letters),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _handedBack(BuildContext context) {
    final u = unitOf(context);
    final hard = _hardest.isEmpty ? null : _hardest.last;
    return BookPage(
      title: 'Ear practice',
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(32 * u),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 40 * u,
            runSpacing: 24 * u,
            children: [
              Grade(right: _firstTime, total: _questions.length),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 400 * u),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PageHeading(
                      hard == null
                          ? 'You heard every one.'
                          : '$_firstTime found first time.',
                    ),
                    SizedBox(height: 8 * u),
                    PageText(
                      hard == null
                          ? 'These will come back in a day or two, with '
                                'new ones when you are ready.'
                          : '${noteName(hard.first)} to '
                                '${noteName(hard.second)}, ${hard.name}, was '
                                'the tricky one. It will come back soon.',
                    ),
                    SizedBox(height: 22 * u),
                    Wrap(
                      spacing: 14 * u,
                      runSpacing: 12 * u,
                      children: [
                        StartButton(label: 'Another round', onPressed: _again),
                        QuietButton(
                          label: 'Back to pieces',
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
