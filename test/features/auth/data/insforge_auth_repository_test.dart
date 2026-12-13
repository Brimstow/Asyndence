import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:asyndence/core/data/insforge/desktop_oauth_handler.dart';
import 'package:asyndence/core/data/insforge/insforge_client.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/auth/data/insforge_auth_repository.dart';

class MockInsForgeClient extends Mock implements InsForgeClient {}

class MockTokenStorage extends Mock implements TokenStorage {}

class MockDesktopOAuthHandler extends Mock implements DesktopOAuthHandler {}

void main() {
  late MockInsForgeClient mockClient;
  late MockTokenStorage mockTokenStorage;
  late MockDesktopOAuthHandler mockOAuth;
  late InsForgeAuthRepository repository;

  // A valid JWT token for testing (payload: {"sub":"user-123","email":"test@example.com","name":"Test User","iat":1700000000})
  final testPayload = base64Url.encode(utf8.encode(jsonEncode({
    'sub': 'user-123',
    'email': 'test@example.com',
    'name': 'Test User',
    'iat': 1700000000,
  })));
  final testToken = 'header.$testPayload.signature';

  setUp(() {
    mockClient = MockInsForgeClient();
    mockTokenStorage = MockTokenStorage();
    mockOAuth = MockDesktopOAuthHandler();
    repository = InsForgeAuthRepository(
      client: mockClient,
      tokenStorage: mockTokenStorage,
      oauthHandler: mockOAuth,
    );
  });

  group('signIn', () {
    test('returns AuthUser on successful sign-in', () async {
      when(() => mockClient.post<Map<String, dynamic>>(
            any(),
            body: any(named: 'body'),
            fromJson: any(named: 'fromJson'),
          )).thenAnswer((_) async => Right({
            'access_token': testToken,
            'refresh_token': 'refresh_abc',
          }));
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});

      final result = await repository.signIn(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.id, 'user-123');
          expect(user.email, 'test@example.com');
          expect(user.displayName, 'Test User');
        },
      );

      verify(() => mockTokenStorage.saveTokens(
            accessToken: testToken,
            refreshToken: 'refresh_abc',
          )).called(1);
    });

    test('returns AuthFailure(invalidCredentials) on 401', () async {
      when(() => mockClient.post<Map<String, dynamic>>(
                any(),
                body: any(named: 'body'),
                fromJson: any(named: 'fromJson'),
              ))
          .thenAnswer((_) async => const Left(
              NetworkFailure(statusCode: 401, serverMessage: 'bad')));

      final result = await repository.signIn(
        email: 'test@example.com',
        password: 'wrong',
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<AuthFailure>());
          expect(
            (failure as AuthFailure).reason,
            AuthFailureReason.invalidCredentials,
          );
        },
        (_) => fail('Expected Left'),
      );
    });

    test('returns AuthFailure(emailNotVerified) on 403 with verify message',
        () async {
      when(() => mockClient.post<Map<String, dynamic>>(
                any(),
                body: any(named: 'body'),
                fromJson: any(named: 'fromJson'),
              ))
          .thenAnswer((_) async => const Left(NetworkFailure(
              statusCode: 403, serverMessage: 'Email not verified')));

      final result = await repository.signIn(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<AuthFailure>());
          expect(
            (failure as AuthFailure).reason,
            AuthFailureReason.emailNotVerified,
          );
        },
        (_) => fail('Expected Left'),
      );
    });
  });

  group('signUp', () {
    test('returns AuthFailure(accountExists) on 409', () async {
      when(() => mockClient.post<Map<String, dynamic>>(
                any(),
                body: any(named: 'body'),
                fromJson: any(named: 'fromJson'),
              ))
          .thenAnswer((_) async => const Left(
              NetworkFailure(statusCode: 409, serverMessage: 'exists')));

      final result = await repository.signUp(
        email: 'test@example.com',
        password: 'password123',
        name: 'Test',
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<AuthFailure>());
          expect(
            (failure as AuthFailure).reason,
            AuthFailureReason.accountExists,
          );
        },
        (_) => fail('Expected Left'),
      );
    });

    test('returns AuthFailure(weakPassword) on validation failure', () async {
      when(() => mockClient.post<Map<String, dynamic>>(
                any(),
                body: any(named: 'body'),
                fromJson: any(named: 'fromJson'),
              ))
          .thenAnswer((_) async =>
              const Left(ValidationFailure('password', 'too short')));

      final result = await repository.signUp(
        email: 'test@example.com',
        password: '12345',
        name: 'Test',
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) {
          expect(failure, isA<AuthFailure>());
          expect(
            (failure as AuthFailure).reason,
            AuthFailureReason.weakPassword,
          );
        },
        (_) => fail('Expected Left'),
      );
    });
  });

  group('signInWithOAuth', () {
    test('returns AuthUser on successful OAuth', () async {
      when(() => mockOAuth.authenticate('google')).thenAnswer(
        (_) async => OAuthTokens(
          accessToken: testToken,
          refreshToken: 'oauth_refresh',
        ),
      );
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});

      final result = await repository.signInWithOAuth('google');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.id, 'user-123');
          expect(user.email, 'test@example.com');
        },
      );
    });

    test('returns AuthFailure on OAuth exception', () async {
      when(() => mockOAuth.authenticate('google'))
          .thenThrow(Exception('Browser closed'));

      final result = await repository.signInWithOAuth('google');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<AuthFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('signOut', () {
    test('clears tokens and cached user', () async {
      when(() => mockClient.delete(any()))
          .thenAnswer((_) async => const Right(null));
      when(() => mockTokenStorage.clearTokens()).thenAnswer((_) async {});

      final result = await repository.signOut();

      expect(result.isRight(), isTrue);
      verify(() => mockTokenStorage.clearTokens()).called(1);
      expect(repository.currentUser, isNull);
    });
  });

  group('restoreSession', () {
    test('returns null when no tokens stored', () async {
      when(() => mockTokenStorage.hasTokens()).thenAnswer((_) async => false);

      final result = await repository.restoreSession();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) => expect(user, isNull),
      );
    });

    test('returns null (not error) when session validation fails', () async {
      when(() => mockTokenStorage.hasTokens()).thenAnswer((_) async => true);
      when(() => mockClient.get<Map<String, dynamic>>(
                any(),
                fromJson: any(named: 'fromJson'),
              ))
          .thenAnswer((_) async =>
              const Left(AuthFailure(reason: AuthFailureReason.tokenExpired)));
      when(() => mockTokenStorage.clearTokens()).thenAnswer((_) async {});

      final result = await repository.restoreSession();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) => expect(user, isNull),
      );
      verify(() => mockTokenStorage.clearTokens()).called(1);
    });
  });

  group('currentUser', () {
    test('is null before sign-in', () {
      expect(repository.currentUser, isNull);
    });
  });

  group('JWT decoding edge cases', () {
    test('malformed token with 2 parts returns fallback user', () async {
      const twoPartToken = 'header.payload'; // missing signature segment

      when(() => mockClient.post<Map<String, dynamic>>(
            any(),
            body: any(named: 'body'),
            fromJson: any(named: 'fromJson'),
          )).thenAnswer((_) async => const Right({
            'access_token': twoPartToken,
            'refresh_token': 'refresh',
          }));
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});

      final result = await repository.signIn(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.id, 'unknown');
          expect(user.email, 'unknown');
        },
      );
    });

    test('malformed token with 4+ parts returns fallback user', () async {
      const fourPartToken = 'a.b.c.d'; // extra segments

      when(() => mockClient.post<Map<String, dynamic>>(
            any(),
            body: any(named: 'body'),
            fromJson: any(named: 'fromJson'),
          )).thenAnswer((_) async => const Right({
            'access_token': fourPartToken,
            'refresh_token': 'refresh',
          }));
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});

      final result = await repository.signIn(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.id, 'unknown');
          expect(user.email, 'unknown');
        },
      );
    });

    test('token with empty claims uses fallback values', () async {
      // JWT with empty object {} as payload
      final emptyClaimsPayload = base64Url.encode(utf8.encode('{}'));
      final emptyClaimsToken = 'header.$emptyClaimsPayload.signature';

      when(() => mockClient.post<Map<String, dynamic>>(
            any(),
            body: any(named: 'body'),
            fromJson: any(named: 'fromJson'),
          )).thenAnswer((_) async => Right({
            'access_token': emptyClaimsToken,
            'refresh_token': 'refresh',
          }));
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});

      final result = await repository.signIn(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.id, 'unknown');
          expect(user.email, 'unknown');
          expect(user.displayName, isNull);
        },
      );
    });

    test('token payload requiring base64 padding (len%4==2) decodes correctly',
        () async {
      // Create a payload that, when base64url encoded, has length%4==2
      final payload = base64Url
          .encode(utf8.encode(jsonEncode({'sub': 'u1', 'email': 'a@b.c'})));
      // Strip trailing padding to simulate real JWT (JWTs omit padding)
      final unpadded = payload.replaceAll('=', '');
      final token = 'hdr.$unpadded.sig';

      when(() => mockClient.post<Map<String, dynamic>>(
            any(),
            body: any(named: 'body'),
            fromJson: any(named: 'fromJson'),
          )).thenAnswer((_) async => Right({
            'access_token': token,
            'refresh_token': 'refresh',
          }));
      when(() => mockTokenStorage.saveTokens(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
          )).thenAnswer((_) async {});

      final result = await repository.signIn(
        email: 'a@b.c',
        password: 'password123',
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (user) {
          expect(user.id, 'u1');
          expect(user.email, 'a@b.c');
        },
      );
    });

    test('token with no access_token in response returns AuthFailure',
        () async {
      when(() => mockClient.post<Map<String, dynamic>>(
            any(),
            body: any(named: 'body'),
            fromJson: any(named: 'fromJson'),
          )).thenAnswer((_) async => const Right({
            'refresh_token': 'refresh',
            // no access_token
          }));

      final result = await repository.signIn(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<AuthFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });
}
