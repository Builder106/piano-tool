import 'package:riverpod/riverpod.dart';
import '../models/level_models.dart';
import 'ingestion_repository.dart';

/// Repository for loading and managing levels/stages.
///
/// Levels are defined in Dart, in [_loadBuiltInLevels] below. There is no
/// JSON asset pipeline: an earlier version read `manifest.json` and
/// `stages.json` from `assets/levels/`, neither of which ever existed, and
/// silently fell back to these same built-in levels whenever that read
/// failed -- which was every time. Do not go looking for a JSON loader; there
/// isn't one.
class LevelRepository {
  final Map<String, StageModel> _stages = {};
  final Map<String, LevelModel> _levels = {};
  final Map<String, StageModel> _importedStages = {};

  LevelRepository() {
    _loadBuiltInLevels();
  }

  /// Load built-in levels as fallback
  void _loadBuiltInLevels() {
    // Beginner method book 1: Middle C
    final middleC = LevelModel(
      id: 'level_beginner_middle_c',
      title: 'Middle C',
      description: 'Find middle C and play it on four steady beats',
      tempo: 60,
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
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 60,
              startBeat: 1,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 1,
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 60,
              startBeat: 2,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 2,
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 60,
              startBeat: 3,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 3,
              finger: 1,
            ), // C4
          ],
        ),
      ],
    );

    // Beginner method book 2: C-D-E
    final cde = LevelModel(
      id: 'level_beginner_cde',
      title: 'C, D and E',
      description: 'Walk up and down between middle C, D and E',
      tempo: 64,
      beatsPerMeasure: 4,
      totalMeasures: 2,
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
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 62,
              startBeat: 1,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 1,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 64,
              startBeat: 2,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 2,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 62,
              startBeat: 3,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 3,
              finger: 2,
            ), // D4
          ],
        ),
        LevelMeasure(
          index: 1,
          startBeat: 4,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 60,
              startBeat: 4,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 0,
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 62,
              startBeat: 5,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 1,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 64,
              startBeat: 6,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 2,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 60,
              startBeat: 7,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 3,
              finger: 1,
            ), // C4
          ],
        ),
      ],
    );

    // Beginner method book 3: Quarter Rests
    final quarterRests = LevelModel(
      id: 'level_beginner_rest',
      title: 'Quarter Rests',
      description: 'Stay silent on the rests and come back in on time',
      tempo: 64,
      beatsPerMeasure: 4,
      totalMeasures: 2,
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
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 0,
              startBeat: 1,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 1,
              isRest: true,
            ), // quarter rest
            LevelNote(
              midiNote: 62,
              startBeat: 2,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 2,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 0,
              startBeat: 3,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 3,
              isRest: true,
            ), // quarter rest
          ],
        ),
        LevelMeasure(
          index: 1,
          startBeat: 4,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 64,
              startBeat: 4,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 0,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 62,
              startBeat: 5,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 1,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 60,
              startBeat: 6,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 2,
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 0,
              startBeat: 7,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 3,
              isRest: true,
            ), // quarter rest
          ],
        ),
      ],
    );

    // Beginner method book 4: Half Notes
    final halfNotes = LevelModel(
      id: 'level_beginner_half_note',
      title: 'Half Notes',
      description: 'Hold each note for two beats before moving on',
      tempo: 68,
      beatsPerMeasure: 4,
      totalMeasures: 2,
      measures: [
        LevelMeasure(
          index: 0,
          startBeat: 0,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 60,
              startBeat: 0,
              durationBeats: 2,
              measureIndex: 0,
              beatIndex: 0,
              finger: 1,
            ), // C4 half
            LevelNote(
              midiNote: 62,
              startBeat: 2,
              durationBeats: 2,
              measureIndex: 0,
              beatIndex: 2,
              finger: 2,
            ), // D4 half
          ],
        ),
        LevelMeasure(
          index: 1,
          startBeat: 4,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 64,
              startBeat: 4,
              durationBeats: 2,
              measureIndex: 1,
              beatIndex: 0,
              finger: 3,
            ), // E4 half
            LevelNote(
              midiNote: 60,
              startBeat: 6,
              durationBeats: 2,
              measureIndex: 1,
              beatIndex: 2,
              finger: 1,
            ), // C4 half
          ],
        ),
      ],
    );

    // Beginner method book 5: Two-Bar Phrase
    final twoBarPhrase = LevelModel(
      id: 'level_beginner_two_bar_phrase',
      title: 'Two-Bar Phrase',
      description: 'C, D and E, a rest and a long note in one short tune',
      tempo: 72,
      beatsPerMeasure: 4,
      totalMeasures: 2,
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
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 62,
              startBeat: 1,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 1,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 64,
              startBeat: 2,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 2,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 0,
              startBeat: 3,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 3,
              isRest: true,
            ), // quarter rest
          ],
        ),
        LevelMeasure(
          index: 1,
          startBeat: 4,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 62,
              startBeat: 4,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 0,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 64,
              startBeat: 5,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 1,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 60,
              startBeat: 6,
              durationBeats: 2,
              measureIndex: 1,
              beatIndex: 2,
              finger: 1,
            ), // C4 half
          ],
        ),
      ],
    );

    // Level 1: Simple C Major Scale
    final level1 = LevelModel(
      id: 'level_1',
      title: 'C Major Scale',
      description: 'Eight white keys in a row, up and back down',
      tempo: 80,
      beatsPerMeasure: 4,
      totalMeasures: 4,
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
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 62,
              startBeat: 1,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 1,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 64,
              startBeat: 2,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 2,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 65,
              startBeat: 3,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 3,
              finger: 1,
            ), // F4
          ],
        ),
        LevelMeasure(
          index: 1,
          startBeat: 4,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 67,
              startBeat: 4,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 0,
              finger: 2,
            ), // G4
            LevelNote(
              midiNote: 69,
              startBeat: 5,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 1,
              finger: 3,
            ), // A4
            LevelNote(
              midiNote: 71,
              startBeat: 6,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 2,
              finger: 4,
            ), // B4
            LevelNote(
              midiNote: 72,
              startBeat: 7,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 3,
              finger: 5,
            ), // C5
          ],
        ),
        LevelMeasure(
          index: 2,
          startBeat: 8,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 72,
              startBeat: 8,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 0,
              finger: 5,
            ), // C5
            LevelNote(
              midiNote: 71,
              startBeat: 9,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 1,
              finger: 4,
            ), // B4
            LevelNote(
              midiNote: 69,
              startBeat: 10,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 2,
              finger: 3,
            ), // A4
            LevelNote(
              midiNote: 67,
              startBeat: 11,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 3,
              finger: 2,
            ), // G4
          ],
        ),
        LevelMeasure(
          index: 3,
          startBeat: 12,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 65,
              startBeat: 12,
              durationBeats: 1,
              measureIndex: 3,
              beatIndex: 0,
              finger: 1,
            ), // F4
            LevelNote(
              midiNote: 64,
              startBeat: 13,
              durationBeats: 1,
              measureIndex: 3,
              beatIndex: 1,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 62,
              startBeat: 14,
              durationBeats: 1,
              measureIndex: 3,
              beatIndex: 2,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 60,
              startBeat: 15,
              durationBeats: 1,
              measureIndex: 3,
              beatIndex: 3,
              finger: 1,
            ), // C4
          ],
        ),
      ],
    );

    // Level 2: Simple melody with half notes
    final level2 = LevelModel(
      id: 'level_2',
      title: 'Ode to Joy (Excerpt)',
      description: 'The famous tune by Beethoven',
      tempo: 90,
      beatsPerMeasure: 4,
      totalMeasures: 4,
      measures: [
        LevelMeasure(
          index: 0,
          startBeat: 0,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 64,
              startBeat: 0,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 0,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 64,
              startBeat: 1,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 1,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 65,
              startBeat: 2,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 2,
              finger: 4,
            ), // F4
            LevelNote(
              midiNote: 67,
              startBeat: 3,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 3,
              finger: 5,
            ), // G4
          ],
        ),
        LevelMeasure(
          index: 1,
          startBeat: 4,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 67,
              startBeat: 4,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 0,
              finger: 5,
            ), // G4
            LevelNote(
              midiNote: 65,
              startBeat: 5,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 1,
              finger: 4,
            ), // F4
            LevelNote(
              midiNote: 64,
              startBeat: 6,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 2,
              finger: 3,
            ), // E4
            LevelNote(
              midiNote: 62,
              startBeat: 7,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 3,
              finger: 2,
            ), // D4
          ],
        ),
        LevelMeasure(
          index: 2,
          startBeat: 8,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 60,
              startBeat: 8,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 0,
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 60,
              startBeat: 9,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 1,
              finger: 1,
            ), // C4
            LevelNote(
              midiNote: 62,
              startBeat: 10,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 2,
              finger: 2,
            ), // D4
            LevelNote(
              midiNote: 64,
              startBeat: 11,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 3,
              finger: 3,
            ), // E4
          ],
        ),
        LevelMeasure(
          index: 3,
          startBeat: 12,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 64,
              startBeat: 12,
              durationBeats: 2,
              measureIndex: 3,
              beatIndex: 0,
              finger: 3,
            ), // E4 (half)
            LevelNote(
              midiNote: 62,
              startBeat: 14,
              durationBeats: 2,
              measureIndex: 3,
              beatIndex: 2,
              finger: 2,
            ), // D4 (half)
          ],
        ),
      ],
    );

    // Level 3: Mixed rhythms
    final level3 = LevelModel(
      id: 'level_3',
      title: 'Mixed Rhythms',
      description: 'Quick notes and long notes together',
      tempo: 70,
      beatsPerMeasure: 4,
      totalMeasures: 4,
      measures: [
        LevelMeasure(
          index: 0,
          startBeat: 0,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 60,
              startBeat: 0,
              durationBeats: 2,
              measureIndex: 0,
              beatIndex: 0,
            ), // C4 half
            LevelNote(
              midiNote: 64,
              startBeat: 2,
              durationBeats: 1,
              measureIndex: 0,
              beatIndex: 2,
            ), // E4 quarter
            LevelNote(
              midiNote: 67,
              startBeat: 3,
              durationBeats: 0.5,
              measureIndex: 0,
              beatIndex: 3,
            ), // G4 eighth
            LevelNote(
              midiNote: 72,
              startBeat: 3.5,
              durationBeats: 0.5,
              measureIndex: 0,
              beatIndex: 3,
            ), // C5 eighth
          ],
        ),
        LevelMeasure(
          index: 1,
          startBeat: 4,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 72,
              startBeat: 4,
              durationBeats: 0.5,
              measureIndex: 1,
              beatIndex: 0,
            ), // C5 eighth
            LevelNote(
              midiNote: 67,
              startBeat: 4.5,
              durationBeats: 0.5,
              measureIndex: 1,
              beatIndex: 0,
            ), // G4 eighth
            LevelNote(
              midiNote: 65,
              startBeat: 5,
              durationBeats: 1,
              measureIndex: 1,
              beatIndex: 1,
            ), // F4 quarter
            LevelNote(
              midiNote: 64,
              startBeat: 6,
              durationBeats: 2,
              measureIndex: 1,
              beatIndex: 2,
            ), // E4 half
          ],
        ),
        LevelMeasure(
          index: 2,
          startBeat: 8,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 62,
              startBeat: 8,
              durationBeats: 0.5,
              measureIndex: 2,
              beatIndex: 0,
            ), // D4 eighth
            LevelNote(
              midiNote: 64,
              startBeat: 8.5,
              durationBeats: 0.5,
              measureIndex: 2,
              beatIndex: 0,
            ), // E4 eighth
            LevelNote(
              midiNote: 65,
              startBeat: 9,
              durationBeats: 0.5,
              measureIndex: 2,
              beatIndex: 1,
            ), // F4 eighth
            LevelNote(
              midiNote: 67,
              startBeat: 9.5,
              durationBeats: 0.5,
              measureIndex: 2,
              beatIndex: 1,
            ), // G4 eighth
            LevelNote(
              midiNote: 69,
              startBeat: 10,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 2,
            ), // A4 quarter
            LevelNote(
              midiNote: 67,
              startBeat: 11,
              durationBeats: 1,
              measureIndex: 2,
              beatIndex: 3,
            ), // G4 quarter
          ],
        ),
        LevelMeasure(
          index: 3,
          startBeat: 12,
          beatsPerMeasure: 4,
          notes: [
            LevelNote(
              midiNote: 65,
              startBeat: 12,
              durationBeats: 2,
              measureIndex: 3,
              beatIndex: 0,
            ), // F4 half
            LevelNote(
              midiNote: 60,
              startBeat: 14,
              durationBeats: 2,
              measureIndex: 3,
              beatIndex: 2,
            ), // C4 half
          ],
        ),
      ],
    );

    _levels[middleC.id] = middleC;
    _levels[cde.id] = cde;
    _levels[quarterRests.id] = quarterRests;
    _levels[halfNotes.id] = halfNotes;
    _levels[twoBarPhrase.id] = twoBarPhrase;
    _levels[level1.id] = level1;
    _levels[level2.id] = level2;
    _levels[level3.id] = level3;

    // Create beginner method book stages before the existing scale and melody
    _stages['stage_beginner_middle_c'] = StageModel(
      id: 'stage_beginner_middle_c',
      title: 'Middle C',
      description: 'Find middle C and play it on four steady beats',
      difficulty: Difficulty.beginner,
      level: middleC,
      order: 1,
      xpReward: 25,
      objective: 'Find middle C and play it four times, once on each beat.',
      demonstration: const StageDemonstration(
        startMeasure: 0,
        endMeasure: 0,
        speed: 1.0,
        label: 'Listen to middle C on four steady beats.',
      ),
      fallback: const StageFallback(
        mode: PracticeMode.waiting,
        speed: 0.75,
        startMeasure: 0,
        endMeasure: 0,
        label: 'Find the C with the music waiting for you.',
      ),
      hint: const StageHint(
        handPosition: 'Rest your right thumb on middle C.',
        explanation:
            'Keep your hand round and count one, two, three, four as you play.',
      ),
    );

    _stages['stage_beginner_cde'] = StageModel(
      id: 'stage_beginner_cde',
      title: 'C, D and E',
      description: 'Walk up and down between middle C, D and E',
      difficulty: Difficulty.beginner,
      level: cde,
      order: 2,
      prerequisites: ['stage_beginner_middle_c'],
      xpReward: 35,
      objective: 'Walk from C up to E and back, one finger on each key.',
      demonstration: const StageDemonstration(
        startMeasure: 0,
        endMeasure: 1,
        speed: 1.0,
        label: 'Listen to the steps before you play them.',
      ),
      fallback: const StageFallback(
        mode: PracticeMode.waiting,
        speed: 0.75,
        startMeasure: 0,
        endMeasure: 0,
        label: 'Find C, D and E in bar 1 with the music waiting for you.',
      ),
      hint: const StageHint(
        handPosition: 'Right hand. Thumb on C, second finger on D, third on E.',
        explanation:
            'Each finger stays over its own key, so your hand never has to move.',
      ),
    );

    _stages['stage_beginner_rest'] = StageModel(
      id: 'stage_beginner_rest',
      title: 'Quarter Rests',
      description: 'Stay silent on the rests and come back in on time',
      difficulty: Difficulty.beginner,
      level: quarterRests,
      order: 3,
      prerequisites: ['stage_beginner_cde'],
      xpReward: 40,
      objective:
          'Stay silent for one beat at every rest, then come in on time.',
      demonstration: const StageDemonstration(
        startMeasure: 0,
        endMeasure: 1,
        speed: 1.0,
        label: 'Hear where the silences fall.',
      ),
      fallback: const StageFallback(
        mode: PracticeMode.timed,
        speed: 0.75,
        startMeasure: 0,
        endMeasure: 0,
        label: 'Slow bar 1 down and count aloud through each rest.',
      ),
      hint: const StageHint(
        handPosition: 'Right hand. Thumb on C, second finger on D, third on E.',
        explanation:
            'Let the key come up for each rest, with your finger ready over the next.',
      ),
    );

    _stages['stage_beginner_half_note'] = StageModel(
      id: 'stage_beginner_half_note',
      title: 'Half Notes',
      description: 'Hold each note for two beats before moving on',
      difficulty: Difficulty.beginner,
      level: halfNotes,
      order: 4,
      prerequisites: ['stage_beginner_rest'],
      xpReward: 45,
      objective: 'Hold each note for two beats before you play the next.',
      demonstration: const StageDemonstration(
        startMeasure: 0,
        endMeasure: 1,
        speed: 1.0,
        label: 'Listen to each note ring for two beats.',
      ),
      fallback: const StageFallback(
        mode: PracticeMode.timed,
        speed: 0.75,
        startMeasure: 0,
        endMeasure: 0,
        label: 'Slow bar 1 down and count one, two for each note.',
      ),
      hint: const StageHint(
        handPosition: 'Right hand. Thumb on C, second finger on D, third on E.',
        explanation: 'Count one, two while the key stays down.',
      ),
    );

    _stages['stage_beginner_two_bar_phrase'] = StageModel(
      id: 'stage_beginner_two_bar_phrase',
      title: 'Two-Bar Phrase',
      description: 'C, D and E, a rest and a long note in one short tune',
      difficulty: Difficulty.beginner,
      level: twoBarPhrase,
      order: 5,
      prerequisites: ['stage_beginner_half_note'],
      xpReward: 60,
      objective:
          'Put the steps, the rest and the long note together in one tune.',
      demonstration: const StageDemonstration(
        startMeasure: 0,
        endMeasure: 1,
        speed: 1.0,
        label: 'Listen to the whole tune once.',
      ),
      fallback: const StageFallback(
        mode: PracticeMode.timed,
        speed: 0.75,
        startMeasure: 0,
        endMeasure: 0,
        label: 'Repeat bar 1 slowly before you join the two bars.',
      ),
      hint: const StageHint(
        handPosition: 'Right hand. Thumb on C, second finger on D, third on E.',
        explanation:
            'Rest on beat four of the first bar, and hold the last C for two beats.',
      ),
      drillLinks: const [
        DrillLink(
          drillStageId: 'stage_beginner_cde',
          label: 'C, D and E',
          reason: 'The steps this tune is made of.',
          startMeasure: 0,
          endMeasure: 0,
        ),
        DrillLink(
          drillStageId: 'stage_beginner_rest',
          label: 'Quarter Rests',
          reason: 'Letting go on the rests.',
          startMeasure: 0,
          endMeasure: 0,
        ),
        DrillLink(
          drillStageId: 'stage_beginner_half_note',
          label: 'Half Notes',
          reason: 'Holding a note for two beats.',
          startMeasure: 0,
          endMeasure: 0,
        ),
      ],
    );

    // Existing repertoire stages follow the beginner method book
    _stages['stage_1'] = StageModel(
      id: 'stage_1',
      title: 'C Major Scale',
      description: 'Eight white keys in a row, up and back down',
      difficulty: Difficulty.beginner,
      level: level1,
      order: 6,
      prerequisites: ['stage_beginner_two_bar_phrase'],
      xpReward: 100,
      objective: 'Play from C up to the next C and back, on white keys only.',
      hint: const StageHint(
        handPosition:
            'Start with your right thumb on C. After E, tuck it under to reach F.',
        explanation:
            'Coming back down, cross your third finger over your thumb to reach E.',
      ),
      drillLinks: const [
        DrillLink(
          drillStageId: 'stage_beginner_cde',
          label: 'C, D and E',
          reason: 'The first three keys of the scale.',
          startMeasure: 0,
          endMeasure: 0,
        ),
        DrillLink(
          drillStageId: 'stage_beginner_two_bar_phrase',
          label: 'Two-Bar Phrase',
          reason: 'Keeping the beat from one bar to the next.',
        ),
      ],
    );

    _stages['stage_2'] = StageModel(
      id: 'stage_2',
      title: 'Ode to Joy',
      description: 'The famous tune by Beethoven',
      difficulty: Difficulty.beginner,
      level: level2,
      order: 7,
      prerequisites: ['stage_1'],
      xpReward: 150,
      objective: 'Play a tune you already know, with your hand in one place.',
      hint: const StageHint(
        handPosition: 'Right thumb on C, then one finger on each white key.',
        explanation:
            'Every note has a finger waiting, so your hand can stay where it is.',
      ),
      drillLinks: const [
        DrillLink(
          drillStageId: 'stage_beginner_cde',
          label: 'C, D and E',
          reason: 'Moving by steps, as this tune does.',
        ),
        DrillLink(
          drillStageId: 'stage_beginner_half_note',
          label: 'Half Notes',
          reason: 'Holding the long notes.',
        ),
        DrillLink(
          drillStageId: 'stage_1',
          label: 'C Major Scale',
          reason: 'Waking up every finger.',
        ),
      ],
    );

    _stages['stage_3'] = StageModel(
      id: 'stage_3',
      title: 'Mixed Rhythms',
      description: 'Quick notes and long notes together',
      difficulty: Difficulty.intermediate,
      level: level3,
      order: 8,
      prerequisites: ['stage_2'],
      xpReward: 200,
      objective: 'Mix quick notes with long ones and keep the beat.',
      hint: const StageHint(
        handPosition: 'Start with your right thumb on C.',
        explanation:
            'Play the quick notes evenly, and let your hand open out to the high C.',
      ),
      drillLinks: const [
        DrillLink(
          drillStageId: 'stage_beginner_half_note',
          label: 'Half Notes',
          reason: 'Counting two beats on the long notes.',
        ),
        DrillLink(
          drillStageId: 'stage_beginner_two_bar_phrase',
          label: 'Two-Bar Phrase',
          reason: 'Short and long notes side by side.',
        ),
      ],
    );
  }

  /// Get a level by ID
  LevelModel? getLevel(String id) => _levels[id];

  /// Get a stage by ID
  StageModel? getStage(String id) {
    final builtIn = _stages[id];
    if (builtIn != null) return builtIn;

    for (final stage in _importedStages.values) {
      if (stage.id == id) return stage;
    }
    return null;
  }

  /// Get all levels
  List<LevelModel> getAllLevels() => _levels.values.toList();

  /// Add an imported level and create a stage wrapper for it
  void addImportedLevel(LevelModel level) {
    _levels[level.id] = level;
    // Create a stage wrapper for the imported level
    final importedStagesCount = _importedStages.length;
    final order = 100 + importedStagesCount; // After built-in stages (1-8)
    _importedStages[level.id] = StageModel(
      id: 'imported_${level.id}',
      title: level.title,
      description: level.description,
      difficulty: Difficulty.beginner,
      level: level,
      order: order,
      prerequisites: const [],
      xpReward: 50,
      requiresMidi: level.isPolyphonic,
    );
  }

  /// Remove an imported level and its stage wrapper
  void removeImportedLevel(String levelId) {
    _levels.remove(levelId);
    _importedStages.remove(levelId);
  }

  /// Get all stages including imported ones
  List<StageModel> getAllStages() {
    final stages = _stages.values.toList();
    stages.sort((a, b) => a.order.compareTo(b.order));
    // Imported stages must render newest-first, so sort descending by
    // order (order increases with each import, so the latest import has
    // the highest order value).
    final importedStages = _importedStages.values.toList();
    importedStages.sort((a, b) => b.order.compareTo(a.order));
    return [...stages, ...importedStages];
  }

  /// Check if a level is imported (not built-in)
  bool isImportedLevel(String levelId) => _importedStages.containsKey(levelId);
}

/// Riverpod provider for the level repository.
///
/// Imported levels are persisted by [IngestionRepository], so the in-memory
/// catalog must hydrate before the level list is rendered.
final levelRepositoryProvider = FutureProvider<LevelRepository>((ref) async {
  final repository = LevelRepository();
  final IngestionRepository ingestion;
  try {
    ingestion = await ref.watch(ingestionRepositoryProvider.future);
  } on FormatException {
    // Ingestion is not configured in this build: built-in levels only.
    return repository;
  }
  final imported = await ingestion.listImportedLevels();
  for (final level in imported) {
    repository.addImportedLevel(level);
  }
  return repository;
});
