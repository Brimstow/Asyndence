import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/core/utils/either.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';

/// Contract for persisting timer session records.
///
/// All methods return [Either] — callers never catch exceptions.
abstract interface class TimerSessionRepository {
  /// Upsert a session (create or update by id).
  Future<Either<Failure, TimerSession>> save(TimerSession session);

  /// Retrieve a single session by its id, or null if not found.
  Future<Either<Failure, TimerSession?>> getById(String id);

  /// Retrieve all sessions, newest first.
  Future<Either<Failure, List<TimerSession>>> getAll();

  /// Retrieve sessions whose [startTime] falls within the given range.
  Future<Either<Failure, List<TimerSession>>> getInDateRange(
    DateTime start,
    DateTime end,
  );

  /// Delete a single session by id.
  Future<Either<Failure, void>> delete(String id);

  /// Delete all sessions (user-initiated reset).
  Future<Either<Failure, void>> deleteAll();
}
