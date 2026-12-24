// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LevelNote implements DiagnosticableTreeMixin {

 int get midiNote; double get startBeat; double get durationBeats; int get measureIndex; int get beatIndex; bool get isRest; int get voiceIndex;/// Written alteration: -1 flat, 0 natural, 1 sharp. Null lets the
/// staff spell black keys as sharps.
 int? get alter;/// Optional authored piano finger number (1 = thumb .. 5 = pinky).
/// Null when unauthored. Never infer fingering from imported pitches alone.
 int? get finger;
/// Create a copy of LevelNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelNoteCopyWith<LevelNote> get copyWith => _$LevelNoteCopyWithImpl<LevelNote>(this as LevelNote, _$identity);

  /// Serializes this LevelNote to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'LevelNote'))
    ..add(DiagnosticsProperty('midiNote', midiNote))..add(DiagnosticsProperty('startBeat', startBeat))..add(DiagnosticsProperty('durationBeats', durationBeats))..add(DiagnosticsProperty('measureIndex', measureIndex))..add(DiagnosticsProperty('beatIndex', beatIndex))..add(DiagnosticsProperty('isRest', isRest))..add(DiagnosticsProperty('voiceIndex', voiceIndex))..add(DiagnosticsProperty('alter', alter))..add(DiagnosticsProperty('finger', finger));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelNote&&(identical(other.midiNote, midiNote) || other.midiNote == midiNote)&&(identical(other.startBeat, startBeat) || other.startBeat == startBeat)&&(identical(other.durationBeats, durationBeats) || other.durationBeats == durationBeats)&&(identical(other.measureIndex, measureIndex) || other.measureIndex == measureIndex)&&(identical(other.beatIndex, beatIndex) || other.beatIndex == beatIndex)&&(identical(other.isRest, isRest) || other.isRest == isRest)&&(identical(other.voiceIndex, voiceIndex) || other.voiceIndex == voiceIndex)&&(identical(other.alter, alter) || other.alter == alter)&&(identical(other.finger, finger) || other.finger == finger));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,midiNote,startBeat,durationBeats,measureIndex,beatIndex,isRest,voiceIndex,alter,finger);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'LevelNote(midiNote: $midiNote, startBeat: $startBeat, durationBeats: $durationBeats, measureIndex: $measureIndex, beatIndex: $beatIndex, isRest: $isRest, voiceIndex: $voiceIndex, alter: $alter, finger: $finger)';
}


}

/// @nodoc
abstract mixin class $LevelNoteCopyWith<$Res>  {
  factory $LevelNoteCopyWith(LevelNote value, $Res Function(LevelNote) _then) = _$LevelNoteCopyWithImpl;
@useResult
$Res call({
 int midiNote, double startBeat, double durationBeats, int measureIndex, int beatIndex, bool isRest, int voiceIndex, int? alter, int? finger
});




}
/// @nodoc
class _$LevelNoteCopyWithImpl<$Res>
    implements $LevelNoteCopyWith<$Res> {
  _$LevelNoteCopyWithImpl(this._self, this._then);

  final LevelNote _self;
  final $Res Function(LevelNote) _then;

/// Create a copy of LevelNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? midiNote = null,Object? startBeat = null,Object? durationBeats = null,Object? measureIndex = null,Object? beatIndex = null,Object? isRest = null,Object? voiceIndex = null,Object? alter = freezed,Object? finger = freezed,}) {
  return _then(_self.copyWith(
midiNote: null == midiNote ? _self.midiNote : midiNote // ignore: cast_nullable_to_non_nullable
as int,startBeat: null == startBeat ? _self.startBeat : startBeat // ignore: cast_nullable_to_non_nullable
as double,durationBeats: null == durationBeats ? _self.durationBeats : durationBeats // ignore: cast_nullable_to_non_nullable
as double,measureIndex: null == measureIndex ? _self.measureIndex : measureIndex // ignore: cast_nullable_to_non_nullable
as int,beatIndex: null == beatIndex ? _self.beatIndex : beatIndex // ignore: cast_nullable_to_non_nullable
as int,isRest: null == isRest ? _self.isRest : isRest // ignore: cast_nullable_to_non_nullable
as bool,voiceIndex: null == voiceIndex ? _self.voiceIndex : voiceIndex // ignore: cast_nullable_to_non_nullable
as int,alter: freezed == alter ? _self.alter : alter // ignore: cast_nullable_to_non_nullable
as int?,finger: freezed == finger ? _self.finger : finger // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelNote].
extension LevelNotePatterns on LevelNote {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelNote() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelNote value)  $default,){
final _that = this;
switch (_that) {
case _LevelNote():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelNote value)?  $default,){
final _that = this;
switch (_that) {
case _LevelNote() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int midiNote,  double startBeat,  double durationBeats,  int measureIndex,  int beatIndex,  bool isRest,  int voiceIndex,  int? alter,  int? finger)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelNote() when $default != null:
return $default(_that.midiNote,_that.startBeat,_that.durationBeats,_that.measureIndex,_that.beatIndex,_that.isRest,_that.voiceIndex,_that.alter,_that.finger);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int midiNote,  double startBeat,  double durationBeats,  int measureIndex,  int beatIndex,  bool isRest,  int voiceIndex,  int? alter,  int? finger)  $default,) {final _that = this;
switch (_that) {
case _LevelNote():
return $default(_that.midiNote,_that.startBeat,_that.durationBeats,_that.measureIndex,_that.beatIndex,_that.isRest,_that.voiceIndex,_that.alter,_that.finger);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int midiNote,  double startBeat,  double durationBeats,  int measureIndex,  int beatIndex,  bool isRest,  int voiceIndex,  int? alter,  int? finger)?  $default,) {final _that = this;
switch (_that) {
case _LevelNote() when $default != null:
return $default(_that.midiNote,_that.startBeat,_that.durationBeats,_that.measureIndex,_that.beatIndex,_that.isRest,_that.voiceIndex,_that.alter,_that.finger);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelNote with DiagnosticableTreeMixin implements LevelNote {
  const _LevelNote({required this.midiNote, required this.startBeat, required this.durationBeats, required this.measureIndex, required this.beatIndex, this.isRest = false, this.voiceIndex = 0, this.alter, this.finger});
  factory _LevelNote.fromJson(Map<String, dynamic> json) => _$LevelNoteFromJson(json);

@override final  int midiNote;
@override final  double startBeat;
@override final  double durationBeats;
@override final  int measureIndex;
@override final  int beatIndex;
@override@JsonKey() final  bool isRest;
@override@JsonKey() final  int voiceIndex;
/// Written alteration: -1 flat, 0 natural, 1 sharp. Null lets the
/// staff spell black keys as sharps.
@override final  int? alter;
/// Optional authored piano finger number (1 = thumb .. 5 = pinky).
/// Null when unauthored. Never infer fingering from imported pitches alone.
@override final  int? finger;

/// Create a copy of LevelNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelNoteCopyWith<_LevelNote> get copyWith => __$LevelNoteCopyWithImpl<_LevelNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelNoteToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'LevelNote'))
    ..add(DiagnosticsProperty('midiNote', midiNote))..add(DiagnosticsProperty('startBeat', startBeat))..add(DiagnosticsProperty('durationBeats', durationBeats))..add(DiagnosticsProperty('measureIndex', measureIndex))..add(DiagnosticsProperty('beatIndex', beatIndex))..add(DiagnosticsProperty('isRest', isRest))..add(DiagnosticsProperty('voiceIndex', voiceIndex))..add(DiagnosticsProperty('alter', alter))..add(DiagnosticsProperty('finger', finger));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelNote&&(identical(other.midiNote, midiNote) || other.midiNote == midiNote)&&(identical(other.startBeat, startBeat) || other.startBeat == startBeat)&&(identical(other.durationBeats, durationBeats) || other.durationBeats == durationBeats)&&(identical(other.measureIndex, measureIndex) || other.measureIndex == measureIndex)&&(identical(other.beatIndex, beatIndex) || other.beatIndex == beatIndex)&&(identical(other.isRest, isRest) || other.isRest == isRest)&&(identical(other.voiceIndex, voiceIndex) || other.voiceIndex == voiceIndex)&&(identical(other.alter, alter) || other.alter == alter)&&(identical(other.finger, finger) || other.finger == finger));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,midiNote,startBeat,durationBeats,measureIndex,beatIndex,isRest,voiceIndex,alter,finger);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'LevelNote(midiNote: $midiNote, startBeat: $startBeat, durationBeats: $durationBeats, measureIndex: $measureIndex, beatIndex: $beatIndex, isRest: $isRest, voiceIndex: $voiceIndex, alter: $alter, finger: $finger)';
}


}

