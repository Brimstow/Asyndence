// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hrv_reading.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

HrvReading _$HrvReadingFromJson(Map<String, dynamic> json) {
return _HrvReading.fromJson(json);
}

/// @nodoc
mixin _$HrvReading {

 String get id => throw _privateConstructorUsedError; HrvMetrics get metrics => throw _privateConstructorUsedError; DateTime get timestamp => throw _privateConstructorUsedError; String? get sessionId => throw _privateConstructorUsedError; String? get deviceId => throw _privateConstructorUsedError; BiometricDataSourceType get dataSource => throw _privateConstructorUsedError; bool get synced => throw _privateConstructorUsedError; DateTime get createdAt => throw _privateConstructorUsedError; DateTime get updatedAt => throw _privateConstructorUsedError; DateTime? get serverUpdatedAt => throw _privateConstructorUsedError; DateTime? get syncedAt => throw _privateConstructorUsedError;






/// Serializes this HrvReading to a JSON map.
Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
/// Create a copy of HrvReading
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$HrvReadingCopyWith<HrvReading> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $HrvReadingCopyWith<$Res>  {
  factory $HrvReadingCopyWith(HrvReading value, $Res Function(HrvReading) then) = _$HrvReadingCopyWithImpl<$Res, HrvReading>;
@useResult
$Res call({
 String id, HrvMetrics metrics, DateTime timestamp, String? sessionId, String? deviceId, BiometricDataSourceType dataSource, bool synced, DateTime createdAt, DateTime updatedAt, DateTime? serverUpdatedAt, DateTime? syncedAt
});


$HrvMetricsCopyWith<$Res> get metrics;
}

/// @nodoc
class _$HrvReadingCopyWithImpl<$Res,$Val extends HrvReading> implements $HrvReadingCopyWith<$Res> {
  _$HrvReadingCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of HrvReading
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? metrics = null,Object? timestamp = null,Object? sessionId = freezed,Object? deviceId = freezed,Object? dataSource = null,Object? synced = null,Object? createdAt = null,Object? updatedAt = null,Object? serverUpdatedAt = freezed,Object? syncedAt = freezed,}) {
  return _then(_value.copyWith(
id: null == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as String,metrics: null == metrics ? _value.metrics : metrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics,timestamp: null == timestamp ? _value.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: freezed == sessionId ? _value.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,deviceId: freezed == deviceId ? _value.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,dataSource: null == dataSource ? _value.dataSource : dataSource // ignore: cast_nullable_to_non_nullable
as BiometricDataSourceType,synced: null == synced ? _value.synced : synced // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _value.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _value.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,serverUpdatedAt: freezed == serverUpdatedAt ? _value.serverUpdatedAt : serverUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,syncedAt: freezed == syncedAt ? _value.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  )as $Val);
}
/// Create a copy of HrvReading
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HrvMetricsCopyWith<$Res> get metrics {
  
  return $HrvMetricsCopyWith<$Res>(_value.metrics, (value) {
    return _then(_value.copyWith(metrics: value) as $Val);
  });
}
}


/// @nodoc
abstract class _$$HrvReadingImplCopyWith<$Res> implements $HrvReadingCopyWith<$Res> {
  factory _$$HrvReadingImplCopyWith(_$HrvReadingImpl value, $Res Function(_$HrvReadingImpl) then) = __$$HrvReadingImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 String id, HrvMetrics metrics, DateTime timestamp, String? sessionId, String? deviceId, BiometricDataSourceType dataSource, bool synced, DateTime createdAt, DateTime updatedAt, DateTime? serverUpdatedAt, DateTime? syncedAt
});


@override $HrvMetricsCopyWith<$Res> get metrics;
}

