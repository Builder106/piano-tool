# Piano Tool Roadmap

Piano Tool should feel like an expressive music desk that helps a learner
understand the score, practise a difficult passage, and know what to try next.

Updated 30 October 2026 from the
[Simply Piano study](docs/research/2026-10-30-simply-piano-study.md), its
[evidence summary](docs/research/2026-10-30-simply-piano-evidence.json), and
the follow-up UI review. Keep the music desk, method books, cool paper,
lacquer, and blue pencil identity. Improve composition, tactile response,
and continuity throughout the practice journey.

## Implemented foundation

These capabilities are present in the reviewed source. Checked items record
implementation; they do not certify current hosted behavior, physical input
reliability, or completed musical validation.

- [x] **Continue desk and navigation:** Current lesson, opening score preview,
  recent progress, method-book selection, and conditional import access.
- [x] **Learner settings and input choice:** Saved starting speed, timing
  tolerance, light/dark appearance, and microphone or digital piano selection
  before requesting input access.
- [x] **Microphone and MIDI input implementations:** Web audio capture,
  native recording, Web MIDI, and native USB/Bluetooth MIDI integration.
- [x] **Import review playback and corrections:** Synthesized preview,
  pitch and duration editing, and false-note deletion.
- [x] **Staff foundation:** Grand and bass staff selection, brace, voice
  assignment, Bravura time signatures, and differentiated hit feedback.
- [x] **Meter candidates:** Backend quantization supports 4/4, 3/4, and 6/8.
- [x] **Visual foundation:** Rendered keyboard and cloth covers, paper
  surfaces, pencil marks, book lift interactions, and pencil draw animations.

## v1.1: Trust the exercise and bring practice to life

Start with one complete journey: select a book, play a phrase, and receive a
marked sheet. Develop the visual improvements alongside notation and input
reliability so the interaction is both expressive and accurate.

### Musical notation and scoring

- [x] **Faithful rhythm engraving:** Carry `durationBeats` and `isRest`
  through `PlacedNote` and staff layout. Draw conventional whole, half,
  quarter, and eighth notes, dots, flags, and rests for supported content.
  Rests are derived from the gaps in each measure. Ties across a barline
  are not engraved yet; such a note is written up to the barline.
- [x] **Separate notation from feedback:** Keep the musical notehead intact
  when a note becomes active, hit, or missed. Use an outline, underline, or
  adjacent mark for performance state, with shape/text support beyond color.
  A half note must remain recognizable before and after scoring.
- [x] **Accidentals and note spelling:** Preserve the written pitch needed
  for sharps, flats, and later key signatures before expanding the lesson
  vocabulary. MIDI pitch alone does not encode enharmonic spelling.
  `LevelNote.alter` carries an authored spelling; black keys default to
  sharps. Key signatures remain.
- [x] **Fresh strikes for repeated notes:** Preserve MIDI note-on identity
  and evaluate microphone onset detection. A held or decaying pitch must not
  score the next repeated note solely because its timing window opens.
  Implemented: MIDI note-ons are strikes, and microphone frames start a
  strike on a pitch change, a silence, or a swell. The microphone
  thresholds still need evaluation on real pianos.
- [x] **Honest polyphony support:** Verify simultaneous-note matching and
  chord behavior separately from grand staff rendering. The microphone's
  YIN detector estimates a fundamental pitch; require and label MIDI for
  lessons that need capabilities the acoustic path cannot yet verify.
  Implemented: StageEngine matches and scores simultaneous notes and chords
  across all timing windows; LevelModel detects polyphony; StageModel
  flags and labels MIDI requirements; StageController enforces MIDI-only
  scoring for polyphonic lessons.

### Instrument setup and calibration

- [x] **Unscored input check:** After the existing source choice, ask for a
  central key and show the incoming pitch and corresponding keyboard key.
  Distinguish permission granted, a device connected, and a note received.
  Provide retry and explicit skip; repeat the check after device changes.
- [x] **Useful input diagnostics:** Distinguish silence, weak signal, and
  unstable pitch. MIDI-only setup must remain free of microphone requests.
  Permission alone must not display a claim that the piano was heard.
