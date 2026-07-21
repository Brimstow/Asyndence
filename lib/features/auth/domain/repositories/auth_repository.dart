import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/auth/domain/entities/auth_user.dart';

/// Contract for authentication operations.
///
/// Implementations handle InsForge API communication, token storage,
/// and OAuth flows. All methods return [Either] — no exceptions escape.
abstract interface class AuthRepository {
  /// Register a new account with email/password.
  Future<Either<Failure, AuthUser>> signUp({
    required String email,
    required String password,
    required String name,
  });

  /// Sign in with email/password credentials.
  Future<Either<Failure, AuthUser>> signIn({
    required String email,
    required String password,
  });

  /// Authenticate via an OAuth provider (e.g., 'google', 'github').
  Future<Either<Failure, AuthUser>> signInWithOAuth(String provider);

  /// Sign out and clear stored tokens.
  Future<Either<Failure, void>> signOut();

  /// Attempt to restore a session from stored tokens.
  ///
  /// Returns the user if tokens are valid, `null` if no stored session
  /// (not an error), or [Left] if restoration failed unexpectedly.
  Future<Either<Failure, AuthUser?>> restoreSession();

  /// The currently authenticated user, or `null`.
  AuthUser? get currentUser;
}
