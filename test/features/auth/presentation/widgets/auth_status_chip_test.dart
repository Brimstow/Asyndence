import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:asyndence/features/auth/application/auth_providers.dart';
import 'package:asyndence/features/auth/domain/entities/auth_user.dart';
import 'package:asyndence/features/auth/domain/repositories/auth_repository.dart';
import 'package:asyndence/features/auth/presentation/widgets/auth_status_chip.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  final testUser = AuthUser(
    id: 'user-1',
    email: 'test@example.com',
    displayName: 'Test User',
    createdAt: DateTime(2024, 1, 1),
  );

  setUp(() {
    mockRepo = MockAuthRepository();
    when(() => mockRepo.currentUser).thenReturn(null);
    when(() => mockRepo.restoreSession())
        .thenAnswer((_) async => const Right(null));
  });

  Widget buildWithGoRouter({AuthUser? user}) {
    if (user != null) {
      when(() => mockRepo.restoreSession())
          .thenAnswer((_) async => Right(user));
      when(() => mockRepo.currentUser).thenReturn(user);
    }

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: AuthStatusChip()),
        ),
        GoRoute(
          path: '/sign-in',
          builder: (_, __) => const Scaffold(body: Text('Sign In Page')),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockRepo),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  group('AuthStatusChip', () {
    testWidgets('shows Sign In button when unauthenticated', (tester) async {
      await tester.pumpWidget(buildWithGoRouter());
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);
    });

    testWidgets('shows user chip when authenticated', (tester) async {
      await tester.pumpWidget(buildWithGoRouter(user: testUser));
      await tester.pumpAndSettle();

      expect(find.text('Test User'), findsOneWidget);
    });

    testWidgets('shows email prefix when no displayName', (tester) async {
      final noNameUser = AuthUser(
        id: 'user-2',
        email: 'alice@example.com',
        createdAt: DateTime(2024, 1, 1),
      );

      await tester.pumpWidget(buildWithGoRouter(user: noNameUser));
      await tester.pumpAndSettle();

      expect(find.text('alice'), findsOneWidget);
    });

    testWidgets('Sign In button navigates to /sign-in', (tester) async {
      await tester.pumpWidget(buildWithGoRouter());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In Page'), findsOneWidget);
    });
  });
}
