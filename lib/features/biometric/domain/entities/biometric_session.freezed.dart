// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'biometric_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

BiometricSession _$BiometricSessionFromJson(Map<String, dynamic> json) {
return _BiometricSession.fromJson(json);
}

/// @nodoc
mixin _$BiometricSession {

 String get id => throw _privateConstructorUsedError; String get timerSessionId => throw _privateConstructorUsedError; DateTime get startTime => throw _privateConstructorUsedError; DateTime? get endTime => throw _privateConstructorUsedError; int get readingCount => throw _privateConstructorUsedError; HrvMetrics? get averageMetrics => throw _privateConstructorUsedError; HrvMetrics? get baselineMetrics => throw _privateConstructorUsedError; HrvMetrics? get finalMetrics => throw _privateConstructorUsedError; IntensityLevel? get intensityLevel => throw _privateConstructorUsedError; String? get deviceId => throw _privateConstructorUsedError; bool get synced => throw _privateConstructorUsedError; DateTime get createdAt => throw _privateConstructorUsedError; DateTime get updatedAt => throw _privateConstructorUsedError; DateTime? get serverUpdatedAt => throw _privateConstructorUsedError; DateTime? get syncedAt => throw _privateConstructorUsedError;






/// Serializes this BiometricSession to a JSON map.
Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$BiometricSessionCopyWith<BiometricSession> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $BiometricSessionCopyWith<$Res>  {
  factory $BiometricSessionCopyWith(BiometricSession value, $Res Function(BiometricSession) then) = _$BiometricSessionCopyWithImpl<$Res, BiometricSession>;
@useResult
$Res call({
 String id, String timerSessionId, DateTime startTime, DateTime? endTime, int readingCount, HrvMetrics? averageMetrics, HrvMetrics? baselineMetrics, HrvMetrics? finalMetrics, IntensityLevel? intensityLevel, String? deviceId, bool synced, DateTime createdAt, DateTime updatedAt, DateTime? serverUpdatedAt, DateTime? syncedAt
});


$HrvMetricsCopyWith<$Res>? get averageMetrics;$HrvMetricsCopyWith<$Res>? get baselineMetrics;$HrvMetricsCopyWith<$Res>? get finalMetrics;
}

/// @nodoc
class _$BiometricSessionCopyWithImpl<$Res,$Val extends BiometricSession> implements $BiometricSessionCopyWith<$Res> {
  _$BiometricSessionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? timerSessionId = null,Object? startTime = null,Object? endTime = freezed,Object? readingCount = null,Object? averageMetrics = freezed,Object? baselineMetrics = freezed,Object? finalMetrics = freezed,Object? intensityLevel = freezed,Object? deviceId = freezed,Object? synced = null,Object? createdAt = null,Object? updatedAt = null,Object? serverUpdatedAt = freezed,Object? syncedAt = freezed,}) {
  return _then(_value.copyWith(
id: null == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as String,timerSessionId: null == timerSessionId ? _value.timerSessionId : timerSessionId // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _value.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: freezed == endTime ? _value.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime?,readingCount: null == readingCount ? _value.readingCount : readingCount // ignore: cast_nullable_to_non_nullable
as int,averageMetrics: freezed == averageMetrics ? _value.averageMetrics : averageMetrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics?,baselineMetrics: freezed == baselineMetrics ? _value.baselineMetrics : baselineMetrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics?,finalMetrics: freezed == finalMetrics ? _value.finalMetrics : finalMetrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics?,intensityLevel: freezed == intensityLevel ? _value.intensityLevel : intensityLevel // ignore: cast_nullable_to_non_nullable
as IntensityLevel?,deviceId: freezed == deviceId ? _value.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,synced: null == synced ? _value.synced : synced // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _value.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _value.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,serverUpdatedAt: freezed == serverUpdatedAt ? _value.serverUpdatedAt : serverUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,syncedAt: freezed == syncedAt ? _value.syncedAt : syncedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  )as $Val);
}
/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HrvMetricsCopyWith<$Res>? get averageMetrics {
    if (_value.averageMetrics == null) {
    return null;
  }

  return $HrvMetricsCopyWith<$Res>(_value.averageMetrics!, (value) {
    return _then(_value.copyWith(averageMetrics: value) as $Val);
  });
}/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HrvMetricsCopyWith<$Res>? get baselineMetrics {
    if (_value.baselineMetrics == null) {
    return null;
  }

  return $HrvMetricsCopyWith<$Res>(_value.baselineMetrics!, (value) {
    return _then(_value.copyWith(baselineMetrics: value) as $Val);
  });
}/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HrvMetricsCopyWith<$Res>? get finalMetrics {
    if (_value.finalMetrics == null) {
    return null;
  }

  return $HrvMetricsCopyWith<$Res>(_value.finalMetrics!, (value) {
    return _then(_value.copyWith(finalMetrics: value) as $Val);
  });
}
}


/// @nodoc
abstract class _$$BiometricSessionImplCopyWith<$Res> implements $BiometricSessionCopyWith<$Res> {
  factory _$$BiometricSessionImplCopyWith(_$BiometricSessionImpl value, $Res Function(_$BiometricSessionImpl) then) = __$$BiometricSessionImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 String id, String timerSessionId, DateTime startTime, DateTime? endTime, int readingCount, HrvMetrics? averageMetrics, HrvMetrics? baselineMetrics, HrvMetrics? finalMetrics, IntensityLevel? intensityLevel, String? deviceId, bool synced, DateTime createdAt, DateTime updatedAt, DateTime? serverUpdatedAt, DateTime? syncedAt
});


