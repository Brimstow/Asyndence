// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biometric_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BiometricSessionImpl _$$BiometricSessionImplFromJson(
        Map<String, dynamic> json) =>
    _$BiometricSessionImpl(
      id: json['id'] as String,
      timerSessionId: json['timerSessionId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] == null
          ? null
          : DateTime.parse(json['endTime'] as String),
      readingCount: (json['readingCount'] as num?)?.toInt() ?? 0,
      averageMetrics: json['averageMetrics'] == null
          ? null
          : HrvMetrics.fromJson(json['averageMetrics'] as Map<String, dynamic>),
      baselineMetrics: json['baselineMetrics'] == null
          ? null
          : HrvMetrics.fromJson(
              json['baselineMetrics'] as Map<String, dynamic>),
      finalMetrics: json['finalMetrics'] == null
          ? null
          : HrvMetrics.fromJson(json['finalMetrics'] as Map<String, dynamic>),
      intensityLevel:
          $enumDecodeNullable(_$IntensityLevelEnumMap, json['intensityLevel']),
      deviceId: json['deviceId'] as String?,
      synced: json['synced'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      serverUpdatedAt: json['serverUpdatedAt'] == null
          ? null
          : DateTime.parse(json['serverUpdatedAt'] as String),
      syncedAt: json['syncedAt'] == null
          ? null
          : DateTime.parse(json['syncedAt'] as String),
    );

Map<String, dynamic> _$$BiometricSessionImplToJson(
        _$BiometricSessionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'timerSessionId': instance.timerSessionId,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime?.toIso8601String(),
      'readingCount': instance.readingCount,
      'averageMetrics': instance.averageMetrics,
      'baselineMetrics': instance.baselineMetrics,
      'finalMetrics': instance.finalMetrics,
      'intensityLevel': _$IntensityLevelEnumMap[instance.intensityLevel],
      'deviceId': instance.deviceId,
      'synced': instance.synced,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'serverUpdatedAt': instance.serverUpdatedAt?.toIso8601String(),
      'syncedAt': instance.syncedAt?.toIso8601String(),
    };

const _$IntensityLevelEnumMap = {
  IntensityLevel.crashed: 'crashed',
  IntensityLevel.declining: 'declining',
  IntensityLevel.stable: 'stable',
  IntensityLevel.rising: 'rising',
};
