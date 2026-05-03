import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

import 'package:pulse/core/data/insforge/insforge_client.dart';
import 'package:pulse/core/data/insforge/insforge_config.dart';
import 'package:pulse/core/data/insforge/token_storage.dart';
import 'package:pulse/core/domain/failures/failure.dart';

class MockHttpClient extends Mock implements http.Client {}

class MockTokenStorage extends Mock implements TokenStorage {}

class FakeBaseRequest extends Fake implements http.BaseRequest {}

void main() {
  late MockHttpClient mockHttp;
  late MockTokenStorage mockTokenStorage;
  late InsForgeClient client;

  const config = InsForgeConfig(
    baseUrl: 'https://test.insforge.app',
    apiKey: 'ik_test_key',
  );

  setUpAll(() {
    registerFallbackValue(FakeBaseRequest());
  });

  setUp(() {
    mockHttp = MockHttpClient();
    mockTokenStorage = MockTokenStorage();
    client = InsForgeClient(
      config: config,
      tokenStorage: mockTokenStorage,
      httpClient: mockHttp,
    );

    when(() => mockTokenStorage.getAccessToken())
        .thenAnswer((_) async => 'test_token');
    when(() => mockTokenStorage.getRefreshToken())
        .thenAnswer((_) async => null);
  });

  http.StreamedResponse _streamedResponse(int statusCode, String body) {
    final bytes = utf8.encode(body);
    return http.StreamedResponse(
      Stream.value(bytes),
      statusCode,
      headers: {'content-type': 'application/json'},
    );
  }

  group('GET requests', () {
    test('returns Right on 200 with parsed JSON', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(200, '{"name":"test"}'),
      );

      final result = await client.get<Map<String, dynamic>>(
        '/api/test',
        fromJson: (json) => json,
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (data) => expect(data['name'], 'test'),
      );
    });

    test('injects Authorization and apikey headers', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(200, '{}'),
      );

      await client.get<Map<String, dynamic>>(
        '/api/test',
        fromJson: (json) => json,
      );

      final captured =
          verify(() => mockHttp.send(captureAny())).captured.last
              as http.BaseRequest;
      expect(captured.headers['Authorization'], 'Bearer test_token');
      expect(captured.headers['apikey'], 'ik_test_key');
      expect(captured.headers['Content-Type'], 'application/json');
    });

    test('includes query parameters', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(200, '{}'),
      );

      await client.get<Map<String, dynamic>>(
        '/api/test',
        queryParams: {'limit': '10', 'offset': '0'},
        fromJson: (json) => json,
      );

      final captured =
          verify(() => mockHttp.send(captureAny())).captured.last
              as http.BaseRequest;
      expect(captured.url.queryParameters['limit'], '10');
      expect(captured.url.queryParameters['offset'], '0');
    });
  });

  group('POST requests', () {
    test('sends body as JSON', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(201, '{"id":"123"}'),
      );

      final result = await client.post<Map<String, dynamic>>(
        '/api/items',
        body: {'name': 'item1'},
        fromJson: (json) => json,
      );

      expect(result.isRight(), isTrue);

      final captured =
          verify(() => mockHttp.send(captureAny())).captured.last
              as http.Request;
      final sentBody = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(sentBody['name'], 'item1');
    });
  });

  group('upsert', () {
    test('sends POST with Prefer header', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(200, '{}'),
      );

      await client.upsert<Map<String, dynamic>>(
        'timer_sessions',
        {'id': 'abc', 'user_id': '123'},
        fromJson: (json) => json,
      );

      final captured =
          verify(() => mockHttp.send(captureAny())).captured.last
              as http.BaseRequest;
      expect(captured.url.path, '/api/database/records/timer_sessions');
      expect(captured.headers['Prefer'], 'resolution=merge-duplicates');
      expect(captured.method, 'POST');
    });
  });

  group('error mapping', () {
    test('400 returns NetworkFailure', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(400, '{"message":"bad request"}'),
      );

      final result = await client.get<void>('/api/bad');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect((failure as NetworkFailure).statusCode, 400);
        },
        (_) => fail('Expected Left'),
      );
    });

    test('422 returns ValidationFailure', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(422, '{"message":"invalid field"}'),
      );

      final result = await client.post<void>('/api/test', body: {});

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('500 returns NetworkFailure', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(500, '{"error":"internal"}'),
      );

      final result = await client.get<void>('/api/fail');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect((failure as NetworkFailure).statusCode, 500);
        },
        (_) => fail('Expected Left'),
      );
    });

    test('429 returns NetworkFailure with rate limit message', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(429, ''),
      );

      final result = await client.get<void>('/api/test');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(failure.userMessage, contains('Too many requests'));
        },
        (_) => fail('Expected Left'),
      );
    });

    test('SocketException returns NetworkFailure', () async {
      when(() => mockHttp.send(any()))
          .thenThrow(const SocketException('No network'));

      final result = await client.get<void>('/api/test');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(failure.userMessage, contains('Unable to connect'));
        },
        (_) => fail('Expected Left'),
      );
    });

    test('TimeoutException returns NetworkFailure', () async {
      when(() => mockHttp.send(any())).thenThrow(TimeoutException('timeout'));

      final result = await client.get<void>('/api/test');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect((failure as NetworkFailure).serverMessage,
              contains('timed out'));
        },
        (_) => fail('Expected Left'),
      );
    });
  });

  group('401 auto-refresh', () {
    test('retries after successful token refresh', () async {
      var callCount = 0;

      when(() => mockTokenStorage.getRefreshToken())
          .thenAnswer((_) async => 'refresh_token');
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});

      when(() => mockHttp.send(any())).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          // First call: 401
          return _streamedResponse(401, '{"message":"expired"}');
        } else if (callCount == 2) {
          // Refresh call: success
          return _streamedResponse(
            200,
            '{"access_token":"new_token","refresh_token":"new_refresh"}',
          );
        } else {
          // Retry: success
          return _streamedResponse(200, '{"data":"success"}');
        }
      });

      final result = await client.get<Map<String, dynamic>>(
        '/api/protected',
        fromJson: (json) => json,
      );

      expect(result.isRight(), isTrue);
      expect(callCount, 3);
      verify(() => mockTokenStorage.saveTokens(
            accessToken: 'new_token',
            refreshToken: 'new_refresh',
          )).called(1);
    });

    test('returns AuthFailure when refresh fails', () async {
      when(() => mockTokenStorage.getRefreshToken())
          .thenAnswer((_) async => 'refresh_token');

      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(401, '{"message":"expired"}'),
      );

      final result = await client.get<void>('/api/protected');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<AuthFailure>());
          expect(
            (failure as AuthFailure).reason,
            AuthFailureReason.tokenExpired,
          );
        },
        (_) => fail('Expected Left'),
      );
    });

    test('returns AuthFailure when no refresh token stored', () async {
      when(() => mockTokenStorage.getRefreshToken())
          .thenAnswer((_) async => null);

      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(401, ''),
      );

      final result = await client.get<void>('/api/protected');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<AuthFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('no token scenario', () {
    test('sends request without Authorization when no token', () async {
      when(() => mockTokenStorage.getAccessToken())
          .thenAnswer((_) async => null);
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(200, '{}'),
      );

      await client.get<Map<String, dynamic>>(
        '/api/public',
        fromJson: (json) => json,
      );

      final captured =
          verify(() => mockHttp.send(captureAny())).captured.last
              as http.BaseRequest;
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(captured.headers['apikey'], 'ik_test_key');
    });
  });

  group('DELETE requests', () {
    test('returns Right(null) on success', () async {
      when(() => mockHttp.send(any())).thenAnswer(
        (_) async => _streamedResponse(204, ''),
      );

      final result = await client.delete('/api/items/123');

      expect(result.isRight(), isTrue);
    });
  });
}