/// @nodoc
abstract mixin class _$LevelNoteCopyWith<$Res> implements $LevelNoteCopyWith<$Res> {
  factory _$LevelNoteCopyWith(_LevelNote value, $Res Function(_LevelNote) _then) = __$LevelNoteCopyWithImpl;
@override @useResult
$Res call({
 int midiNote, double startBeat, double durationBeats, int measureIndex, int beatIndex, bool isRest, int voiceIndex, int? alter, int? finger
});




}
/// @nodoc
class __$LevelNoteCopyWithImpl<$Res>
    implements _$LevelNoteCopyWith<$Res> {
  __$LevelNoteCopyWithImpl(this._self, this._then);

  final _LevelNote _self;
  final $Res Function(_LevelNote) _then;

/// Create a copy of LevelNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? midiNote = null,Object? startBeat = null,Object? durationBeats = null,Object? measureIndex = null,Object? beatIndex = null,Object? isRest = null,Object? voiceIndex = null,Object? alter = freezed,Object? finger = freezed,}) {
  return _then(_LevelNote(
midiNote: null == midiNote ? _self.midiNote : midiNote // ignore: cast_nullable_to_non_nullable
as int,startBeat: null == startBeat ? _self.startBeat : startBeat // ignore: cast_nullable_to_non_nullable
as double,durationBeats: null == durationBeats ? _self.durationBeats : durationBeats // ignore: cast_nullable_to_non_nullable
as double,measureIndex: null == measureIndex ? _self.measureIndex : measureIndex // ignore: cast_nullable_to_non_nullable
as int,beatIndex: null == beatIndex ? _self.beatIndex : beatIndex // ignore: cast_nullable_to_non_nullable
as int,isRest: null == isRest ? _self.isRest : isRest // ignore: cast_nullable_to_non_nullable
as bool,voiceIndex: null == voiceIndex ? _self.voiceIndex : voiceIndex // ignore: cast_nullable_to_non_nullable
as int,alter: freezed == alter ? _self.alter : alter // ignore: cast_nullable_to_non_nullable
as int?,finger: freezed == finger ? _self.finger : finger // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$LevelMeasure implements DiagnosticableTreeMixin {

 int get index; double get startBeat; int get beatsPerMeasure; List<LevelNote> get notes;
/// Create a copy of LevelMeasure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelMeasureCopyWith<LevelMeasure> get copyWith => _$LevelMeasureCopyWithImpl<LevelMeasure>(this as LevelMeasure, _$identity);

  /// Serializes this LevelMeasure to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'LevelMeasure'))
    ..add(DiagnosticsProperty('index', index))..add(DiagnosticsProperty('startBeat', startBeat))..add(DiagnosticsProperty('beatsPerMeasure', beatsPerMeasure))..add(DiagnosticsProperty('notes', notes));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelMeasure&&(identical(other.index, index) || other.index == index)&&(identical(other.startBeat, startBeat) || other.startBeat == startBeat)&&(identical(other.beatsPerMeasure, beatsPerMeasure) || other.beatsPerMeasure == beatsPerMeasure)&&const DeepCollectionEquality().equals(other.notes, notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,startBeat,beatsPerMeasure,const DeepCollectionEquality().hash(notes));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'LevelMeasure(index: $index, startBeat: $startBeat, beatsPerMeasure: $beatsPerMeasure, notes: $notes)';
}


}

/// @nodoc
abstract mixin class $LevelMeasureCopyWith<$Res>  {
  factory $LevelMeasureCopyWith(LevelMeasure value, $Res Function(LevelMeasure) _then) = _$LevelMeasureCopyWithImpl;
@useResult
$Res call({
 int index, double startBeat, int beatsPerMeasure, List<LevelNote> notes
});




}
/// @nodoc
class _$LevelMeasureCopyWithImpl<$Res>
    implements $LevelMeasureCopyWith<$Res> {
  _$LevelMeasureCopyWithImpl(this._self, this._then);

  final LevelMeasure _self;
  final $Res Function(LevelMeasure) _then;

/// Create a copy of LevelMeasure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = null,Object? startBeat = null,Object? beatsPerMeasure = null,Object? notes = null,}) {
  return _then(_self.copyWith(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,startBeat: null == startBeat ? _self.startBeat : startBeat // ignore: cast_nullable_to_non_nullable
as double,beatsPerMeasure: null == beatsPerMeasure ? _self.beatsPerMeasure : beatsPerMeasure // ignore: cast_nullable_to_non_nullable
as int,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<LevelNote>,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelMeasure].
extension LevelMeasurePatterns on LevelMeasure {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelMeasure value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelMeasure() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelMeasure value)  $default,){
final _that = this;
switch (_that) {
case _LevelMeasure():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelMeasure value)?  $default,){
final _that = this;
switch (_that) {
case _LevelMeasure() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int index,  double startBeat,  int beatsPerMeasure,  List<LevelNote> notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelMeasure() when $default != null:
return $default(_that.index,_that.startBeat,_that.beatsPerMeasure,_that.notes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int index,  double startBeat,  int beatsPerMeasure,  List<LevelNote> notes)  $default,) {final _that = this;
switch (_that) {
case _LevelMeasure():
return $default(_that.index,_that.startBeat,_that.beatsPerMeasure,_that.notes);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int index,  double startBeat,  int beatsPerMeasure,  List<LevelNote> notes)?  $default,) {final _that = this;
switch (_that) {
case _LevelMeasure() when $default != null:
return $default(_that.index,_that.startBeat,_that.beatsPerMeasure,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelMeasure with DiagnosticableTreeMixin implements LevelMeasure {
  const _LevelMeasure({required this.index, required this.startBeat, required this.beatsPerMeasure, required final  List<LevelNote> notes}): _notes = notes;
  factory _LevelMeasure.fromJson(Map<String, dynamic> json) => _$LevelMeasureFromJson(json);

@override final  int index;
@override final  double startBeat;
@override final  int beatsPerMeasure;
 final  List<LevelNote> _notes;
@override List<LevelNote> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}


/// Create a copy of LevelMeasure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelMeasureCopyWith<_LevelMeasure> get copyWith => __$LevelMeasureCopyWithImpl<_LevelMeasure>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelMeasureToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'LevelMeasure'))
    ..add(DiagnosticsProperty('index', index))..add(DiagnosticsProperty('startBeat', startBeat))..add(DiagnosticsProperty('beatsPerMeasure', beatsPerMeasure))..add(DiagnosticsProperty('notes', notes));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelMeasure&&(identical(other.index, index) || other.index == index)&&(identical(other.startBeat, startBeat) || other.startBeat == startBeat)&&(identical(other.beatsPerMeasure, beatsPerMeasure) || other.beatsPerMeasure == beatsPerMeasure)&&const DeepCollectionEquality().equals(other._notes, _notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,startBeat,beatsPerMeasure,const DeepCollectionEquality().hash(_notes));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'LevelMeasure(index: $index, startBeat: $startBeat, beatsPerMeasure: $beatsPerMeasure, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$LevelMeasureCopyWith<$Res> implements $LevelMeasureCopyWith<$Res> {
  factory _$LevelMeasureCopyWith(_LevelMeasure value, $Res Function(_LevelMeasure) _then) = __$LevelMeasureCopyWithImpl;
@override @useResult
$Res call({
 int index, double startBeat, int beatsPerMeasure, List<LevelNote> notes
});




}
/// @nodoc
class __$LevelMeasureCopyWithImpl<$Res>
    implements _$LevelMeasureCopyWith<$Res> {
  __$LevelMeasureCopyWithImpl(this._self, this._then);

  final _LevelMeasure _self;
  final $Res Function(_LevelMeasure) _then;

/// Create a copy of LevelMeasure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = null,Object? startBeat = null,Object? beatsPerMeasure = null,Object? notes = null,}) {
  return _then(_LevelMeasure(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,startBeat: null == startBeat ? _self.startBeat : startBeat // ignore: cast_nullable_to_non_nullable
as double,beatsPerMeasure: null == beatsPerMeasure ? _self.beatsPerMeasure : beatsPerMeasure // ignore: cast_nullable_to_non_nullable
as int,notes: null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<LevelNote>,
  ));
}


}


/// @nodoc
mixin _$LevelModel implements DiagnosticableTreeMixin {

 String get id; String get title; String get description; int get tempo; int get beatsPerMeasure; int get totalMeasures; List<LevelMeasure> get measures; int get clefOctave;// 4 = middle C octave
 int get transpose;// semitones to transpose
 LevelClef get clef; int get beatUnit;
/// Create a copy of LevelModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LevelModelCopyWith<LevelModel> get copyWith => _$LevelModelCopyWithImpl<LevelModel>(this as LevelModel, _$identity);

  /// Serializes this LevelModel to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'LevelModel'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('description', description))..add(DiagnosticsProperty('tempo', tempo))..add(DiagnosticsProperty('beatsPerMeasure', beatsPerMeasure))..add(DiagnosticsProperty('totalMeasures', totalMeasures))..add(DiagnosticsProperty('measures', measures))..add(DiagnosticsProperty('clefOctave', clefOctave))..add(DiagnosticsProperty('transpose', transpose))..add(DiagnosticsProperty('clef', clef))..add(DiagnosticsProperty('beatUnit', beatUnit));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LevelModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.tempo, tempo) || other.tempo == tempo)&&(identical(other.beatsPerMeasure, beatsPerMeasure) || other.beatsPerMeasure == beatsPerMeasure)&&(identical(other.totalMeasures, totalMeasures) || other.totalMeasures == totalMeasures)&&const DeepCollectionEquality().equals(other.measures, measures)&&(identical(other.clefOctave, clefOctave) || other.clefOctave == clefOctave)&&(identical(other.transpose, transpose) || other.transpose == transpose)&&(identical(other.clef, clef) || other.clef == clef)&&(identical(other.beatUnit, beatUnit) || other.beatUnit == beatUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,tempo,beatsPerMeasure,totalMeasures,const DeepCollectionEquality().hash(measures),clefOctave,transpose,clef,beatUnit);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'LevelModel(id: $id, title: $title, description: $description, tempo: $tempo, beatsPerMeasure: $beatsPerMeasure, totalMeasures: $totalMeasures, measures: $measures, clefOctave: $clefOctave, transpose: $transpose, clef: $clef, beatUnit: $beatUnit)';
}


}

/// @nodoc
abstract mixin class $LevelModelCopyWith<$Res>  {
  factory $LevelModelCopyWith(LevelModel value, $Res Function(LevelModel) _then) = _$LevelModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, int tempo, int beatsPerMeasure, int totalMeasures, List<LevelMeasure> measures, int clefOctave, int transpose, LevelClef clef, int beatUnit
});




}
/// @nodoc
class _$LevelModelCopyWithImpl<$Res>
    implements $LevelModelCopyWith<$Res> {
  _$LevelModelCopyWithImpl(this._self, this._then);

  final LevelModel _self;
  final $Res Function(LevelModel) _then;

/// Create a copy of LevelModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? tempo = null,Object? beatsPerMeasure = null,Object? totalMeasures = null,Object? measures = null,Object? clefOctave = null,Object? transpose = null,Object? clef = null,Object? beatUnit = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tempo: null == tempo ? _self.tempo : tempo // ignore: cast_nullable_to_non_nullable
as int,beatsPerMeasure: null == beatsPerMeasure ? _self.beatsPerMeasure : beatsPerMeasure // ignore: cast_nullable_to_non_nullable
as int,totalMeasures: null == totalMeasures ? _self.totalMeasures : totalMeasures // ignore: cast_nullable_to_non_nullable
as int,measures: null == measures ? _self.measures : measures // ignore: cast_nullable_to_non_nullable
as List<LevelMeasure>,clefOctave: null == clefOctave ? _self.clefOctave : clefOctave // ignore: cast_nullable_to_non_nullable
as int,transpose: null == transpose ? _self.transpose : transpose // ignore: cast_nullable_to_non_nullable
as int,clef: null == clef ? _self.clef : clef // ignore: cast_nullable_to_non_nullable
as LevelClef,beatUnit: null == beatUnit ? _self.beatUnit : beatUnit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LevelModel].
extension LevelModelPatterns on LevelModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LevelModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LevelModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LevelModel value)  $default,){
final _that = this;
switch (_that) {
case _LevelModel():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LevelModel value)?  $default,){
final _that = this;
switch (_that) {
case _LevelModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  int tempo,  int beatsPerMeasure,  int totalMeasures,  List<LevelMeasure> measures,  int clefOctave,  int transpose,  LevelClef clef,  int beatUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LevelModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.tempo,_that.beatsPerMeasure,_that.totalMeasures,_that.measures,_that.clefOctave,_that.transpose,_that.clef,_that.beatUnit);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  int tempo,  int beatsPerMeasure,  int totalMeasures,  List<LevelMeasure> measures,  int clefOctave,  int transpose,  LevelClef clef,  int beatUnit)  $default,) {final _that = this;
switch (_that) {
case _LevelModel():
return $default(_that.id,_that.title,_that.description,_that.tempo,_that.beatsPerMeasure,_that.totalMeasures,_that.measures,_that.clefOctave,_that.transpose,_that.clef,_that.beatUnit);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  int tempo,  int beatsPerMeasure,  int totalMeasures,  List<LevelMeasure> measures,  int clefOctave,  int transpose,  LevelClef clef,  int beatUnit)?  $default,) {final _that = this;
switch (_that) {
case _LevelModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.tempo,_that.beatsPerMeasure,_that.totalMeasures,_that.measures,_that.clefOctave,_that.transpose,_that.clef,_that.beatUnit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LevelModel with DiagnosticableTreeMixin implements LevelModel {
  const _LevelModel({required this.id, required this.title, required this.description, required this.tempo, required this.beatsPerMeasure, required this.totalMeasures, required final  List<LevelMeasure> measures, this.clefOctave = 4, this.transpose = 0, this.clef = LevelClef.treble, this.beatUnit = 4}): _measures = measures;
  factory _LevelModel.fromJson(Map<String, dynamic> json) => _$LevelModelFromJson(json);

@override final  String id;
@override final  String title;
@override final  String description;
@override final  int tempo;
@override final  int beatsPerMeasure;
@override final  int totalMeasures;
 final  List<LevelMeasure> _measures;
@override List<LevelMeasure> get measures {
  if (_measures is EqualUnmodifiableListView) return _measures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_measures);
}

@override@JsonKey() final  int clefOctave;
// 4 = middle C octave
@override@JsonKey() final  int transpose;
// semitones to transpose
@override@JsonKey() final  LevelClef clef;
@override@JsonKey() final  int beatUnit;

/// Create a copy of LevelModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LevelModelCopyWith<_LevelModel> get copyWith => __$LevelModelCopyWithImpl<_LevelModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LevelModelToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'LevelModel'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('description', description))..add(DiagnosticsProperty('tempo', tempo))..add(DiagnosticsProperty('beatsPerMeasure', beatsPerMeasure))..add(DiagnosticsProperty('totalMeasures', totalMeasures))..add(DiagnosticsProperty('measures', measures))..add(DiagnosticsProperty('clefOctave', clefOctave))..add(DiagnosticsProperty('transpose', transpose))..add(DiagnosticsProperty('clef', clef))..add(DiagnosticsProperty('beatUnit', beatUnit));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LevelModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.tempo, tempo) || other.tempo == tempo)&&(identical(other.beatsPerMeasure, beatsPerMeasure) || other.beatsPerMeasure == beatsPerMeasure)&&(identical(other.totalMeasures, totalMeasures) || other.totalMeasures == totalMeasures)&&const DeepCollectionEquality().equals(other._measures, _measures)&&(identical(other.clefOctave, clefOctave) || other.clefOctave == clefOctave)&&(identical(other.transpose, transpose) || other.transpose == transpose)&&(identical(other.clef, clef) || other.clef == clef)&&(identical(other.beatUnit, beatUnit) || other.beatUnit == beatUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,tempo,beatsPerMeasure,totalMeasures,const DeepCollectionEquality().hash(_measures),clefOctave,transpose,clef,beatUnit);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'LevelModel(id: $id, title: $title, description: $description, tempo: $tempo, beatsPerMeasure: $beatsPerMeasure, totalMeasures: $totalMeasures, measures: $measures, clefOctave: $clefOctave, transpose: $transpose, clef: $clef, beatUnit: $beatUnit)';
}


}

