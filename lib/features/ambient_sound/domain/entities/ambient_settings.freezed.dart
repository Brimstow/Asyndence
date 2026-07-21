// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ambient_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AmbientSettings _$AmbientSettingsFromJson(Map<String, dynamic> json) {
return _AmbientSettings.fromJson(json);
}

/// @nodoc
mixin _$AmbientSettings {

/// Master enable flag. When false, no ambient is played in any phase.
 bool get enabled => throw _privateConstructorUsedError;/// Track to play during the wind-down phase.
 AmbientTrackId get windDownTrack => throw _privateConstructorUsedError;/// Track to play during the breathing phase.
 AmbientTrackId get breathingTrack => throw _privateConstructorUsedError;/// Track to play during the ramp-up phase.
 AmbientTrackId get rampUpTrack => throw _privateConstructorUsedError;/// Voice channel volume (0.0 – 1.0).
 double get voiceVolume => throw _privateConstructorUsedError;/// Ambient channel volume (0.0 – 1.0).
 double get ambientVolume => throw _privateConstructorUsedError;






/// Serializes this AmbientSettings to a JSON map.
Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
/// Create a copy of AmbientSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$AmbientSettingsCopyWith<AmbientSettings> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $AmbientSettingsCopyWith<$Res>  {
  factory $AmbientSettingsCopyWith(AmbientSettings value, $Res Function(AmbientSettings) then) = _$AmbientSettingsCopyWithImpl<$Res, AmbientSettings>;
@useResult
$Res call({
 bool enabled, AmbientTrackId windDownTrack, AmbientTrackId breathingTrack, AmbientTrackId rampUpTrack, double voiceVolume, double ambientVolume
});



}

/// @nodoc
class _$AmbientSettingsCopyWithImpl<$Res,$Val extends AmbientSettings> implements $AmbientSettingsCopyWith<$Res> {
  _$AmbientSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of AmbientSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? windDownTrack = null,Object? breathingTrack = null,Object? rampUpTrack = null,Object? voiceVolume = null,Object? ambientVolume = null,}) {
  return _then(_value.copyWith(
enabled: null == enabled ? _value.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,windDownTrack: null == windDownTrack ? _value.windDownTrack : windDownTrack // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,breathingTrack: null == breathingTrack ? _value.breathingTrack : breathingTrack // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,rampUpTrack: null == rampUpTrack ? _value.rampUpTrack : rampUpTrack // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,voiceVolume: null == voiceVolume ? _value.voiceVolume : voiceVolume // ignore: cast_nullable_to_non_nullable
as double,ambientVolume: null == ambientVolume ? _value.ambientVolume : ambientVolume // ignore: cast_nullable_to_non_nullable
as double,
  )as $Val);
}

}


/// @nodoc
abstract class _$$AmbientSettingsImplCopyWith<$Res> implements $AmbientSettingsCopyWith<$Res> {
  factory _$$AmbientSettingsImplCopyWith(_$AmbientSettingsImpl value, $Res Function(_$AmbientSettingsImpl) then) = __$$AmbientSettingsImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 bool enabled, AmbientTrackId windDownTrack, AmbientTrackId breathingTrack, AmbientTrackId rampUpTrack, double voiceVolume, double ambientVolume
});



}

