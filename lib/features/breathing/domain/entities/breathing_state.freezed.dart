// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'breathing_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BreathingState {

 BreathingStatus get status => throw _privateConstructorUsedError; BreathingPattern get pattern => throw _privateConstructorUsedError;/// 1-based current cycle number.
 int get currentCycle => throw _privateConstructorUsedError; int get totalCycles => throw _privateConstructorUsedError;/// Index into [pattern.phases] for the active phase.
 int get currentPhaseIndex => throw _privateConstructorUsedError;/// Seconds remaining in the current phase.
 int get phaseRemainingSeconds => throw _privateConstructorUsedError;/// Total seconds elapsed since exercise started.
 int get totalElapsedSeconds => throw _privateConstructorUsedError;/// The active status before a pause, so we can resume correctly.
 BreathingStatus? get statusBeforePause => throw _privateConstructorUsedError;







/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$BreathingStateCopyWith<BreathingState> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $BreathingStateCopyWith<$Res>  {
  factory $BreathingStateCopyWith(BreathingState value, $Res Function(BreathingState) then) = _$BreathingStateCopyWithImpl<$Res, BreathingState>;
@useResult
$Res call({
 BreathingStatus status, BreathingPattern pattern, int currentCycle, int totalCycles, int currentPhaseIndex, int phaseRemainingSeconds, int totalElapsedSeconds, BreathingStatus? statusBeforePause
});


$BreathingPatternCopyWith<$Res> get pattern;
}

/// @nodoc
class _$BreathingStateCopyWithImpl<$Res,$Val extends BreathingState> implements $BreathingStateCopyWith<$Res> {
  _$BreathingStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? pattern = null,Object? currentCycle = null,Object? totalCycles = null,Object? currentPhaseIndex = null,Object? phaseRemainingSeconds = null,Object? totalElapsedSeconds = null,Object? statusBeforePause = freezed,}) {
  return _then(_value.copyWith(
status: null == status ? _value.status : status // ignore: cast_nullable_to_non_nullable
as BreathingStatus,pattern: null == pattern ? _value.pattern : pattern // ignore: cast_nullable_to_non_nullable
as BreathingPattern,currentCycle: null == currentCycle ? _value.currentCycle : currentCycle // ignore: cast_nullable_to_non_nullable
as int,totalCycles: null == totalCycles ? _value.totalCycles : totalCycles // ignore: cast_nullable_to_non_nullable
as int,currentPhaseIndex: null == currentPhaseIndex ? _value.currentPhaseIndex : currentPhaseIndex // ignore: cast_nullable_to_non_nullable
as int,phaseRemainingSeconds: null == phaseRemainingSeconds ? _value.phaseRemainingSeconds : phaseRemainingSeconds // ignore: cast_nullable_to_non_nullable
as int,totalElapsedSeconds: null == totalElapsedSeconds ? _value.totalElapsedSeconds : totalElapsedSeconds // ignore: cast_nullable_to_non_nullable
as int,statusBeforePause: freezed == statusBeforePause ? _value.statusBeforePause : statusBeforePause // ignore: cast_nullable_to_non_nullable
as BreathingStatus?,
  )as $Val);
}
/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BreathingPatternCopyWith<$Res> get pattern {
  
  return $BreathingPatternCopyWith<$Res>(_value.pattern, (value) {
    return _then(_value.copyWith(pattern: value) as $Val);
  });
}
}


/// @nodoc
abstract class _$$BreathingStateImplCopyWith<$Res> implements $BreathingStateCopyWith<$Res> {
  factory _$$BreathingStateImplCopyWith(_$BreathingStateImpl value, $Res Function(_$BreathingStateImpl) then) = __$$BreathingStateImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 BreathingStatus status, BreathingPattern pattern, int currentCycle, int totalCycles, int currentPhaseIndex, int phaseRemainingSeconds, int totalElapsedSeconds, BreathingStatus? statusBeforePause
});


@override $BreathingPatternCopyWith<$Res> get pattern;
}

