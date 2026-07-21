import 'package:hive_ce/hive.dart';

import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

part 'timer_session_model.g.dart';

/// Hive model for persisting timer sessions.
///
/// TypeId 2 (0 = HrvReadingModel, 1 = BiometricSessionModel).
@HiveType(typeId: 2)
class TimerSessionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final DateTime? endTime;

  @HiveField(3)
  final int focusDurationSeconds;

  @HiveField(4)
  final int breakDurationSeconds;

  @HiveField(5)
  final int completedCycles;

  @HiveField(6)
  final String outcome;

  @HiveField(7)
  final String? deviceId;

  @HiveField(8)
  final bool synced;

  @HiveField(9)
  final DateTime createdAt;

  @HiveField(10)
  final DateTime updatedAt;

  @HiveField(11)
  final DateTime? serverUpdatedAt;

  TimerSessionModel({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.focusDurationSeconds,
    required this.breakDurationSeconds,
    required this.completedCycles,
    required this.outcome,
    this.deviceId,
    required this.synced,
    required this.createdAt,
    required this.updatedAt,
    this.serverUpdatedAt,
  });

  /// Convert domain entity to Hive model.
  factory TimerSessionModel.fromDomain(TimerSession session) =>
      TimerSessionModel(
        id: session.id,
        startTime: session.startTime,
        endTime: session.endTime,
        focusDurationSeconds: session.focusDurationSeconds,
        breakDurationSeconds: session.breakDurationSeconds,
        completedCycles: session.completedCycles,
        outcome: session.outcome.name,
        deviceId: session.deviceId,
        synced: session.synced,
        createdAt: session.createdAt,
        updatedAt: session.updatedAt,
        serverUpdatedAt: session.serverUpdatedAt,
      );

  /// Convert Hive model to domain entity.
  TimerSession toDomain() => TimerSession(
        id: id,
        startTime: startTime,
        endTime: endTime,
        focusDurationSeconds: focusDurationSeconds,
        breakDurationSeconds: breakDurationSeconds,
        completedCycles: completedCycles,
        outcome: SessionOutcome.values.firstWhere(
          (e) => e.name == outcome,
          orElse: () => SessionOutcome.abandoned,
        ),
        deviceId: deviceId,
        synced: synced,
        createdAt: createdAt,
        updatedAt: updatedAt,
        serverUpdatedAt: serverUpdatedAt,
      );

  @override
  String toString() =>
      'TimerSessionModel(id: $id, outcome: $outcome, cycles: $completedCycles)';
}
