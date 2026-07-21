import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/auth/application/auth_providers.dart';
import 'package:asyndence/features/auth/domain/entities/auth_user.dart';
import 'package:asyndence/features/auth/domain/repositories/auth_repository.dart';

part 'auth_notifier.g.dart';

/// Manages authentication state for the app.
///
/// On startup, attempts to restore a session from stored tokens.
/// Provides sign-in, sign-up, OAuth, and sign-out operations.
///
/// Auth failure never blocks the app — unauthenticated state is
/// `AsyncData(null)`, and the timer works fine without sign-in.
@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  late AuthRepository _repo;

  @override
  Future<AuthUser?> build() async {
    _repo = ref.watch(authRepositoryProvider);

    final result = await _repo.restoreSession();
    return result.fold(
      (_) => null, // Restore failure is not fatal
      (user) => user,
    );
  }

  /// Sign in with email and password.
  Future<Either<Failure, AuthUser>> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    final result = await _repo.signIn(email: email, password: password);
    result.fold(
      (_) => state = AsyncData(state.valueOrNull),
      (user) => state = AsyncData(user),
    );
    return result;
  }

  /// Register a new account.
  Future<Either<Failure, AuthUser>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncLoading();

    final result = await _repo.signUp(
      email: email,
      password: password,
      name: name,
    );
    result.fold(
      (_) => state = AsyncData(state.valueOrNull),
      (user) => state = AsyncData(user),
    );
    return result;
  }

  /// Sign in with Google OAuth (opens browser on desktop).
  Future<Either<Failure, AuthUser>> signInWithGoogle() async {
    state = const AsyncLoading();

    final result = await _repo.signInWithOAuth('google');
    result.fold(
      (_) => state = AsyncData(state.valueOrNull),
      (user) => state = AsyncData(user),
    );
    return result;
  }

  /// Sign out and clear authentication state.
  Future<void> signOut() async {
    await _repo.signOut();
    state = const AsyncData(null);
  }
}
