/// Sealed failure hierarchy for structured error handling.
///
/// All expected error paths return [Either<Failure, T>] instead of
/// throwing exceptions. Presentation layer maps failures to user messages.
sealed class Failure {
  const Failure();

  String get userMessage;
}

/// Local storage read/write failures (SharedPreferences, etc.)
class StorageFailure extends Failure {
  const StorageFailure([this.detail]);

  final String? detail;

  @override
  String get userMessage => 'Unable to save your settings. Please try again.';

  @override
  String toString() => 'StorageFailure($detail)';
}

/// Input validation failures (invalid duration, out-of-range values)
class ValidationFailure extends Failure {
  const ValidationFailure(this.field, this.reason);

  final String field;
  final String reason;

  @override
  String get userMessage => '$field: $reason';

  @override
  String toString() => 'ValidationFailure($field: $reason)';
}

/// Biometric device connection/communication failures
class DeviceFailure extends Failure {
  const DeviceFailure({required this.message, this.stackTrace});

  final String message;
  final StackTrace? stackTrace;

  @override
  String get userMessage => 'Device error: $message';

  @override
  String toString() => 'DeviceFailure($message)';
}

/// Database/storage operation failures
class DatabaseFailure extends Failure {
  const DatabaseFailure({required this.message, this.stackTrace});

  final String message;
  final StackTrace? stackTrace;

  @override
  String get userMessage => 'Storage error: $message';

  @override
  String toString() => 'DatabaseFailure($message)';
}
