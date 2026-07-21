// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ambient_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AmbientSettingsImpl _$$AmbientSettingsImplFromJson(
        Map<String, dynamic> json) =>
    _$AmbientSettingsImpl(
      enabled: json['enabled'] as bool? ?? AmbientDefaults.enabledByDefault,
      windDownTrack:
          $enumDecodeNullable(_$AmbientTrackIdEnumMap, json['windDownTrack']) ??
              AmbientDefaults.defaultWindDownTrack,
      breathingTrack: $enumDecodeNullable(
              _$AmbientTrackIdEnumMap, json['breathingTrack']) ??
          AmbientDefaults.defaultBreathingTrack,
      rampUpTrack:
          $enumDecodeNullable(_$AmbientTrackIdEnumMap, json['rampUpTrack']) ??
              AmbientDefaults.defaultRampUpTrack,
      voiceVolume: (json['voiceVolume'] as num?)?.toDouble() ??
          AmbientDefaults.defaultVoiceVolume,
      ambientVolume: (json['ambientVolume'] as num?)?.toDouble() ??
          AmbientDefaults.defaultAmbientVolume,
    );

Map<String, dynamic> _$$AmbientSettingsImplToJson(
        _$AmbientSettingsImpl instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'windDownTrack': _$AmbientTrackIdEnumMap[instance.windDownTrack]!,
      'breathingTrack': _$AmbientTrackIdEnumMap[instance.breathingTrack]!,
      'rampUpTrack': _$AmbientTrackIdEnumMap[instance.rampUpTrack]!,
      'voiceVolume': instance.voiceVolume,
      'ambientVolume': instance.ambientVolume,
    };

const _$AmbientTrackIdEnumMap = {
  AmbientTrackId.none: 'none',
  AmbientTrackId.brownNoise: 'brownNoise',
  AmbientTrackId.forestRain: 'forestRain',
  AmbientTrackId.riverStream: 'riverStream',
  AmbientTrackId.forestMorning: 'forestMorning',
  AmbientTrackId.oceanWave: 'oceanWave',
  AmbientTrackId.dawnChorus: 'dawnChorus',
};
