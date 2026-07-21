// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) {
return _UserSettings.fromJson(json);
}

/// @nodoc
mixin _$UserSettings {

 int get focusMinutes => throw _privateConstructorUsedError; int get breakMinutes => throw _privateConstructorUsedError;// Breathing & audio settings
 bool get audioEnabled => throw _privateConstructorUsedError; bool get visualCuesEnabled => throw _privateConstructorUsedError; double get audioVolume => throw _privateConstructorUsedError; int get windDownSeconds => throw _privateConstructorUsedError; int get rampUpSeconds => throw _privateConstructorUsedError; String? get preferredBreathingPattern => throw _privateConstructorUsedError;// Personal-use patterns (e.g. WHM) — hidden by default.
 bool get enablePersonalPatterns => throw _privateConstructorUsedError;// TTS engine selection (debug builds only).
 String get ttsProvider => throw _privateConstructorUsedError;// Break mode: 'structured' (wind-down → breathing → ramp-up) or 'free'.
 String get breakMode => throw _privateConstructorUsedError;// Target duration for structured breathing (the breathing IS the break).
// Cycles are calculated: ceil(targetSeconds / cycleDurationSeconds).
// The breathing always completes its last full cycle.
 int get structuredBreakMinutes => throw _privateConstructorUsedError;// Voice commentary spoken during wind-down and ramp-up windows.
// Tone: 'coach' (default) | 'calm' | 'clinical'.
// See docs/specs/wind-down-ramp-up-voice-commentary.md.
 bool get breakCommentaryEnabled => throw _privateConstructorUsedError; String get breakCommentaryTone => throw _privateConstructorUsedError;// Sync fields — nullable so existing code using const UserSettings() works.
 String? get id => throw _privateConstructorUsedError; DateTime? get updatedAt => throw _privateConstructorUsedError; String? get deviceId => throw _privateConstructorUsedError; DateTime? get serverUpdatedAt => throw _privateConstructorUsedError;






/// Serializes this UserSettings to a JSON map.
Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$UserSettingsCopyWith<UserSettings> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $UserSettingsCopyWith<$Res>  {
  factory $UserSettingsCopyWith(UserSettings value, $Res Function(UserSettings) then) = _$UserSettingsCopyWithImpl<$Res, UserSettings>;
@useResult
$Res call({
 int focusMinutes, int breakMinutes, bool audioEnabled, bool visualCuesEnabled, double audioVolume, int windDownSeconds, int rampUpSeconds, String? preferredBreathingPattern, bool enablePersonalPatterns, String ttsProvider, String breakMode, int structuredBreakMinutes, bool breakCommentaryEnabled, String breakCommentaryTone, String? id, DateTime? updatedAt, String? deviceId, DateTime? serverUpdatedAt
});



}

/// @nodoc
class _$UserSettingsCopyWithImpl<$Res,$Val extends UserSettings> implements $UserSettingsCopyWith<$Res> {
  _$UserSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? focusMinutes = null,Object? breakMinutes = null,Object? audioEnabled = null,Object? visualCuesEnabled = null,Object? audioVolume = null,Object? windDownSeconds = null,Object? rampUpSeconds = null,Object? preferredBreathingPattern = freezed,Object? enablePersonalPatterns = null,Object? ttsProvider = null,Object? breakMode = null,Object? structuredBreakMinutes = null,Object? breakCommentaryEnabled = null,Object? breakCommentaryTone = null,Object? id = freezed,Object? updatedAt = freezed,Object? deviceId = freezed,Object? serverUpdatedAt = freezed,}) {
  return _then(_value.copyWith(
focusMinutes: null == focusMinutes ? _value.focusMinutes : focusMinutes // ignore: cast_nullable_to_non_nullable
as int,breakMinutes: null == breakMinutes ? _value.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int,audioEnabled: null == audioEnabled ? _value.audioEnabled : audioEnabled // ignore: cast_nullable_to_non_nullable
as bool,visualCuesEnabled: null == visualCuesEnabled ? _value.visualCuesEnabled : visualCuesEnabled // ignore: cast_nullable_to_non_nullable
as bool,audioVolume: null == audioVolume ? _value.audioVolume : audioVolume // ignore: cast_nullable_to_non_nullable
as double,windDownSeconds: null == windDownSeconds ? _value.windDownSeconds : windDownSeconds // ignore: cast_nullable_to_non_nullable
as int,rampUpSeconds: null == rampUpSeconds ? _value.rampUpSeconds : rampUpSeconds // ignore: cast_nullable_to_non_nullable
as int,preferredBreathingPattern: freezed == preferredBreathingPattern ? _value.preferredBreathingPattern : preferredBreathingPattern // ignore: cast_nullable_to_non_nullable
as String?,enablePersonalPatterns: null == enablePersonalPatterns ? _value.enablePersonalPatterns : enablePersonalPatterns // ignore: cast_nullable_to_non_nullable
as bool,ttsProvider: null == ttsProvider ? _value.ttsProvider : ttsProvider // ignore: cast_nullable_to_non_nullable
as String,breakMode: null == breakMode ? _value.breakMode : breakMode // ignore: cast_nullable_to_non_nullable
as String,structuredBreakMinutes: null == structuredBreakMinutes ? _value.structuredBreakMinutes : structuredBreakMinutes // ignore: cast_nullable_to_non_nullable
as int,breakCommentaryEnabled: null == breakCommentaryEnabled ? _value.breakCommentaryEnabled : breakCommentaryEnabled // ignore: cast_nullable_to_non_nullable
as bool,breakCommentaryTone: null == breakCommentaryTone ? _value.breakCommentaryTone : breakCommentaryTone // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _value.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deviceId: freezed == deviceId ? _value.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,serverUpdatedAt: freezed == serverUpdatedAt ? _value.serverUpdatedAt : serverUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  )as $Val);
}

}


/// @nodoc
abstract class _$$UserSettingsImplCopyWith<$Res> implements $UserSettingsCopyWith<$Res> {
  factory _$$UserSettingsImplCopyWith(_$UserSettingsImpl value, $Res Function(_$UserSettingsImpl) then) = __$$UserSettingsImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 int focusMinutes, int breakMinutes, bool audioEnabled, bool visualCuesEnabled, double audioVolume, int windDownSeconds, int rampUpSeconds, String? preferredBreathingPattern, bool enablePersonalPatterns, String ttsProvider, String breakMode, int structuredBreakMinutes, bool breakCommentaryEnabled, String breakCommentaryTone, String? id, DateTime? updatedAt, String? deviceId, DateTime? serverUpdatedAt
});



}

