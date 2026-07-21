import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:asyndence/core/data/insforge/token_storage.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late TokenStorage tokenStorage;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    tokenStorage = TokenStorage(mockStorage);
  });

  group('saveTokens', () {
    test('saves access token', () async {
      when(() => mockStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'))).thenAnswer((_) async {});

      await tokenStorage.saveTokens(accessToken: 'access_123');

      verify(() => mockStorage.write(
            key: 'asyndence_access_token',
            value: 'access_123',
          )).called(1);
    });

    test('saves both tokens when refresh provided', () async {
      when(() => mockStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'))).thenAnswer((_) async {});

      await tokenStorage.saveTokens(
        accessToken: 'access_123',
        refreshToken: 'refresh_456',
      );

      verify(() => mockStorage.write(
            key: 'asyndence_access_token',
            value: 'access_123',
          )).called(1);
      verify(() => mockStorage.write(
            key: 'asyndence_refresh_token',
            value: 'refresh_456',
          )).called(1);
    });
  });

  group('getAccessToken', () {
    test('returns stored token', () async {
      when(() => mockStorage.read(key: 'asyndence_access_token'))
          .thenAnswer((_) async => 'stored_token');

      final result = await tokenStorage.getAccessToken();
      expect(result, 'stored_token');
    });

    test('returns null when no token stored', () async {
      when(() => mockStorage.read(key: 'asyndence_access_token'))
          .thenAnswer((_) async => null);

      final result = await tokenStorage.getAccessToken();
      expect(result, isNull);
    });
  });

  group('getRefreshToken', () {
    test('returns stored refresh token', () async {
      when(() => mockStorage.read(key: 'asyndence_refresh_token'))
          .thenAnswer((_) async => 'refresh_token');

      final result = await tokenStorage.getRefreshToken();
      expect(result, 'refresh_token');
    });
  });

  group('clearTokens', () {
    test('deletes both tokens', () async {
      when(() => mockStorage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await tokenStorage.clearTokens();

      verify(() => mockStorage.delete(key: 'asyndence_access_token')).called(1);
      verify(() => mockStorage.delete(key: 'asyndence_refresh_token')).called(1);
    });
  });

  group('hasTokens', () {
    test('returns true when access token exists', () async {
      when(() => mockStorage.read(key: 'asyndence_access_token'))
          .thenAnswer((_) async => 'some_token');

      final result = await tokenStorage.hasTokens();
      expect(result, isTrue);
    });

    test('returns false when no access token', () async {
      when(() => mockStorage.read(key: 'asyndence_access_token'))
          .thenAnswer((_) async => null);

      final result = await tokenStorage.hasTokens();
      expect(result, isFalse);
    });
  });
}
