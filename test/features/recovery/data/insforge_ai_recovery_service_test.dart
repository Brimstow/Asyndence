import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/recovery/data/insforge_ai_recovery_service.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';
import 'package:asyndence/features/recovery/domain/enums/recovery_type.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  late MockTokenStorage tokenStorage;
  const config = InsForgeConfig(
    baseUrl: 'https://test.insforge.app',
    apiKey: 'test-key',
  );
  const snapshot = BiometricSnapshot(
    avgRmssd: 45.0,
    hrvTrend: -0.15,
    sessionDurationMinutes: 25,
  );

  setUp(() {
    tokenStorage = MockTokenStorage();
    when(() => tokenStorage.getAccessToken())
        .thenAnswer((_) async => 'test-token');
  });

  InsForgeAiRecoveryService createService(http.Client client) =>
      InsForgeAiRecoveryService(
        config: config,
        tokenStorage: tokenStorage,
        httpClient: client,
      );

  group('InsForgeAiRecoveryService', () {
    test('returns AI recovery result on success', () async {
      final client = MockClient((request) async => http.Response(
            jsonEncode({
              'type': 'fullBreathing',
              'title': 'HRV Recovery',
              'description': 'Your HRV is declining. Take a longer break.',
              'durationSeconds': 300,
              'breathingPattern': 'breathing478',
              'breathingCycles': 5,
              'adaptiveBreakMultiplier': 1.35,
            }),
            200,
            headers: {'content-type': 'application/json'},
          ));

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 14,
        sessionCount: 2,
      );

      expect(result.isRight(), true);
      final aiResult = result.getOrElse((_) => throw Error());
      expect(aiResult.protocol.type, RecoveryType.fullBreathing);
      expect(aiResult.protocol.title, 'HRV Recovery');
      expect(aiResult.protocol.durationSeconds, 300);
      expect(aiResult.adaptiveBreakMultiplier, closeTo(1.35, 0.01));
    });

    test('sends correct request body', () async {
      Map<String, dynamic>? capturedBody;

      final client = MockClient((request) async {
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'type': 'shortBreathwork',
            'title': 'Test',
            'description': 'Test',
            'durationSeconds': 180,
            'breathingPattern': null,
            'breathingCycles': null,
            'adaptiveBreakMultiplier': 1.0,
          }),
          200,
        );
      });

      final service = createService(client);
      await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 3,
      );

      expect(capturedBody, isNotNull);
      expect(capturedBody!['avgRmssd'], 45.0);
      expect(capturedBody!['hrvTrend'], -0.15);
      expect(capturedBody!['sessionDurationMinutes'], 25);
      expect(capturedBody!['hour'], 10);
      expect(capturedBody!['sessionCount'], 3);
    });

    test('sends Authorization and apikey headers', () async {
      Map<String, String>? capturedHeaders;

      final client = MockClient((request) async {
        capturedHeaders = request.headers;
        return http.Response(
          jsonEncode({
            'type': 'microReset',
            'title': 'Quick',
            'description': 'Quick reset',
            'durationSeconds': 45,
            'breathingPattern': null,
            'breathingCycles': null,
            'adaptiveBreakMultiplier': 0.8,
          }),
          200,
        );
      });

      final service = createService(client);
      await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(capturedHeaders!['Authorization'], 'Bearer test-token');
      expect(capturedHeaders!['apikey'], 'test-key');
    });

    test('returns AuthFailure when no token', () async {
      when(() => tokenStorage.getAccessToken()).thenAnswer((_) async => null);
      final client = MockClient((_) async => http.Response('', 200));

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<AuthFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('returns AuthFailure on 401', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"Unauthorized"}', 401),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<AuthFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('returns NetworkFailure on 500', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"Internal server error"}', 500),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect((failure as NetworkFailure).statusCode, 500);
        },
        (_) => fail('Expected failure'),
      );
    });

    test('returns NetworkFailure on invalid JSON response', () async {
      final client = MockClient(
        (_) async => http.Response('not-json', 200),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure, isA<NetworkFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('clamps adaptive multiplier to valid range', () async {
      final client = MockClient((_) async => http.Response(
            jsonEncode({
              'type': 'fullBreathing',
              'title': 'Test',
              'description': 'Test',
              'durationSeconds': 300,
              'breathingPattern': 'breathing478',
              'breathingCycles': 5,
              'adaptiveBreakMultiplier': 5.0, // Exceeds max
            }),
            200,
          ));

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      final aiResult = result.getOrElse((_) => throw Error());
      expect(aiResult.adaptiveBreakMultiplier, 2.0); // Clamped to max
    });

    test('handles unknown recovery type gracefully', () async {
      final client = MockClient((_) async => http.Response(
            jsonEncode({
              'type': 'unknownType',
              'title': 'Test',
              'description': 'Test',
              'durationSeconds': 120,
              'breathingPattern': null,
              'breathingCycles': null,
              'adaptiveBreakMultiplier': 1.0,
            }),
            200,
          ));

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      final aiResult = result.getOrElse((_) => throw Error());
      expect(aiResult.protocol.type, RecoveryType.shortBreathwork);
    });

    // ── _extractMessage edge cases (exercised via non-200 responses) ──

    test('extracts error field from JSON error body', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"Rate limit exceeded"}', 429),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(
            (failure as NetworkFailure).serverMessage,
            'Rate limit exceeded',
          );
        },
        (_) => fail('Expected failure'),
      );
    });

    test('extracts message field when error field is absent', () async {
      final client = MockClient(
        (_) async => http.Response('{"message":"Service unavailable"}', 503),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(
            (failure as NetworkFailure).serverMessage,
            'Service unavailable',
          );
        },
        (_) => fail('Expected failure'),
      );
    });

    test('returns raw body when response is plain text (not JSON)', () async {
      final client = MockClient(
        (_) async => http.Response('Bad Gateway', 502),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect(
            (failure as NetworkFailure).serverMessage,
            'Bad Gateway',
          );
        },
        (_) => fail('Expected failure'),
      );
    });

    test('returns null message when error body is empty', () async {
      final client = MockClient(
        (_) async => http.Response('', 500),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          expect((failure as NetworkFailure).serverMessage, isNull);
        },
        (_) => fail('Expected failure'),
      );
    });

    test('handles malformed JSON in error body gracefully', () async {
      final client = MockClient(
        (_) async => http.Response('{not valid json', 500),
      );

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      expect(result.isLeft(), true);
      result.fold(
        (failure) {
          expect(failure, isA<NetworkFailure>());
          // Falls back to raw body since JSON parsing fails
          expect(
            (failure as NetworkFailure).serverMessage,
            '{not valid json',
          );
        },
        (_) => fail('Expected failure'),
      );
    });

    test('handles missing optional fields', () async {
      final client = MockClient((_) async => http.Response(
            jsonEncode({
              'type': 'microReset',
              'durationSeconds': 45,
              'adaptiveBreakMultiplier': 0.8,
            }),
            200,
          ));

      final service = createService(client);
      final result = await service.getPersonalizedRecovery(
        snapshot: snapshot,
        hour: 10,
        sessionCount: 0,
      );

      final aiResult = result.getOrElse((_) => throw Error());
      expect(aiResult.protocol.type, RecoveryType.microReset);
      expect(aiResult.protocol.title, RecoveryType.microReset.label);
      expect(aiResult.protocol.breathingPattern, isNull);
      expect(aiResult.protocol.breathingCycles, isNull);
    });
  });
}
