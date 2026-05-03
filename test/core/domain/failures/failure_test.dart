import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/core/domain/failures/failure.dart';

void main() {
  group('NetworkFailure', () {
    test('userMessage for rate limiting (429)', () {
      const failure = NetworkFailure(statusCode: 429);
      expect(failure.userMessage, contains('Too many requests'));
    });

    test('userMessage for general network error', () {
      const failure = NetworkFailure(statusCode: 500, serverMessage: 'oops');
      expect(failure.userMessage, contains('Unable to connect'));
    });

    test('toString includes status code and message', () {
      const failure =
          NetworkFailure(statusCode: 404, serverMessage: 'Not found');
      expect(failure.toString(), contains('404'));
      expect(failure.toString(), contains('Not found'));
    });
  });

  group('AuthFailure', () {
    test('userMessage for invalidCredentials', () {
      const failure =
          AuthFailure(reason: AuthFailureReason.invalidCredentials);
      expect(failure.userMessage, contains('Invalid email or password'));
    });

    test('userMessage for emailNotVerified', () {
      const failure =
          AuthFailure(reason: AuthFailureReason.emailNotVerified);
      expect(failure.userMessage, contains('verify your email'));
    });

    test('userMessage for tokenExpired', () {
      const failure = AuthFailure(reason: AuthFailureReason.tokenExpired);
      expect(failure.userMessage, contains('session has expired'));
    });

    test('userMessage for accountExists', () {
      const failure = AuthFailure(reason: AuthFailureReason.accountExists);
      expect(failure.userMessage, contains('already exists'));
    });

    test('userMessage for weakPassword', () {
      const failure = AuthFailure(reason: AuthFailureReason.weakPassword);
      expect(failure.userMessage, contains('too weak'));
    });

    test('userMessage for unknown with detail', () {
      const failure =
          AuthFailure(reason: AuthFailureReason.unknown, detail: 'custom');
      expect(failure.userMessage, 'custom');
    });

    test('userMessage for unknown without detail', () {
      const failure = AuthFailure(reason: AuthFailureReason.unknown);
      expect(failure.userMessage, 'Authentication failed.');
    });

    test('toString includes reason', () {
      const failure =
          AuthFailure(reason: AuthFailureReason.invalidCredentials);
      expect(failure.toString(), contains('invalidCredentials'));
    });
  });

  group('SyncFailure', () {
    test('userMessage is user-friendly', () {
      const failure =
          SyncFailure(message: 'timeout', tableName: 'timer_sessions');
      expect(failure.userMessage, contains('Sync failed'));
      expect(failure.userMessage, contains('safe locally'));
    });

    test('toString includes message and table', () {
      const failure =
          SyncFailure(message: 'conflict', tableName: 'user_settings');
      expect(failure.toString(), contains('conflict'));
      expect(failure.toString(), contains('user_settings'));
    });
  });
}
