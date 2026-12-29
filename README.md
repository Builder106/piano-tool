<picture>
  <source media="(prefers-color-scheme: dark)" srcset="brand/mark-dark.svg">
  <img src="brand/mark.svg" width="72" height="72" alt="Piano Tool mark: middle C circled in pencil">
</picture>

# Piano Tool

> **A piano lesson book that listens.** It shows the music, hears you play, and marks every note.

## What is Piano Tool?

Learning to read music is slow when nobody tells you whether that last note was right. Piano Tool gives a beginner that answer on every note, at any time of day.

It opens as a lesson book with eight pieces, starting from middle C. You play on your own piano and the app listens through the microphone or a MIDI cable. If you have no piano, you can tap the keys on the screen or use a computer keyboard.

- **Find the notes** names the first notes of a new piece and waits while you find each one.
- **Practice** scrolls the music past a line and circles the key to play next. You can repeat a few bars, slow the piece down, have it wait for you, or hear it first.
- **The marked page** comes back with a tick under each right note, a red circle around each miss, and one sentence about what to repeat.
- **Ear practice** plays two notes and asks you to find the second on the keys.
- **Add a piece** writes down the notes from a recording, an audio file or a YouTube link. You can listen to the result and fix wrong notes before you keep it. The web version leaves this out because it has no import service.

Home remembers where things went wrong last time and suggests what to play next. A piece you have learned comes back after a day, then after longer gaps, so it stays learned.

## Project status

One codebase builds for the web, iOS, Android and desktop. The microphone, USB MIDI and Bluetooth MIDI paths are tested with synthetic input; checks against real pianos are still open. `ROADMAP.md` lists what is left, and `DESIGN.md` explains how the app looks and why.

## Where the levels actually come from

Read this before touching level content, because the obvious answer is wrong.

Levels are **hardcoded in Dart**, in `lib/data/level_repository.dart`
(`_loadBuiltInLevels`). There is no JSON asset pipeline: an earlier version of
this app read `manifest.json` and `stages.json` from `assets/levels/`, neither
of which ever existed, and silently fell back to these same built-in levels
every time. That dead code path, and the `assets/levels/twinkle_twinkle.json`
fixture that went with it, are gone.

`LevelRepository` exposes eight stages through `getAllStages()`. Five short
beginner lessons come first (`stage_beginner_middle_c` to
`stage_beginner_two_bar_phrase`), then `stage_1`, `stage_2` and `stage_3`: a C
major scale, Ode to Joy, and a mixed rhythm study. Each one opens after the one
before it, through `prerequisites`. Trust `lib/models/level_models.dart` for the data model and
`lib/data/level_repository.dart` for the actual content.

## Architecture

```text
lib/
├── main.dart      App entry and the routes between screens
├── brand/         Colours, buttons, the page and the pencil loop
├── home/          The book's contents and what to play next
├── practice/      Find the notes, practice, set up, the marked page, engraving
├── ear/           Ear practice
├── pieces/        All pieces, adding a piece, correcting its notes
├── settings/      How you play, speed and marking
├── engine/        Scoring and coaching rules, with no Flutter widgets
├── audio/         Microphone, pitch detection and the piano tone
├── services/      MIDI and on-screen key input
├── data/          Levels, progress, settings, ear practice and imports
└── models/        Freezed data models and JSON serialisation
```

`lib/practice/stage_controller.dart` ties the engine, the input and saved
progress together for the practice screens.

## The data model

A note is a MIDI number and a position in beats. There is no pitch name, no
octave field, and no clef.

```dart
LevelNote(
  midiNote: 60,        // C4
  startBeat: 0,
  durationBeats: 1,
  measureIndex: 0,
  beatIndex: 0,
)
```

`LevelModel` carries `tempo`, `beatsPerMeasure`, `totalMeasures`, its measures,
and a `clefOctave` plus `transpose`. It does not carry a clef; the
interface decides which clef to draw.

`NoteState` has six values: `upcoming`, `active`, `hitPerfect`, `hitGood`,
`hitOkay`, `missed`.

## Pitch detection

`PitchDetector` implements the YIN estimator: a difference function, cumulative
mean normalisation, the first dip below a 0.1 threshold, parabolic interpolation
for sub-sample accuracy, and an autocorrelation confidence score.

Defaults live in `AudioEngineConfig` (`lib/models/audio_models.dart`): 44.1kHz
and a 2048 sample buffer. The 80Hz to 1000Hz detection gate is not one of
those defaults; it is hardcoded in `PitchDetector.processBuffer`
(`lib/audio/pitch_detector.dart`), not configurable through `AudioEngineConfig`
at all. There is no cent-tolerance field anywhere in the config; pitch
matching accuracy is a property of the scoring engine, not of detection.

## Building and testing

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

Release builds require an explicit `INGESTION_API_BASE_URL` and
`INGESTION_API_TOKEN`; release builds require the API URL to use HTTPS.

The ingestion backend is a persistent FastAPI service with a separate worker.
Run the API from `backend` with `python -m uvicorn app.main:app` and the worker
with `python -m app.worker`. Job endpoints require a bearer token; `/health`
is unauthenticated and `/ready` checks runtime dependencies.

## Platform notes

Android needs `RECORD_AUDIO`. iOS needs `NSMicrophoneUsageDescription` and
iOS 15.

Android build tooling does not ship for Linux ARM64. The GitHub Actions Android
job builds `piano-tool-debug-apk` and smoke-tests it on an x86_64 emulator.
