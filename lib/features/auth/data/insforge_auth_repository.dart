import 'dart:convert';

import 'package:fpdart/fpdart.dart';

import 'package:pulse/core/data/insforge/desktop_oauth_handler.dart';
import 'package:pulse/core/data/insforge/insforge_client.dart';
import 'package:pulse/core/data/insforge/token_storage.dart';
import 'package:pulse/core/domain/failures/failure.dart';
import 'package:pulse/features/auth/domain/entities/auth_user.dart';
import 'package:pulse/features/auth/domain/repositories/auth_repository.dart';

/// InsForge-backed implementation of [AuthRepository].
///
/// Handles email/password and OAuth flows, token persistence,
/// and session restoration.
class InsForgeAuthRepository implements AuthRepository {
  InsForgeAuthRepository({
    required InsForgeClient client,
    required TokenStorage tokenStorage,
    required DesktopOAuthHandler oauthHandler,
  })  : _client = client,
        _tokenStorage = tokenStorage,
        _oauthHandler = oauthHandler;

  final InsForgeClient _client;
  final TokenStorage _tokenStorage;
  final DesktopOAuthHandler _oauthHandler;

  AuthUser? _cachedUser;

  @override
  AuthUser? get currentUser => _cachedUser;

  @override
  Future<Either<Failure, AuthUser>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final result = await _client.post<Map<String, dynamic>>(
      '/api/auth/users',
      body: {'email': email, 'password': password, 'name': name},
      fromJson: (json) => json,
    );

    return result.fold(
      (failure) => Left(_mapSignUpFailure(failure)),
      (_) async {
        // Auto sign-in after successful registration
        return signIn(email: email, password: password);
      },
    );
  }

  @override
  Future<Either<Failure, AuthUser>> signIn({
    required String email,
    required String password,
  }) async {
    final result = await _client.post<Map<String, dynamic>>(
      '/api/auth/sessions',
      body: {'email': email, 'password': password},
      fromJson: (json) => json,
    );

    return result.fold(
      (failure) => Left(_mapSignInFailure(failure)),
      (data) async {
        final accessToken = data['access_token'] as String?;
        final refreshToken = data['refresh_token'] as String?;

        if (accessToken == null) {
          return const Left(
            AuthFailure(
                reason: AuthFailureReason.unknown,
                detail: 'No token in response'),
          );
        }

        await _tokenStorage.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        final user = _decodeUserFromToken(accessToken);
        _cachedUser = user;
        return Right(user);
      },
    );
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithOAuth(String provider) async {
    try {
      final tokens = await _oauthHandler.authenticate(provider);

      await _tokenStorage.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );

      final user = _decodeUserFromToken(tokens.accessToken);
      _cachedUser = user;
      return Right(user);
    } on Exception catch (e) {
      return Left(
        AuthFailure(reason: AuthFailureReason.unknown, detail: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    _cachedUser = null;

    // Best-effort server sign-out (don't fail if network is down)
    await _client.delete('/api/auth/sessions/current');
    await _tokenStorage.clearTokens();

    return const Right(null);
  }

  @override
  Future<Either<Failure, AuthUser?>> restoreSession() async {
    final hasTokens = await _tokenStorage.hasTokens();
    if (!hasTokens) return const Right(null);

    final result = await _client.get<Map<String, dynamic>>(
      '/api/auth/sessions/current',
      fromJson: (json) => json,
    );

    return result.fold(
      (failure) {
        // If token expired, clear stored tokens
        if (failure is AuthFailure &&
            failure.reason == AuthFailureReason.tokenExpired) {
          _tokenStorage.clearTokens();
        }
        // Restoration failure is not fatal — return null (unauthenticated)
        return const Right(null);
      },
      (data) {
        final accessToken = data['access_token'] as String?;
        if (accessToken != null) {
          // Server returned refreshed tokens
          _tokenStorage.saveTokens(
            accessToken: accessToken,
            refreshToken: data['refresh_token'] as String?,
          );
          final user = _decodeUserFromToken(accessToken);
          _cachedUser = user;
          return Right(user);
        }

        // Session is valid, decode from stored token
        return _tokenStorage.getAccessToken().then((storedToken) {
          if (storedToken == null) return const Right(null);
          final user = _decodeUserFromToken(storedToken);
          _cachedUser = user;
          return Right<Failure, AuthUser?>(user);
        });
      },
    );
  }

  // ─── Private Helpers ──────────────────────────────────────────────

  /// Decode JWT payload (middle segment) without signature verification.
  /// Server validates signatures; client only reads claims.
  AuthUser _decodeUserFromToken(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      return AuthUser(
        id: 'unknown',
        email: 'unknown',
        createdAt: DateTime.now(),
      );
    }

    final payload = _decodeBase64Url(parts[1]);
    final claims = jsonDecode(payload) as Map<String, dynamic>;

    return AuthUser(
      id: (claims['sub'] ?? 'unknown') as String,
      email: (claims['email'] ?? 'unknown') as String,
      displayName: claims['name'] as String?,
      createdAt: claims['iat'] != null
          ? DateTime.fromMillisecondsSinceEpoch(
              (claims['iat'] as int) * 1000,
            )
          : DateTime.now(),
    );
  }

  String _decodeBase64Url(String encoded) {
    // Add padding if needed
    var padded = encoded;
    switch (padded.length % 4) {
      case 2:
        padded += '==';
      case 3:
        padded += '=';
    }
    return utf8.decode(base64Url.decode(padded));
  }

  Failure _mapSignUpFailure(Failure original) {
    if (original is NetworkFailure && original.statusCode == 409) {
      return const AuthFailure(reason: AuthFailureReason.accountExists);
    }
    if (original is ValidationFailure) {
      return const AuthFailure(reason: AuthFailureReason.weakPassword);
    }
    return original;
  }

  Failure _mapSignInFailure(Failure original) {
    if (original is AuthFailure) return original;
    if (original is NetworkFailure) {
      if (original.statusCode == 401) {
        return const AuthFailure(reason: AuthFailureReason.invalidCredentials);
      }
      if (original.statusCode == 403) {
        final msg = original.serverMessage?.toLowerCase() ?? '';
        if (msg.contains('verify') || msg.contains('verified')) {
          return const AuthFailure(reason: AuthFailureReason.emailNotVerified);
        }
        return AuthFailure(
          reason: AuthFailureReason.unknown,
          detail: original.serverMessage,
        );
      }
    }
    return original;
  }
}
