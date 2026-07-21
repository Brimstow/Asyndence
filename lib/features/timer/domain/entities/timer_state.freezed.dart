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

 TimerStatus get status => throw _privateConstructorUsedError; int get remainingSeconds => throw _privateConstructorUsedError; int get focusDurationSeconds => throw _privateConstructorUsedError; int get breakDurationSeconds => throw _privateConstructorUsedError; int get completedSessions => throw _privateConstructorUsedError;/// Sub-phase of the current break. Only meaningful when
/// [status] is [TimerStatus.breakTime] or [TimerStatus.breakPaused].
 BreakPhase? get breakPhase => throw _privateConstructorUsedError;/// Whether breaks are structured (wind-down → breathing → ramp-up)
/// or free (traditional countdown).
 BreakMode get breakMode => throw _privateConstructorUsedError;/// Duration of the wind-down phase in seconds (snapshotted at session start).
 int get windDownSeconds => throw _privateConstructorUsedError;/// Duration of the ramp-up phase in seconds (snapshotted at session start).
 int get rampUpSeconds => throw _privateConstructorUsedError;/// When paused, remembers which active state to resume to.
/// Set when transitioning to [TimerStatus.paused] or
/// [TimerStatus.breakPaused] from windDown/rampUp.
 TimerStatus? get statusBeforePause => throw _privateConstructorUsedError;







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
 TimerStatus status, int remainingSeconds, int focusDurationSeconds, int breakDurationSeconds, int completedSessions, BreakPhase? breakPhase, BreakMode breakMode, int windDownSeconds, int rampUpSeconds, TimerStatus? statusBeforePause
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? remainingSeconds = null,Object? focusDurationSeconds = null,Object? breakDurationSeconds = null,Object? completedSessions = null,Object? breakPhase = freezed,Object? breakMode = null,Object? windDownSeconds = null,Object? rampUpSeconds = null,Object? statusBeforePause = freezed,}) {
  return _then(_value.copyWith(
status: null == status ? _value.status : status // ignore: cast_nullable_to_non_nullable
as TimerStatus,remainingSeconds: null == remainingSeconds ? _value.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,focusDurationSeconds: null == focusDurationSeconds ? _value.focusDurationSeconds : focusDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,breakDurationSeconds: null == breakDurationSeconds ? _value.breakDurationSeconds : breakDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,completedSessions: null == completedSessions ? _value.completedSessions : completedSessions // ignore: cast_nullable_to_non_nullable
as int,breakPhase: freezed == breakPhase ? _value.breakPhase : breakPhase // ignore: cast_nullable_to_non_nullable
as BreakPhase?,breakMode: null == breakMode ? _value.breakMode : breakMode // ignore: cast_nullable_to_non_nullable
as BreakMode,windDownSeconds: null == windDownSeconds ? _value.windDownSeconds : windDownSeconds // ignore: cast_nullable_to_non_nullable
as int,rampUpSeconds: null == rampUpSeconds ? _value.rampUpSeconds : rampUpSeconds // ignore: cast_nullable_to_non_nullable
as int,statusBeforePause: freezed == statusBeforePause ? _value.statusBeforePause : statusBeforePause // ignore: cast_nullable_to_non_nullable
as TimerStatus?,
  )as $Val);
}

}


/// @nodoc
abstract class _$$TimerStateImplCopyWith<$Res> implements $TimerStateCopyWith<$Res> {
  factory _$$TimerStateImplCopyWith(_$TimerStateImpl value, $Res Function(_$TimerStateImpl) then) = __$$TimerStateImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 TimerStatus status, int remainingSeconds, int focusDurationSeconds, int breakDurationSeconds, int completedSessions, BreakPhase? breakPhase, BreakMode breakMode, int windDownSeconds, int rampUpSeconds, TimerStatus? statusBeforePause
});



}

/// @nodoc
class __$$TimerStateImplCopyWithImpl<$Res> extends _$TimerStateCopyWithImpl<$Res, _$TimerStateImpl> implements _$$TimerStateImplCopyWith<$Res> {
  __$$TimerStateImplCopyWithImpl(_$TimerStateImpl _value, $Res Function(_$TimerStateImpl) _then)
      : super(_value, _then);


/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? remainingSeconds = null,Object? focusDurationSeconds = null,Object? breakDurationSeconds = null,Object? completedSessions = null,Object? breakPhase = freezed,Object? breakMode = null,Object? windDownSeconds = null,Object? rampUpSeconds = null,Object? statusBeforePause = freezed,}) {
  return _then(_$TimerStateImpl(
status: null == status ? _value.status : status // ignore: cast_nullable_to_non_nullable
as TimerStatus,remainingSeconds: null == remainingSeconds ? _value.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,focusDurationSeconds: null == focusDurationSeconds ? _value.focusDurationSeconds : focusDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,breakDurationSeconds: null == breakDurationSeconds ? _value.breakDurationSeconds : breakDurationSeconds // ignore: cast_nullable_to_non_nullable
as int,completedSessions: null == completedSessions ? _value.completedSessions : completedSessions // ignore: cast_nullable_to_non_nullable
as int,breakPhase: freezed == breakPhase ? _value.breakPhase : breakPhase // ignore: cast_nullable_to_non_nullable
as BreakPhase?,breakMode: null == breakMode ? _value.breakMode : breakMode // ignore: cast_nullable_to_non_nullable
as BreakMode,windDownSeconds: null == windDownSeconds ? _value.windDownSeconds : windDownSeconds // ignore: cast_nullable_to_non_nullable
as int,rampUpSeconds: null == rampUpSeconds ? _value.rampUpSeconds : rampUpSeconds // ignore: cast_nullable_to_non_nullable
as int,statusBeforePause: freezed == statusBeforePause ? _value.statusBeforePause : statusBeforePause // ignore: cast_nullable_to_non_nullable
as TimerStatus?,
  ));
}


}

