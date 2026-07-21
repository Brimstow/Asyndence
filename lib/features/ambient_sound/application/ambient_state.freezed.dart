// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ambient_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AmbientState {

 AmbientSettings get settings => throw _privateConstructorUsedError; AmbientTrackId get currentlyPlaying => throw _privateConstructorUsedError; bool get isInitialized => throw _privateConstructorUsedError; AmbientPhase? get activePhase => throw _privateConstructorUsedError; Failure? get lastError => throw _privateConstructorUsedError;







/// Create a copy of AmbientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$AmbientStateCopyWith<AmbientState> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $AmbientStateCopyWith<$Res>  {
  factory $AmbientStateCopyWith(AmbientState value, $Res Function(AmbientState) then) = _$AmbientStateCopyWithImpl<$Res, AmbientState>;
@useResult
$Res call({
 AmbientSettings settings, AmbientTrackId currentlyPlaying, bool isInitialized, AmbientPhase? activePhase, Failure? lastError
});


$AmbientSettingsCopyWith<$Res> get settings;
}

/// @nodoc
class _$AmbientStateCopyWithImpl<$Res,$Val extends AmbientState> implements $AmbientStateCopyWith<$Res> {
  _$AmbientStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of AmbientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? settings = null,Object? currentlyPlaying = null,Object? isInitialized = null,Object? activePhase = freezed,Object? lastError = freezed,}) {
  return _then(_value.copyWith(
settings: null == settings ? _value.settings : settings // ignore: cast_nullable_to_non_nullable
as AmbientSettings,currentlyPlaying: null == currentlyPlaying ? _value.currentlyPlaying : currentlyPlaying // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,isInitialized: null == isInitialized ? _value.isInitialized : isInitialized // ignore: cast_nullable_to_non_nullable
as bool,activePhase: freezed == activePhase ? _value.activePhase : activePhase // ignore: cast_nullable_to_non_nullable
as AmbientPhase?,lastError: freezed == lastError ? _value.lastError : lastError // ignore: cast_nullable_to_non_nullable
as Failure?,
  )as $Val);
}
/// Create a copy of AmbientState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AmbientSettingsCopyWith<$Res> get settings {
  
  return $AmbientSettingsCopyWith<$Res>(_value.settings, (value) {
    return _then(_value.copyWith(settings: value) as $Val);
  });
}
}


/// @nodoc
abstract class _$$AmbientStateImplCopyWith<$Res> implements $AmbientStateCopyWith<$Res> {
  factory _$$AmbientStateImplCopyWith(_$AmbientStateImpl value, $Res Function(_$AmbientStateImpl) then) = __$$AmbientStateImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 AmbientSettings settings, AmbientTrackId currentlyPlaying, bool isInitialized, AmbientPhase? activePhase, Failure? lastError
});


@override $AmbientSettingsCopyWith<$Res> get settings;
}

/// @nodoc
class __$$AmbientStateImplCopyWithImpl<$Res> extends _$AmbientStateCopyWithImpl<$Res, _$AmbientStateImpl> implements _$$AmbientStateImplCopyWith<$Res> {
  __$$AmbientStateImplCopyWithImpl(_$AmbientStateImpl _value, $Res Function(_$AmbientStateImpl) _then)
      : super(_value, _then);


/// Create a copy of AmbientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? settings = null,Object? currentlyPlaying = null,Object? isInitialized = null,Object? activePhase = freezed,Object? lastError = freezed,}) {
  return _then(_$AmbientStateImpl(
settings: null == settings ? _value.settings : settings // ignore: cast_nullable_to_non_nullable
as AmbientSettings,currentlyPlaying: null == currentlyPlaying ? _value.currentlyPlaying : currentlyPlaying // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,isInitialized: null == isInitialized ? _value.isInitialized : isInitialized // ignore: cast_nullable_to_non_nullable
as bool,activePhase: freezed == activePhase ? _value.activePhase : activePhase // ignore: cast_nullable_to_non_nullable
as AmbientPhase?,lastError: freezed == lastError ? _value.lastError : lastError // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

/// @nodoc


class _$AmbientStateImpl extends _AmbientState  {
  const _$AmbientStateImpl({required this.settings, required this.currentlyPlaying, required this.isInitialized, this.activePhase, this.lastError}): super._();

  

@override final  AmbientSettings settings;
@override final  AmbientTrackId currentlyPlaying;
@override final  bool isInitialized;
@override final  AmbientPhase? activePhase;
@override final  Failure? lastError;

@override
String toString() {
  return 'AmbientState(settings: $settings, currentlyPlaying: $currentlyPlaying, isInitialized: $isInitialized, activePhase: $activePhase, lastError: $lastError)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$AmbientStateImpl&&(identical(other.settings, settings) || other.settings == settings)&&(identical(other.currentlyPlaying, currentlyPlaying) || other.currentlyPlaying == currentlyPlaying)&&(identical(other.isInitialized, isInitialized) || other.isInitialized == isInitialized)&&(identical(other.activePhase, activePhase) || other.activePhase == activePhase)&&(identical(other.lastError, lastError) || other.lastError == lastError));
}


@override
int get hashCode => Object.hash(runtimeType,settings,currentlyPlaying,isInitialized,activePhase,lastError);

/// Create a copy of AmbientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$AmbientStateImplCopyWith<_$AmbientStateImpl> get copyWith => __$$AmbientStateImplCopyWithImpl<_$AmbientStateImpl>(this, _$identity);








}


abstract class _AmbientState extends AmbientState {
  const factory _AmbientState({required final  AmbientSettings settings, required final  AmbientTrackId currentlyPlaying, required final  bool isInitialized, final  AmbientPhase? activePhase, final  Failure? lastError}) = _$AmbientStateImpl;
  const _AmbientState._(): super._();

  

@override AmbientSettings get settings;@override AmbientTrackId get currentlyPlaying;@override bool get isInitialized;@override AmbientPhase? get activePhase;@override Failure? get lastError;
/// Create a copy of AmbientState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$AmbientStateImplCopyWith<_$AmbientStateImpl> get copyWith => throw _privateConstructorUsedError;

}