/// @nodoc
abstract mixin class _$LevelModelCopyWith<$Res> implements $LevelModelCopyWith<$Res> {
  factory _$LevelModelCopyWith(_LevelModel value, $Res Function(_LevelModel) _then) = __$LevelModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, int tempo, int beatsPerMeasure, int totalMeasures, List<LevelMeasure> measures, int clefOctave, int transpose, LevelClef clef, int beatUnit
});




}
/// @nodoc
class __$LevelModelCopyWithImpl<$Res>
    implements _$LevelModelCopyWith<$Res> {
  __$LevelModelCopyWithImpl(this._self, this._then);

  final _LevelModel _self;
  final $Res Function(_LevelModel) _then;

/// Create a copy of LevelModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? tempo = null,Object? beatsPerMeasure = null,Object? totalMeasures = null,Object? measures = null,Object? clefOctave = null,Object? transpose = null,Object? clef = null,Object? beatUnit = null,}) {
  return _then(_LevelModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tempo: null == tempo ? _self.tempo : tempo // ignore: cast_nullable_to_non_nullable
as int,beatsPerMeasure: null == beatsPerMeasure ? _self.beatsPerMeasure : beatsPerMeasure // ignore: cast_nullable_to_non_nullable
as int,totalMeasures: null == totalMeasures ? _self.totalMeasures : totalMeasures // ignore: cast_nullable_to_non_nullable
as int,measures: null == measures ? _self._measures : measures // ignore: cast_nullable_to_non_nullable
as List<LevelMeasure>,clefOctave: null == clefOctave ? _self.clefOctave : clefOctave // ignore: cast_nullable_to_non_nullable
as int,transpose: null == transpose ? _self.transpose : transpose // ignore: cast_nullable_to_non_nullable
as int,clef: null == clef ? _self.clef : clef // ignore: cast_nullable_to_non_nullable
as LevelClef,beatUnit: null == beatUnit ? _self.beatUnit : beatUnit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$StageDemonstration implements DiagnosticableTreeMixin {

 int get startMeasure; int get endMeasure; double get speed; String get label;
/// Create a copy of StageDemonstration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageDemonstrationCopyWith<StageDemonstration> get copyWith => _$StageDemonstrationCopyWithImpl<StageDemonstration>(this as StageDemonstration, _$identity);

  /// Serializes this StageDemonstration to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageDemonstration'))
    ..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure))..add(DiagnosticsProperty('speed', speed))..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageDemonstration&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,startMeasure,endMeasure,speed,label);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageDemonstration(startMeasure: $startMeasure, endMeasure: $endMeasure, speed: $speed, label: $label)';
}


}

/// @nodoc
abstract mixin class $StageDemonstrationCopyWith<$Res>  {
  factory $StageDemonstrationCopyWith(StageDemonstration value, $Res Function(StageDemonstration) _then) = _$StageDemonstrationCopyWithImpl;
@useResult
$Res call({
 int startMeasure, int endMeasure, double speed, String label
});




}
/// @nodoc
class _$StageDemonstrationCopyWithImpl<$Res>
    implements $StageDemonstrationCopyWith<$Res> {
  _$StageDemonstrationCopyWithImpl(this._self, this._then);

  final StageDemonstration _self;
  final $Res Function(StageDemonstration) _then;

/// Create a copy of StageDemonstration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startMeasure = null,Object? endMeasure = null,Object? speed = null,Object? label = null,}) {
  return _then(_self.copyWith(
startMeasure: null == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int,endMeasure: null == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StageDemonstration].
extension StageDemonstrationPatterns on StageDemonstration {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageDemonstration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageDemonstration() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageDemonstration value)  $default,){
final _that = this;
switch (_that) {
case _StageDemonstration():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageDemonstration value)?  $default,){
final _that = this;
switch (_that) {
case _StageDemonstration() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int startMeasure,  int endMeasure,  double speed,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageDemonstration() when $default != null:
return $default(_that.startMeasure,_that.endMeasure,_that.speed,_that.label);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int startMeasure,  int endMeasure,  double speed,  String label)  $default,) {final _that = this;
switch (_that) {
case _StageDemonstration():
return $default(_that.startMeasure,_that.endMeasure,_that.speed,_that.label);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int startMeasure,  int endMeasure,  double speed,  String label)?  $default,) {final _that = this;
switch (_that) {
case _StageDemonstration() when $default != null:
return $default(_that.startMeasure,_that.endMeasure,_that.speed,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageDemonstration extends StageDemonstration with DiagnosticableTreeMixin {
  const _StageDemonstration({required this.startMeasure, required this.endMeasure, this.speed = 1.0, required this.label}): super._();
  factory _StageDemonstration.fromJson(Map<String, dynamic> json) => _$StageDemonstrationFromJson(json);

@override final  int startMeasure;
@override final  int endMeasure;
@override@JsonKey() final  double speed;
@override final  String label;

/// Create a copy of StageDemonstration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageDemonstrationCopyWith<_StageDemonstration> get copyWith => __$StageDemonstrationCopyWithImpl<_StageDemonstration>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageDemonstrationToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageDemonstration'))
    ..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure))..add(DiagnosticsProperty('speed', speed))..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageDemonstration&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,startMeasure,endMeasure,speed,label);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageDemonstration(startMeasure: $startMeasure, endMeasure: $endMeasure, speed: $speed, label: $label)';
}


}

/// @nodoc
abstract mixin class _$StageDemonstrationCopyWith<$Res> implements $StageDemonstrationCopyWith<$Res> {
  factory _$StageDemonstrationCopyWith(_StageDemonstration value, $Res Function(_StageDemonstration) _then) = __$StageDemonstrationCopyWithImpl;
@override @useResult
$Res call({
 int startMeasure, int endMeasure, double speed, String label
});




}
/// @nodoc
class __$StageDemonstrationCopyWithImpl<$Res>
    implements _$StageDemonstrationCopyWith<$Res> {
  __$StageDemonstrationCopyWithImpl(this._self, this._then);

  final _StageDemonstration _self;
  final $Res Function(_StageDemonstration) _then;

/// Create a copy of StageDemonstration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startMeasure = null,Object? endMeasure = null,Object? speed = null,Object? label = null,}) {
  return _then(_StageDemonstration(
startMeasure: null == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int,endMeasure: null == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StageFallback implements DiagnosticableTreeMixin {

 PracticeMode get mode; double get speed; int? get startMeasure; int? get endMeasure; String get label;
/// Create a copy of StageFallback
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageFallbackCopyWith<StageFallback> get copyWith => _$StageFallbackCopyWithImpl<StageFallback>(this as StageFallback, _$identity);

  /// Serializes this StageFallback to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageFallback'))
    ..add(DiagnosticsProperty('mode', mode))..add(DiagnosticsProperty('speed', speed))..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure))..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageFallback&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,speed,startMeasure,endMeasure,label);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageFallback(mode: $mode, speed: $speed, startMeasure: $startMeasure, endMeasure: $endMeasure, label: $label)';
}


}

/// @nodoc
abstract mixin class $StageFallbackCopyWith<$Res>  {
  factory $StageFallbackCopyWith(StageFallback value, $Res Function(StageFallback) _then) = _$StageFallbackCopyWithImpl;
@useResult
$Res call({
 PracticeMode mode, double speed, int? startMeasure, int? endMeasure, String label
});




}
/// @nodoc
class _$StageFallbackCopyWithImpl<$Res>
    implements $StageFallbackCopyWith<$Res> {
  _$StageFallbackCopyWithImpl(this._self, this._then);

  final StageFallback _self;
  final $Res Function(StageFallback) _then;

/// Create a copy of StageFallback
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? speed = null,Object? startMeasure = freezed,Object? endMeasure = freezed,Object? label = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PracticeMode,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,startMeasure: freezed == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int?,endMeasure: freezed == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StageFallback].
extension StageFallbackPatterns on StageFallback {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageFallback value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageFallback() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageFallback value)  $default,){
final _that = this;
switch (_that) {
case _StageFallback():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageFallback value)?  $default,){
final _that = this;
switch (_that) {
case _StageFallback() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PracticeMode mode,  double speed,  int? startMeasure,  int? endMeasure,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageFallback() when $default != null:
return $default(_that.mode,_that.speed,_that.startMeasure,_that.endMeasure,_that.label);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PracticeMode mode,  double speed,  int? startMeasure,  int? endMeasure,  String label)  $default,) {final _that = this;
switch (_that) {
case _StageFallback():
return $default(_that.mode,_that.speed,_that.startMeasure,_that.endMeasure,_that.label);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PracticeMode mode,  double speed,  int? startMeasure,  int? endMeasure,  String label)?  $default,) {final _that = this;
switch (_that) {
case _StageFallback() when $default != null:
return $default(_that.mode,_that.speed,_that.startMeasure,_that.endMeasure,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageFallback extends StageFallback with DiagnosticableTreeMixin {
  const _StageFallback({required this.mode, this.speed = 0.75, this.startMeasure, this.endMeasure, required this.label}): super._();
  factory _StageFallback.fromJson(Map<String, dynamic> json) => _$StageFallbackFromJson(json);

@override final  PracticeMode mode;
@override@JsonKey() final  double speed;
@override final  int? startMeasure;
@override final  int? endMeasure;
@override final  String label;

/// Create a copy of StageFallback
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageFallbackCopyWith<_StageFallback> get copyWith => __$StageFallbackCopyWithImpl<_StageFallback>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageFallbackToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageFallback'))
    ..add(DiagnosticsProperty('mode', mode))..add(DiagnosticsProperty('speed', speed))..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure))..add(DiagnosticsProperty('label', label));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageFallback&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,speed,startMeasure,endMeasure,label);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageFallback(mode: $mode, speed: $speed, startMeasure: $startMeasure, endMeasure: $endMeasure, label: $label)';
}


}