/// @nodoc


class _$TimerStateImpl  implements _TimerState {
  const _$TimerStateImpl({required this.status, required this.remainingSeconds, required this.focusDurationSeconds, required this.breakDurationSeconds, required this.completedSessions, this.breakPhase, this.breakMode = BreakMode.structured, this.windDownSeconds = TimerDefaults.windDownSeconds, this.rampUpSeconds = TimerDefaults.rampUpSeconds, this.statusBeforePause});

  

@override final  TimerStatus status;
@override final  int remainingSeconds;
@override final  int focusDurationSeconds;
@override final  int breakDurationSeconds;
@override final  int completedSessions;
/// Sub-phase of the current break. Only meaningful when
/// [status] is [TimerStatus.breakTime] or [TimerStatus.breakPaused].
@override final  BreakPhase? breakPhase;
/// Whether breaks are structured (wind-down → breathing → ramp-up)
/// or free (traditional countdown).
@override@JsonKey() final  BreakMode breakMode;
/// Duration of the wind-down phase in seconds (snapshotted at session start).
@override@JsonKey() final  int windDownSeconds;
/// Duration of the ramp-up phase in seconds (snapshotted at session start).
@override@JsonKey() final  int rampUpSeconds;
/// When paused, remembers which active state to resume to.
/// Set when transitioning to [TimerStatus.paused] or
/// [TimerStatus.breakPaused] from windDown/rampUp.
@override final  TimerStatus? statusBeforePause;

@override
String toString() {
  return 'TimerState(status: $status, remainingSeconds: $remainingSeconds, focusDurationSeconds: $focusDurationSeconds, breakDurationSeconds: $breakDurationSeconds, completedSessions: $completedSessions, breakPhase: $breakPhase, breakMode: $breakMode, windDownSeconds: $windDownSeconds, rampUpSeconds: $rampUpSeconds, statusBeforePause: $statusBeforePause)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$TimerStateImpl&&(identical(other.status, status) || other.status == status)&&(identical(other.remainingSeconds, remainingSeconds) || other.remainingSeconds == remainingSeconds)&&(identical(other.focusDurationSeconds, focusDurationSeconds) || other.focusDurationSeconds == focusDurationSeconds)&&(identical(other.breakDurationSeconds, breakDurationSeconds) || other.breakDurationSeconds == breakDurationSeconds)&&(identical(other.completedSessions, completedSessions) || other.completedSessions == completedSessions)&&(identical(other.breakPhase, breakPhase) || other.breakPhase == breakPhase)&&(identical(other.breakMode, breakMode) || other.breakMode == breakMode)&&(identical(other.windDownSeconds, windDownSeconds) || other.windDownSeconds == windDownSeconds)&&(identical(other.rampUpSeconds, rampUpSeconds) || other.rampUpSeconds == rampUpSeconds)&&(identical(other.statusBeforePause, statusBeforePause) || other.statusBeforePause == statusBeforePause));
}


@override
int get hashCode => Object.hash(runtimeType,status,remainingSeconds,focusDurationSeconds,breakDurationSeconds,completedSessions,breakPhase,breakMode,windDownSeconds,rampUpSeconds,statusBeforePause);

/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$TimerStateImplCopyWith<_$TimerStateImpl> get copyWith => __$$TimerStateImplCopyWithImpl<_$TimerStateImpl>(this, _$identity);








}


abstract class _TimerState implements TimerState {
  const factory _TimerState({required final  TimerStatus status, required final  int remainingSeconds, required final  int focusDurationSeconds, required final  int breakDurationSeconds, required final  int completedSessions, final  BreakPhase? breakPhase, final  BreakMode breakMode, final  int windDownSeconds, final  int rampUpSeconds, final  TimerStatus? statusBeforePause}) = _$TimerStateImpl;
  

  

@override TimerStatus get status;@override int get remainingSeconds;@override int get focusDurationSeconds;@override int get breakDurationSeconds;@override int get completedSessions;/// Sub-phase of the current break. Only meaningful when
/// [status] is [TimerStatus.breakTime] or [TimerStatus.breakPaused].
@override BreakPhase? get breakPhase;/// Whether breaks are structured (wind-down → breathing → ramp-up)
/// or free (traditional countdown).
@override BreakMode get breakMode;/// Duration of the wind-down phase in seconds (snapshotted at session start).
@override int get windDownSeconds;/// Duration of the ramp-up phase in seconds (snapshotted at session start).
@override int get rampUpSeconds;/// When paused, remembers which active state to resume to.
/// Set when transitioning to [TimerStatus.paused] or
/// [TimerStatus.breakPaused] from windDown/rampUp.
@override TimerStatus? get statusBeforePause;
/// Create a copy of TimerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$TimerStateImplCopyWith<_$TimerStateImpl> get copyWith => throw _privateConstructorUsedError;

}
