// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hrv_reading.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HrvReadingImpl _$$HrvReadingImplFromJson(Map<String, dynamic> json) =>
    _$HrvReadingImpl(
      id: json['id'] as String,
      metrics: HrvMetrics.fromJson(json['metrics'] as Map<String, dynamic>),
      timestamp: DateTime.parse(json['timestamp'] as String),
      sessionId: json['sessionId'] as String?,
      deviceId: json['deviceId'] as String?,
      dataSource: $enumDecodeNullable(
              _$BiometricDataSourceTypeEnumMap, json['dataSource']) ??
          BiometricDataSourceType.unknown,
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

Map<String, dynamic> _$$HrvReadingImplToJson(_$HrvReadingImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'metrics': instance.metrics,
      'timestamp': instance.timestamp.toIso8601String(),
      'sessionId': instance.sessionId,
      'deviceId': instance.deviceId,
      'dataSource': _$BiometricDataSourceTypeEnumMap[instance.dataSource]!,
      'synced': instance.synced,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'serverUpdatedAt': instance.serverUpdatedAt?.toIso8601String(),
      'syncedAt': instance.syncedAt?.toIso8601String(),
    };

const _$BiometricDataSourceTypeEnumMap = {
  BiometricDataSourceType.unknown: 'unknown',
  BiometricDataSourceType.mock: 'mock',
  BiometricDataSourceType.ble: 'ble',
  BiometricDataSourceType.health: 'health',
};
