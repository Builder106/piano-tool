# piano-tool journal

dev log of architecture decisions, audio/MIDI bugs, and UI overhauls on piano-tool (Strung).

## 2026-12-29

### everything the engine knew, finally on screen

v1.1 to v1.3 had been piling up behind the ui: suggestions, drills, hints, loops, slower speeds, waiting mode, all done and tested, none of it reachable. this pass put it on the pages.

home picks what to play next and says why in one line, and the button opens the piece already set up that way (bars, speed, wait or not). that's `NextStep` -> `PracticePlan` -> `StageController.prepare`. prepare also clears the last visit, because reopening a piece used to show old marks and an old loop :/

practice got one Set up page instead of a row of toggles. four questions, in place of the music while it's stopped, and nothing but Pause and Speed while it plays.

### hit windows are per quarter note now

the 6/8 question from the 24th: windows were in raw beats, so an eighth-note beat at 360 gave about 17 ms for "perfect". they now scale by `beatUnit`, so a quick 6/8 gets the same real time as 4/4.

### ear practice and spaced review

no streaks, on purpose. a learned piece comes back after 1, 3, 7, 14, 30, 60 days and that's it. ear practice starts with a few near notes and opens wider ones as you get them. the mic is off there, so it's allowed to make sound (same reason as on-screen keys and Hear it).

### fixing notes in an added piece

`LevelEdit` works on a copy of the level and undo is just the previous copy. no new model fields. bar lines and tempo still can't be changed.

### small things worth remembering

- white on `#F0402A` is only 3.84:1, so small buttons use `#D93420`. the loops and the grade keep the brighter red.
- flutter's sampled contrast check lies on settings (short lines in wide boxes), so that screen skips it and `palette_test.dart` checks the real colour pairs.
- sixteenths ran into each other on the marked page. `closestNotes` widens the staff for quick pieces now.
- the lesson drawings come from a python script that writes svg, not glaxnimate. the roadmap asked for glaxnimate so i left that box open.

## 2026-12-24

### broader meter validation (3/4 and 6/8)

checked notation, count-in, quantization, and scoring together for 3/4 and 6/8 and fixed three real cross-layer bugs uncovered by the audit:

- **compound beaming & rest splitting (`lib/practice/notation.dart`)**: `engrave()` was beaming by quarter-note beat (`* toQuarters`), which turned 6/8 into `[0,1] [2,3] [4,5]` pairs instead of `[0,1,2] [3,4,5]` compound groups. switched beaming and rest-gap splitting to 3-beat pulse boundaries via `MeterGrouping.isCompound(m.beatsPerMeasure, level.beatUnit)`.
- **loop count-in & seek state (`lib/engine/stage_engine.dart`, `lib/practice/stage_controller.dart`)**: `StageEngine.countInBeat` and `StageUiState` assumed count-in always happened at `currentBeat < 0.0`, so looping measure 1+ with count-in returned `countInBeat = null` and emitted `measureIndex: 0`. computed count-in relative to `_loop?.start ?? 0.0`, cleared `isCountingIn`/`countInBeat` on `seekToBeat`, guarded non-positive `beatsPerMeasure`, and synced the engine's count-in fields onto `StageUiState`.
- **auto-detected 6/8 tempo contract (`backend/app/quantize.py`)**: `detect_meter()` treats `tempo_bpm` as the dotted-quarter pulse rate (checking 1/3 and 2/3 subdivisions), while `quantize_notes()` treats `tempo_bpm` as `beatUnit` (eighth-note) BPM. calling `quantize_notes()` on 6/8 audio without an explicit meter collapsed all 6 eighths into beats `0.0..1.5` with collisions. when `detect_meter()` auto-detects a compound meter and `beat_unit` is unset, `quantize_notes()` now multiplies `tempo_bpm` by 3 before quantizing and storing `LevelModel.tempo` (explicit `beats_per_measure`/`beat_unit` callers keep their existing contract).

notes before adding other compound meters (9/8, 12/8):
- `PaperStaffPainter._paintClefs` renders `_G.timeSig0 + level.beatsPerMeasure` as a single glyph, so two-digit numerators like `12/8` will need multi-digit glyph rendering during human UI review.
- `StageEngineConfig` hit windows are currently expressed in raw beats (0.1 perfect / 0.5 miss), which is noticeably tighter in wall-clock time for auto-detected 6/8 at 360 eighth-note BPM (~17 ms perfect window vs ~50 ms at 120 quarter-note BPM). decide whether to scale scoring windows by `beatUnit` or keep them per-beat before widening compound meter support.
- onset-only `detect_meter()` cannot distinguish a 6/8 piece already provided at eighth-note tempo (all integer beats) from 3/4 waltz time without beat-accent grouping.

