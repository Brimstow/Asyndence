import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';

/// Validated duration in minutes. Guaranteed to be within
/// `minValue` and `maxValue`.
///
/// Use the factory `DurationMinutes.create` which returns
/// `Either<Failure, DurationMinutes>`.
/// This prevents invalid durations from propagating through the system.
class DurationMinutes {
  const DurationMinutes._(this.value);

  final int value;

  static const int minValue = 1;
  static const int maxValue = 240;

  /// Creates a validated [DurationMinutes]. Returns [Left(ValidationFailure)]
  /// if value is outside [minValue, maxValue].
  static Either<Failure, DurationMinutes> create(int minutes) {
    if (minutes < minValue) {
      return const Left(
        ValidationFailure('Duration', 'Must be at least $minValue minute'),
      );
    }
    if (minutes > maxValue) {
      return const Left(
        ValidationFailure('Duration', 'Must be at most $maxValue minutes'),
      );
    }
    return Right(DurationMinutes._(minutes));
  }

  int get inSeconds => value * 60;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DurationMinutes && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'DurationMinutes($value)';
}