/// @nodoc
class __$$HrvReadingImplCopyWithImpl<$Res> extends _$HrvReadingCopyWithImpl<$Res, _$HrvReadingImpl> implements _$$HrvReadingImplCopyWith<$Res> {
  __$$HrvReadingImplCopyWithImpl(_$HrvReadingImpl _value, $Res Function(_$HrvReadingImpl) _then)
      : super(_value, _then);


/// Create a copy of HrvReading
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? metrics = null,Object? timestamp = null,Object? sessionId = freezed,Object? deviceId = freezed,Object? dataSource = null,Object? synced = null,Object? createdAt = null,Object? updatedAt = null,Object? serverUpdatedAt = freezed,Object? syncedAt = freezed,}) {
  return _then(_$HrvReadingImpl(
id: null == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as String,metrics: null == metrics ? _value.metrics : metrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics,timestamp: null == timestamp ? _value.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,sessionId: freezed == sessionId ? _value.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,deviceId: freezed == deviceId ? _value.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,dataSource: null == dataSource ? _value.dataSource : dataSource // ignore: cast_nullable_to_non_nullable
as BiometricDataSourceType,synced: null == synced ? _value.synced : synced // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _value.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _value.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,serverUpdatedAt: freezed == serverUpdatedAt ? _value.serverUpdatedAt : serverUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,syncedAt: freezed == syncedAt ? _value.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class _$HrvReadingImpl extends _HrvReading  {
  const _$HrvReadingImpl({required this.id, required this.metrics, required this.timestamp, this.sessionId, this.deviceId, this.dataSource = BiometricDataSourceType.unknown, this.synced = false, required this.createdAt, required this.updatedAt, this.serverUpdatedAt, this.syncedAt}): super._();

  factory _$HrvReadingImpl.fromJson(Map<String, dynamic> json) => _$$HrvReadingImplFromJson(json);

@override final  String id;
@override final  HrvMetrics metrics;
@override final  DateTime timestamp;
@override final  String? sessionId;
@override final  String? deviceId;
@override@JsonKey() final  BiometricDataSourceType dataSource;
@override@JsonKey() final  bool synced;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? serverUpdatedAt;
@override final  DateTime? syncedAt;

@override
String toString() {
  return 'HrvReading(id: $id, metrics: $metrics, timestamp: $timestamp, sessionId: $sessionId, deviceId: $deviceId, dataSource: $dataSource, synced: $synced, createdAt: $createdAt, updatedAt: $updatedAt, serverUpdatedAt: $serverUpdatedAt, syncedAt: $syncedAt)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$HrvReadingImpl&&(identical(other.id, id) || other.id == id)&&(identical(other.metrics, metrics) || other.metrics == metrics)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.dataSource, dataSource) || other.dataSource == dataSource)&&(identical(other.synced, synced) || other.synced == synced)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.serverUpdatedAt, serverUpdatedAt) || other.serverUpdatedAt == serverUpdatedAt)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,metrics,timestamp,sessionId,deviceId,dataSource,synced,createdAt,updatedAt,serverUpdatedAt,syncedAt);

/// Create a copy of HrvReading
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$HrvReadingImplCopyWith<_$HrvReadingImpl> get copyWith => __$$HrvReadingImplCopyWithImpl<_$HrvReadingImpl>(this, _$identity);







@override
Map<String, dynamic> toJson() {
  return _$$HrvReadingImplToJson(this, );
}
}


abstract class _HrvReading extends HrvReading {
  const factory _HrvReading({required final  String id, required final  HrvMetrics metrics, required final  DateTime timestamp, final  String? sessionId, final  String? deviceId, final  BiometricDataSourceType dataSource, final  bool synced, required final  DateTime createdAt, required final  DateTime updatedAt, final  DateTime? serverUpdatedAt, final  DateTime? syncedAt}) = _$HrvReadingImpl;
  const _HrvReading._(): super._();

  factory _HrvReading.fromJson(Map<String, dynamic> json) = _$HrvReadingImpl.fromJson;

@override String get id;@override HrvMetrics get metrics;@override DateTime get timestamp;@override String? get sessionId;@override String? get deviceId;@override BiometricDataSourceType get dataSource;@override bool get synced;@override DateTime get createdAt;@override DateTime get updatedAt;@override DateTime? get serverUpdatedAt;@override DateTime? get syncedAt;
/// Create a copy of HrvReading
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$HrvReadingImplCopyWith<_$HrvReadingImpl> get copyWith => throw _privateConstructorUsedError;

}
