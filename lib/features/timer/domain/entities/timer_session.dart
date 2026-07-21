import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

part 'timer_session.freezed.dart';
part 'timer_session.g.dart';

/// A persisted record of a timer session (focus + break cycle).
///
/// Distinct from [TimerState] which is the ephemeral state machine.
/// TimerSession is the durable record written to storage and synced
/// across devices.
@freezed
class TimerSession with _$TimerSession {
  const factory TimerSession({
    required String id,
    required DateTime startTime,
    DateTime? endTime,
    required int focusDurationSeconds,
    required int breakDurationSeconds,
    required int completedCycles,
    required SessionOutcome outcome,
    String? deviceId,
    @Default(false) bool synced,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? serverUpdatedAt,
  }) = _TimerSession;

  const TimerSession._();

  factory TimerSession.fromJson(Map<String, dynamic> json) =>
      _$TimerSessionFromJson(json);

  /// Whether this session is still running.
  bool get isActive => outcome == SessionOutcome.inProgress;

  /// Wall-clock duration of the session.
  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  /// Whether this session needs to be synced to the server.
  bool get needsSync => !synced;
}
