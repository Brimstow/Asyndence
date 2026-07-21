// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserSettingsImpl _$$UserSettingsImplFromJson(Map<String, dynamic> json) =>
    _$UserSettingsImpl(
      focusMinutes: (json['focusMinutes'] as num?)?.toInt() ??
          TimerDefaults.focusDurationMinutes,
      breakMinutes: (json['breakMinutes'] as num?)?.toInt() ??
          TimerDefaults.breakDurationMinutes,
      audioEnabled: json['audioEnabled'] as bool? ?? true,
      visualCuesEnabled: json['visualCuesEnabled'] as bool? ?? true,
      audioVolume: (json['audioVolume'] as num?)?.toDouble() ?? 0.7,
      windDownSeconds: (json['windDownSeconds'] as num?)?.toInt() ??
          TimerDefaults.windDownSeconds,
      rampUpSeconds: (json['rampUpSeconds'] as num?)?.toInt() ??
          TimerDefaults.rampUpSeconds,
      preferredBreathingPattern: json['preferredBreathingPattern'] as String?,
      enablePersonalPatterns: json['enablePersonalPatterns'] as bool? ?? false,
      ttsProvider: json['ttsProvider'] as String? ?? 'piper',
      breakMode: json['breakMode'] as String? ?? 'structured',
      structuredBreakMinutes:
          (json['structuredBreakMinutes'] as num?)?.toInt() ?? 20,
      breakCommentaryEnabled: json['breakCommentaryEnabled'] as bool? ?? true,
      breakCommentaryTone: json['breakCommentaryTone'] as String? ?? 'coach',
      id: json['id'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      deviceId: json['deviceId'] as String?,
      serverUpdatedAt: json['serverUpdatedAt'] == null
          ? null
          : DateTime.parse(json['serverUpdatedAt'] as String),
    );

Map<String, dynamic> _$$UserSettingsImplToJson(_$UserSettingsImpl instance) =>
    <String, dynamic>{
      'focusMinutes': instance.focusMinutes,
      'breakMinutes': instance.breakMinutes,
      'audioEnabled': instance.audioEnabled,
      'visualCuesEnabled': instance.visualCuesEnabled,
      'audioVolume': instance.audioVolume,
      'windDownSeconds': instance.windDownSeconds,
      'rampUpSeconds': instance.rampUpSeconds,
      'preferredBreathingPattern': instance.preferredBreathingPattern,
      'enablePersonalPatterns': instance.enablePersonalPatterns,
      'ttsProvider': instance.ttsProvider,
      'breakMode': instance.breakMode,
      'structuredBreakMinutes': instance.structuredBreakMinutes,
      'breakCommentaryEnabled': instance.breakCommentaryEnabled,
      'breakCommentaryTone': instance.breakCommentaryTone,
      'id': instance.id,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'deviceId': instance.deviceId,
      'serverUpdatedAt': instance.serverUpdatedAt?.toIso8601String(),
    };
