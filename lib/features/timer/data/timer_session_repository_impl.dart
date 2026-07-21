import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/timer/data/datasources/local_timer_session_datasource.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/repositories/timer_session_repository.dart';

/// Hive-backed implementation of [TimerSessionRepository].
///
/// When an [Outbox] is provided, saves also queue the record for sync.
class TimerSessionRepositoryImpl implements TimerSessionRepository {
  TimerSessionRepositoryImpl(this._datasource, {Outbox? outbox})
      : _outbox = outbox;

  final LocalTimerSessionDatasource _datasource;
  final Outbox? _outbox;

  @override
  Future<Either<Failure, TimerSession>> save(TimerSession session) async {
    try {
      await _datasource.saveSession(session);
      // Queue for sync (fire-and-forget)
      _enqueueForSync(session);
      return Right(session);
    } on Exception catch (e, st) {
      return Left(
        DatabaseFailure(message: 'Failed to save session: $e', stackTrace: st),
      );
    }
  }

  @override
  Future<Either<Failure, TimerSession?>> getById(String id) async {
    try {
      final session = await _datasource.getSession(id);
      return Right(session);
    } on Exception catch (e, st) {
      return Left(
        DatabaseFailure(message: 'Failed to get session: $e', stackTrace: st),
      );
    }
  }

  @override
  Future<Either<Failure, List<TimerSession>>> getAll() async {
    try {
      final sessions = await _datasource.getAllSessions();
      return Right(sessions);
    } on Exception catch (e, st) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get sessions: $e',
          stackTrace: st,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<TimerSession>>> getInDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final sessions = await _datasource.getSessionsInRange(
        start: start,
        end: end,
      );
      return Right(sessions);
    } on Exception catch (e, st) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get sessions in range: $e',
          stackTrace: st,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> delete(String id) async {
    try {
      await _datasource.deleteSession(id);
      return const Right(null);
    } on Exception catch (e, st) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete session: $e',
          stackTrace: st,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteAll() async {
    try {
      await _datasource.clearAll();
      return const Right(null);
    } on Exception catch (e, st) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete all sessions: $e',
          stackTrace: st,
        ),
      );
    }
  }

  void _enqueueForSync(TimerSession session) {
    final outbox = _outbox;
    if (outbox == null) return;
    Future(() async {
      try {
        await outbox.add(
          tableName: 'timer_sessions',
          recordId: session.id,
          payload: session.toJson(),
        );
      } catch (e) {
        debugPrint('TimerSessionRepo: failed to enqueue for sync: $e');
      }
    });
  }
}