- [x] **Measured calibration:** Validate input latency, microphone threshold,
  and reference tuning with representative hardware. Keep timing tolerance
  separate from pitch tuning, and calibrate before generating timing advice.
  Do not copy another app's device offsets or recognition thresholds.
  Implemented: PitchDetector honors AudioEngineConfig.referenceFrequency
  and rejects frames below minVolumeThreshold / minConfidenceThreshold;
  PitchCalibration handles reference pitch and cent deviation;
  StageEngineConfig and AppSettings support calibrated inputLatency;
  StageEngine compensates measured input latency while preserving signed
  timing errors; TimingAdvice guards and refuses to generate timing advice
  until input latency is calibrated.

### UI composition and response

- [x] **A stronger home composition:** Make the current lesson an open
  method book with its score visible; arrange the remaining books as a
  smaller collection. Use deliberate scale and spacing. Retain the
  distinction for imported pieces and avoid an equal-card dashboard.
- [ ] **Lesson illustrations:** Original artwork tied to each lesson,
  authored in Blender or Glaxnimate, for the open book's pages.
  Done so far: every built-in lesson has an ink drawing on its open page.
  They are vectors drawn by `design/lessons/draw.py`, so this stays open
  until they are accepted as they are or redrawn in Glaxnimate.
- [x] **Clearer material and color hierarchy:** Strengthen separation between
  lacquer, cool neutral paper, cloth covers, and blue pencil actions. Give
  the current lesson the richest emphasis. Preserve contrast and avoid
  cream surfaces or decoration that competes with reading.
- [x] **A practice composition built around playing:** Rebalance the existing
  control column, metrics strip, score, and keyboard. Give the current
  musical task priority; keep controls stable while playing and move
  secondary choices into the paused state.
- [x] **Book-to-score continuity:** Carry the selected book into its practice
  sheet; mark that sheet on completion and reflect the result on the book
  when returning to the desk. Keep navigation usable throughout and provide
  immediate equivalent states with reduced motion.
- [x] **Tactile musical feedback:** Add a brief press/release response to
  detected keys, a restrained completion treatment around notes, and a
  pencil acknowledgement when a measure is resolved successfully. Keep
  notation steady and distinguish completion from successful playing.
- [x] **A readable keyboard range:** Offer a closer view of the relevant
  octave or two, clear target/played-key states, and optional note labels.
  Retain full-keyboard orientation and explicit range navigation. Avoid
  automatic viewport shifts while the learner is reading.
- [x] **An expressive results sheet:** Draw the accuracy circle and place a
  completion star once when earned. Annotate the actual difficult passage
  and carry the marked score into the next action. Keep summary text visible
  without waiting for animation; avoid persistent celebratory loops.

## v1.2: Short phrase practice and useful results

### Practice transport and assistance

- [x] **Measure selection and repeat:** Let learners select a short range,
  seek within it, and repeat it. Scope scoring to that range and define a
  fresh attempt for each repeat. `seekToBeat` currently preserves note
  results and accumulated score, so wiring it directly to a loop is unsafe.
  Implemented: StageEngine scopes pitch matching, note states, scoring,
  and misses strictly to the active loop range; fresh attempts are defined
  on repeat wraps with reset scores and counts; seekToBeat is loop-safe,
  clamping within bounds and safely resetting/recalculating attempt results
  without polluting notes outside the range; StageController supports
  loopRange and loopBar with StageUiState loopRange tracking.
- [x] **Listen first:** Reuse the existing synthesizer to demonstrate a
  selected phrase. Suspend microphone scoring during demonstration so
  playback cannot score itself; restore the learner's selected input.
  Implemented: StageEngine supports phrase demonstration across selected
  ranges, sounding notes via AudioSynthesizer while ignoring incoming pitch
  events and skipping miss evaluation; StageController coordinates
  demonstratePhrase/demonstrate/stopDemonstration, tracking isDemonstrating
  and suspending microphone scoring in isMicrophoneScoringActive so audio
  playback cannot score itself; resets note states to upcoming and restores
  the learner's selected input upon phrase completion or stopping.
