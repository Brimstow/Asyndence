import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/core/utils/either.dart';

/// Interface for persisting timer session data.
///
/// MVP uses in-memory stub. Future phases add real persistence.
abstract class TimerRepository {
  Future<Either<Failure, void>> saveSessionCount(int count);
  Future<Either<Failure, int>> loadSessionCount();
}
