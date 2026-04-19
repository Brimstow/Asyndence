// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserSettingsImpl _$$UserSettingsImplFromJson(Map<String, dynamic> json) =>
    _$UserSettingsImpl(
      focusMinutes:
          (json['focusMinutes'] as num?)?.toInt() ??
          TimerDefaults.focusDurationMinutes,
      breakMinutes:
          (json['breakMinutes'] as num?)?.toInt() ??
          TimerDefaults.breakDurationMinutes,
    );

Map<String, dynamic> _$$UserSettingsImplToJson(_$UserSettingsImpl instance) =>
    <String, dynamic>{
      'focusMinutes': instance.focusMinutes,
      'breakMinutes': instance.breakMinutes,
    };
