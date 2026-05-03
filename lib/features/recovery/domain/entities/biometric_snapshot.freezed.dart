// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'biometric_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BiometricSnapshot {

/// Average RMSSD (root mean square of successive differences) in ms.
 double get avgRmssd => throw _privateConstructorUsedError;/// HRV trend: positive = improving, negative = declining, ~0 = stable.
 double get hrvTrend => throw _privateConstructorUsedError;/// How long the session lasted, in minutes.
 int get sessionDurationMinutes => throw _privateConstructorUsedError;







/// Create a copy of BiometricSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$BiometricSnapshotCopyWith<BiometricSnapshot> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $BiometricSnapshotCopyWith<$Res>  {
  factory $BiometricSnapshotCopyWith(BiometricSnapshot value, $Res Function(BiometricSnapshot) then) = _$BiometricSnapshotCopyWithImpl<$Res, BiometricSnapshot>;
@useResult
$Res call({
 double avgRmssd, double hrvTrend, int sessionDurationMinutes
});



}

/// @nodoc
class _$BiometricSnapshotCopyWithImpl<$Res,$Val extends BiometricSnapshot> implements $BiometricSnapshotCopyWith<$Res> {
  _$BiometricSnapshotCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of BiometricSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? avgRmssd = null,Object? hrvTrend = null,Object? sessionDurationMinutes = null,}) {
  return _then(_value.copyWith(
avgRmssd: null == avgRmssd ? _value.avgRmssd : avgRmssd // ignore: cast_nullable_to_non_nullable
as double,hrvTrend: null == hrvTrend ? _value.hrvTrend : hrvTrend // ignore: cast_nullable_to_non_nullable
as double,sessionDurationMinutes: null == sessionDurationMinutes ? _value.sessionDurationMinutes : sessionDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,
  )as $Val);
}

}


/// @nodoc
abstract class _$$BiometricSnapshotImplCopyWith<$Res> implements $BiometricSnapshotCopyWith<$Res> {
  factory _$$BiometricSnapshotImplCopyWith(_$BiometricSnapshotImpl value, $Res Function(_$BiometricSnapshotImpl) then) = __$$BiometricSnapshotImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 double avgRmssd, double hrvTrend, int sessionDurationMinutes
});



}

/// @nodoc
class __$$BiometricSnapshotImplCopyWithImpl<$Res> extends _$BiometricSnapshotCopyWithImpl<$Res, _$BiometricSnapshotImpl> implements _$$BiometricSnapshotImplCopyWith<$Res> {
  __$$BiometricSnapshotImplCopyWithImpl(_$BiometricSnapshotImpl _value, $Res Function(_$BiometricSnapshotImpl) _then)
      : super(_value, _then);


/// Create a copy of BiometricSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? avgRmssd = null,Object? hrvTrend = null,Object? sessionDurationMinutes = null,}) {
  return _then(_$BiometricSnapshotImpl(
avgRmssd: null == avgRmssd ? _value.avgRmssd : avgRmssd // ignore: cast_nullable_to_non_nullable
as double,hrvTrend: null == hrvTrend ? _value.hrvTrend : hrvTrend // ignore: cast_nullable_to_non_nullable
as double,sessionDurationMinutes: null == sessionDurationMinutes ? _value.sessionDurationMinutes : sessionDurationMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _$BiometricSnapshotImpl  implements _BiometricSnapshot {
  const _$BiometricSnapshotImpl({required this.avgRmssd, required this.hrvTrend, required this.sessionDurationMinutes});

  

/// Average RMSSD (root mean square of successive differences) in ms.
@override final  double avgRmssd;
/// HRV trend: positive = improving, negative = declining, ~0 = stable.
@override final  double hrvTrend;
/// How long the session lasted, in minutes.
@override final  int sessionDurationMinutes;

@override
String toString() {
  return 'BiometricSnapshot(avgRmssd: $avgRmssd, hrvTrend: $hrvTrend, sessionDurationMinutes: $sessionDurationMinutes)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$BiometricSnapshotImpl&&(identical(other.avgRmssd, avgRmssd) || other.avgRmssd == avgRmssd)&&(identical(other.hrvTrend, hrvTrend) || other.hrvTrend == hrvTrend)&&(identical(other.sessionDurationMinutes, sessionDurationMinutes) || other.sessionDurationMinutes == sessionDurationMinutes));
}


@override
int get hashCode => Object.hash(runtimeType,avgRmssd,hrvTrend,sessionDurationMinutes);

/// Create a copy of BiometricSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$BiometricSnapshotImplCopyWith<_$BiometricSnapshotImpl> get copyWith => __$$BiometricSnapshotImplCopyWithImpl<_$BiometricSnapshotImpl>(this, _$identity);








}


abstract class _BiometricSnapshot implements BiometricSnapshot {
  const factory _BiometricSnapshot({required final  double avgRmssd, required final  double hrvTrend, required final  int sessionDurationMinutes}) = _$BiometricSnapshotImpl;
  

  

/// Average RMSSD (root mean square of successive differences) in ms.
@override double get avgRmssd;/// HRV trend: positive = improving, negative = declining, ~0 = stable.
@override double get hrvTrend;/// How long the session lasted, in minutes.
@override int get sessionDurationMinutes;
/// Create a copy of BiometricSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$BiometricSnapshotImplCopyWith<_$BiometricSnapshotImpl> get copyWith => throw _privateConstructorUsedError;

}
