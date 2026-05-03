// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recovery_protocol.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$RecoveryProtocol {

 RecoveryType get type => throw _privateConstructorUsedError; String get title => throw _privateConstructorUsedError; String get description => throw _privateConstructorUsedError; int get durationSeconds => throw _privateConstructorUsedError;/// The breathing pattern to use, or null for non-breathing recovery.
 BreathingPatternType? get breathingPattern => throw _privateConstructorUsedError;/// How many cycles to run, or null to use the pattern's default.
 int? get breathingCycles => throw _privateConstructorUsedError;







/// Create a copy of RecoveryProtocol
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$RecoveryProtocolCopyWith<RecoveryProtocol> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $RecoveryProtocolCopyWith<$Res>  {
  factory $RecoveryProtocolCopyWith(RecoveryProtocol value, $Res Function(RecoveryProtocol) then) = _$RecoveryProtocolCopyWithImpl<$Res, RecoveryProtocol>;
@useResult
$Res call({
 RecoveryType type, String title, String description, int durationSeconds, BreathingPatternType? breathingPattern, int? breathingCycles
});



}

/// @nodoc
class _$RecoveryProtocolCopyWithImpl<$Res,$Val extends RecoveryProtocol> implements $RecoveryProtocolCopyWith<$Res> {
  _$RecoveryProtocolCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of RecoveryProtocol
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? title = null,Object? description = null,Object? durationSeconds = null,Object? breathingPattern = freezed,Object? breathingCycles = freezed,}) {
  return _then(_value.copyWith(
type: null == type ? _value.type : type // ignore: cast_nullable_to_non_nullable
as RecoveryType,title: null == title ? _value.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _value.description : description // ignore: cast_nullable_to_non_nullable
as String,durationSeconds: null == durationSeconds ? _value.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,breathingPattern: freezed == breathingPattern ? _value.breathingPattern : breathingPattern // ignore: cast_nullable_to_non_nullable
as BreathingPatternType?,breathingCycles: freezed == breathingCycles ? _value.breathingCycles : breathingCycles // ignore: cast_nullable_to_non_nullable
as int?,
  )as $Val);
}

}


/// @nodoc
abstract class _$$RecoveryProtocolImplCopyWith<$Res> implements $RecoveryProtocolCopyWith<$Res> {
  factory _$$RecoveryProtocolImplCopyWith(_$RecoveryProtocolImpl value, $Res Function(_$RecoveryProtocolImpl) then) = __$$RecoveryProtocolImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 RecoveryType type, String title, String description, int durationSeconds, BreathingPatternType? breathingPattern, int? breathingCycles
});



}

/// @nodoc
class __$$RecoveryProtocolImplCopyWithImpl<$Res> extends _$RecoveryProtocolCopyWithImpl<$Res, _$RecoveryProtocolImpl> implements _$$RecoveryProtocolImplCopyWith<$Res> {
  __$$RecoveryProtocolImplCopyWithImpl(_$RecoveryProtocolImpl _value, $Res Function(_$RecoveryProtocolImpl) _then)
      : super(_value, _then);


/// Create a copy of RecoveryProtocol
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? title = null,Object? description = null,Object? durationSeconds = null,Object? breathingPattern = freezed,Object? breathingCycles = freezed,}) {
  return _then(_$RecoveryProtocolImpl(
type: null == type ? _value.type : type // ignore: cast_nullable_to_non_nullable
as RecoveryType,title: null == title ? _value.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _value.description : description // ignore: cast_nullable_to_non_nullable
as String,durationSeconds: null == durationSeconds ? _value.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,breathingPattern: freezed == breathingPattern ? _value.breathingPattern : breathingPattern // ignore: cast_nullable_to_non_nullable
as BreathingPatternType?,breathingCycles: freezed == breathingCycles ? _value.breathingCycles : breathingCycles // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class _$RecoveryProtocolImpl  implements _RecoveryProtocol {
  const _$RecoveryProtocolImpl({required this.type, required this.title, required this.description, required this.durationSeconds, this.breathingPattern, this.breathingCycles});

  

@override final  RecoveryType type;
@override final  String title;
@override final  String description;
@override final  int durationSeconds;
/// The breathing pattern to use, or null for non-breathing recovery.
@override final  BreathingPatternType? breathingPattern;
/// How many cycles to run, or null to use the pattern's default.
@override final  int? breathingCycles;

@override
String toString() {
  return 'RecoveryProtocol(type: $type, title: $title, description: $description, durationSeconds: $durationSeconds, breathingPattern: $breathingPattern, breathingCycles: $breathingCycles)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$RecoveryProtocolImpl&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.breathingPattern, breathingPattern) || other.breathingPattern == breathingPattern)&&(identical(other.breathingCycles, breathingCycles) || other.breathingCycles == breathingCycles));
}


@override
int get hashCode => Object.hash(runtimeType,type,title,description,durationSeconds,breathingPattern,breathingCycles);

/// Create a copy of RecoveryProtocol
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$RecoveryProtocolImplCopyWith<_$RecoveryProtocolImpl> get copyWith => __$$RecoveryProtocolImplCopyWithImpl<_$RecoveryProtocolImpl>(this, _$identity);








}


abstract class _RecoveryProtocol implements RecoveryProtocol {
  const factory _RecoveryProtocol({required final  RecoveryType type, required final  String title, required final  String description, required final  int durationSeconds, final  BreathingPatternType? breathingPattern, final  int? breathingCycles}) = _$RecoveryProtocolImpl;
  

  

@override RecoveryType get type;@override String get title;@override String get description;@override int get durationSeconds;/// The breathing pattern to use, or null for non-breathing recovery.
@override BreathingPatternType? get breathingPattern;/// How many cycles to run, or null to use the pattern's default.
@override int? get breathingCycles;
/// Create a copy of RecoveryProtocol
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$RecoveryProtocolImplCopyWith<_$RecoveryProtocolImpl> get copyWith => throw _privateConstructorUsedError;

}