/// @nodoc
abstract mixin class _$StageFallbackCopyWith<$Res> implements $StageFallbackCopyWith<$Res> {
  factory _$StageFallbackCopyWith(_StageFallback value, $Res Function(_StageFallback) _then) = __$StageFallbackCopyWithImpl;
@override @useResult
$Res call({
 PracticeMode mode, double speed, int? startMeasure, int? endMeasure, String label
});




}
/// @nodoc
class __$StageFallbackCopyWithImpl<$Res>
    implements _$StageFallbackCopyWith<$Res> {
  __$StageFallbackCopyWithImpl(this._self, this._then);

  final _StageFallback _self;
  final $Res Function(_StageFallback) _then;

/// Create a copy of StageFallback
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? speed = null,Object? startMeasure = freezed,Object? endMeasure = freezed,Object? label = null,}) {
  return _then(_StageFallback(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PracticeMode,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,startMeasure: freezed == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int?,endMeasure: freezed == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int?,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StageHint implements DiagnosticableTreeMixin {

/// Authored hand-position guidance (for example, C five-finger position).
 String? get handPosition;/// Optional authored explanation shown beside the score.
 String? get explanation;
/// Create a copy of StageHint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageHintCopyWith<StageHint> get copyWith => _$StageHintCopyWithImpl<StageHint>(this as StageHint, _$identity);

  /// Serializes this StageHint to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageHint'))
    ..add(DiagnosticsProperty('handPosition', handPosition))..add(DiagnosticsProperty('explanation', explanation));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageHint&&(identical(other.handPosition, handPosition) || other.handPosition == handPosition)&&(identical(other.explanation, explanation) || other.explanation == explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,handPosition,explanation);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageHint(handPosition: $handPosition, explanation: $explanation)';
}


}

/// @nodoc
abstract mixin class $StageHintCopyWith<$Res>  {
  factory $StageHintCopyWith(StageHint value, $Res Function(StageHint) _then) = _$StageHintCopyWithImpl;
@useResult
$Res call({
 String? handPosition, String? explanation
});




}
/// @nodoc
class _$StageHintCopyWithImpl<$Res>
    implements $StageHintCopyWith<$Res> {
  _$StageHintCopyWithImpl(this._self, this._then);

  final StageHint _self;
  final $Res Function(StageHint) _then;

/// Create a copy of StageHint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? handPosition = freezed,Object? explanation = freezed,}) {
  return _then(_self.copyWith(
handPosition: freezed == handPosition ? _self.handPosition : handPosition // ignore: cast_nullable_to_non_nullable
as String?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StageHint].
extension StageHintPatterns on StageHint {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageHint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageHint() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageHint value)  $default,){
final _that = this;
switch (_that) {
case _StageHint():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageHint value)?  $default,){
final _that = this;
switch (_that) {
case _StageHint() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? handPosition,  String? explanation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageHint() when $default != null:
return $default(_that.handPosition,_that.explanation);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? handPosition,  String? explanation)  $default,) {final _that = this;
switch (_that) {
case _StageHint():
return $default(_that.handPosition,_that.explanation);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? handPosition,  String? explanation)?  $default,) {final _that = this;
switch (_that) {
case _StageHint() when $default != null:
return $default(_that.handPosition,_that.explanation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageHint with DiagnosticableTreeMixin implements StageHint {
  const _StageHint({this.handPosition, this.explanation});
  factory _StageHint.fromJson(Map<String, dynamic> json) => _$StageHintFromJson(json);

/// Authored hand-position guidance (for example, C five-finger position).
@override final  String? handPosition;
/// Optional authored explanation shown beside the score.
@override final  String? explanation;

/// Create a copy of StageHint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageHintCopyWith<_StageHint> get copyWith => __$StageHintCopyWithImpl<_StageHint>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageHintToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageHint'))
    ..add(DiagnosticsProperty('handPosition', handPosition))..add(DiagnosticsProperty('explanation', explanation));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageHint&&(identical(other.handPosition, handPosition) || other.handPosition == handPosition)&&(identical(other.explanation, explanation) || other.explanation == explanation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,handPosition,explanation);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageHint(handPosition: $handPosition, explanation: $explanation)';
}


}

/// @nodoc
abstract mixin class _$StageHintCopyWith<$Res> implements $StageHintCopyWith<$Res> {
  factory _$StageHintCopyWith(_StageHint value, $Res Function(_StageHint) _then) = __$StageHintCopyWithImpl;
@override @useResult
$Res call({
 String? handPosition, String? explanation
});




}
/// @nodoc
class __$StageHintCopyWithImpl<$Res>
    implements _$StageHintCopyWith<$Res> {
  __$StageHintCopyWithImpl(this._self, this._then);

  final _StageHint _self;
  final $Res Function(_StageHint) _then;

/// Create a copy of StageHint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? handPosition = freezed,Object? explanation = freezed,}) {
  return _then(_StageHint(
handPosition: freezed == handPosition ? _self.handPosition : handPosition // ignore: cast_nullable_to_non_nullable
as String?,explanation: freezed == explanation ? _self.explanation : explanation // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DrillLink implements DiagnosticableTreeMixin {

/// Stage ID of the short exercise to practise.
 String get drillStageId;/// Short learner-facing label describing the drill.
 String get label;/// Why this drill helps prepare for the piece.
 String get reason;/// Optional 0-indexed inclusive start measure inside the drill stage.
 int? get startMeasure;/// Optional 0-indexed inclusive end measure inside the drill stage.
 int? get endMeasure;
/// Create a copy of DrillLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DrillLinkCopyWith<DrillLink> get copyWith => _$DrillLinkCopyWithImpl<DrillLink>(this as DrillLink, _$identity);

  /// Serializes this DrillLink to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'DrillLink'))
    ..add(DiagnosticsProperty('drillStageId', drillStageId))..add(DiagnosticsProperty('label', label))..add(DiagnosticsProperty('reason', reason))..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DrillLink&&(identical(other.drillStageId, drillStageId) || other.drillStageId == drillStageId)&&(identical(other.label, label) || other.label == label)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,drillStageId,label,reason,startMeasure,endMeasure);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'DrillLink(drillStageId: $drillStageId, label: $label, reason: $reason, startMeasure: $startMeasure, endMeasure: $endMeasure)';
}


}

/// @nodoc
abstract mixin class $DrillLinkCopyWith<$Res>  {
  factory $DrillLinkCopyWith(DrillLink value, $Res Function(DrillLink) _then) = _$DrillLinkCopyWithImpl;
@useResult
$Res call({
 String drillStageId, String label, String reason, int? startMeasure, int? endMeasure
});




}
/// @nodoc
class _$DrillLinkCopyWithImpl<$Res>
    implements $DrillLinkCopyWith<$Res> {
  _$DrillLinkCopyWithImpl(this._self, this._then);

  final DrillLink _self;
  final $Res Function(DrillLink) _then;

/// Create a copy of DrillLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? drillStageId = null,Object? label = null,Object? reason = null,Object? startMeasure = freezed,Object? endMeasure = freezed,}) {
  return _then(_self.copyWith(
drillStageId: null == drillStageId ? _self.drillStageId : drillStageId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,startMeasure: freezed == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int?,endMeasure: freezed == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [DrillLink].
extension DrillLinkPatterns on DrillLink {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DrillLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DrillLink() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DrillLink value)  $default,){
final _that = this;
switch (_that) {
case _DrillLink():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DrillLink value)?  $default,){
final _that = this;
switch (_that) {
case _DrillLink() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String drillStageId,  String label,  String reason,  int? startMeasure,  int? endMeasure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DrillLink() when $default != null:
return $default(_that.drillStageId,_that.label,_that.reason,_that.startMeasure,_that.endMeasure);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String drillStageId,  String label,  String reason,  int? startMeasure,  int? endMeasure)  $default,) {final _that = this;
switch (_that) {
case _DrillLink():
return $default(_that.drillStageId,_that.label,_that.reason,_that.startMeasure,_that.endMeasure);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String drillStageId,  String label,  String reason,  int? startMeasure,  int? endMeasure)?  $default,) {final _that = this;
switch (_that) {
case _DrillLink() when $default != null:
return $default(_that.drillStageId,_that.label,_that.reason,_that.startMeasure,_that.endMeasure);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DrillLink extends DrillLink with DiagnosticableTreeMixin {
  const _DrillLink({required this.drillStageId, required this.label, required this.reason, this.startMeasure, this.endMeasure}): super._();
  factory _DrillLink.fromJson(Map<String, dynamic> json) => _$DrillLinkFromJson(json);

/// Stage ID of the short exercise to practise.
@override final  String drillStageId;
/// Short learner-facing label describing the drill.
@override final  String label;
/// Why this drill helps prepare for the piece.
@override final  String reason;
/// Optional 0-indexed inclusive start measure inside the drill stage.
@override final  int? startMeasure;
/// Optional 0-indexed inclusive end measure inside the drill stage.
@override final  int? endMeasure;

/// Create a copy of DrillLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DrillLinkCopyWith<_DrillLink> get copyWith => __$DrillLinkCopyWithImpl<_DrillLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DrillLinkToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'DrillLink'))
    ..add(DiagnosticsProperty('drillStageId', drillStageId))..add(DiagnosticsProperty('label', label))..add(DiagnosticsProperty('reason', reason))..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DrillLink&&(identical(other.drillStageId, drillStageId) || other.drillStageId == drillStageId)&&(identical(other.label, label) || other.label == label)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,drillStageId,label,reason,startMeasure,endMeasure);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'DrillLink(drillStageId: $drillStageId, label: $label, reason: $reason, startMeasure: $startMeasure, endMeasure: $endMeasure)';
}


}

/// @nodoc
abstract mixin class _$DrillLinkCopyWith<$Res> implements $DrillLinkCopyWith<$Res> {
  factory _$DrillLinkCopyWith(_DrillLink value, $Res Function(_DrillLink) _then) = __$DrillLinkCopyWithImpl;
@override @useResult
$Res call({
 String drillStageId, String label, String reason, int? startMeasure, int? endMeasure
});




}
/// @nodoc
class __$DrillLinkCopyWithImpl<$Res>
    implements _$DrillLinkCopyWith<$Res> {
  __$DrillLinkCopyWithImpl(this._self, this._then);

  final _DrillLink _self;
  final $Res Function(_DrillLink) _then;

/// Create a copy of DrillLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? drillStageId = null,Object? label = null,Object? reason = null,Object? startMeasure = freezed,Object? endMeasure = freezed,}) {
  return _then(_DrillLink(
drillStageId: null == drillStageId ? _self.drillStageId : drillStageId // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,startMeasure: freezed == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int?,endMeasure: freezed == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$StageModel implements DiagnosticableTreeMixin {

 String get id; String get title; String get description; Difficulty get difficulty; LevelModel get level; int get order; List<String> get prerequisites; int get xpReward; bool get requiresMidi; String? get objective; StageDemonstration? get demonstration; StageFallback? get fallback; StageHint? get hint; List<DrillLink> get drillLinks;
/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageModelCopyWith<StageModel> get copyWith => _$StageModelCopyWithImpl<StageModel>(this as StageModel, _$identity);

  /// Serializes this StageModel to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageModel'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('description', description))..add(DiagnosticsProperty('difficulty', difficulty))..add(DiagnosticsProperty('level', level))..add(DiagnosticsProperty('order', order))..add(DiagnosticsProperty('prerequisites', prerequisites))..add(DiagnosticsProperty('xpReward', xpReward))..add(DiagnosticsProperty('requiresMidi', requiresMidi))..add(DiagnosticsProperty('objective', objective))..add(DiagnosticsProperty('demonstration', demonstration))..add(DiagnosticsProperty('fallback', fallback))..add(DiagnosticsProperty('hint', hint))..add(DiagnosticsProperty('drillLinks', drillLinks));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.level, level) || other.level == level)&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.prerequisites, prerequisites)&&(identical(other.xpReward, xpReward) || other.xpReward == xpReward)&&(identical(other.requiresMidi, requiresMidi) || other.requiresMidi == requiresMidi)&&(identical(other.objective, objective) || other.objective == objective)&&(identical(other.demonstration, demonstration) || other.demonstration == demonstration)&&(identical(other.fallback, fallback) || other.fallback == fallback)&&(identical(other.hint, hint) || other.hint == hint)&&const DeepCollectionEquality().equals(other.drillLinks, drillLinks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,difficulty,level,order,const DeepCollectionEquality().hash(prerequisites),xpReward,requiresMidi,objective,demonstration,fallback,hint,const DeepCollectionEquality().hash(drillLinks));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageModel(id: $id, title: $title, description: $description, difficulty: $difficulty, level: $level, order: $order, prerequisites: $prerequisites, xpReward: $xpReward, requiresMidi: $requiresMidi, objective: $objective, demonstration: $demonstration, fallback: $fallback, hint: $hint, drillLinks: $drillLinks)';
}


}

/// @nodoc
abstract mixin class $StageModelCopyWith<$Res>  {
  factory $StageModelCopyWith(StageModel value, $Res Function(StageModel) _then) = _$StageModelCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, Difficulty difficulty, LevelModel level, int order, List<String> prerequisites, int xpReward, bool requiresMidi, String? objective, StageDemonstration? demonstration, StageFallback? fallback, StageHint? hint, List<DrillLink> drillLinks
});


$LevelModelCopyWith<$Res> get level;$StageDemonstrationCopyWith<$Res>? get demonstration;$StageFallbackCopyWith<$Res>? get fallback;$StageHintCopyWith<$Res>? get hint;

}
/// @nodoc
class _$StageModelCopyWithImpl<$Res>
    implements $StageModelCopyWith<$Res> {
  _$StageModelCopyWithImpl(this._self, this._then);

  final StageModel _self;
  final $Res Function(StageModel) _then;

/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? difficulty = null,Object? level = null,Object? order = null,Object? prerequisites = null,Object? xpReward = null,Object? requiresMidi = null,Object? objective = freezed,Object? demonstration = freezed,Object? fallback = freezed,Object? hint = freezed,Object? drillLinks = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as Difficulty,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as LevelModel,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,prerequisites: null == prerequisites ? _self.prerequisites : prerequisites // ignore: cast_nullable_to_non_nullable
as List<String>,xpReward: null == xpReward ? _self.xpReward : xpReward // ignore: cast_nullable_to_non_nullable
as int,requiresMidi: null == requiresMidi ? _self.requiresMidi : requiresMidi // ignore: cast_nullable_to_non_nullable
as bool,objective: freezed == objective ? _self.objective : objective // ignore: cast_nullable_to_non_nullable
as String?,demonstration: freezed == demonstration ? _self.demonstration : demonstration // ignore: cast_nullable_to_non_nullable
as StageDemonstration?,fallback: freezed == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as StageFallback?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as StageHint?,drillLinks: null == drillLinks ? _self.drillLinks : drillLinks // ignore: cast_nullable_to_non_nullable
as List<DrillLink>,
  ));
}
/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelModelCopyWith<$Res> get level {
  
  return $LevelModelCopyWith<$Res>(_self.level, (value) {
    return _then(_self.copyWith(level: value));
  });
}/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StageDemonstrationCopyWith<$Res>? get demonstration {
    if (_self.demonstration == null) {
    return null;
  }

  return $StageDemonstrationCopyWith<$Res>(_self.demonstration!, (value) {
    return _then(_self.copyWith(demonstration: value));
  });
}/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StageFallbackCopyWith<$Res>? get fallback {
    if (_self.fallback == null) {
    return null;
  }

  return $StageFallbackCopyWith<$Res>(_self.fallback!, (value) {
    return _then(_self.copyWith(fallback: value));
  });
}/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StageHintCopyWith<$Res>? get hint {
    if (_self.hint == null) {
    return null;
  }

  return $StageHintCopyWith<$Res>(_self.hint!, (value) {
    return _then(_self.copyWith(hint: value));
  });
}
}


/// Adds pattern-matching-related methods to [StageModel].
extension StageModelPatterns on StageModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageModel value)  $default,){
final _that = this;
switch (_that) {
case _StageModel():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageModel value)?  $default,){
final _that = this;
switch (_that) {
case _StageModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  Difficulty difficulty,  LevelModel level,  int order,  List<String> prerequisites,  int xpReward,  bool requiresMidi,  String? objective,  StageDemonstration? demonstration,  StageFallback? fallback,  StageHint? hint,  List<DrillLink> drillLinks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.difficulty,_that.level,_that.order,_that.prerequisites,_that.xpReward,_that.requiresMidi,_that.objective,_that.demonstration,_that.fallback,_that.hint,_that.drillLinks);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  Difficulty difficulty,  LevelModel level,  int order,  List<String> prerequisites,  int xpReward,  bool requiresMidi,  String? objective,  StageDemonstration? demonstration,  StageFallback? fallback,  StageHint? hint,  List<DrillLink> drillLinks)  $default,) {final _that = this;
switch (_that) {
case _StageModel():
return $default(_that.id,_that.title,_that.description,_that.difficulty,_that.level,_that.order,_that.prerequisites,_that.xpReward,_that.requiresMidi,_that.objective,_that.demonstration,_that.fallback,_that.hint,_that.drillLinks);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  Difficulty difficulty,  LevelModel level,  int order,  List<String> prerequisites,  int xpReward,  bool requiresMidi,  String? objective,  StageDemonstration? demonstration,  StageFallback? fallback,  StageHint? hint,  List<DrillLink> drillLinks)?  $default,) {final _that = this;
switch (_that) {
case _StageModel() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.difficulty,_that.level,_that.order,_that.prerequisites,_that.xpReward,_that.requiresMidi,_that.objective,_that.demonstration,_that.fallback,_that.hint,_that.drillLinks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageModel with DiagnosticableTreeMixin implements StageModel {
  const _StageModel({required this.id, required this.title, required this.description, required this.difficulty, required this.level, this.order = 0, final  List<String> prerequisites = const [], this.xpReward = 0, this.requiresMidi = false, this.objective, this.demonstration, this.fallback, this.hint, final  List<DrillLink> drillLinks = const []}): _prerequisites = prerequisites,_drillLinks = drillLinks;
  factory _StageModel.fromJson(Map<String, dynamic> json) => _$StageModelFromJson(json);

@override final  String id;
@override final  String title;
@override final  String description;
@override final  Difficulty difficulty;
@override final  LevelModel level;
@override@JsonKey() final  int order;
 final  List<String> _prerequisites;
@override@JsonKey() List<String> get prerequisites {
  if (_prerequisites is EqualUnmodifiableListView) return _prerequisites;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_prerequisites);
}

@override@JsonKey() final  int xpReward;
@override@JsonKey() final  bool requiresMidi;
@override final  String? objective;
@override final  StageDemonstration? demonstration;
@override final  StageFallback? fallback;
@override final  StageHint? hint;
 final  List<DrillLink> _drillLinks;
@override@JsonKey() List<DrillLink> get drillLinks {
  if (_drillLinks is EqualUnmodifiableListView) return _drillLinks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drillLinks);
}


/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageModelCopyWith<_StageModel> get copyWith => __$StageModelCopyWithImpl<_StageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageModelToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageModel'))
    ..add(DiagnosticsProperty('id', id))..add(DiagnosticsProperty('title', title))..add(DiagnosticsProperty('description', description))..add(DiagnosticsProperty('difficulty', difficulty))..add(DiagnosticsProperty('level', level))..add(DiagnosticsProperty('order', order))..add(DiagnosticsProperty('prerequisites', prerequisites))..add(DiagnosticsProperty('xpReward', xpReward))..add(DiagnosticsProperty('requiresMidi', requiresMidi))..add(DiagnosticsProperty('objective', objective))..add(DiagnosticsProperty('demonstration', demonstration))..add(DiagnosticsProperty('fallback', fallback))..add(DiagnosticsProperty('hint', hint))..add(DiagnosticsProperty('drillLinks', drillLinks));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageModel&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.difficulty, difficulty) || other.difficulty == difficulty)&&(identical(other.level, level) || other.level == level)&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other._prerequisites, _prerequisites)&&(identical(other.xpReward, xpReward) || other.xpReward == xpReward)&&(identical(other.requiresMidi, requiresMidi) || other.requiresMidi == requiresMidi)&&(identical(other.objective, objective) || other.objective == objective)&&(identical(other.demonstration, demonstration) || other.demonstration == demonstration)&&(identical(other.fallback, fallback) || other.fallback == fallback)&&(identical(other.hint, hint) || other.hint == hint)&&const DeepCollectionEquality().equals(other._drillLinks, _drillLinks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,difficulty,level,order,const DeepCollectionEquality().hash(_prerequisites),xpReward,requiresMidi,objective,demonstration,fallback,hint,const DeepCollectionEquality().hash(_drillLinks));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageModel(id: $id, title: $title, description: $description, difficulty: $difficulty, level: $level, order: $order, prerequisites: $prerequisites, xpReward: $xpReward, requiresMidi: $requiresMidi, objective: $objective, demonstration: $demonstration, fallback: $fallback, hint: $hint, drillLinks: $drillLinks)';
}


}

