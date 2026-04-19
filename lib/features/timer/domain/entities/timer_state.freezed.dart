// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timer_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TimerState {

 TimerStatus get status => throw _privateConstructorUsedError; int get remainingSeconds => throw _privateConstructorUsedError; int get focusDurationSeconds => throw _privateConstructorUsedError; int get breakDurationSeconds => throw _privateConstructorUsedError; int get completedSessions => throw _privateConstructorUsedError;







/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$TimerStateCopyWith<TimerState> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $TimerStateCopyWith<$Res>  {
  factory $TimerStateCopyWith(TimerState value, $Res Function(TimerState) then) = _$TimerStateCopyWithImpl<$Res, TimerState>;
@useResult
$Res call({
 TimerStatus status, int remainingSeconds, int focusDurationSeconds, int breakDurationSeconds, int completedSessions
});



}

/// @nodoc
class _$TimerStateCopyWithImpl<$Res,$Val extends TimerState> implements $TimerStateCopyWith<$Res> {
  _$TimerStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? remainingSeconds = null,Object? focusDurationSeconds = null,Object? breakDurationSeconds = null,Object? completedSessions = null,}) {
  return _then(_value.copyWith(
status: null == status ? _value.status : status // ignore: cast_nullable_to_non_nullable
as TimerStatus,remainingSeconds: null == remainingSeconds ? _value.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,focusDurationSeconds: null == focusDurationSeconds ? _value.focusDurationSeconds : focusDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,breakDurationSeconds: null == breakDurationSeconds ? _value.breakDurationSeconds : breakDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,completedSessions: null == completedSessions ? _value.completedSessions : completedSessions // ignore: cast_nullable_to_non_nullable
as int,
  )as $Val);
}

}


/// @nodoc
abstract class _$$TimerStateImplCopyWith<$Res> implements $TimerStateCopyWith<$Res> {
  factory _$$TimerStateImplCopyWith(_$TimerStateImpl value, $Res Function(_$TimerStateImpl) then) = __$$TimerStateImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 TimerStatus status, int remainingSeconds, int focusDurationSeconds, int breakDurationSeconds, int completedSessions
});



}

/// @nodoc
class __$$TimerStateImplCopyWithImpl<$Res> extends _$TimerStateCopyWithImpl<$Res, _$TimerStateImpl> implements _$$TimerStateImplCopyWith<$Res> {
  __$$TimerStateImplCopyWithImpl(_$TimerStateImpl _value, $Res Function(_$TimerStateImpl) _then)
      : super(_value, _then);


/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? remainingSeconds = null,Object? focusDurationSeconds = null,Object? breakDurationSeconds = null,Object? completedSessions = null,}) {
  return _then(_$TimerStateImpl(
status: null == status ? _value.status : status // ignore: cast_nullable_to_non_nullable
as TimerStatus,remainingSeconds: null == remainingSeconds ? _value.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,focusDurationSeconds: null == focusDurationSeconds ? _value.focusDurationSeconds : focusDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,breakDurationSeconds: null == breakDurationSeconds ? _value.breakDurationSeconds : breakDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,completedSessions: null == completedSessions ? _value.completedSessions : completedSessions // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _$TimerStateImpl  implements _TimerState {
  const _$TimerStateImpl({required this.status, required this.remainingSeconds, required this.focusDurationSeconds, required this.breakDurationSeconds, required this.completedSessions});

  

@override final  TimerStatus status;
@override final  int remainingSeconds;
@override final  int focusDurationSeconds;
@override final  int breakDurationSeconds;
@override final  int completedSessions;

@override
String toString() {
  return 'TimerState(status: $status, remainingSeconds: $remainingSeconds, focusDurationSeconds: $focusDurationSeconds, breakDurationSeconds: $breakDurationSeconds, completedSessions: $completedSessions)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$TimerStateImpl&&(identical(other.status, status) || other.status == status)&&(identical(other.remainingSeconds, remainingSeconds) || other.remainingSeconds == remainingSeconds)&&(identical(other.focusDurationSeconds, focusDurationSeconds) || other.focusDurationSeconds == focusDurationSeconds)&&(identical(other.breakDurationSeconds, breakDurationSeconds) || other.breakDurationSeconds == breakDurationSeconds)&&(identical(other.completedSessions, completedSessions) || other.completedSessions == completedSessions));
}


@override
int get hashCode => Object.hash(runtimeType,status,remainingSeconds,focusDurationSeconds,breakDurationSeconds,completedSessions);

/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$TimerStateImplCopyWith<_$TimerStateImpl> get copyWith => __$$TimerStateImplCopyWithImpl<_$TimerStateImpl>(this, _$identity);








}


abstract class _TimerState implements TimerState {
  const factory _TimerState({required final  TimerStatus status, required final  int remainingSeconds, required final  int focusDurationSeconds, required final  int breakDurationSeconds, required final  int completedSessions}) = _$TimerStateImpl;
  

  

@override TimerStatus get status;@override int get remainingSeconds;@override int get focusDurationSeconds;@override int get breakDurationSeconds;@override int get completedSessions;
/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$TimerStateImplCopyWith<_$TimerStateImpl> get copyWith => throw _privateConstructorUsedError;

}
