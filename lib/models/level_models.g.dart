// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'level_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LevelNote _$LevelNoteFromJson(Map<String, dynamic> json) => _LevelNote(
  midiNote: (json['midiNote'] as num).toInt(),
  startBeat: (json['startBeat'] as num).toDouble(),
  durationBeats: (json['durationBeats'] as num).toDouble(),
  measureIndex: (json['measureIndex'] as num).toInt(),
  beatIndex: (json['beatIndex'] as num).toInt(),
  isRest: json['isRest'] as bool? ?? false,
  voiceIndex: (json['voiceIndex'] as num?)?.toInt() ?? 0,
  alter: (json['alter'] as num?)?.toInt(),
  finger: (json['finger'] as num?)?.toInt(),
);

Map<String, dynamic> _$LevelNoteToJson(_LevelNote instance) =>
    <String, dynamic>{
      'midiNote': instance.midiNote,
      'startBeat': instance.startBeat,
      'durationBeats': instance.durationBeats,
      'measureIndex': instance.measureIndex,
      'beatIndex': instance.beatIndex,
      'isRest': instance.isRest,
      'voiceIndex': instance.voiceIndex,
      'alter': instance.alter,
      'finger': instance.finger,
    };

_LevelMeasure _$LevelMeasureFromJson(Map<String, dynamic> json) =>
    _LevelMeasure(
      index: (json['index'] as num).toInt(),
      startBeat: (json['startBeat'] as num).toDouble(),
      beatsPerMeasure: (json['beatsPerMeasure'] as num).toInt(),
      notes: (json['notes'] as List<dynamic>)
          .map((e) => LevelNote.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$LevelMeasureToJson(_LevelMeasure instance) =>
    <String, dynamic>{
      'index': instance.index,
      'startBeat': instance.startBeat,
      'beatsPerMeasure': instance.beatsPerMeasure,
      'notes': instance.notes,
    };

_LevelModel _$LevelModelFromJson(Map<String, dynamic> json) => _LevelModel(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  tempo: (json['tempo'] as num).toInt(),
  beatsPerMeasure: (json['beatsPerMeasure'] as num).toInt(),
  totalMeasures: (json['totalMeasures'] as num).toInt(),
  measures: (json['measures'] as List<dynamic>)
      .map((e) => LevelMeasure.fromJson(e as Map<String, dynamic>))
      .toList(),
  clefOctave: (json['clefOctave'] as num?)?.toInt() ?? 4,
  transpose: (json['transpose'] as num?)?.toInt() ?? 0,
  clef:
      $enumDecodeNullable(_$LevelClefEnumMap, json['clef']) ?? LevelClef.treble,
  beatUnit: (json['beatUnit'] as num?)?.toInt() ?? 4,
);

Map<String, dynamic> _$LevelModelToJson(_LevelModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'tempo': instance.tempo,
      'beatsPerMeasure': instance.beatsPerMeasure,
      'totalMeasures': instance.totalMeasures,
      'measures': instance.measures,
      'clefOctave': instance.clefOctave,
      'transpose': instance.transpose,
      'clef': _$LevelClefEnumMap[instance.clef]!,
      'beatUnit': instance.beatUnit,
    };

const _$LevelClefEnumMap = {
  LevelClef.treble: 'treble',
  LevelClef.bass: 'bass',
  LevelClef.grand: 'grand',
};

_StageDemonstration _$StageDemonstrationFromJson(Map<String, dynamic> json) =>
    _StageDemonstration(
      startMeasure: (json['startMeasure'] as num).toInt(),
      endMeasure: (json['endMeasure'] as num).toInt(),
      speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
      label: json['label'] as String,
    );

Map<String, dynamic> _$StageDemonstrationToJson(_StageDemonstration instance) =>
    <String, dynamic>{
      'startMeasure': instance.startMeasure,
      'endMeasure': instance.endMeasure,
      'speed': instance.speed,
      'label': instance.label,
    };

_StageFallback _$StageFallbackFromJson(Map<String, dynamic> json) =>
    _StageFallback(
      mode: $enumDecode(_$PracticeModeEnumMap, json['mode']),
      speed: (json['speed'] as num?)?.toDouble() ?? 0.75,
      startMeasure: (json['startMeasure'] as num?)?.toInt(),
      endMeasure: (json['endMeasure'] as num?)?.toInt(),
      label: json['label'] as String,
    );

Map<String, dynamic> _$StageFallbackToJson(_StageFallback instance) =>
    <String, dynamic>{
      'mode': _$PracticeModeEnumMap[instance.mode]!,
      'speed': instance.speed,
      'startMeasure': instance.startMeasure,
      'endMeasure': instance.endMeasure,
      'label': instance.label,
    };

const _$PracticeModeEnumMap = {
  PracticeMode.timed: 'timed',
  PracticeMode.waiting: 'waiting',
};

_StageHint _$StageHintFromJson(Map<String, dynamic> json) => _StageHint(
  handPosition: json['handPosition'] as String?,
  explanation: json['explanation'] as String?,
);

Map<String, dynamic> _$StageHintToJson(_StageHint instance) =>
    <String, dynamic>{
      'handPosition': instance.handPosition,
      'explanation': instance.explanation,
    };

_DrillLink _$DrillLinkFromJson(Map<String, dynamic> json) => _DrillLink(
  drillStageId: json['drillStageId'] as String,
  label: json['label'] as String,
  reason: json['reason'] as String,
  startMeasure: (json['startMeasure'] as num?)?.toInt(),
  endMeasure: (json['endMeasure'] as num?)?.toInt(),
);

Map<String, dynamic> _$DrillLinkToJson(_DrillLink instance) =>
    <String, dynamic>{
      'drillStageId': instance.drillStageId,
      'label': instance.label,
      'reason': instance.reason,
      'startMeasure': instance.startMeasure,
      'endMeasure': instance.endMeasure,
    };

_StageModel _$StageModelFromJson(Map<String, dynamic> json) => _StageModel(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  difficulty: $enumDecode(_$DifficultyEnumMap, json['difficulty']),
  level: LevelModel.fromJson(json['level'] as Map<String, dynamic>),
  order: (json['order'] as num?)?.toInt() ?? 0,
  prerequisites:
      (json['prerequisites'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  xpReward: (json['xpReward'] as num?)?.toInt() ?? 0,
  requiresMidi: json['requiresMidi'] as bool? ?? false,
  objective: json['objective'] as String?,
  demonstration: json['demonstration'] == null
      ? null
      : StageDemonstration.fromJson(
          json['demonstration'] as Map<String, dynamic>,
        ),
  fallback: json['fallback'] == null
      ? null
      : StageFallback.fromJson(json['fallback'] as Map<String, dynamic>),
  hint: json['hint'] == null
      ? null
      : StageHint.fromJson(json['hint'] as Map<String, dynamic>),
  drillLinks:
      (json['drillLinks'] as List<dynamic>?)
          ?.map((e) => DrillLink.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$StageModelToJson(_StageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'difficulty': _$DifficultyEnumMap[instance.difficulty]!,
      'level': instance.level,
      'order': instance.order,
      'prerequisites': instance.prerequisites,
      'xpReward': instance.xpReward,
      'requiresMidi': instance.requiresMidi,
      'objective': instance.objective,
      'demonstration': instance.demonstration,
      'fallback': instance.fallback,
      'hint': instance.hint,
      'drillLinks': instance.drillLinks,
    };

const _$DifficultyEnumMap = {
  Difficulty.beginner: 'beginner',
  Difficulty.intermediate: 'intermediate',
  Difficulty.advanced: 'advanced',
  Difficulty.expert: 'expert',
};

_AttemptResult _$AttemptResultFromJson(Map<String, dynamic> json) =>
    _AttemptResult(
      accuracy: (json['accuracy'] as num).toDouble(),
      score: (json['score'] as num).toInt(),
      totalNotes: (json['totalNotes'] as num?)?.toInt() ?? 0,
      hitNotes: (json['hitNotes'] as num?)?.toInt() ?? 0,
      missedNotes: (json['missedNotes'] as num?)?.toInt() ?? 0,
      completed: json['completed'] as bool? ?? false,
      passed: json['passed'] as bool? ?? false,
    );

Map<String, dynamic> _$AttemptResultToJson(_AttemptResult instance) =>
    <String, dynamic>{
      'accuracy': instance.accuracy,
      'score': instance.score,
      'totalNotes': instance.totalNotes,
      'hitNotes': instance.hitNotes,
      'missedNotes': instance.missedNotes,
      'completed': instance.completed,
      'passed': instance.passed,
    };

_AttemptRecord _$AttemptRecordFromJson(Map<String, dynamic> json) =>
    _AttemptRecord(
      exercise: json['exercise'] as String,
      startMeasure: (json['startMeasure'] as num?)?.toInt(),
      endMeasure: (json['endMeasure'] as num?)?.toInt(),
      hand:
          $enumDecodeNullable(_$HandSelectionEnumMap, json['hand']) ??
          HandSelection.both,
      mode:
          $enumDecodeNullable(_$PracticeModeEnumMap, json['mode']) ??
          PracticeMode.timed,
      tempo: (json['tempo'] as num).toInt(),
      targetTempo: (json['targetTempo'] as num?)?.toInt(),
      speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
      result: AttemptResult.fromJson(json['result'] as Map<String, dynamic>),
      date: DateTime.parse(json['date'] as String),
      isAssisted: json['isAssisted'] as bool? ?? false,
      missedMeasureIndices:
          (json['missedMeasureIndices'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      wrongPitchMeasureIndices:
          (json['wrongPitchMeasureIndices'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
    );

Map<String, dynamic> _$AttemptRecordToJson(_AttemptRecord instance) =>
    <String, dynamic>{
      'exercise': instance.exercise,
      'startMeasure': instance.startMeasure,
      'endMeasure': instance.endMeasure,
      'hand': _$HandSelectionEnumMap[instance.hand]!,
      'mode': _$PracticeModeEnumMap[instance.mode]!,
      'tempo': instance.tempo,
      'targetTempo': instance.targetTempo,
      'speed': instance.speed,
      'result': instance.result,
      'date': instance.date.toIso8601String(),
      'isAssisted': instance.isAssisted,
      'missedMeasureIndices': instance.missedMeasureIndices,
      'wrongPitchMeasureIndices': instance.wrongPitchMeasureIndices,
    };

const _$HandSelectionEnumMap = {
  HandSelection.both: 'both',
  HandSelection.right: 'right',
  HandSelection.left: 'left',
};

_StageProgress _$StageProgressFromJson(Map<String, dynamic> json) =>
    _StageProgress(
      stageId: json['stageId'] as String,
      bestAccuracy: (json['bestAccuracy'] as num?)?.toDouble() ?? 0,
      bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
      attempts: (json['attempts'] as num?)?.toInt() ?? 0,
      completed: json['completed'] as bool? ?? false,
      unlocked: json['unlocked'] as bool? ?? false,
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      lastAttemptAt: json['lastAttemptAt'] == null
          ? null
          : DateTime.parse(json['lastAttemptAt'] as String),
      targetTempoReady: json['targetTempoReady'] as bool? ?? false,
      targetTempoReadyAt: json['targetTempoReadyAt'] == null
          ? null
          : DateTime.parse(json['targetTempoReadyAt'] as String),
      bestTargetTempoAccuracy:
          (json['bestTargetTempoAccuracy'] as num?)?.toDouble() ?? 0,
      bestTargetTempoScore:
          (json['bestTargetTempoScore'] as num?)?.toInt() ?? 0,
      assistedCompletions: (json['assistedCompletions'] as num?)?.toInt() ?? 0,
      timedCompletions: (json['timedCompletions'] as num?)?.toInt() ?? 0,
      history:
          (json['history'] as List<dynamic>?)
              ?.map((e) => AttemptRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$StageProgressToJson(_StageProgress instance) =>
    <String, dynamic>{
      'stageId': instance.stageId,
      'bestAccuracy': instance.bestAccuracy,
      'bestScore': instance.bestScore,
      'attempts': instance.attempts,
      'completed': instance.completed,
      'unlocked': instance.unlocked,
      'completedAt': instance.completedAt?.toIso8601String(),
      'lastAttemptAt': instance.lastAttemptAt?.toIso8601String(),
      'targetTempoReady': instance.targetTempoReady,
      'targetTempoReadyAt': instance.targetTempoReadyAt?.toIso8601String(),
      'bestTargetTempoAccuracy': instance.bestTargetTempoAccuracy,
      'bestTargetTempoScore': instance.bestTargetTempoScore,
      'assistedCompletions': instance.assistedCompletions,
      'timedCompletions': instance.timedCompletions,
      'history': instance.history,
    };