/// @nodoc
abstract mixin class _$StageModelCopyWith<$Res> implements $StageModelCopyWith<$Res> {
  factory _$StageModelCopyWith(_StageModel value, $Res Function(_StageModel) _then) = __$StageModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, Difficulty difficulty, LevelModel level, int order, List<String> prerequisites, int xpReward, bool requiresMidi, String? objective, StageDemonstration? demonstration, StageFallback? fallback, StageHint? hint, List<DrillLink> drillLinks
});


@override $LevelModelCopyWith<$Res> get level;@override $StageDemonstrationCopyWith<$Res>? get demonstration;@override $StageFallbackCopyWith<$Res>? get fallback;@override $StageHintCopyWith<$Res>? get hint;

}
/// @nodoc
class __$StageModelCopyWithImpl<$Res>
    implements _$StageModelCopyWith<$Res> {
  __$StageModelCopyWithImpl(this._self, this._then);

  final _StageModel _self;
  final $Res Function(_StageModel) _then;

/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? difficulty = null,Object? level = null,Object? order = null,Object? prerequisites = null,Object? xpReward = null,Object? requiresMidi = null,Object? objective = freezed,Object? demonstration = freezed,Object? fallback = freezed,Object? hint = freezed,Object? drillLinks = null,}) {
  return _then(_StageModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,difficulty: null == difficulty ? _self.difficulty : difficulty // ignore: cast_nullable_to_non_nullable
as Difficulty,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as LevelModel,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,prerequisites: null == prerequisites ? _self._prerequisites : prerequisites // ignore: cast_nullable_to_non_nullable
as List<String>,xpReward: null == xpReward ? _self.xpReward : xpReward // ignore: cast_nullable_to_non_nullable
as int,requiresMidi: null == requiresMidi ? _self.requiresMidi : requiresMidi // ignore: cast_nullable_to_non_nullable
as bool,objective: freezed == objective ? _self.objective : objective // ignore: cast_nullable_to_non_nullable
as String?,demonstration: freezed == demonstration ? _self.demonstration : demonstration // ignore: cast_nullable_to_non_nullable
as StageDemonstration?,fallback: freezed == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as StageFallback?,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as StageHint?,drillLinks: null == drillLinks ? _self._drillLinks : drillLinks // ignore: cast_nullable_to_non_nullable
as List<DrillLink>,
  ));
}

/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LevelModelCopyWith<$Res> get level {
  
  return $LevelModelCopyWith<$Res>(_self.level, (value) {
    return _then(_self.copyWith(level: value));
  });
}/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StageDemonstrationCopyWith<$Res>? get demonstration {
    if (_self.demonstration == null) {
    return null;
  }

  return $StageDemonstrationCopyWith<$Res>(_self.demonstration!, (value) {
    return _then(_self.copyWith(demonstration: value));
  });
}/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StageFallbackCopyWith<$Res>? get fallback {
    if (_self.fallback == null) {
    return null;
  }

  return $StageFallbackCopyWith<$Res>(_self.fallback!, (value) {
    return _then(_self.copyWith(fallback: value));
  });
}/// Create a copy of StageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StageHintCopyWith<$Res>? get hint {
    if (_self.hint == null) {
    return null;
  }

  return $StageHintCopyWith<$Res>(_self.hint!, (value) {
    return _then(_self.copyWith(hint: value));
  });
}
}


/// @nodoc
mixin _$AttemptResult implements DiagnosticableTreeMixin {

 double get accuracy; int get score; int get totalNotes; int get hitNotes; int get missedNotes; bool get completed; bool get passed;
/// Create a copy of AttemptResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttemptResultCopyWith<AttemptResult> get copyWith => _$AttemptResultCopyWithImpl<AttemptResult>(this as AttemptResult, _$identity);

  /// Serializes this AttemptResult to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AttemptResult'))
    ..add(DiagnosticsProperty('accuracy', accuracy))..add(DiagnosticsProperty('score', score))..add(DiagnosticsProperty('totalNotes', totalNotes))..add(DiagnosticsProperty('hitNotes', hitNotes))..add(DiagnosticsProperty('missedNotes', missedNotes))..add(DiagnosticsProperty('completed', completed))..add(DiagnosticsProperty('passed', passed));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttemptResult&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.score, score) || other.score == score)&&(identical(other.totalNotes, totalNotes) || other.totalNotes == totalNotes)&&(identical(other.hitNotes, hitNotes) || other.hitNotes == hitNotes)&&(identical(other.missedNotes, missedNotes) || other.missedNotes == missedNotes)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.passed, passed) || other.passed == passed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accuracy,score,totalNotes,hitNotes,missedNotes,completed,passed);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AttemptResult(accuracy: $accuracy, score: $score, totalNotes: $totalNotes, hitNotes: $hitNotes, missedNotes: $missedNotes, completed: $completed, passed: $passed)';
}


}