/// @nodoc
class __$$AmbientSettingsImplCopyWithImpl<$Res> extends _$AmbientSettingsCopyWithImpl<$Res, _$AmbientSettingsImpl> implements _$$AmbientSettingsImplCopyWith<$Res> {
  __$$AmbientSettingsImplCopyWithImpl(_$AmbientSettingsImpl _value, $Res Function(_$AmbientSettingsImpl) _then)
      : super(_value, _then);


/// Create a copy of AmbientSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? windDownTrack = null,Object? breathingTrack = null,Object? rampUpTrack = null,Object? voiceVolume = null,Object? ambientVolume = null,}) {
  return _then(_$AmbientSettingsImpl(
enabled: null == enabled ? _value.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,windDownTrack: null == windDownTrack ? _value.windDownTrack : windDownTrack // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,breathingTrack: null == breathingTrack ? _value.breathingTrack : breathingTrack // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,rampUpTrack: null == rampUpTrack ? _value.rampUpTrack : rampUpTrack // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,voiceVolume: null == voiceVolume ? _value.voiceVolume : voiceVolume // ignore: cast_nullable_to_non_nullable
as double,ambientVolume: null == ambientVolume ? _value.ambientVolume : ambientVolume // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
@JsonSerializable()

class _$AmbientSettingsImpl extends _AmbientSettings  {
  const _$AmbientSettingsImpl({this.enabled = AmbientDefaults.enabledByDefault, this.windDownTrack = AmbientDefaults.defaultWindDownTrack, this.breathingTrack = AmbientDefaults.defaultBreathingTrack, this.rampUpTrack = AmbientDefaults.defaultRampUpTrack, this.voiceVolume = AmbientDefaults.defaultVoiceVolume, this.ambientVolume = AmbientDefaults.defaultAmbientVolume}): super._();

  factory _$AmbientSettingsImpl.fromJson(Map<String, dynamic> json) => _$$AmbientSettingsImplFromJson(json);

/// Master enable flag. When false, no ambient is played in any phase.
@override@JsonKey() final  bool enabled;
/// Track to play during the wind-down phase.
@override@JsonKey() final  AmbientTrackId windDownTrack;
/// Track to play during the breathing phase.
@override@JsonKey() final  AmbientTrackId breathingTrack;
/// Track to play during the ramp-up phase.
@override@JsonKey() final  AmbientTrackId rampUpTrack;
/// Voice channel volume (0.0 – 1.0).
@override@JsonKey() final  double voiceVolume;
/// Ambient channel volume (0.0 – 1.0).
@override@JsonKey() final  double ambientVolume;

@override
String toString() {
  return 'AmbientSettings(enabled: $enabled, windDownTrack: $windDownTrack, breathingTrack: $breathingTrack, rampUpTrack: $rampUpTrack, voiceVolume: $voiceVolume, ambientVolume: $ambientVolume)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$AmbientSettingsImpl&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.windDownTrack, windDownTrack) || other.windDownTrack == windDownTrack)&&(identical(other.breathingTrack, breathingTrack) || other.breathingTrack == breathingTrack)&&(identical(other.rampUpTrack, rampUpTrack) || other.rampUpTrack == rampUpTrack)&&(identical(other.voiceVolume, voiceVolume) || other.voiceVolume == voiceVolume)&&(identical(other.ambientVolume, ambientVolume) || other.ambientVolume == ambientVolume));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,enabled,windDownTrack,breathingTrack,rampUpTrack,voiceVolume,ambientVolume);

/// Create a copy of AmbientSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$AmbientSettingsImplCopyWith<_$AmbientSettingsImpl> get copyWith => __$$AmbientSettingsImplCopyWithImpl<_$AmbientSettingsImpl>(this, _$identity);







@override
Map<String, dynamic> toJson() {
  return _$$AmbientSettingsImplToJson(this, );
}
}


abstract class _AmbientSettings extends AmbientSettings {
  const factory _AmbientSettings({final  bool enabled, final  AmbientTrackId windDownTrack, final  AmbientTrackId breathingTrack, final  AmbientTrackId rampUpTrack, final  double voiceVolume, final  double ambientVolume}) = _$AmbientSettingsImpl;
  const _AmbientSettings._(): super._();

  factory _AmbientSettings.fromJson(Map<String, dynamic> json) = _$AmbientSettingsImpl.fromJson;

/// Master enable flag. When false, no ambient is played in any phase.
@override bool get enabled;/// Track to play during the wind-down phase.
@override AmbientTrackId get windDownTrack;/// Track to play during the breathing phase.
@override AmbientTrackId get breathingTrack;/// Track to play during the ramp-up phase.
@override AmbientTrackId get rampUpTrack;/// Voice channel volume (0.0 – 1.0).
@override double get voiceVolume;/// Ambient channel volume (0.0 – 1.0).
@override double get ambientVolume;
/// Create a copy of AmbientSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$AmbientSettingsImplCopyWith<_$AmbientSettingsImpl> get copyWith => throw _privateConstructorUsedError;

}
