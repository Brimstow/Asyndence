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

/// Reason for authentication failure.
enum AuthFailureReason {
  invalidCredentials,
  emailNotVerified,
  tokenExpired,
  accountExists,
  weakPassword,
  unknown,
}

/// Network/HTTP request failures
class NetworkFailure extends Failure {
  const NetworkFailure({this.statusCode, this.serverMessage});

  final int? statusCode;
  final String? serverMessage;

  @override
  String get userMessage => statusCode == 429
      ? 'Too many requests. Please try again later.'
      : 'Unable to connect. Check your internet connection.';

  @override
  String toString() =>
      'NetworkFailure(statusCode: $statusCode, message: $serverMessage)';
}

/// Authentication failures (sign-in, token refresh, etc.)
class AuthFailure extends Failure {
  const AuthFailure({required this.reason, this.detail});

  final AuthFailureReason reason;
  final String? detail;

  @override
  String get userMessage => switch (reason) {
        AuthFailureReason.invalidCredentials =>
          'Invalid email or password.',
        AuthFailureReason.emailNotVerified =>
          'Please verify your email first.',
        AuthFailureReason.tokenExpired =>
          'Your session has expired. Please sign in again.',
        AuthFailureReason.accountExists =>
          'An account with this email already exists.',
        AuthFailureReason.weakPassword =>
          'Password is too weak. Use at least 6 characters.',
        AuthFailureReason.unknown => detail ?? 'Authentication failed.',
      };

  @override
  String toString() => 'AuthFailure($reason, detail: $detail)';
}

/// Data sync failures (upload/download/conflict)
class SyncFailure extends Failure {
  const SyncFailure({required this.message, this.tableName});

  final String message;
  final String? tableName;

  @override
  String get userMessage => 'Sync failed. Your data is safe locally.';

  @override
  String toString() => 'SyncFailure($message, table: $tableName)';
}
