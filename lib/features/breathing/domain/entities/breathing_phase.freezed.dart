// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'breathing_phase.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BreathingPhase {

 BreathingPhaseType get type => throw _privateConstructorUsedError; int get durationSeconds => throw _privateConstructorUsedError;/// When true the phase has no fixed duration — the reducer counts UP and
/// only [BreathingEvent.skipPhase] advances past it.  Used for the WHM
/// retention hold where the user decides when to end.
 bool get isOpenEnded => throw _privateConstructorUsedError;







/// Create a copy of BreathingPhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$BreathingPhaseCopyWith<BreathingPhase> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $BreathingPhaseCopyWith<$Res>  {
  factory $BreathingPhaseCopyWith(BreathingPhase value, $Res Function(BreathingPhase) then) = _$BreathingPhaseCopyWithImpl<$Res, BreathingPhase>;
@useResult
$Res call({
 BreathingPhaseType type, int durationSeconds, bool isOpenEnded
});



}

/// @nodoc
class _$BreathingPhaseCopyWithImpl<$Res,$Val extends BreathingPhase> implements $BreathingPhaseCopyWith<$Res> {
  _$BreathingPhaseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of BreathingPhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? durationSeconds = null,Object? isOpenEnded = null,}) {
  return _then(_value.copyWith(
type: null == type ? _value.type : type // ignore: cast_nullable_to_non_nullable
as BreathingPhaseType,durationSeconds: null == durationSeconds ? _value.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,isOpenEnded: null == isOpenEnded ? _value.isOpenEnded : isOpenEnded // ignore: cast_nullable_to_non_nullable
as bool,
  )as $Val);
}

}


/// @nodoc
abstract class _$$BreathingPhaseImplCopyWith<$Res> implements $BreathingPhaseCopyWith<$Res> {
  factory _$$BreathingPhaseImplCopyWith(_$BreathingPhaseImpl value, $Res Function(_$BreathingPhaseImpl) then) = __$$BreathingPhaseImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 BreathingPhaseType type, int durationSeconds, bool isOpenEnded
});



}

/// @nodoc
class __$$BreathingPhaseImplCopyWithImpl<$Res> extends _$BreathingPhaseCopyWithImpl<$Res, _$BreathingPhaseImpl> implements _$$BreathingPhaseImplCopyWith<$Res> {
  __$$BreathingPhaseImplCopyWithImpl(_$BreathingPhaseImpl _value, $Res Function(_$BreathingPhaseImpl) _then)
      : super(_value, _then);


/// Create a copy of BreathingPhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? durationSeconds = null,Object? isOpenEnded = null,}) {
  return _then(_$BreathingPhaseImpl(
type: null == type ? _value.type : type // ignore: cast_nullable_to_non_nullable
as BreathingPhaseType,durationSeconds: null == durationSeconds ? _value.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,isOpenEnded: null == isOpenEnded ? _value.isOpenEnded : isOpenEnded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _$BreathingPhaseImpl extends _BreathingPhase  {
  const _$BreathingPhaseImpl({required this.type, required this.durationSeconds, this.isOpenEnded = false}): super._();

  

@override final  BreathingPhaseType type;
@override final  int durationSeconds;
/// When true the phase has no fixed duration — the reducer counts UP and
/// only [BreathingEvent.skipPhase] advances past it.  Used for the WHM
/// retention hold where the user decides when to end.
@override@JsonKey() final  bool isOpenEnded;

@override
String toString() {
  return 'BreathingPhase(type: $type, durationSeconds: $durationSeconds, isOpenEnded: $isOpenEnded)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$BreathingPhaseImpl&&(identical(other.type, type) || other.type == type)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.isOpenEnded, isOpenEnded) || other.isOpenEnded == isOpenEnded));
}


@override
int get hashCode => Object.hash(runtimeType,type,durationSeconds,isOpenEnded);

/// Create a copy of BreathingPhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$BreathingPhaseImplCopyWith<_$BreathingPhaseImpl> get copyWith => __$$BreathingPhaseImplCopyWithImpl<_$BreathingPhaseImpl>(this, _$identity);








}


abstract class _BreathingPhase extends BreathingPhase {
  const factory _BreathingPhase({required final  BreathingPhaseType type, required final  int durationSeconds, final  bool isOpenEnded}) = _$BreathingPhaseImpl;
  const _BreathingPhase._(): super._();

  

@override BreathingPhaseType get type;@override int get durationSeconds;/// When true the phase has no fixed duration — the reducer counts UP and
/// only [BreathingEvent.skipPhase] advances past it.  Used for the WHM
/// retention hold where the user decides when to end.
@override bool get isOpenEnded;
/// Create a copy of BreathingPhase
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$BreathingPhaseImplCopyWith<_$BreathingPhaseImpl> get copyWith => throw _privateConstructorUsedError;

}