### piece-to-drill links (domain layer)

added optional `DrillLink` entries (`drillStageId`, `label`, `reason`, optional `startMeasure`/`endMeasure`) on `StageModel` with an empty default so legacy JSON stays clean.

reused existing built-in short stages as drills instead of adding a separate drill catalog or genre browser: attached authored links on `stage_beginner_two_bar_phrase`, `stage_1` (`C Major Scale`), `stage_2` (`Ode to Joy`), and `stage_3` (`Mixed Rhythms`), while keeping `imported_*` stages strictly free of drills.

added `PieceDrillsEvaluator` (`lib/engine/piece_drills.dart`) to resolve valid non-imported links, drop self/missing/imported targets and clamped duplicates, surface `primaryDrill`, and construct `DrillReturnTarget` records defaulting to a full-piece return. wired `pieceDrillsProvider` plus `activeDrillReturnProvider` / `drillReturnTargetForStageProvider` via `ActiveDrillReturnNotifier`. left UI screens untouched for human review.

## 2026-12-23

### contextual hints and fingering (domain layer)

added optional `finger` (1–5) on `LevelNote`, `StageHint` (`handPosition`, `explanation`) on `StageModel`, and `targetFingers` on `WaitingHint` (leaving `hintText` untouched and keeping legacy JSON decoding clean with nulls).

added `ContextualHintsEvaluator` (`lib/engine/contextual_hints.dart`) to gate authored hints behind visibility and hand selection while strictly refusing to infer fingering for imported pieces or rests. authored standard right-hand fingerings and guidance on the five beginner stages, `stage_1` (`C Major Scale`), and `stage_2` (`Ode to Joy`), while keeping `stage_3` (`Mixed Rhythms`) guidance-only so fingering stays genuinely optional.

persisted `AppSettings.showContextualHints` in `SettingsRepository` and wired `contextualHintsProvider` / `stageContextualHintsVisibleProvider` on `StageController`, syncing live with `settingsProvider`. left score/UI rendering untouched for human review.

### lessons inside the books (domain layer)

added `BookContentsEvaluator`, `BookDefinition`, `BookLessonEntry`, and `BookContents` (`lib/engine/book_contents.dart`) to expose a book's `nextActivity` and a bounded `shortContents()` list with completed and available entries while keeping imported pieces separate in `Your Pieces`. deliberately reused existing `StageModel` IDs and `prerequisites` (resolving cross-book prerequisites like `stage_1` -> `stage_beginner_two_bar_phrase` across the full stage list) instead of introducing a separate lesson-step model.

wired `allBookContentsProvider`, `bookContentsProvider`, and `currentBookNextActivityProvider` in `lib/data/progress_repository.dart` using `LevelRepository.isImportedLevel` rather than duplicating stage lists. left UI screens untouched for human review.

### beginner method book stages & lesson metadata

extended `StageModel` with optional `objective`, `StageDemonstration`, and `StageFallback` fields (keeping legacy JSON decoding clean with nulls) so each lesson activity can carry one focus, a demo range/speed, and a practical fallback without introducing a separate lesson-step model.

authored five sequential beginner activities in `LevelRepository` before `stage_1` (`C Major Scale`), `stage_2` (`Ode to Joy`), and `stage_3` (`Mixed Rhythms`): `stage_beginner_middle_c`, `stage_beginner_cde`, `stage_beginner_rest`, `stage_beginner_half_note`, and `stage_beginner_two_bar_phrase`. kept the existing `stage_1`–`stage_3` and `level_1`–`level_3` IDs intact so stored `ProgressRepository` keys and deep links don't break, chaining `stage_1.prerequisites` behind `stage_beginner_two_bar_phrase`.

added `currentStage`, `demonstrateActivity()` (restoring pre-demo speed cleanly on stop/complete via `demonstratePhrase(speed: ...)`), and reversible `applyStageFallback()` on `StageController` (restoring speed, loop range, and practice mode through `revertAssistance()`). left UI screens untouched for human review.

### continue suggestion engine & phrase error persistence

persisted `missedMeasureIndices` and `wrongPitchMeasureIndices` (defaulting to `[]` for legacy records) on `AttemptRecord` and forwarded them from `StageController` into `ProgressRepository` so coaching can reason across recent attempts rather than only the run that just ended.

