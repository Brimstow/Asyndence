import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_id.freezed.dart';

/// Typed wrapper around a session identifier string.
///
/// Prevents stringly-typed confusion between session IDs and other strings.
@freezed
abstract class SessionId with _$SessionId {
  const factory SessionId(String value) = _SessionId;
}