/// @nodoc
abstract mixin class $AttemptResultCopyWith<$Res>  {
  factory $AttemptResultCopyWith(AttemptResult value, $Res Function(AttemptResult) _then) = _$AttemptResultCopyWithImpl;
@useResult
$Res call({
 double accuracy, int score, int totalNotes, int hitNotes, int missedNotes, bool completed, bool passed
});




}
/// @nodoc
class _$AttemptResultCopyWithImpl<$Res>
    implements $AttemptResultCopyWith<$Res> {
  _$AttemptResultCopyWithImpl(this._self, this._then);

  final AttemptResult _self;
  final $Res Function(AttemptResult) _then;

/// Create a copy of AttemptResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accuracy = null,Object? score = null,Object? totalNotes = null,Object? hitNotes = null,Object? missedNotes = null,Object? completed = null,Object? passed = null,}) {
  return _then(_self.copyWith(
accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,totalNotes: null == totalNotes ? _self.totalNotes : totalNotes // ignore: cast_nullable_to_non_nullable
as int,hitNotes: null == hitNotes ? _self.hitNotes : hitNotes // ignore: cast_nullable_to_non_nullable
as int,missedNotes: null == missedNotes ? _self.missedNotes : missedNotes // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,passed: null == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AttemptResult].
extension AttemptResultPatterns on AttemptResult {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttemptResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttemptResult() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttemptResult value)  $default,){
final _that = this;
switch (_that) {
case _AttemptResult():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttemptResult value)?  $default,){
final _that = this;
switch (_that) {
case _AttemptResult() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double accuracy,  int score,  int totalNotes,  int hitNotes,  int missedNotes,  bool completed,  bool passed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttemptResult() when $default != null:
return $default(_that.accuracy,_that.score,_that.totalNotes,_that.hitNotes,_that.missedNotes,_that.completed,_that.passed);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double accuracy,  int score,  int totalNotes,  int hitNotes,  int missedNotes,  bool completed,  bool passed)  $default,) {final _that = this;
switch (_that) {
case _AttemptResult():
return $default(_that.accuracy,_that.score,_that.totalNotes,_that.hitNotes,_that.missedNotes,_that.completed,_that.passed);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double accuracy,  int score,  int totalNotes,  int hitNotes,  int missedNotes,  bool completed,  bool passed)?  $default,) {final _that = this;
switch (_that) {
case _AttemptResult() when $default != null:
return $default(_that.accuracy,_that.score,_that.totalNotes,_that.hitNotes,_that.missedNotes,_that.completed,_that.passed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttemptResult with DiagnosticableTreeMixin implements AttemptResult {
  const _AttemptResult({required this.accuracy, required this.score, this.totalNotes = 0, this.hitNotes = 0, this.missedNotes = 0, this.completed = false, this.passed = false});
  factory _AttemptResult.fromJson(Map<String, dynamic> json) => _$AttemptResultFromJson(json);

@override final  double accuracy;
@override final  int score;
@override@JsonKey() final  int totalNotes;
@override@JsonKey() final  int hitNotes;
@override@JsonKey() final  int missedNotes;
@override@JsonKey() final  bool completed;
@override@JsonKey() final  bool passed;

/// Create a copy of AttemptResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttemptResultCopyWith<_AttemptResult> get copyWith => __$AttemptResultCopyWithImpl<_AttemptResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttemptResultToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AttemptResult'))
    ..add(DiagnosticsProperty('accuracy', accuracy))..add(DiagnosticsProperty('score', score))..add(DiagnosticsProperty('totalNotes', totalNotes))..add(DiagnosticsProperty('hitNotes', hitNotes))..add(DiagnosticsProperty('missedNotes', missedNotes))..add(DiagnosticsProperty('completed', completed))..add(DiagnosticsProperty('passed', passed));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttemptResult&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.score, score) || other.score == score)&&(identical(other.totalNotes, totalNotes) || other.totalNotes == totalNotes)&&(identical(other.hitNotes, hitNotes) || other.hitNotes == hitNotes)&&(identical(other.missedNotes, missedNotes) || other.missedNotes == missedNotes)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.passed, passed) || other.passed == passed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,accuracy,score,totalNotes,hitNotes,missedNotes,completed,passed);

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AttemptResult(accuracy: $accuracy, score: $score, totalNotes: $totalNotes, hitNotes: $hitNotes, missedNotes: $missedNotes, completed: $completed, passed: $passed)';
}


}

/// @nodoc
abstract mixin class _$AttemptResultCopyWith<$Res> implements $AttemptResultCopyWith<$Res> {
  factory _$AttemptResultCopyWith(_AttemptResult value, $Res Function(_AttemptResult) _then) = __$AttemptResultCopyWithImpl;
@override @useResult
$Res call({
 double accuracy, int score, int totalNotes, int hitNotes, int missedNotes, bool completed, bool passed
});




}
/// @nodoc
class __$AttemptResultCopyWithImpl<$Res>
    implements _$AttemptResultCopyWith<$Res> {
  __$AttemptResultCopyWithImpl(this._self, this._then);

  final _AttemptResult _self;
  final $Res Function(_AttemptResult) _then;

/// Create a copy of AttemptResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accuracy = null,Object? score = null,Object? totalNotes = null,Object? hitNotes = null,Object? missedNotes = null,Object? completed = null,Object? passed = null,}) {
  return _then(_AttemptResult(
accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as int,totalNotes: null == totalNotes ? _self.totalNotes : totalNotes // ignore: cast_nullable_to_non_nullable
as int,hitNotes: null == hitNotes ? _self.hitNotes : hitNotes // ignore: cast_nullable_to_non_nullable
as int,missedNotes: null == missedNotes ? _self.missedNotes : missedNotes // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,passed: null == passed ? _self.passed : passed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$AttemptRecord implements DiagnosticableTreeMixin {

 String get exercise; int? get startMeasure; int? get endMeasure; HandSelection get hand; PracticeMode get mode; int get tempo; int? get targetTempo; double get speed; AttemptResult get result; DateTime get date; bool get isAssisted; List<int> get missedMeasureIndices; List<int> get wrongPitchMeasureIndices;
/// Create a copy of AttemptRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttemptRecordCopyWith<AttemptRecord> get copyWith => _$AttemptRecordCopyWithImpl<AttemptRecord>(this as AttemptRecord, _$identity);

  /// Serializes this AttemptRecord to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AttemptRecord'))
    ..add(DiagnosticsProperty('exercise', exercise))..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure))..add(DiagnosticsProperty('hand', hand))..add(DiagnosticsProperty('mode', mode))..add(DiagnosticsProperty('tempo', tempo))..add(DiagnosticsProperty('targetTempo', targetTempo))..add(DiagnosticsProperty('speed', speed))..add(DiagnosticsProperty('result', result))..add(DiagnosticsProperty('date', date))..add(DiagnosticsProperty('isAssisted', isAssisted))..add(DiagnosticsProperty('missedMeasureIndices', missedMeasureIndices))..add(DiagnosticsProperty('wrongPitchMeasureIndices', wrongPitchMeasureIndices));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttemptRecord&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure)&&(identical(other.hand, hand) || other.hand == hand)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.tempo, tempo) || other.tempo == tempo)&&(identical(other.targetTempo, targetTempo) || other.targetTempo == targetTempo)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.result, result) || other.result == result)&&(identical(other.date, date) || other.date == date)&&(identical(other.isAssisted, isAssisted) || other.isAssisted == isAssisted)&&const DeepCollectionEquality().equals(other.missedMeasureIndices, missedMeasureIndices)&&const DeepCollectionEquality().equals(other.wrongPitchMeasureIndices, wrongPitchMeasureIndices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,exercise,startMeasure,endMeasure,hand,mode,tempo,targetTempo,speed,result,date,isAssisted,const DeepCollectionEquality().hash(missedMeasureIndices),const DeepCollectionEquality().hash(wrongPitchMeasureIndices));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AttemptRecord(exercise: $exercise, startMeasure: $startMeasure, endMeasure: $endMeasure, hand: $hand, mode: $mode, tempo: $tempo, targetTempo: $targetTempo, speed: $speed, result: $result, date: $date, isAssisted: $isAssisted, missedMeasureIndices: $missedMeasureIndices, wrongPitchMeasureIndices: $wrongPitchMeasureIndices)';
}


}

/// @nodoc
abstract mixin class $AttemptRecordCopyWith<$Res>  {
  factory $AttemptRecordCopyWith(AttemptRecord value, $Res Function(AttemptRecord) _then) = _$AttemptRecordCopyWithImpl;
@useResult
$Res call({
 String exercise, int? startMeasure, int? endMeasure, HandSelection hand, PracticeMode mode, int tempo, int? targetTempo, double speed, AttemptResult result, DateTime date, bool isAssisted, List<int> missedMeasureIndices, List<int> wrongPitchMeasureIndices
});


$AttemptResultCopyWith<$Res> get result;

}
/// @nodoc
class _$AttemptRecordCopyWithImpl<$Res>
    implements $AttemptRecordCopyWith<$Res> {
  _$AttemptRecordCopyWithImpl(this._self, this._then);

  final AttemptRecord _self;
  final $Res Function(AttemptRecord) _then;

/// Create a copy of AttemptRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? exercise = null,Object? startMeasure = freezed,Object? endMeasure = freezed,Object? hand = null,Object? mode = null,Object? tempo = null,Object? targetTempo = freezed,Object? speed = null,Object? result = null,Object? date = null,Object? isAssisted = null,Object? missedMeasureIndices = null,Object? wrongPitchMeasureIndices = null,}) {
  return _then(_self.copyWith(
exercise: null == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as String,startMeasure: freezed == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int?,endMeasure: freezed == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int?,hand: null == hand ? _self.hand : hand // ignore: cast_nullable_to_non_nullable
as HandSelection,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PracticeMode,tempo: null == tempo ? _self.tempo : tempo // ignore: cast_nullable_to_non_nullable
as int,targetTempo: freezed == targetTempo ? _self.targetTempo : targetTempo // ignore: cast_nullable_to_non_nullable
as int?,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AttemptResult,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,isAssisted: null == isAssisted ? _self.isAssisted : isAssisted // ignore: cast_nullable_to_non_nullable
as bool,missedMeasureIndices: null == missedMeasureIndices ? _self.missedMeasureIndices : missedMeasureIndices // ignore: cast_nullable_to_non_nullable
as List<int>,wrongPitchMeasureIndices: null == wrongPitchMeasureIndices ? _self.wrongPitchMeasureIndices : wrongPitchMeasureIndices // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}
/// Create a copy of AttemptRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AttemptResultCopyWith<$Res> get result {
  
  return $AttemptResultCopyWith<$Res>(_self.result, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}


/// Adds pattern-matching-related methods to [AttemptRecord].
extension AttemptRecordPatterns on AttemptRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttemptRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttemptRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttemptRecord value)  $default,){
final _that = this;
switch (_that) {
case _AttemptRecord():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttemptRecord value)?  $default,){
final _that = this;
switch (_that) {
case _AttemptRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String exercise,  int? startMeasure,  int? endMeasure,  HandSelection hand,  PracticeMode mode,  int tempo,  int? targetTempo,  double speed,  AttemptResult result,  DateTime date,  bool isAssisted,  List<int> missedMeasureIndices,  List<int> wrongPitchMeasureIndices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttemptRecord() when $default != null:
return $default(_that.exercise,_that.startMeasure,_that.endMeasure,_that.hand,_that.mode,_that.tempo,_that.targetTempo,_that.speed,_that.result,_that.date,_that.isAssisted,_that.missedMeasureIndices,_that.wrongPitchMeasureIndices);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String exercise,  int? startMeasure,  int? endMeasure,  HandSelection hand,  PracticeMode mode,  int tempo,  int? targetTempo,  double speed,  AttemptResult result,  DateTime date,  bool isAssisted,  List<int> missedMeasureIndices,  List<int> wrongPitchMeasureIndices)  $default,) {final _that = this;
switch (_that) {
case _AttemptRecord():
return $default(_that.exercise,_that.startMeasure,_that.endMeasure,_that.hand,_that.mode,_that.tempo,_that.targetTempo,_that.speed,_that.result,_that.date,_that.isAssisted,_that.missedMeasureIndices,_that.wrongPitchMeasureIndices);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String exercise,  int? startMeasure,  int? endMeasure,  HandSelection hand,  PracticeMode mode,  int tempo,  int? targetTempo,  double speed,  AttemptResult result,  DateTime date,  bool isAssisted,  List<int> missedMeasureIndices,  List<int> wrongPitchMeasureIndices)?  $default,) {final _that = this;
switch (_that) {
case _AttemptRecord() when $default != null:
return $default(_that.exercise,_that.startMeasure,_that.endMeasure,_that.hand,_that.mode,_that.tempo,_that.targetTempo,_that.speed,_that.result,_that.date,_that.isAssisted,_that.missedMeasureIndices,_that.wrongPitchMeasureIndices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttemptRecord extends AttemptRecord with DiagnosticableTreeMixin {
  const _AttemptRecord({required this.exercise, this.startMeasure, this.endMeasure, this.hand = HandSelection.both, this.mode = PracticeMode.timed, required this.tempo, this.targetTempo, this.speed = 1.0, required this.result, required this.date, this.isAssisted = false, final  List<int> missedMeasureIndices = const [], final  List<int> wrongPitchMeasureIndices = const []}): _missedMeasureIndices = missedMeasureIndices,_wrongPitchMeasureIndices = wrongPitchMeasureIndices,super._();
  factory _AttemptRecord.fromJson(Map<String, dynamic> json) => _$AttemptRecordFromJson(json);

@override final  String exercise;
@override final  int? startMeasure;
@override final  int? endMeasure;
@override@JsonKey() final  HandSelection hand;
@override@JsonKey() final  PracticeMode mode;
@override final  int tempo;
@override final  int? targetTempo;
@override@JsonKey() final  double speed;
@override final  AttemptResult result;
@override final  DateTime date;
@override@JsonKey() final  bool isAssisted;
 final  List<int> _missedMeasureIndices;
@override@JsonKey() List<int> get missedMeasureIndices {
  if (_missedMeasureIndices is EqualUnmodifiableListView) return _missedMeasureIndices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missedMeasureIndices);
}

 final  List<int> _wrongPitchMeasureIndices;
@override@JsonKey() List<int> get wrongPitchMeasureIndices {
  if (_wrongPitchMeasureIndices is EqualUnmodifiableListView) return _wrongPitchMeasureIndices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wrongPitchMeasureIndices);
}


/// Create a copy of AttemptRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttemptRecordCopyWith<_AttemptRecord> get copyWith => __$AttemptRecordCopyWithImpl<_AttemptRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttemptRecordToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'AttemptRecord'))
    ..add(DiagnosticsProperty('exercise', exercise))..add(DiagnosticsProperty('startMeasure', startMeasure))..add(DiagnosticsProperty('endMeasure', endMeasure))..add(DiagnosticsProperty('hand', hand))..add(DiagnosticsProperty('mode', mode))..add(DiagnosticsProperty('tempo', tempo))..add(DiagnosticsProperty('targetTempo', targetTempo))..add(DiagnosticsProperty('speed', speed))..add(DiagnosticsProperty('result', result))..add(DiagnosticsProperty('date', date))..add(DiagnosticsProperty('isAssisted', isAssisted))..add(DiagnosticsProperty('missedMeasureIndices', missedMeasureIndices))..add(DiagnosticsProperty('wrongPitchMeasureIndices', wrongPitchMeasureIndices));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttemptRecord&&(identical(other.exercise, exercise) || other.exercise == exercise)&&(identical(other.startMeasure, startMeasure) || other.startMeasure == startMeasure)&&(identical(other.endMeasure, endMeasure) || other.endMeasure == endMeasure)&&(identical(other.hand, hand) || other.hand == hand)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.tempo, tempo) || other.tempo == tempo)&&(identical(other.targetTempo, targetTempo) || other.targetTempo == targetTempo)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.result, result) || other.result == result)&&(identical(other.date, date) || other.date == date)&&(identical(other.isAssisted, isAssisted) || other.isAssisted == isAssisted)&&const DeepCollectionEquality().equals(other._missedMeasureIndices, _missedMeasureIndices)&&const DeepCollectionEquality().equals(other._wrongPitchMeasureIndices, _wrongPitchMeasureIndices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,exercise,startMeasure,endMeasure,hand,mode,tempo,targetTempo,speed,result,date,isAssisted,const DeepCollectionEquality().hash(_missedMeasureIndices),const DeepCollectionEquality().hash(_wrongPitchMeasureIndices));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'AttemptRecord(exercise: $exercise, startMeasure: $startMeasure, endMeasure: $endMeasure, hand: $hand, mode: $mode, tempo: $tempo, targetTempo: $targetTempo, speed: $speed, result: $result, date: $date, isAssisted: $isAssisted, missedMeasureIndices: $missedMeasureIndices, wrongPitchMeasureIndices: $wrongPitchMeasureIndices)';
}


}

