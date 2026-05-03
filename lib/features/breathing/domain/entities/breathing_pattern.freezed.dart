// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'breathing_pattern.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$BreathingPattern {

 BreathingPatternType get type => throw _privateConstructorUsedError; String get name => throw _privateConstructorUsedError; List<BreathingPhase> get phases => throw _privateConstructorUsedError; int get defaultCycles => throw _privateConstructorUsedError; String? get description => throw _privateConstructorUsedError; String? get attribution => throw _privateConstructorUsedError;







/// Create a copy of BreathingPattern
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$BreathingPatternCopyWith<BreathingPattern> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $BreathingPatternCopyWith<$Res>  {
  factory $BreathingPatternCopyWith(BreathingPattern value, $Res Function(BreathingPattern) then) = _$BreathingPatternCopyWithImpl<$Res, BreathingPattern>;
@useResult
$Res call({
 BreathingPatternType type, String name, List<BreathingPhase> phases, int defaultCycles, String? description, String? attribution
});



}

/// @nodoc
class _$BreathingPatternCopyWithImpl<$Res,$Val extends BreathingPattern> implements $BreathingPatternCopyWith<$Res> {
  _$BreathingPatternCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of BreathingPattern
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? name = null,Object? phases = null,Object? defaultCycles = null,Object? description = freezed,Object? attribution = freezed,}) {
  return _then(_value.copyWith(
type: null == type ? _value.type : type // ignore: cast_nullable_to_non_nullable
as BreathingPatternType,name: null == name ? _value.name : name // ignore: cast_nullable_to_non_nullable
as String,phases: null == phases ? _value.phases : phases // ignore: cast_nullable_to_non_nullable
as List<BreathingPhase>,defaultCycles: null == defaultCycles ? _value.defaultCycles : defaultCycles // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _value.description : description // ignore: cast_nullable_to_non_nullable
as String?,attribution: freezed == attribution ? _value.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String?,
  )as $Val);
}

}


/// @nodoc
abstract class _$$BreathingPatternImplCopyWith<$Res> implements $BreathingPatternCopyWith<$Res> {
  factory _$$BreathingPatternImplCopyWith(_$BreathingPatternImpl value, $Res Function(_$BreathingPatternImpl) then) = __$$BreathingPatternImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 BreathingPatternType type, String name, List<BreathingPhase> phases, int defaultCycles, String? description, String? attribution
});



}

/// @nodoc
class __$$BreathingPatternImplCopyWithImpl<$Res> extends _$BreathingPatternCopyWithImpl<$Res, _$BreathingPatternImpl> implements _$$BreathingPatternImplCopyWith<$Res> {
  __$$BreathingPatternImplCopyWithImpl(_$BreathingPatternImpl _value, $Res Function(_$BreathingPatternImpl) _then)
      : super(_value, _then);


/// Create a copy of BreathingPattern
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? name = null,Object? phases = null,Object? defaultCycles = null,Object? description = freezed,Object? attribution = freezed,}) {
  return _then(_$BreathingPatternImpl(
type: null == type ? _value.type : type // ignore: cast_nullable_to_non_nullable
as BreathingPatternType,name: null == name ? _value.name : name // ignore: cast_nullable_to_non_nullable
as String,phases: null == phases ? _value._phases : phases // ignore: cast_nullable_to_non_nullable
as List<BreathingPhase>,defaultCycles: null == defaultCycles ? _value.defaultCycles : defaultCycles // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _value.description : description // ignore: cast_nullable_to_non_nullable
as String?,attribution: freezed == attribution ? _value.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _$BreathingPatternImpl extends _BreathingPattern  {
  const _$BreathingPatternImpl({required this.type, required this.name, required final  List<BreathingPhase> phases, required this.defaultCycles, this.description, this.attribution}): _phases = phases,super._();

  

@override final  BreathingPatternType type;
@override final  String name;
 final  List<BreathingPhase> _phases;
@override List<BreathingPhase> get phases {
  if (_phases is EqualUnmodifiableListView) return _phases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phases);
}

@override final  int defaultCycles;
@override final  String? description;
@override final  String? attribution;

@override
String toString() {
  return 'BreathingPattern(type: $type, name: $name, phases: $phases, defaultCycles: $defaultCycles, description: $description, attribution: $attribution)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$BreathingPatternImpl&&(identical(other.type, type) || other.type == type)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._phases, _phases)&&(identical(other.defaultCycles, defaultCycles) || other.defaultCycles == defaultCycles)&&(identical(other.description, description) || other.description == description)&&(identical(other.attribution, attribution) || other.attribution == attribution));
}


@override
int get hashCode => Object.hash(runtimeType,type,name,const DeepCollectionEquality().hash(_phases),defaultCycles,description,attribution);

/// Create a copy of BreathingPattern
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$BreathingPatternImplCopyWith<_$BreathingPatternImpl> get copyWith => __$$BreathingPatternImplCopyWithImpl<_$BreathingPatternImpl>(this, _$identity);








}


abstract class _BreathingPattern extends BreathingPattern {
  const factory _BreathingPattern({required final  BreathingPatternType type, required final  String name, required final  List<BreathingPhase> phases, required final  int defaultCycles, final  String? description, final  String? attribution}) = _$BreathingPatternImpl;
  const _BreathingPattern._(): super._();

  

@override BreathingPatternType get type;@override String get name;@override List<BreathingPhase> get phases;@override int get defaultCycles;@override String? get description;@override String? get attribution;
/// Create a copy of BreathingPattern
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$BreathingPatternImplCopyWith<_$BreathingPatternImpl> get copyWith => throw _privateConstructorUsedError;

}