- [x] **Learn notes and play in time:** Provide distinct waiting and timed
  modes. Waiting offers contextual hints without awarding a timed score.
  Preserve notation and accessible state information in both modes.
  Implemented: StageEngine and StageController support distinct PracticeMode.timed
  and PracticeMode.waiting modes; waiting mode holds the playhead at awaited notes,
  disabling miss evaluation and timer progression while generating contextual WaitingHint
  feedback with note names, target beats, and wrong-note corrections; note hits in
  waiting mode do not award timed score points (score remains 0); notation (notes,
  note states, staves) and accessible state descriptions (StageUiState.accessibleDescription)
  are preserved across both modes.
- [x] **Count-in and metronome:** Add an optional count-in and beat reference
  that follow the selected tempo and meter, including appropriate 6/8
  grouping. Show effective BPM alongside the existing speed multiplier.
  Implemented: `MeterGrouping` supports simple (4/4, 3/4, 2/4) and compound (6/8,
  9/8, 12/8) meter classifications, providing correct compound 6/8 pulse accents
  (primary downbeat on beat 0, secondary accent on beat 3, and subdivisions on beats
  1, 2, 4, 5); `ToneGenerator` and `AudioSynthesizer` synthesize distinct woodblock click
  WAV buffers for `downbeat`, `secondaryAccent`, `regular`, and `subdivision` beats;
  `StageEngine` emits `StageEvent.beat` with beat classification across tempo and speed
  multiplier changes, supports optional pre-roll count-in with negative beat progression
  and pitch scoring suppression, and computes `effectiveBpm`; `StageController` and
  `StageUiState` expose `effectiveBpm`, `speedMultiplierLabel`, count-in state tracking,
  synthesizer click triggering, and microphone scoring suspension during count-in.
- [x] **Hand selection:** Offer left, right, or both hands where authored
  voice data supports it. Filter playback, hints, and scoring consistently;
  identify content whose hand assignment is unknown.
  Implemented: `HandSelection` (`both`, `right`, `left`) and `NoteHand` (`right`,
  `left`, `unknown`) support hand filtering where authored voice data exists
  (`LevelHandSupport` extension classifies `hasAuthoredVoices`, `isHandAssignmentKnown`,
  `isHandAssignmentUnknown`, and `supportedHands`); content without distinct authored
  voices is cleanly identified as `isHandAssignmentUnknown` and restricted to `both`;
  `StageEngine` validates hand selection against supported hands and filters phrase
  demonstration playback, waiting-mode playhead progression and contextual hints,
  timed-mode pitch matching, miss checking, seeking, and stage completion stats
  (`accuracy`, `totalNotes`, `hitNotes`) to strictly include notes of the active hand;
  `StageController` and `StageUiState` expose `handSelection`, `supportedHands`,
  `isHandAssignmentKnown`, and reactive Riverpod providers, with screen reader
  announcements in `accessibleDescription` prefixed by active hand context.
- [x] **Assistance after difficulty:** After repeated unsuccessful attempts,
  offer a shorter phrase or slower speed with a clear way back. Keep the
  change visible and reversible; do not silently change mode or tempo.
  Implemented: `DifficultyAssistanceEvaluator` derives deterministic assistance
  offers (`AssistanceOffer`) after repeated unsuccessful attempts (< 80% accuracy)
  in timed mode, identifying the most-missed measure to suggest a targeted single-measure
  drill or sub-range, alongside stepped-down playback speeds (1.0 -> 0.75 -> 0.5);
  `StageEngine` emits `StageEvent.loopPassCompleted` on repeat wraps; `StageController`
  and `StageUiState` expose `assistanceOffer`, `appliedAssistance`, and consecutive
  failure metrics without silently changing tempo, loop, or mode; actions
  (`applySlowerSpeed`, `applyShorterPhrase`, `applyAssistance`, `revertAssistance`,
  `dismissAssistanceOffer`) preserve baseline parameters in `AppliedAssistance` for
  a clear way back; screen reader announcements in `accessibleDescription` and reactive
  Riverpod providers keep assistance visible and accessible.

### Coaching and progress

- [x] **Preserve attempt detail:** Carry note results and signed timing errors
  into the results flow. Separate a missed expected note from a confirmed
  wrong pitch; the current scorer does not classify every unexpected pitch.
