// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TimerSessionImpl _$$TimerSessionImplFromJson(Map<String, dynamic> json) =>
    _$TimerSessionImpl(
      id: json['id'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] == null
          ? null
          : DateTime.parse(json['endTime'] as String),
      focusDurationSeconds: (json['focusDurationSeconds'] as num).toInt(),
      breakDurationSeconds: (json['breakDurationSeconds'] as num).toInt(),
      completedCycles: (json['completedCycles'] as num).toInt(),
      outcome: $enumDecode(_$SessionOutcomeEnumMap, json['outcome']),
      deviceId: json['deviceId'] as String?,
      synced: json['synced'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      serverUpdatedAt: json['serverUpdatedAt'] == null
          ? null
          : DateTime.parse(json['serverUpdatedAt'] as String),
    );

Map<String, dynamic> _$$TimerSessionImplToJson(_$TimerSessionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime?.toIso8601String(),
      'focusDurationSeconds': instance.focusDurationSeconds,
      'breakDurationSeconds': instance.breakDurationSeconds,
      'completedCycles': instance.completedCycles,
      'outcome': _$SessionOutcomeEnumMap[instance.outcome]!,
      'deviceId': instance.deviceId,
      'synced': instance.synced,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'serverUpdatedAt': instance.serverUpdatedAt?.toIso8601String(),
    };

const _$SessionOutcomeEnumMap = {
  SessionOutcome.completed: 'completed',
  SessionOutcome.abandoned: 'abandoned',
  SessionOutcome.inProgress: 'inProgress',
};
