import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/data/insforge/desktop_oauth_handler.dart';
import 'package:asyndence/core/data/insforge/insforge_client.dart';
import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/features/auth/application/auth_notifier.dart';
import 'package:asyndence/features/auth/data/insforge_auth_repository.dart';
import 'package:asyndence/features/auth/domain/entities/auth_user.dart';
import 'package:asyndence/features/auth/domain/repositories/auth_repository.dart';

part 'auth_providers.g.dart';

/// Token storage — must be overridden in ProviderScope (main.dart).
final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => throw UnimplementedError(
    'tokenStorageProvider must be overridden in ProviderScope',
  ),
);

/// InsForge REST client — must be overridden in ProviderScope (main.dart).
final insForgeClientProvider = Provider<InsForgeClient>(
  (ref) => throw UnimplementedError(
    'insForgeClientProvider must be overridden in ProviderScope',
  ),
);

/// InsForge config — must be overridden in ProviderScope (main.dart).
final insForgeConfigProvider = Provider<InsForgeConfig>(
  (ref) => throw UnimplementedError(
    'insForgeConfigProvider must be overridden in ProviderScope',
  ),
);

/// Auth repository backed by InsForge.
@Riverpod(keepAlive: true)
AuthRepository authRepository(AuthRepositoryRef ref) {
  final client = ref.watch(insForgeClientProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final config = ref.watch(insForgeConfigProvider);
  final oauthHandler = DesktopOAuthHandler(config);

  return InsForgeAuthRepository(
    client: client,
    tokenStorage: tokenStorage,
    oauthHandler: oauthHandler,
  );
}

/// The currently authenticated user, or `null`.
@Riverpod(keepAlive: true)
AuthUser? currentUser(CurrentUserRef ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.valueOrNull;
}

/// Whether the user is authenticated.
@Riverpod(keepAlive: true)
bool isAuthenticated(IsAuthenticatedRef ref) =>
    ref.watch(currentUserProvider) != null;