- [x] **Results that lead somewhere:** Derive a specific observation and
  difficult measure range from the completed attempt. Offer practice of
  that range, or the next available stage after success. Keep replay and
  return-to-desk actions. Empty or abandoned attempts must not invent advice.
  Implemented: `ResultsObservationEvaluator` derives specific observations
  and contiguous difficult measure ranges `(startMeasure, endMeasure)` by
  analyzing confirmed wrong pitches, missed expected notes, and signed
  timing errors per measure; empty or uncompleted/abandoned attempts are guarded
  to never invent advice (`isAbandonedOrEmpty`); `RunSummary` and `ResultsPage`
  offer focused practice of the difficult measure range (`Practise bars X–Y` /
  `Practise bar X`) or the next available stage after successful runs
  (`Next piece: Title`), while preserving 'Play again' (replay) and 'Back to pieces'
  (return-to-desk) actions; `StageController` and `StageUiState` expose
  `difficultMeasureRange`, `specificObservation`, `nextStageId`, `nextStageTitle`,
  and `practiceDifficultRange()` with reactive Riverpod providers.
- [x] **Mastery at a tempo:** Store a bounded history of exercise, range,
  hand, mode, tempo, result, and date. Distinguish assisted completion from
  timed performance; a high score earned slowly does not establish target
  tempo readiness. Preserve existing bests during any storage migration.
  Implemented: `AttemptRecord` and `AttemptResult` capture exercise, measure
  range, hand selection, practice mode, effective and target tempo, speed,
  scoring result, timestamp, and assisted status; `StageProgress` stores a
  bounded attempt history (default 50 entries) per exercise, with
  `targetTempoReady`, `targetTempoReadyAt`, `bestTargetTempoAccuracy`, and
  `bestTargetTempoScore`; `ProgressRepository` distinguishes assisted completion
  (waiting mode, slow tempo < 1.0, or active difficulty assistance) from timed
  performance, preventing slow runs from establishing target tempo readiness
  while preserving existing bests across legacy storage decoding;
  `StageController` records full attempt context on stage completion and loop
  pass boundaries; reactive providers (`isTargetTempoReadyProvider`,
  `stageHistoryProvider`) expose mastery and history.
- [x] **A useful Continue suggestion:** Use recent phrase errors and
  successful tempos to suggest one activity on the current lesson sheet.
  Start with a small deterministic rule and a measurable session goal.
  Implemented: `AttemptRecord` persists sorted deduplicated
  `missedMeasureIndices` and `wrongPitchMeasureIndices` (defaulting to
  empty for legacy entries); `ProgressRepository.record` and
  `StageController` forward phrase error measures from `AttemptDetail`;
  `ContinueSuggestionEvaluator` deterministically derives one
  `ContinueSuggestion` (`firstRun`, `practicePhrase`, `buildTempo`,
  `fullRunAtTempo`, or `nextPiece`) with a measurable session goal
  (scope, pass count, BPM, and accuracy threshold) from recent phrase
  errors and highest successful timed tempos; `continueSuggestionProvider`
  exposes it reactively for the current lesson sheet. Home shows
  it as a line of plain words and a button that opens the piece ready to go.

## v1.3: A small authored learning path

- [x] **Beginner method book:** Teach middle C, C-D-E, a rest, a half note,
  and a two-bar phrase before the existing melody and scale. Each activity
  gets one objective, a demonstration, and a useful fallback.
  Implemented: `StageModel` carries optional `objective`,
  `StageDemonstration`, and `StageFallback` metadata (backward-compatible
  with legacy JSON). `LevelRepository` authors five sequential beginner
  activities (`stage_beginner_middle_c`, `stage_beginner_cde`,
  `stage_beginner_rest`, `stage_beginner_half_note`, and
  `stage_beginner_two_bar_phrase`) ahead of `stage_1` (`C Major Scale`),
  `stage_2` (`Ode to Joy`), and `stage_3` (`Mixed Rhythms`), keeping existing
  stage IDs and saved progress keys intact. `StageController` adds
  `currentStage`, `demonstrateActivity()` (with speed restoration via
  `demonstratePhrase(speed: ...)`), and reversible `applyStageFallback()`.
  Home shows the objective; practice offers Hear it and Set up.
