// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_history_notifier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;


final _privateConstructorUsedError = UnsupportedError('It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SessionHistoryState {

 List<TimerSession> get sessions => throw _privateConstructorUsedError; DateFilter get filter => throw _privateConstructorUsedError; bool get isLoading => throw _privateConstructorUsedError;







/// Create a copy of SessionHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
$SessionHistoryStateCopyWith<SessionHistoryState> get copyWith => throw _privateConstructorUsedError;

}

/// @nodoc
abstract class $SessionHistoryStateCopyWith<$Res>  {
  factory $SessionHistoryStateCopyWith(SessionHistoryState value, $Res Function(SessionHistoryState) then) = _$SessionHistoryStateCopyWithImpl<$Res, SessionHistoryState>;
@useResult
$Res call({
 List<TimerSession> sessions, DateFilter filter, bool isLoading
});



}

/// @nodoc
class _$SessionHistoryStateCopyWithImpl<$Res,$Val extends SessionHistoryState> implements $SessionHistoryStateCopyWith<$Res> {
  _$SessionHistoryStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

/// Create a copy of SessionHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessions = null,Object? filter = null,Object? isLoading = null,}) {
  return _then(_value.copyWith(
sessions: null == sessions ? _value.sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<TimerSession>,filter: null == filter ? _value.filter : filter // ignore: cast_nullable_to_non_nullable
as DateFilter,isLoading: null == isLoading ? _value.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,
  )as $Val);
}

}


/// @nodoc
abstract class _$$SessionHistoryStateImplCopyWith<$Res> implements $SessionHistoryStateCopyWith<$Res> {
  factory _$$SessionHistoryStateImplCopyWith(_$SessionHistoryStateImpl value, $Res Function(_$SessionHistoryStateImpl) then) = __$$SessionHistoryStateImplCopyWithImpl<$Res>;
@override @useResult
$Res call({
 List<TimerSession> sessions, DateFilter filter, bool isLoading
});



}

/// @nodoc
class __$$SessionHistoryStateImplCopyWithImpl<$Res> extends _$SessionHistoryStateCopyWithImpl<$Res, _$SessionHistoryStateImpl> implements _$$SessionHistoryStateImplCopyWith<$Res> {
  __$$SessionHistoryStateImplCopyWithImpl(_$SessionHistoryStateImpl _value, $Res Function(_$SessionHistoryStateImpl) _then)
      : super(_value, _then);


/// Create a copy of SessionHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessions = null,Object? filter = null,Object? isLoading = null,}) {
  return _then(_$SessionHistoryStateImpl(
sessions: null == sessions ? _value._sessions : sessions // ignore: cast_nullable_to_non_nullable
as List<TimerSession>,filter: null == filter ? _value.filter : filter // ignore: cast_nullable_to_non_nullable
as DateFilter,isLoading: null == isLoading ? _value.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _$SessionHistoryStateImpl  implements _SessionHistoryState {
  const _$SessionHistoryStateImpl({final  List<TimerSession> sessions = const [], this.filter = DateFilter.allTime, this.isLoading = false}): _sessions = sessions;

  

 final  List<TimerSession> _sessions;
@override@JsonKey() List<TimerSession> get sessions {
  if (_sessions is EqualUnmodifiableListView) return _sessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessions);
}

@override@JsonKey() final  DateFilter filter;
@override@JsonKey() final  bool isLoading;

@override
String toString() {
  return 'SessionHistoryState(sessions: $sessions, filter: $filter, isLoading: $isLoading)';
}


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _$SessionHistoryStateImpl&&const DeepCollectionEquality().equals(other._sessions, _sessions)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_sessions),filter,isLoading);

/// Create a copy of SessionHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@override
@pragma('vm:prefer-inline')
_$$SessionHistoryStateImplCopyWith<_$SessionHistoryStateImpl> get copyWith => __$$SessionHistoryStateImplCopyWithImpl<_$SessionHistoryStateImpl>(this, _$identity);








}


abstract class _SessionHistoryState implements SessionHistoryState {
  const factory _SessionHistoryState({final  List<TimerSession> sessions, final  DateFilter filter, final  bool isLoading}) = _$SessionHistoryStateImpl;
  

  

@override List<TimerSession> get sessions;@override DateFilter get filter;@override bool get isLoading;
/// Create a copy of SessionHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
_$$SessionHistoryStateImplCopyWith<_$SessionHistoryStateImpl> get copyWith => throw _privateConstructorUsedError;

}
