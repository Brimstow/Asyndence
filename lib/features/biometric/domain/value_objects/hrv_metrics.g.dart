// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hrv_metrics.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HrvMetricsImpl _$$HrvMetricsImplFromJson(Map<String, dynamic> json) =>
    _$HrvMetricsImpl(
      rmssd: (json['rmssd'] as num?)?.toDouble(),
      sdnn: (json['sdnn'] as num?)?.toDouble(),
      pnn50: (json['pnn50'] as num?)?.toDouble(),
      meanHr: (json['meanHr'] as num?)?.toDouble(),
      lfPower: (json['lfPower'] as num?)?.toDouble(),
      hfPower: (json['hfPower'] as num?)?.toDouble(),
      lfHfRatio: (json['lfHfRatio'] as num?)?.toDouble(),
      totalPower: (json['totalPower'] as num?)?.toDouble(),
      rrCount: (json['rrCount'] as num?)?.toInt(),
      calculatedAt: DateTime.parse(json['calculatedAt'] as String),
    );

Map<String, dynamic> _$$HrvMetricsImplToJson(_$HrvMetricsImpl instance) =>
    <String, dynamic>{
      'rmssd': instance.rmssd,
      'sdnn': instance.sdnn,
      'pnn50': instance.pnn50,
      'meanHr': instance.meanHr,
      'lfPower': instance.lfPower,
      'hfPower': instance.hfPower,
      'lfHfRatio': instance.lfHfRatio,
      'totalPower': instance.totalPower,
      'rrCount': instance.rrCount,
      'calculatedAt': instance.calculatedAt.toIso8601String(),
    };