/// @nodoc
abstract mixin class _$AttemptRecordCopyWith<$Res> implements $AttemptRecordCopyWith<$Res> {
  factory _$AttemptRecordCopyWith(_AttemptRecord value, $Res Function(_AttemptRecord) _then) = __$AttemptRecordCopyWithImpl;
@override @useResult
$Res call({
 String exercise, int? startMeasure, int? endMeasure, HandSelection hand, PracticeMode mode, int tempo, int? targetTempo, double speed, AttemptResult result, DateTime date, bool isAssisted, List<int> missedMeasureIndices, List<int> wrongPitchMeasureIndices
});


@override $AttemptResultCopyWith<$Res> get result;

}
/// @nodoc
class __$AttemptRecordCopyWithImpl<$Res>
    implements _$AttemptRecordCopyWith<$Res> {
  __$AttemptRecordCopyWithImpl(this._self, this._then);

  final _AttemptRecord _self;
  final $Res Function(_AttemptRecord) _then;

/// Create a copy of AttemptRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? exercise = null,Object? startMeasure = freezed,Object? endMeasure = freezed,Object? hand = null,Object? mode = null,Object? tempo = null,Object? targetTempo = freezed,Object? speed = null,Object? result = null,Object? date = null,Object? isAssisted = null,Object? missedMeasureIndices = null,Object? wrongPitchMeasureIndices = null,}) {
  return _then(_AttemptRecord(
exercise: null == exercise ? _self.exercise : exercise // ignore: cast_nullable_to_non_nullable
as String,startMeasure: freezed == startMeasure ? _self.startMeasure : startMeasure // ignore: cast_nullable_to_non_nullable
as int?,endMeasure: freezed == endMeasure ? _self.endMeasure : endMeasure // ignore: cast_nullable_to_non_nullable
as int?,hand: null == hand ? _self.hand : hand // ignore: cast_nullable_to_non_nullable
as HandSelection,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PracticeMode,tempo: null == tempo ? _self.tempo : tempo // ignore: cast_nullable_to_non_nullable
as int,targetTempo: freezed == targetTempo ? _self.targetTempo : targetTempo // ignore: cast_nullable_to_non_nullable
as int?,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as AttemptResult,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,isAssisted: null == isAssisted ? _self.isAssisted : isAssisted // ignore: cast_nullable_to_non_nullable
as bool,missedMeasureIndices: null == missedMeasureIndices ? _self._missedMeasureIndices : missedMeasureIndices // ignore: cast_nullable_to_non_nullable
as List<int>,wrongPitchMeasureIndices: null == wrongPitchMeasureIndices ? _self._wrongPitchMeasureIndices : wrongPitchMeasureIndices // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

/// Create a copy of AttemptRecord
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AttemptResultCopyWith<$Res> get result {
  
  return $AttemptResultCopyWith<$Res>(_self.result, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}


/// @nodoc
mixin _$StageProgress implements DiagnosticableTreeMixin {

 String get stageId; double get bestAccuracy; int get bestScore; int get attempts; bool get completed; bool get unlocked; DateTime? get completedAt; DateTime? get lastAttemptAt; bool get targetTempoReady; DateTime? get targetTempoReadyAt; double get bestTargetTempoAccuracy; int get bestTargetTempoScore; int get assistedCompletions; int get timedCompletions; List<AttemptRecord> get history;
/// Create a copy of StageProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageProgressCopyWith<StageProgress> get copyWith => _$StageProgressCopyWithImpl<StageProgress>(this as StageProgress, _$identity);

  /// Serializes this StageProgress to a JSON map.
  Map<String, dynamic> toJson();

@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageProgress'))
    ..add(DiagnosticsProperty('stageId', stageId))..add(DiagnosticsProperty('bestAccuracy', bestAccuracy))..add(DiagnosticsProperty('bestScore', bestScore))..add(DiagnosticsProperty('attempts', attempts))..add(DiagnosticsProperty('completed', completed))..add(DiagnosticsProperty('unlocked', unlocked))..add(DiagnosticsProperty('completedAt', completedAt))..add(DiagnosticsProperty('lastAttemptAt', lastAttemptAt))..add(DiagnosticsProperty('targetTempoReady', targetTempoReady))..add(DiagnosticsProperty('targetTempoReadyAt', targetTempoReadyAt))..add(DiagnosticsProperty('bestTargetTempoAccuracy', bestTargetTempoAccuracy))..add(DiagnosticsProperty('bestTargetTempoScore', bestTargetTempoScore))..add(DiagnosticsProperty('assistedCompletions', assistedCompletions))..add(DiagnosticsProperty('timedCompletions', timedCompletions))..add(DiagnosticsProperty('history', history));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageProgress&&(identical(other.stageId, stageId) || other.stageId == stageId)&&(identical(other.bestAccuracy, bestAccuracy) || other.bestAccuracy == bestAccuracy)&&(identical(other.bestScore, bestScore) || other.bestScore == bestScore)&&(identical(other.attempts, attempts) || other.attempts == attempts)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.unlocked, unlocked) || other.unlocked == unlocked)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.lastAttemptAt, lastAttemptAt) || other.lastAttemptAt == lastAttemptAt)&&(identical(other.targetTempoReady, targetTempoReady) || other.targetTempoReady == targetTempoReady)&&(identical(other.targetTempoReadyAt, targetTempoReadyAt) || other.targetTempoReadyAt == targetTempoReadyAt)&&(identical(other.bestTargetTempoAccuracy, bestTargetTempoAccuracy) || other.bestTargetTempoAccuracy == bestTargetTempoAccuracy)&&(identical(other.bestTargetTempoScore, bestTargetTempoScore) || other.bestTargetTempoScore == bestTargetTempoScore)&&(identical(other.assistedCompletions, assistedCompletions) || other.assistedCompletions == assistedCompletions)&&(identical(other.timedCompletions, timedCompletions) || other.timedCompletions == timedCompletions)&&const DeepCollectionEquality().equals(other.history, history));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stageId,bestAccuracy,bestScore,attempts,completed,unlocked,completedAt,lastAttemptAt,targetTempoReady,targetTempoReadyAt,bestTargetTempoAccuracy,bestTargetTempoScore,assistedCompletions,timedCompletions,const DeepCollectionEquality().hash(history));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageProgress(stageId: $stageId, bestAccuracy: $bestAccuracy, bestScore: $bestScore, attempts: $attempts, completed: $completed, unlocked: $unlocked, completedAt: $completedAt, lastAttemptAt: $lastAttemptAt, targetTempoReady: $targetTempoReady, targetTempoReadyAt: $targetTempoReadyAt, bestTargetTempoAccuracy: $bestTargetTempoAccuracy, bestTargetTempoScore: $bestTargetTempoScore, assistedCompletions: $assistedCompletions, timedCompletions: $timedCompletions, history: $history)';
}


}