- [x] **Lessons inside the books:** Show the next activity and a short
  contents list with completed and available entries. Reuse existing stages
  and prerequisites before adding a more general lesson-step model.
  Implemented: `BookContentsEvaluator` (`lib/engine/book_contents.dart`)
  reuses existing `StageModel`s and `prerequisites` (no separate lesson-step
  model) to group authored stages into `Beginner Method Book` and
  `First Repertoire` while keeping imported pieces distinct in `Your Pieces`.
  `BookContents` exposes `entries`, `nextActivity`, `completedEntries`,
  `availableEntries`, `lockedEntries`, cross-book prerequisite labels, and
  `shortContents()` (bounded around `nextActivity`, defaulting to completed
  and available entries only). Reactive Riverpod providers
  (`allBookContentsProvider`, `bookContentsProvider`,
  `currentBookNextActivityProvider`) expose the contents from
  `progress_repository.dart`. Home lists the books in parts and circles
  the next piece.
- [x] **Contextual hints and fingering:** Provide optional authored finger
  numbers, hand-position guidance, and an explanation beside the score.
  Let learners hide hints as they progress. Do not infer correct fingering
  from imported pitches alone.
  Implemented: `LevelNote.finger` (optional 1–5), `StageHint` (`handPosition`,
  `explanation`), and `WaitingHint.targetFingers` preserve authored hints
  without breaking legacy JSON. `ContextualHintsEvaluator`
  (`lib/engine/contextual_hints.dart`) enforces strict authored-only rules
  (never inferring fingering for imported pieces or rests, and honoring
  active hand selection) and visibility gating while preserving availability
  flags. Built-in beginner stages, `stage_1` (`C Major Scale`), and `stage_2`
  (`Ode to Joy`) carry authored finger numbers and guidance; `stage_3`
  (`Mixed Rhythms`) demonstrates optionality with guidance only.
  `AppSettings.showContextualHints` persists hint visibility via
  `SettingsRepository`, and `StageController` exposes
  `contextualHintsProvider` and `stageContextualHintsVisibleProvider` synced
  with settings. The practice page writes finger numbers over the staff
  and the guidance above it; Set up turns them off.
- [x] **Piece-to-drill links:** Attach useful short exercises to a piece and
  return learners to the full piece afterward. Keep imported pieces distinct
  and defer a broad genre browser until the catalog warrants it.
  Implemented: `DrillLink` (`drillStageId`, `label`, `reason`, optional
  `startMeasure`/`endMeasure`) on `StageModel` (backward-compatible with legacy
  JSON) reuses existing built-in short exercises without introducing a separate
  drill catalog or genre browser. `LevelRepository` attaches authored drill
  links to `stage_beginner_two_bar_phrase`, `stage_1` (`C Major Scale`),
  `stage_2` (`Ode to Joy`), and `stage_3` (`Mixed Rhythms`) while leaving
  imported pieces free of drills. `PieceDrillsEvaluator`
  (`lib/engine/piece_drills.dart`) resolves links with prerequisite/completion
  state, guards against imported/self/missing/duplicate targets, selects a
  `primaryDrill`, and builds `DrillReturnTarget` routes back to the full
  piece. `pieceDrillsProvider` (`lib/data/progress_repository.dart`),
  `activeDrillReturnProvider`, and `drillReturnTargetForStageProvider`
  (`lib/practice/stage_controller.dart`) expose reactive drill resolution and
  return-to-piece session state. Home offers the drill as a warm-up and the
  marked page leads back to the full piece.
- [x] **Broader meter validation:** Check notation, count-in, quantization,
  and scoring together for 3/4 and 6/8 before adding other compound meters.
  Implemented: Validated 3/4 and 6/8 end-to-end across pure engraving, count-in
  (including loop count-in starting after measure 0), backend quantization, and
  timed/waiting scoring. Fixed three cross-layer bugs found during validation:
  (1) `engrave()` (`lib/practice/notation.dart`) now groups beams by 3-beat
  compound pulse (`[0,1,2] [3,4,5]` in 6/8 instead of pairs of two) and splits
  compound-meter rests across 3-beat pulse boundaries so rests do not cross
  the middle of the bar; (2) `StageEngine` (`lib/engine/stage_engine.dart`) and
  `StageController` (`lib/practice/stage_controller.dart`) now compute and sync
  `isCountingIn`, `countInBeat`, and `measureIndex: -1` relative to the active
  loop start threshold (and clear count-in state on `seekToBeat`); and
  (3) `quantize_notes()` (`backend/app/quantize.py`) converts `tempo_bpm` from
  the dotted-quarter pulse rate assumed by `detect_meter()` to eighth-note
  `beatUnit` BPM when auto-detecting compound meters like 6/8 so onsets no
  longer collapse into colliding beats. Added regression coverage in
  `test/practice/notation_test.dart`, `test/engine/meter_validation_test.dart`,
  and `backend/tests/test_quantize.py`. Two-digit time
  signature glyphs are still needed before adding 12/8.