added `ContinueSuggestionEvaluator` (`lib/engine/continue_suggestion.dart`) and `continueSuggestionProvider` using a small deterministic rule order: first playthrough -> recent/recurring phrase errors (using the highest successful slower timed tempo or stepping down one notch along `0.5 / 0.75 / 1.0`) -> step up from best successful slow full run toward target tempo -> next unlocked piece (or a 95% polish run on the final piece). every suggestion carries a measurable session goal (scope, pass count, BPM, accuracy). left `HomeScreen` untouched for human UI review.

## 2026-11-20

### mastery at tempo vs assisted completion

separated full-tempo mastery runs from slowed-down or assisted runs so bounded attempt history tracks real progress accurately instead of awarding full stage mastery when training wheels were turned on.

## 2026-11-19

### attempt detail, wrong pitches & specific coaching

updated `StageEngine._tryMatchNote` so confirmed wrong pitches inside an open hit window map distinctly to `NoteHitResult.wrongPitch` (still score 0.0, but tracking struck pitch and signed timing error separately from skipped/missed expected notes). stray notes played well outside any hit window (rests, early strikes) still stay ignored.

bundled everything into `AttemptDetail` -> `ResultsObservationEvaluator` so `ResultsPage` gives concrete feedback ("Practise bars X-Y", rushing vs dragging per section) or points straight to the next stage, while empty or early-abandoned attempts strictly suppress fabricated advice (`isAbandonedOrEmpty: true`).

### reversible difficulty offers, hand filtering & 6/8 meter

wired `HandSelection` consistently across playback, visual hints, and pitch scoring (plus `isHandAssignmentUnknown` warnings when music data lacks hand tags), added reversible mid-run difficulty assistance offers tracked with `loopPassCompleted`, and finished 6/8 `MeterGrouping` with count-in + `effectiveBpm`.

## 2026-11-18

### waiting mode, phrase demos & loop-safe seeking

split `PracticeMode.waiting` cleanly from timed playback with contextual hints and state preservation, muted live mic scoring automatically during `AudioReviewSynthesizer` phrase demos (restoring input cleanly after), and fixed measure-range loop seeking so repeated loops isolate each pass cleanly.

## 2026-11-14

### input latency calibration & polyphony limits

added `referenceFrequency` tuning plus calibrated `inputLatency` (`TimingTrend.uncalibrated` keeps uncalibrated runs from giving bogus early/late coaching!).

also verified live mic YIN detection is inherently monophonic: rather than pretending single-pitch audio tracks chords reliably, polyphonic passages cleanly require MIDI (`requiresMidi`) rather than silently mis-scoring notes.

## 2026-11-09

### settings, piece library, add-a-piece & on-screen keys

extended the method-book layout (`BookPage` + circled `Choices`) across Settings, All Pieces, and Add a Piece (with `importAvailableProvider` hiding file/recording import on web builds lacking tokens, plus macOS sandbox entitlements for network client + user-selected files).