/// @nodoc
class __$$BreathingStateImplCopyWithImpl<$Res> extends _$BreathingStateCopyWithImpl<$Res, _$BreathingStateImpl> implements _$$BreathingStateImplCopyWith<$Res> {
  __$$BreathingStateImplCopyWithImpl(_$BreathingStateImpl _value, $Res Function(_$BreathingStateImpl) _then)
      : super(_value, _then);


/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? pattern = null,Object? currentCycle = null,Object? totalCycles = null,Object? currentPhaseIndex = null,Object? phaseRemainingSeconds = null,Object? totalElapsedSeconds = null,Object? statusBeforePause = freezed,}) {
  return _then(_$BreathingStateImpl(
status: null == status ? _value.status : status // ignore: cast_nullable_to_non_nullable
as BreathingStatus,pattern: null == pattern ? _value.pattern : pattern // ignore: cast_nullable_to_non_nullable
as BreathingPattern,currentCycle: null == currentCycle ? _value.currentCycle : currentCycle // ignore: cast_nullable_to_non_nullable
as int,totalCycles: null == totalCycles ? _value.totalCycles : totalCycles // ignore: cast_nullable_to_non_nullable
as int,currentPhaseIndex: null == currentPhaseIndex ? _value.currentPhaseIndex : currentPhaseIndex // ignore: cast_nullable_to_non_nullable
as int,phaseRemainingSeconds: null == phaseRemainingSeconds ? _value.phaseRemainingSeconds : phaseRemainingSeconds // ignore: cast_nullable_to_non_nullable
as int,totalElapsedSeconds: null == totalElapsedSeconds ? _value.totalElapsedSeconds : totalElapsedSeconds // ignore: cast_nullable_to_non_nullable
as int,statusBeforePause: freezed == statusBeforePause ? _value.statusBeforePause : statusBeforePause // ignore: cast_nullable_to_non_nullable
as BreathingStatus?,
  ));
}


}

/// @nodoc


class _$BreathingStateImpl extends _BreathingState  {
  const _$BreathingStateImpl({required this.status, required this.pattern, required this.currentCycle, required this.totalCycles, required this.currentPhaseIndex, required this.phaseRemainingSeconds, required this.totalElapsedSeconds, this.statusBeforePause}): super._();

  

@override final  BreathingStatus status;
@override final  BreathingPattern pattern;
/// 1-based current cycle number.
@override final  int currentCycle;
@override final  int totalCycles;
/// Index into [pattern.phases] for the active phase.
@override final  int currentPhaseIndex;
/// Seconds remaining in the current phase.
@override final  int phaseRemainingSeconds;
/// Total seconds elapsed since exercise started.
@override final  int totalElapsedSeconds;
/// The active status before a pause, so we can resume correctly.
@override final  BreathingStatus? statusBeforePause;

@override
String toString() {
  return 'BreathingState(status: $status, pattern: $pattern, currentCycle: $currentCycle, totalCycles: $totalCycles, currentPhaseIndex: $currentPhaseIndex, phaseRemainingSeconds: $phaseRemainingSeconds, totalElapsedSeconds: $totalElapsedSeconds, statusBeforePause: $statusBeforePause)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$BreathingStateImpl&&(identical(other.status, status) || other.status == status)&&(identical(other.pattern, pattern) || other.pattern == pattern)&&(identical(other.currentCycle, currentCycle) || other.currentCycle == currentCycle)&&(identical(other.totalCycles, totalCycles) || other.totalCycles == totalCycles)&&(identical(other.currentPhaseIndex, currentPhaseIndex) || other.currentPhaseIndex == currentPhaseIndex)&&(identical(other.phaseRemainingSeconds, phaseRemainingSeconds) || other.phaseRemainingSeconds == phaseRemainingSeconds)&&(identical(other.totalElapsedSeconds, totalElapsedSeconds) || other.totalElapsedSeconds == totalElapsedSeconds)&&(identical(other.statusBeforePause, statusBeforePause) || other.statusBeforePause == statusBeforePause));
}


@override
int get hashCode => Object.hash(runtimeType,status,pattern,currentCycle,totalCycles,currentPhaseIndex,phaseRemainingSeconds,totalElapsedSeconds,statusBeforePause);

/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$BreathingStateImplCopyWith<_$BreathingStateImpl> get copyWith => __$$BreathingStateImplCopyWithImpl<_$BreathingStateImpl>(this, _$identity);








}


abstract class _BreathingState extends BreathingState {
  const factory _BreathingState({required final  BreathingStatus status, required final  BreathingPattern pattern, required final  int currentCycle, required final  int totalCycles, required final  int currentPhaseIndex, required final  int phaseRemainingSeconds, required final  int totalElapsedSeconds, final  BreathingStatus? statusBeforePause}) = _$BreathingStateImpl;
  const _BreathingState._(): super._();

  

@override BreathingStatus get status;@override BreathingPattern get pattern;/// 1-based current cycle number.
@override int get currentCycle;@override int get totalCycles;/// Index into [pattern.phases] for the active phase.
@override int get currentPhaseIndex;/// Seconds remaining in the current phase.
@override int get phaseRemainingSeconds;/// Total seconds elapsed since exercise started.
@override int get totalElapsedSeconds;/// The active status before a pause, so we can resume correctly.
@override BreathingStatus? get statusBeforePause;
/// Create a copy of BreathingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$BreathingStateImplCopyWith<_$BreathingStateImpl> get copyWith => throw _privateConstructorUsedError;

}
