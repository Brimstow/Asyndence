import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:pulse/core/domain/failures/failure.dart';
import 'package:pulse/features/auth/application/auth_notifier.dart';
import 'package:pulse/features/auth/application/auth_providers.dart';
import 'package:pulse/features/auth/domain/entities/auth_user.dart';
import 'package:pulse/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;
  late ProviderContainer container;

  final testUser = AuthUser(
    id: 'user-123',
    email: 'test@example.com',
    displayName: 'Test User',
    createdAt: DateTime(2024, 1, 1),
  );

  setUp(() {
    mockRepo = MockAuthRepository();

    // Default: no session to restore
    when(() => mockRepo.restoreSession())
        .thenAnswer((_) async => const Right(null));
    when(() => mockRepo.currentUser).thenReturn(null);

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('build (session restore)', () {
    test('returns null when no stored session', () async {
      // Wait for the notifier to build
      await container.read(authNotifierProvider.future);
      final state = container.read(authNotifierProvider);

      expect(state.valueOrNull, isNull);
    });

    test('returns user when session is restored', () async {
      when(() => mockRepo.restoreSession())
          .thenAnswer((_) async => Right(testUser));

      final restoreContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(restoreContainer.dispose);

      final user = await restoreContainer.read(authNotifierProvider.future);
      expect(user?.email, 'test@example.com');
    });

    test('returns null on restore failure (graceful)', () async {
      when(() => mockRepo.restoreSession()).thenAnswer(
        (_) async =>
            const Left(NetworkFailure(serverMessage: 'no network')),
      );

      final failContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(failContainer.dispose);

      final user = await failContainer.read(authNotifierProvider.future);
      expect(user, isNull);
    });
  });

  group('signIn', () {
    test('updates state on success', () async {
      await container.read(authNotifierProvider.future);

      when(() => mockRepo.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => Right(testUser));

      final notifier = container.read(authNotifierProvider.notifier);
      final result = await notifier.signIn(
        email: 'test@example.com',
        password: 'password',
      );

      expect(result.isRight(), isTrue);
      expect(container.read(authNotifierProvider).valueOrNull?.email,
          'test@example.com');
    });

    test('preserves null state on failure', () async {
      await container.read(authNotifierProvider.future);

      when(() => mockRepo.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => const Left(
            AuthFailure(reason: AuthFailureReason.invalidCredentials),
          ));

      final notifier = container.read(authNotifierProvider.notifier);
      final result = await notifier.signIn(
        email: 'test@example.com',
        password: 'wrong',
      );

      expect(result.isLeft(), isTrue);
      expect(container.read(authNotifierProvider).valueOrNull, isNull);
    });
  });

  group('signUp', () {
    test('updates state on success', () async {
      await container.read(authNotifierProvider.future);

      when(() => mockRepo.signUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
          )).thenAnswer((_) async => Right(testUser));

      final notifier = container.read(authNotifierProvider.notifier);
      final result = await notifier.signUp(
        email: 'test@example.com',
        password: 'password',
        name: 'Test User',
      );

      expect(result.isRight(), isTrue);
      expect(container.read(authNotifierProvider).valueOrNull?.id,
          'user-123');
    });
  });

  group('signInWithGoogle', () {
    test('updates state on success', () async {
      await container.read(authNotifierProvider.future);

      when(() => mockRepo.signInWithOAuth('google'))
          .thenAnswer((_) async => Right(testUser));

      final notifier = container.read(authNotifierProvider.notifier);
      final result = await notifier.signInWithGoogle();

      expect(result.isRight(), isTrue);
      expect(container.read(authNotifierProvider).valueOrNull?.email,
          'test@example.com');
    });

    test('preserves state on failure', () async {
      await container.read(authNotifierProvider.future);

      when(() => mockRepo.signInWithOAuth('google')).thenAnswer(
        (_) async => const Left(
          AuthFailure(reason: AuthFailureReason.unknown, detail: 'cancelled'),
        ),
      );

      final notifier = container.read(authNotifierProvider.notifier);
      final result = await notifier.signInWithGoogle();

      expect(result.isLeft(), isTrue);
      expect(container.read(authNotifierProvider).valueOrNull, isNull);
    });
  });

  group('signOut', () {
    test('clears state to null', () async {
      // Sign in first
      when(() => mockRepo.restoreSession())
          .thenAnswer((_) async => Right(testUser));

      final signedInContainer = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(signedInContainer.dispose);

      await signedInContainer.read(authNotifierProvider.future);
      expect(
        signedInContainer.read(authNotifierProvider).valueOrNull?.email,
        'test@example.com',
      );

      // Sign out
      when(() => mockRepo.signOut())
          .thenAnswer((_) async => const Right(null));

      await signedInContainer
          .read(authNotifierProvider.notifier)
          .signOut();

      expect(
        signedInContainer.read(authNotifierProvider).valueOrNull,
        isNull,
      );
    });
  });

  group('derived providers', () {
    test('currentUserProvider reflects auth state', () async {
      await container.read(authNotifierProvider.future);
      expect(container.read(currentUserProvider), isNull);
    });

    test('isAuthenticatedProvider reflects auth state', () async {
      await container.read(authNotifierProvider.future);
      expect(container.read(isAuthenticatedProvider), isFalse);
    });
  });
}