- [x] **Retention and ear training:** Add spaced repetition and interval
  exercises after phrase attempts and tempo-aware history provide a useful
  foundation. Prefer clear recall goals over streak pressure.
  Implemented: `ReviewSchedule` (`lib/engine/review_schedule.dart`) brings a
  learned piece back after 1, 3, 7, 14, 30 and 60 days, and Home says when it
  is time. `EarTraining` (`lib/engine/ear_training.dart`) and Ear practice
  play two notes and ask for the second, adding wider distances as the near
  ones are known. Neither keeps a streak.

## v2.0: Sheet music OMR and advanced ingestion

- [ ] **Optical music recognition:** Extend the feasibility work into a
  photograph/scan-to-level pipeline using Audiveris and MusicXML, with review
  and correction before practice.
- [ ] **Source separation:** Evaluate piano isolation from mixed recordings
  before Basic Pitch inference. Compare transcription quality with and
  without separation on representative examples.
- [ ] **Import editing beyond current controls:** Evaluate start-time,
  measure-boundary, hand/voice, and notation corrections as real imports
  expose gaps. Pitch, duration, start time, hand and deletion controls
  exist, with undo; bar lines and tempo cannot be changed yet.

## Validation and delivery gates

- [ ] **Rendered UI review:** Capture the book-to-practice-to-results journey
  on current builds at phone and tablet sizes, including 320, 375, 414, and
  768 px widths, landscape layouts, and larger text. Assess hierarchy,
  keyboard legibility, clipping, material contrast, and transition continuity.
  Done so far: every screen rendered and looked at from 320 to 1280 px wide,
  in landscape, and with text at 1.5 times; layout tests cover text at twice
  the size. Still open: watching the moves between screens on a real device.
- [ ] **Accessible interaction and motion:** Verify keyboard/focus behavior,
  assistive-technology labels, non-color feedback, contrast, and reduced
  motion. Every animation needs a useful static equivalent. Use existing
  Flutter motion support where it fits; author original 3D assets in Blender
  and vector art/animation in Glaxnimate.
  Done so far: tests check labels, tap sizes and contrast on the screens,
  that Home works from the keyboard alone, and the computer's letter keys can
  play the piano. Still open: a pass with VoiceOver and TalkBack, and motion.
- [x] **Musical and attempt checks:** Cover duration/rest engraving through
  every feedback state, repeated notes, range boundaries, replay resets,
  tempo changes, hand filtering, and waiting versus timed scoring. Repeating
  a phrase must not inherit results or double count earlier hits.
  Checked by tests in `test/engine` and `test/practice`, and by looking at
  each note length in each feedback state. Quick notes used to run together
  on the marked page; the staff now widens for them.
- [ ] **Physical input checks:** Verify acoustic microphone, USB MIDI, and
  Bluetooth MIDI on supported devices/browsers. Record platform limits,
  denied access, disconnect/reconnect behavior, and background/resume cases.
  Synthetic input proof does not establish physical instrument reliability.

The current research is static package and source inspection. The supplied
Android app was not launched. Bundled variants do not establish active
features, and Simply's documentation distinguishes Android and iOS controls.
A review of motion on a real device is still open.

## Out of scope

- Real-time client-side neural transcription; Basic Pitch remains a backend
  ingestion capability.
- Public cloud multi-tenant hosting, commercial microtransactions, and public
  social leaderboards.
- Reintroducing backend tokens or engine internals into learner settings.
  Backend configuration remains separate from instrument setup.
- Replacing the existing identity with Simply Piano's artwork, a copied
  screen structure, or a generic colorful course dashboard.
- A large catalog, generalized analytics framework, or extra animation
  dependencies before concrete content and interaction needs justify them.

For technical specifications, see [docs/specs/](docs/specs/). The October 29
journal decisions supersede the original UI specification's warm palette
and engine-heavy settings direction.
