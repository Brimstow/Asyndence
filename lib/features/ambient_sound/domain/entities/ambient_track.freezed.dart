// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ambient_track.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AmbientTrack {

 AmbientTrackId get id => throw _privateConstructorUsedError; String get displayName => throw _privateConstructorUsedError; String get assetPath => throw _privateConstructorUsedError; List<AmbientPhase> get compatiblePhases => throw _privateConstructorUsedError; String get attribution => throw _privateConstructorUsedError;







/// Create a copy of AmbientTrack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$AmbientTrackCopyWith<AmbientTrack> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $AmbientTrackCopyWith<$Res>  {
  factory $AmbientTrackCopyWith(AmbientTrack value, $Res Function(AmbientTrack) then) = _$AmbientTrackCopyWithImpl<$Res, AmbientTrack>;
@useResult
$Res call({
 AmbientTrackId id, String displayName, String assetPath, List<AmbientPhase> compatiblePhases, String attribution
});



}

/// @nodoc
class _$AmbientTrackCopyWithImpl<$Res,$Val extends AmbientTrack> implements $AmbientTrackCopyWith<$Res> {
  _$AmbientTrackCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of AmbientTrack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? assetPath = null,Object? compatiblePhases = null,Object? attribution = null,}) {
  return _then(_value.copyWith(
id: null == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,displayName: null == displayName ? _value.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,assetPath: null == assetPath ? _value.assetPath : assetPath // ignore: cast_nullable_to_non_nullable
as String,compatiblePhases: null == compatiblePhases ? _value.compatiblePhases : compatiblePhases // ignore: cast_nullable_to_non_nullable
as List<AmbientPhase>,attribution: null == attribution ? _value.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String,
  )as $Val);
}

}


/// @nodoc
abstract class _$$AmbientTrackImplCopyWith<$Res> implements $AmbientTrackCopyWith<$Res> {
  factory _$$AmbientTrackImplCopyWith(_$AmbientTrackImpl value, $Res Function(_$AmbientTrackImpl) then) = __$$AmbientTrackImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 AmbientTrackId id, String displayName, String assetPath, List<AmbientPhase> compatiblePhases, String attribution
});



}

/// @nodoc
class __$$AmbientTrackImplCopyWithImpl<$Res> extends _$AmbientTrackCopyWithImpl<$Res, _$AmbientTrackImpl> implements _$$AmbientTrackImplCopyWith<$Res> {
  __$$AmbientTrackImplCopyWithImpl(_$AmbientTrackImpl _value, $Res Function(_$AmbientTrackImpl) _then)
      : super(_value, _then);


/// Create a copy of AmbientTrack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? assetPath = null,Object? compatiblePhases = null,Object? attribution = null,}) {
  return _then(_$AmbientTrackImpl(
id: null == id ? _value.id : id // ignore: cast_nullable_to_non_nullable
as AmbientTrackId,displayName: null == displayName ? _value.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,assetPath: null == assetPath ? _value.assetPath : assetPath // ignore: cast_nullable_to_non_nullable
as String,compatiblePhases: null == compatiblePhases ? _value._compatiblePhases : compatiblePhases // ignore: cast_nullable_to_non_nullable
as List<AmbientPhase>,attribution: null == attribution ? _value.attribution : attribution // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _$AmbientTrackImpl extends _AmbientTrack  {
  const _$AmbientTrackImpl({required this.id, required this.displayName, required this.assetPath, required final  List<AmbientPhase> compatiblePhases, required this.attribution}): _compatiblePhases = compatiblePhases,super._();

  

@override final  AmbientTrackId id;
@override final  String displayName;
@override final  String assetPath;
 final  List<AmbientPhase> _compatiblePhases;
@override List<AmbientPhase> get compatiblePhases {
  if (_compatiblePhases is EqualUnmodifiableListView) return _compatiblePhases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_compatiblePhases);
}

@override final  String attribution;

@override
String toString() {
  return 'AmbientTrack(id: $id, displayName: $displayName, assetPath: $assetPath, compatiblePhases: $compatiblePhases, attribution: $attribution)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$AmbientTrackImpl&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.assetPath, assetPath) || other.assetPath == assetPath)&&const DeepCollectionEquality().equals(other._compatiblePhases, _compatiblePhases)&&(identical(other.attribution, attribution) || other.attribution == attribution));
}


@override
int get hashCode => Object.hash(runtimeType,id,displayName,assetPath,const DeepCollectionEquality().hash(_compatiblePhases),attribution);

/// Create a copy of AmbientTrack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$AmbientTrackImplCopyWith<_$AmbientTrackImpl> get copyWith => __$$AmbientTrackImplCopyWithImpl<_$AmbientTrackImpl>(this, _$identity);








}


abstract class _AmbientTrack extends AmbientTrack {
  const factory _AmbientTrack({required final  AmbientTrackId id, required final  String displayName, required final  String assetPath, required final  List<AmbientPhase> compatiblePhases, required final  String attribution}) = _$AmbientTrackImpl;
  const _AmbientTrack._(): super._();

  

@override AmbientTrackId get id;@override String get displayName;@override String get assetPath;@override List<AmbientPhase> get compatiblePhases;@override String get attribution;
/// Create a copy of AmbientTrack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$AmbientTrackImplCopyWith<_$AmbientTrackImpl> get copyWith => throw _privateConstructorUsedError;

}