@override $HrvMetricsCopyWith<$Res>? get averageMetrics;@override $HrvMetricsCopyWith<$Res>? get baselineMetrics;@override $HrvMetricsCopyWith<$Res>? get finalMetrics;
}

/// @nodoc
class __$$BiometricSessionImplCopyWithImpl<$Res> extends _$BiometricSessionCopyWithImpl<$Res, _$BiometricSessionImpl> implements _$$BiometricSessionImplCopyWith<$Res> {
  __$$BiometricSessionImplCopyWithImpl(_$BiometricSessionImpl _value, $Res Function(_$BiometricSessionImpl) _then)
      : super(_value, _then);


/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? timerSessionId = null,Object? startTime = null,Object? endTime = freezed,Object? readingCount = null,Object? averageMetrics = freezed,Object? baselineMetrics = freezed,Object? finalMetrics = freezed,Object? intensityLevel = freezed,Object? deviceId = freezed,Object? synced = null,Object? createdAt = null,Object? updatedAt = null,Object? serverUpdatedAt = freezed,Object? syncedAt = freezed,}) {
  return _then(_$BiometricSessionImpl(
id: null == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as String,timerSessionId: null == timerSessionId ? _value.timerSessionId : timerSessionId // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _value.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: freezed == endTime ? _value.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime?,readingCount: null == readingCount ? _value.readingCount : readingCount // ignore: cast_nullable_to_non_nullable
as int,averageMetrics: freezed == averageMetrics ? _value.averageMetrics : averageMetrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics?,baselineMetrics: freezed == baselineMetrics ? _value.baselineMetrics : baselineMetrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics?,finalMetrics: freezed == finalMetrics ? _value.finalMetrics : finalMetrics // ignore: cast_nullable_to_non_nullable
as HrvMetrics?,intensityLevel: freezed == intensityLevel ? _value.intensityLevel : intensityLevel // ignore: cast_nullable_to_non_nullable
as IntensityLevel?,deviceId: freezed == deviceId ? _value.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,synced: null == synced ? _value.synced : synced // ignore: cast_nullable_to_non_nullable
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

class _$BiometricSessionImpl extends _BiometricSession  {
  const _$BiometricSessionImpl({required this.id, required this.timerSessionId, required this.startTime, this.endTime, this.readingCount = 0, this.averageMetrics, this.baselineMetrics, this.finalMetrics, this.intensityLevel, this.deviceId, this.synced = false, required this.createdAt, required this.updatedAt, this.serverUpdatedAt, this.syncedAt}): super._();

  factory _$BiometricSessionImpl.fromJson(Map<String, dynamic> json) => _$$BiometricSessionImplFromJson(json);

@override final  String id;
@override final  String timerSessionId;
@override final  DateTime startTime;
@override final  DateTime? endTime;
@override@JsonKey() final  int readingCount;
@override final  HrvMetrics? averageMetrics;
@override final  HrvMetrics? baselineMetrics;
@override final  HrvMetrics? finalMetrics;
@override final  IntensityLevel? intensityLevel;
@override final  String? deviceId;
@override@JsonKey() final  bool synced;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? serverUpdatedAt;
@override final  DateTime? syncedAt;

@override
String toString() {
  return 'BiometricSession(id: $id, timerSessionId: $timerSessionId, startTime: $startTime, endTime: $endTime, readingCount: $readingCount, averageMetrics: $averageMetrics, baselineMetrics: $baselineMetrics, finalMetrics: $finalMetrics, intensityLevel: $intensityLevel, deviceId: $deviceId, synced: $synced, createdAt: $createdAt, updatedAt: $updatedAt, serverUpdatedAt: $serverUpdatedAt, syncedAt: $syncedAt)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$BiometricSessionImpl&&(identical(other.id, id) || other.id == id)&&(identical(other.timerSessionId, timerSessionId) || other.timerSessionId == timerSessionId)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.readingCount, readingCount) || other.readingCount == readingCount)&&(identical(other.averageMetrics, averageMetrics) || other.averageMetrics == averageMetrics)&&(identical(other.baselineMetrics, baselineMetrics) || other.baselineMetrics == baselineMetrics)&&(identical(other.finalMetrics, finalMetrics) || other.finalMetrics == finalMetrics)&&(identical(other.intensityLevel, intensityLevel) || other.intensityLevel == intensityLevel)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.synced, synced) || other.synced == synced)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.serverUpdatedAt, serverUpdatedAt) || other.serverUpdatedAt == serverUpdatedAt)&&(identical(other.syncedAt, syncedAt) || other.syncedAt == syncedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,timerSessionId,startTime,endTime,readingCount,averageMetrics,baselineMetrics,finalMetrics,intensityLevel,deviceId,synced,createdAt,updatedAt,serverUpdatedAt,syncedAt);

/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$BiometricSessionImplCopyWith<_$BiometricSessionImpl> get copyWith => __$$BiometricSessionImplCopyWithImpl<_$BiometricSessionImpl>(this, _$identity);







@override
Map<String, dynamic> toJson() {
  return _$$BiometricSessionImplToJson(this, );
}
}


abstract class _BiometricSession extends BiometricSession {
  const factory _BiometricSession({required final  String id, required final  String timerSessionId, required final  DateTime startTime, final  DateTime? endTime, final  int readingCount, final  HrvMetrics? averageMetrics, final  HrvMetrics? baselineMetrics, final  HrvMetrics? finalMetrics, final  IntensityLevel? intensityLevel, final  String? deviceId, final  bool synced, required final  DateTime createdAt, required final  DateTime updatedAt, final  DateTime? serverUpdatedAt, final  DateTime? syncedAt}) = _$BiometricSessionImpl;
  const _BiometricSession._(): super._();

  factory _BiometricSession.fromJson(Map<String, dynamic> json) = _$BiometricSessionImpl.fromJson;

@override String get id;@override String get timerSessionId;@override DateTime get startTime;@override DateTime? get endTime;@override int get readingCount;@override HrvMetrics? get averageMetrics;@override HrvMetrics? get baselineMetrics;@override HrvMetrics? get finalMetrics;@override IntensityLevel? get intensityLevel;@override String? get deviceId;@override bool get synced;@override DateTime get createdAt;@override DateTime get updatedAt;@override DateTime? get serverUpdatedAt;@override DateTime? get syncedAt;
/// Create a copy of BiometricSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$BiometricSessionImplCopyWith<_$BiometricSessionImpl> get copyWith => throw _privateConstructorUsedError;

}