/// @nodoc
abstract mixin class $StageProgressCopyWith<$Res>  {
  factory $StageProgressCopyWith(StageProgress value, $Res Function(StageProgress) _then) = _$StageProgressCopyWithImpl;
@useResult
$Res call({
 String stageId, double bestAccuracy, int bestScore, int attempts, bool completed, bool unlocked, DateTime? completedAt, DateTime? lastAttemptAt, bool targetTempoReady, DateTime? targetTempoReadyAt, double bestTargetTempoAccuracy, int bestTargetTempoScore, int assistedCompletions, int timedCompletions, List<AttemptRecord> history
});




}
/// @nodoc
class _$StageProgressCopyWithImpl<$Res>
    implements $StageProgressCopyWith<$Res> {
  _$StageProgressCopyWithImpl(this._self, this._then);

  final StageProgress _self;
  final $Res Function(StageProgress) _then;

/// Create a copy of StageProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stageId = null,Object? bestAccuracy = null,Object? bestScore = null,Object? attempts = null,Object? completed = null,Object? unlocked = null,Object? completedAt = freezed,Object? lastAttemptAt = freezed,Object? targetTempoReady = null,Object? targetTempoReadyAt = freezed,Object? bestTargetTempoAccuracy = null,Object? bestTargetTempoScore = null,Object? assistedCompletions = null,Object? timedCompletions = null,Object? history = null,}) {
  return _then(_self.copyWith(
stageId: null == stageId ? _self.stageId : stageId // ignore: cast_nullable_to_non_nullable
as String,bestAccuracy: null == bestAccuracy ? _self.bestAccuracy : bestAccuracy // ignore: cast_nullable_to_non_nullable
as double,bestScore: null == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAttemptAt: freezed == lastAttemptAt ? _self.lastAttemptAt : lastAttemptAt // ignore: cast_nullable_to_non_nullable
as DateTime?,targetTempoReady: null == targetTempoReady ? _self.targetTempoReady : targetTempoReady // ignore: cast_nullable_to_non_nullable
as bool,targetTempoReadyAt: freezed == targetTempoReadyAt ? _self.targetTempoReadyAt : targetTempoReadyAt // ignore: cast_nullable_to_non_nullable
as DateTime?,bestTargetTempoAccuracy: null == bestTargetTempoAccuracy ? _self.bestTargetTempoAccuracy : bestTargetTempoAccuracy // ignore: cast_nullable_to_non_nullable
as double,bestTargetTempoScore: null == bestTargetTempoScore ? _self.bestTargetTempoScore : bestTargetTempoScore // ignore: cast_nullable_to_non_nullable
as int,assistedCompletions: null == assistedCompletions ? _self.assistedCompletions : assistedCompletions // ignore: cast_nullable_to_non_nullable
as int,timedCompletions: null == timedCompletions ? _self.timedCompletions : timedCompletions // ignore: cast_nullable_to_non_nullable
as int,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<AttemptRecord>,
  ));
}

}


/// Adds pattern-matching-related methods to [StageProgress].
extension StageProgressPatterns on StageProgress {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageProgress() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageProgress value)  $default,){
final _that = this;
switch (_that) {
case _StageProgress():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageProgress value)?  $default,){
final _that = this;
switch (_that) {
case _StageProgress() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stageId,  double bestAccuracy,  int bestScore,  int attempts,  bool completed,  bool unlocked,  DateTime? completedAt,  DateTime? lastAttemptAt,  bool targetTempoReady,  DateTime? targetTempoReadyAt,  double bestTargetTempoAccuracy,  int bestTargetTempoScore,  int assistedCompletions,  int timedCompletions,  List<AttemptRecord> history)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageProgress() when $default != null:
return $default(_that.stageId,_that.bestAccuracy,_that.bestScore,_that.attempts,_that.completed,_that.unlocked,_that.completedAt,_that.lastAttemptAt,_that.targetTempoReady,_that.targetTempoReadyAt,_that.bestTargetTempoAccuracy,_that.bestTargetTempoScore,_that.assistedCompletions,_that.timedCompletions,_that.history);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stageId,  double bestAccuracy,  int bestScore,  int attempts,  bool completed,  bool unlocked,  DateTime? completedAt,  DateTime? lastAttemptAt,  bool targetTempoReady,  DateTime? targetTempoReadyAt,  double bestTargetTempoAccuracy,  int bestTargetTempoScore,  int assistedCompletions,  int timedCompletions,  List<AttemptRecord> history)  $default,) {final _that = this;
switch (_that) {
case _StageProgress():
return $default(_that.stageId,_that.bestAccuracy,_that.bestScore,_that.attempts,_that.completed,_that.unlocked,_that.completedAt,_that.lastAttemptAt,_that.targetTempoReady,_that.targetTempoReadyAt,_that.bestTargetTempoAccuracy,_that.bestTargetTempoScore,_that.assistedCompletions,_that.timedCompletions,_that.history);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stageId,  double bestAccuracy,  int bestScore,  int attempts,  bool completed,  bool unlocked,  DateTime? completedAt,  DateTime? lastAttemptAt,  bool targetTempoReady,  DateTime? targetTempoReadyAt,  double bestTargetTempoAccuracy,  int bestTargetTempoScore,  int assistedCompletions,  int timedCompletions,  List<AttemptRecord> history)?  $default,) {final _that = this;
switch (_that) {
case _StageProgress() when $default != null:
return $default(_that.stageId,_that.bestAccuracy,_that.bestScore,_that.attempts,_that.completed,_that.unlocked,_that.completedAt,_that.lastAttemptAt,_that.targetTempoReady,_that.targetTempoReadyAt,_that.bestTargetTempoAccuracy,_that.bestTargetTempoScore,_that.assistedCompletions,_that.timedCompletions,_that.history);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageProgress with DiagnosticableTreeMixin implements StageProgress {
  const _StageProgress({required this.stageId, this.bestAccuracy = 0, this.bestScore = 0, this.attempts = 0, this.completed = false, this.unlocked = false, this.completedAt, this.lastAttemptAt, this.targetTempoReady = false, this.targetTempoReadyAt, this.bestTargetTempoAccuracy = 0, this.bestTargetTempoScore = 0, this.assistedCompletions = 0, this.timedCompletions = 0, final  List<AttemptRecord> history = const []}): _history = history;
  factory _StageProgress.fromJson(Map<String, dynamic> json) => _$StageProgressFromJson(json);

@override final  String stageId;
@override@JsonKey() final  double bestAccuracy;
@override@JsonKey() final  int bestScore;
@override@JsonKey() final  int attempts;
@override@JsonKey() final  bool completed;
@override@JsonKey() final  bool unlocked;
@override final  DateTime? completedAt;
@override final  DateTime? lastAttemptAt;
@override@JsonKey() final  bool targetTempoReady;
@override final  DateTime? targetTempoReadyAt;
@override@JsonKey() final  double bestTargetTempoAccuracy;
@override@JsonKey() final  int bestTargetTempoScore;
@override@JsonKey() final  int assistedCompletions;
@override@JsonKey() final  int timedCompletions;
 final  List<AttemptRecord> _history;
@override@JsonKey() List<AttemptRecord> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}


/// Create a copy of StageProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageProgressCopyWith<_StageProgress> get copyWith => __$StageProgressCopyWithImpl<_StageProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageProgressToJson(this, );
}
@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  properties
    ..add(DiagnosticsProperty('type', 'StageProgress'))
    ..add(DiagnosticsProperty('stageId', stageId))..add(DiagnosticsProperty('bestAccuracy', bestAccuracy))..add(DiagnosticsProperty('bestScore', bestScore))..add(DiagnosticsProperty('attempts', attempts))..add(DiagnosticsProperty('completed', completed))..add(DiagnosticsProperty('unlocked', unlocked))..add(DiagnosticsProperty('completedAt', completedAt))..add(DiagnosticsProperty('lastAttemptAt', lastAttemptAt))..add(DiagnosticsProperty('targetTempoReady', targetTempoReady))..add(DiagnosticsProperty('targetTempoReadyAt', targetTempoReadyAt))..add(DiagnosticsProperty('bestTargetTempoAccuracy', bestTargetTempoAccuracy))..add(DiagnosticsProperty('bestTargetTempoScore', bestTargetTempoScore))..add(DiagnosticsProperty('assistedCompletions', assistedCompletions))..add(DiagnosticsProperty('timedCompletions', timedCompletions))..add(DiagnosticsProperty('history', history));
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageProgress&&(identical(other.stageId, stageId) || other.stageId == stageId)&&(identical(other.bestAccuracy, bestAccuracy) || other.bestAccuracy == bestAccuracy)&&(identical(other.bestScore, bestScore) || other.bestScore == bestScore)&&(identical(other.attempts, attempts) || other.attempts == attempts)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.unlocked, unlocked) || other.unlocked == unlocked)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.lastAttemptAt, lastAttemptAt) || other.lastAttemptAt == lastAttemptAt)&&(identical(other.targetTempoReady, targetTempoReady) || other.targetTempoReady == targetTempoReady)&&(identical(other.targetTempoReadyAt, targetTempoReadyAt) || other.targetTempoReadyAt == targetTempoReadyAt)&&(identical(other.bestTargetTempoAccuracy, bestTargetTempoAccuracy) || other.bestTargetTempoAccuracy == bestTargetTempoAccuracy)&&(identical(other.bestTargetTempoScore, bestTargetTempoScore) || other.bestTargetTempoScore == bestTargetTempoScore)&&(identical(other.assistedCompletions, assistedCompletions) || other.assistedCompletions == assistedCompletions)&&(identical(other.timedCompletions, timedCompletions) || other.timedCompletions == timedCompletions)&&const DeepCollectionEquality().equals(other._history, _history));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,stageId,bestAccuracy,bestScore,attempts,completed,unlocked,completedAt,lastAttemptAt,targetTempoReady,targetTempoReadyAt,bestTargetTempoAccuracy,bestTargetTempoScore,assistedCompletions,timedCompletions,const DeepCollectionEquality().hash(_history));

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  return 'StageProgress(stageId: $stageId, bestAccuracy: $bestAccuracy, bestScore: $bestScore, attempts: $attempts, completed: $completed, unlocked: $unlocked, completedAt: $completedAt, lastAttemptAt: $lastAttemptAt, targetTempoReady: $targetTempoReady, targetTempoReadyAt: $targetTempoReadyAt, bestTargetTempoAccuracy: $bestTargetTempoAccuracy, bestTargetTempoScore: $bestTargetTempoScore, assistedCompletions: $assistedCompletions, timedCompletions: $timedCompletions, history: $history)';
}


}

/// @nodoc
abstract mixin class _$StageProgressCopyWith<$Res> implements $StageProgressCopyWith<$Res> {
  factory _$StageProgressCopyWith(_StageProgress value, $Res Function(_StageProgress) _then) = __$StageProgressCopyWithImpl;
@override @useResult
$Res call({
 String stageId, double bestAccuracy, int bestScore, int attempts, bool completed, bool unlocked, DateTime? completedAt, DateTime? lastAttemptAt, bool targetTempoReady, DateTime? targetTempoReadyAt, double bestTargetTempoAccuracy, int bestTargetTempoScore, int assistedCompletions, int timedCompletions, List<AttemptRecord> history
});




}
/// @nodoc
class __$StageProgressCopyWithImpl<$Res>
    implements _$StageProgressCopyWith<$Res> {
  __$StageProgressCopyWithImpl(this._self, this._then);

  final _StageProgress _self;
  final $Res Function(_StageProgress) _then;

/// Create a copy of StageProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stageId = null,Object? bestAccuracy = null,Object? bestScore = null,Object? attempts = null,Object? completed = null,Object? unlocked = null,Object? completedAt = freezed,Object? lastAttemptAt = freezed,Object? targetTempoReady = null,Object? targetTempoReadyAt = freezed,Object? bestTargetTempoAccuracy = null,Object? bestTargetTempoScore = null,Object? assistedCompletions = null,Object? timedCompletions = null,Object? history = null,}) {
  return _then(_StageProgress(
stageId: null == stageId ? _self.stageId : stageId // ignore: cast_nullable_to_non_nullable
as String,bestAccuracy: null == bestAccuracy ? _self.bestAccuracy : bestAccuracy // ignore: cast_nullable_to_non_nullable
as double,bestScore: null == bestScore ? _self.bestScore : bestScore // ignore: cast_nullable_to_non_nullable
as int,attempts: null == attempts ? _self.attempts : attempts // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as bool,unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAttemptAt: freezed == lastAttemptAt ? _self.lastAttemptAt : lastAttemptAt // ignore: cast_nullable_to_non_nullable
as DateTime?,targetTempoReady: null == targetTempoReady ? _self.targetTempoReady : targetTempoReady // ignore: cast_nullable_to_non_nullable
as bool,targetTempoReadyAt: freezed == targetTempoReadyAt ? _self.targetTempoReadyAt : targetTempoReadyAt // ignore: cast_nullable_to_non_nullable
as DateTime?,bestTargetTempoAccuracy: null == bestTargetTempoAccuracy ? _self.bestTargetTempoAccuracy : bestTargetTempoAccuracy // ignore: cast_nullable_to_non_nullable
as double,bestTargetTempoScore: null == bestTargetTempoScore ? _self.bestTargetTempoScore : bestTargetTempoScore // ignore: cast_nullable_to_non_nullable
as int,assistedCompletions: null == assistedCompletions ? _self.assistedCompletions : assistedCompletions // ignore: cast_nullable_to_non_nullable
as int,timedCompletions: null == timedCompletions ? _self.timedCompletions : timedCompletions // ignore: cast_nullable_to_non_nullable
as int,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<AttemptRecord>,
  ));
}


}

// dart format on
