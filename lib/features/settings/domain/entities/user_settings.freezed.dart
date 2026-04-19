// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) {
return _UserSettings.fromJson(json);
}

/// @nodoc
mixin _$UserSettings {

 int get focusMinutes => throw _privateConstructorUsedError; int get breakMinutes => throw _privateConstructorUsedError;






/// Serializes this UserSettings to a JSON map.
Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$UserSettingsCopyWith<UserSettings> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $UserSettingsCopyWith<$Res>  {
  factory $UserSettingsCopyWith(UserSettings value, $Res Function(UserSettings) then) = _$UserSettingsCopyWithImpl<$Res, UserSettings>;
@useResult
$Res call({
 int focusMinutes, int breakMinutes
});



}

/// @nodoc
class _$UserSettingsCopyWithImpl<$Res,$Val extends UserSettings> implements $UserSettingsCopyWith<$Res> {
  _$UserSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? focusMinutes = null,Object? breakMinutes = null,}) {
  return _then(_value.copyWith(
focusMinutes: null == focusMinutes ? _value.focusMinutes : focusMinutes // ignore: cast_nullable_to_non_nullable
as int,breakMinutes: null == breakMinutes ? _value.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int,
  )as $Val);
}

}


/// @nodoc
abstract class _$$UserSettingsImplCopyWith<$Res> implements $UserSettingsCopyWith<$Res> {
  factory _$$UserSettingsImplCopyWith(_$UserSettingsImpl value, $Res Function(_$UserSettingsImpl) then) = __$$UserSettingsImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 int focusMinutes, int breakMinutes
});



}

/// @nodoc
class __$$UserSettingsImplCopyWithImpl<$Res> extends _$UserSettingsCopyWithImpl<$Res, _$UserSettingsImpl> implements _$$UserSettingsImplCopyWith<$Res> {
  __$$UserSettingsImplCopyWithImpl(_$UserSettingsImpl _value, $Res Function(_$UserSettingsImpl) _then)
      : super(_value, _then);


/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? focusMinutes = null,Object? breakMinutes = null,}) {
  return _then(_$UserSettingsImpl(
focusMinutes: null == focusMinutes ? _value.focusMinutes : focusMinutes // ignore: cast_nullable_to_non_nullable
as int,breakMinutes: null == breakMinutes ? _value.breakMinutes : breakMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class _$UserSettingsImpl  implements _UserSettings {
  const _$UserSettingsImpl({this.focusMinutes = TimerDefaults.focusDurationMinutes, this.breakMinutes = TimerDefaults.breakDurationMinutes});

  factory _$UserSettingsImpl.fromJson(Map<String, dynamic> json) => _$$UserSettingsImplFromJson(json);

@override@JsonKey() final  int focusMinutes;
@override@JsonKey() final  int breakMinutes;

@override
String toString() {
  return 'UserSettings(focusMinutes: $focusMinutes, breakMinutes: $breakMinutes)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$UserSettingsImpl&&(identical(other.focusMinutes, focusMinutes) || other.focusMinutes == focusMinutes)&&(identical(other.breakMinutes, breakMinutes) || other.breakMinutes == breakMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,focusMinutes,breakMinutes);

/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$UserSettingsImplCopyWith<_$UserSettingsImpl> get copyWith => __$$UserSettingsImplCopyWithImpl<_$UserSettingsImpl>(this, _$identity);







@override
Map<String, dynamic> toJson() {
  return _$$UserSettingsImplToJson(this, );
}
}


abstract class _UserSettings implements UserSettings {
  const factory _UserSettings({final  int focusMinutes, final  int breakMinutes}) = _$UserSettingsImpl;
  

  factory _UserSettings.fromJson(Map<String, dynamic> json) = _$UserSettingsImpl.fromJson;

@override int get focusMinutes;@override int get breakMinutes;
/// Create a copy of UserSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$UserSettingsImplCopyWith<_$UserSettingsImpl> get copyWith => throw _privateConstructorUsedError;

}