added a 4th input source (on-screen touch keys modeled on Simply Piano's `TouchCourse1`) emitting the exact same `PitchEvent(struck: true)` as MIDI while turning the mic off so it doesn't hear itself. fixed single-voice tone cutoff with `PooledTonePlayer` (6 round-robin `FlutterSoundPlayer` voices so fast runs and chords ring over each other).

## 2026-11-07

### strung 8-pass concept, bass/grand staves & bravura escape warning

refined the Strung visual concept (an 8-pass Blender editorial aesthetic for the cover + music desk) alongside bass/grand staves, metronome/loop controls, and a note to watch out for Bravura SMuFL font escaping / fallback rendering across test hosts.

## 2026-11-06

### wiped old frontend for redesign

cleared out the earlier frontend shell on `redesign/app-ui` to rebuild around the method-book / Strung direction without carrying legacy navigation baggage forward.

## 2026-10-30

### simply piano study & v1.1 practice desk roadmap

dug through Simply Piano 7.33.10's onboarding and teaching flow (`TouchCourse1`, progressive guidance, calm pacing), then drafted v1.1: notation cleanup, middle-C input check, music desk landing, method-book browsing, and Blender-rendered piece covers.

## 2026-10-29

### practice desk concept & penciled-c brand (`#2456C8`)

committed to making the app feel like an open paper music desk instead of a dark neon rhythm game: light-only warm paper backdrop, ask for practice input before grabbing mic permissions, and locked in the Penciled-C `#2456C8` blue pencil mark.

## 2026-10-26

### ci timeout caps & auto-merge verification gate

bounded CI job runtimes so hung Flutter/Android jobs don't burn runner minutes, and fixed an issue where token-suppressed bot merges slipped past deployment triggers without running checks.

## 2026-10-25

### web audio & ble midi fixes, plus `/tour/` + `/app/` split

chased down a cluster of real web/device bugs:

- infinite Riverpod retry hang on hosted web when audio initialization failed
- `WebPcmRecorder` needing clean 44.1kHz resampling for browser mic streams
- switched playhead timing onto `clock.stopwatch()` instead of drift-prone tick deltas
- BLE MIDI `midiPitchStreamProvider` rebuilding unpredictably mid-session
- MIDI-only mode accidentally skipping or hanging on mic permission checks

also hosted the Astro showcase at `/` (`site/`) while serving the Flutter Web app cleanly at `/app/`.

## 2026-10-21

### v1.2 notation, meter expansion, continue hub & settings

rolled out grand staff rendering, 3/4 + 6/8 meter detection, SMuFL numerals, audio review synth, Continue hub on home, and the calibration/settings page.

## 2026-09-20

### major flutter dependency bumps

upgraded lagging Flutter/Dart dependencies cleanly across audio, routing, and Riverpod without breaking web or Android builds.

## 2026-09-14

### vercel switched from fastapi to flutter web

retired Vercel's FastAPI preset, moved root directory back out of the old monorepo subpath, and pointed builds at `scripts/build_web.sh` -> `build/web` behind GitHub Actions gates.

## 2026-09-12

### android packaging on x86_64 ci

kept regular Flutter tests/analyze on the ARM64 Linux build VM while offloading Android debug APK packaging + emulator smoke tests to `x86_64` GitHub Actions.

## 2026-09-06

### dropped staging branch & ruff alignment

retired `staging` (identical to `main` anyway) and tweaked Ruff `pip check` rules because Basic Pitch skips TensorFlow on purpose in favor of ONNX runtime.

## 2026-09-05

### durable ingestion worker (fastapi + sqlite wal)

moved ingestion off Vercel serverless limits completely: persistent FastAPI API + separately supervised SQLite-WAL worker + filesystem spool, bearer tokens, bounded uploads, lease recovery, cancellation tombstones, HTTPS-only YouTube acquisition, and `/ready` health checks.

## 2026-08-28

### results flow & squeezing vercel python under 500 mb

before pulling the backend off Vercel, hit a 522.97 MB bundle limit failure: stripped optional `scikit-learn` (post-resolve) and `uvicorn` extras so the ONNX-only Python 3.12 env dropped to ~480 MB with all 39 backend tests passing.

wired the missing results route too so finished runs save completion stats and hydrate imported levels on reload.

## 2026-08-20

### audio ingestion backend merged + subtree structure

merged `IngestionRepository`, `ImportScreen`, `ReviewScreen`, `LevelListScreen`, `go_router`, and FastAPI `backend/` into `main`. (`code-wes-projects` consumes this repo as a git subtree at `apps/piano-tool/`, while `Builder106/piano-tool` stays canonical.)

## 2026-08-18

### ui revamp phase 2: practice screen & engine fixes

replaced the crusty single-screen prototype with `PracticeScreen` + `StageController`:

- deliberately kept `stageControllerProvider` without `.autoDispose` until real multi-stage routing landed so rebuilds wouldn't wipe active engine state
- shared a single `audioEngineProvider` across permission checks and the live pitch stream (opening the mic twice breaks retry-after-denial)
- discovered `StageEngine.setPlaybackSpeed` had literally just been two comments ignoring its argument while `_config` stayed `final` :) fixed it for real
- caught a staff-height overflow visually in screenshots (`staffGeometryForBand` + `kDefaultMaxStaffHeight`) after 92 green unit tests swore everything was fine :/

## 2026-08-17

### ui revamp phase 1: staff geometry, bravura & golden traps

rebuilt typography, Material 3 tokens, and staff math after realizing the old prototype was hard-coded for wide desktop and overflowed a 1080px portrait phone by 211px (`README.md` also documented fake `pitch`/`clef` fields that didn't exist in `LevelModel`!).

four hard lessons from phase 1:

1. shape before color: filled/hollow/ringed/crossed noteheads encode hit state structurally for red-green colorblindness
2. Bravura + bundled fonts: stopped fetching `google_fonts` over the network and loaded SMuFL Bravura + variable Cormorant/IBM Plex Sans locally via `fontVariations` (`wght` axis, since registering one variable file five times gave zero weight contrast!)
3. staff-space units: sizing notes, clefs, and header offsets together in staff-spaces killed a nasty collision where tall staves pushed the time signature right over the opening notes
4. `flutter_test_config.dart` is mandatory: goldens render tofu boxes and pass happily unless fonts load inside test config (always eyeball the actual golden PNGs!)

one of those subtle things that prolly would have haunted every release if we hadn't checked the PNG pixels directly.