/// @nodoc
class __$$UserSettingsImplCopyWithImpl<$Res> extends _$UserSettingsCopyWithImpl<$Res, _$UserSettingsImpl> implements _$$UserSettingsImplCopyWith<$Res> {
  __$$UserSettingsImplCopyWithImpl(_$UserSettingsImpl _value, $Res Function(_$UserSettingsImpl) _then)
      : super(_value, _then);


/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? focusMinutes = null,Object? breakMinutes = null,Object? audioEnabled = null,Object? visualCuesEnabled = null,Object? audioVolume = null,Object? windDownSeconds = null,Object? rampUpSeconds = null,Object? preferredBreathingPattern = freezed,Object? enablePersonalPatterns = null,Object? ttsProvider = null,Object? breakMode = null,Object? structuredBreakMinutes = null,Object? breakCommentaryEnabled = null,Object? breakCommentaryTone = null,Object? id = freezed,Object? updatedAt = freezed,Object? deviceId = freezed,Object? serverUpdatedAt = freezed,}) {
  return _then(_$UserSettingsImpl(
focusMinutes: null == focusMinutes ? _value.focusMinutes : focusMinutes // ignore: cast_nullable_to_non_nullable
as int,breakMinutes: null == breakMinutes ? _value.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int,audioEnabled: null == audioEnabled ? _value.audioEnabled : audioEnabled // ignore: cast_nullable_to_non_nullable
as bool,visualCuesEnabled: null == visualCuesEnabled ? _value.visualCuesEnabled : visualCuesEnabled // ignore: cast_nullable_to_non_nullable
as bool,audioVolume: null == audioVolume ? _value.audioVolume : audioVolume // ignore: cast_nullable_to_non_nullable
as double,windDownSeconds: null == windDownSeconds ? _value.windDownSeconds : windDownSeconds // ignore: cast_nullable_to_non_nullable
as int,rampUpSeconds: null == rampUpSeconds ? _value.rampUpSeconds : rampUpSeconds // ignore: cast_nullable_to_non_nullable
as int,preferredBreathingPattern: freezed == preferredBreathingPattern ? _value.preferredBreathingPattern : preferredBreathingPattern // ignore: cast_nullable_to_non_nullable
as String?,enablePersonalPatterns: null == enablePersonalPatterns ? _value.enablePersonalPatterns : enablePersonalPatterns // ignore: cast_nullable_to_non_nullable
as bool,ttsProvider: null == ttsProvider ? _value.ttsProvider : ttsProvider // ignore: cast_nullable_to_non_nullable
as String,breakMode: null == breakMode ? _value.breakMode : breakMode // ignore: cast_nullable_to_non_nullable
as String,structuredBreakMinutes: null == structuredBreakMinutes ? _value.structuredBreakMinutes : structuredBreakMinutes // ignore: cast_nullable_to_non_nullable
as int,breakCommentaryEnabled: null == breakCommentaryEnabled ? _value.breakCommentaryEnabled : breakCommentaryEnabled // ignore: cast_nullable_to_non_nullable
as bool,breakCommentaryTone: null == breakCommentaryTone ? _value.breakCommentaryTone : breakCommentaryTone // ignore: cast_nullable_to_non_nullable
as String,id: freezed == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _value.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deviceId: freezed == deviceId ? _value.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,serverUpdatedAt: freezed == serverUpdatedAt ? _value.serverUpdatedAt : serverUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class _$UserSettingsImpl  implements _UserSettings {
  const _$UserSettingsImpl({this.focusMinutes = TimerDefaults.focusDurationMinutes, this.breakMinutes = TimerDefaults.breakDurationMinutes, this.audioEnabled = true, this.visualCuesEnabled = true, this.audioVolume = 0.7, this.windDownSeconds = TimerDefaults.windDownSeconds, this.rampUpSeconds = TimerDefaults.rampUpSeconds, this.preferredBreathingPattern, this.enablePersonalPatterns = false, this.ttsProvider = 'piper', this.breakMode = 'structured', this.structuredBreakMinutes = 20, this.breakCommentaryEnabled = true, this.breakCommentaryTone = 'coach', this.id, this.updatedAt, this.deviceId, this.serverUpdatedAt});

  factory _$UserSettingsImpl.fromJson(Map<String, dynamic> json) => _$$UserSettingsImplFromJson(json);

@override@JsonKey() final  int focusMinutes;
@override@JsonKey() final  int breakMinutes;
// Breathing & audio settings
@override@JsonKey() final  bool audioEnabled;
@override@JsonKey() final  bool visualCuesEnabled;
@override@JsonKey() final  double audioVolume;
@override@JsonKey() final  int windDownSeconds;
@override@JsonKey() final  int rampUpSeconds;
@override final  String? preferredBreathingPattern;
// Personal-use patterns (e.g. WHM) — hidden by default.
@override@JsonKey() final  bool enablePersonalPatterns;
// TTS engine selection (debug builds only).
@override@JsonKey() final  String ttsProvider;
// Break mode: 'structured' (wind-down → breathing → ramp-up) or 'free'.
@override@JsonKey() final  String breakMode;
// Target duration for structured breathing (the breathing IS the break).
// Cycles are calculated: ceil(targetSeconds / cycleDurationSeconds).
// The breathing always completes its last full cycle.
@override@JsonKey() final  int structuredBreakMinutes;
// Voice commentary spoken during wind-down and ramp-up windows.
// Tone: 'coach' (default) | 'calm' | 'clinical'.
// See docs/specs/wind-down-ramp-up-voice-commentary.md.
@override@JsonKey() final  bool breakCommentaryEnabled;
@override@JsonKey() final  String breakCommentaryTone;
// Sync fields — nullable so existing code using const UserSettings() works.
@override final  String? id;
@override final  DateTime? updatedAt;
@override final  String? deviceId;
@override final  DateTime? serverUpdatedAt;

@override
String toString() {
  return 'UserSettings(focusMinutes: $focusMinutes, breakMinutes: $breakMinutes, audioEnabled: $audioEnabled, visualCuesEnabled: $visualCuesEnabled, audioVolume: $audioVolume, windDownSeconds: $windDownSeconds, rampUpSeconds: $rampUpSeconds, preferredBreathingPattern: $preferredBreathingPattern, enablePersonalPatterns: $enablePersonalPatterns, ttsProvider: $ttsProvider, breakMode: $breakMode, structuredBreakMinutes: $structuredBreakMinutes, breakCommentaryEnabled: $breakCommentaryEnabled, breakCommentaryTone: $breakCommentaryTone, id: $id, updatedAt: $updatedAt, deviceId: $deviceId, serverUpdatedAt: $serverUpdatedAt)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$UserSettingsImpl&&(identical(other.focusMinutes, focusMinutes) || other.focusMinutes == focusMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes)&&(identical(other.audioEnabled, audioEnabled) || other.audioEnabled == audioEnabled)&&(identical(other.visualCuesEnabled, visualCuesEnabled) || other.visualCuesEnabled == visualCuesEnabled)&&(identical(other.audioVolume, audioVolume) || other.audioVolume == audioVolume)&&(identical(other.windDownSeconds, windDownSeconds) || other.windDownSeconds == windDownSeconds)&&(identical(other.rampUpSeconds, rampUpSeconds) || other.rampUpSeconds == rampUpSeconds)&&(identical(other.preferredBreathingPattern, preferredBreathingPattern) || other.preferredBreathingPattern == preferredBreathingPattern)&&(identical(other.enablePersonalPatterns, enablePersonalPatterns) || other.enablePersonalPatterns == enablePersonalPatterns)&&(identical(other.ttsProvider, ttsProvider) || other.ttsProvider == ttsProvider)&&(identical(other.breakMode, breakMode) || other.breakMode == breakMode)&&(identical(other.structuredBreakMinutes, structuredBreakMinutes) || other.structuredBreakMinutes == structuredBreakMinutes)&&(identical(other.breakCommentaryEnabled, breakCommentaryEnabled) || other.breakCommentaryEnabled == breakCommentaryEnabled)&&(identical(other.breakCommentaryTone, breakCommentaryTone) || other.breakCommentaryTone == breakCommentaryTone)&&(identical(other.id, id) || other.id == id)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.serverUpdatedAt, serverUpdatedAt) || other.serverUpdatedAt == serverUpdatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,focusMinutes,breakMinutes,audioEnabled,visualCuesEnabled,audioVolume,windDownSeconds,rampUpSeconds,preferredBreathingPattern,enablePersonalPatterns,ttsProvider,breakMode,structuredBreakMinutes,breakCommentaryEnabled,breakCommentaryTone,id,updatedAt,deviceId,serverUpdatedAt);

/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$UserSettingsImplCopyWith<_$UserSettingsImpl> get copyWith => __$$UserSettingsImplCopyWithImpl<_$UserSettingsImpl>(this, _$identity);







@override
Map<String, dynamic> toJson() {
  return _$$UserSettingsImplToJson(this, );
}
}


abstract class _UserSettings implements UserSettings {
  const factory _UserSettings({final  int focusMinutes, final  int breakMinutes, final  bool audioEnabled, final  bool visualCuesEnabled, final  double audioVolume, final  int windDownSeconds, final  int rampUpSeconds, final  String? preferredBreathingPattern, final  bool enablePersonalPatterns, final  String ttsProvider, final  String breakMode, final  int structuredBreakMinutes, final  bool breakCommentaryEnabled, final  String breakCommentaryTone, final  String? id, final  DateTime? updatedAt, final  String? deviceId, final  DateTime? serverUpdatedAt}) = _$UserSettingsImpl;
  

  factory _UserSettings.fromJson(Map<String, dynamic> json) = _$UserSettingsImpl.fromJson;

@override int get focusMinutes;@override int get breakMinutes;// Breathing & audio settings
@override bool get audioEnabled;@override bool get visualCuesEnabled;@override double get audioVolume;@override int get windDownSeconds;@override int get rampUpSeconds;@override String? get preferredBreathingPattern;// Personal-use patterns (e.g. WHM) — hidden by default.
@override bool get enablePersonalPatterns;// TTS engine selection (debug builds only).
@override String get ttsProvider;// Break mode: 'structured' (wind-down → breathing → ramp-up) or 'free'.
@override String get breakMode;// Target duration for structured breathing (the breathing IS the break).
// Cycles are calculated: ceil(targetSeconds / cycleDurationSeconds).
// The breathing always completes its last full cycle.
@override int get structuredBreakMinutes;// Voice commentary spoken during wind-down and ramp-up windows.
// Tone: 'coach' (default) | 'calm' | 'clinical'.
// See docs/specs/wind-down-ramp-up-voice-commentary.md.
@override bool get breakCommentaryEnabled;@override String get breakCommentaryTone;// Sync fields — nullable so existing code using const UserSettings() works.
@override String? get id;@override DateTime? get updatedAt;@override String? get deviceId;@override DateTime? get serverUpdatedAt;
/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$UserSettingsImplCopyWith<_$UserSettingsImpl> get copyWith => throw _privateConstructorUsedError;

}
