import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/core/utils/either.dart';
import 'package:asyndence/features/timer/domain/repositories/timer_repository.dart';

/// In-memory stub for MVP. No real persistence needed for session count yet.
class InMemoryTimerRepository implements TimerRepository {
  int _sessionCount = 0;

  @override
  Future<Either<Failure, void>> saveSessionCount(int count) async {
    _sessionCount = count;
    return const Right(null);
  }

  @override
  Future<Either<Failure, int>> loadSessionCount() async => Right(_sessionCount);
}
