import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/ambient_sound/domain/repositories/ambient_settings_repository.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/ambient_audio_engine.dart';

part 'ambient_providers.g.dart';

/// Provides the [AmbientSettingsRepository].
///
/// Must be overridden in [ProviderScope] with a concrete implementation
/// (e.g. [SharedPreferencesAmbientRepository]). Same pattern as
/// `audioCueServiceProvider`.
@Riverpod(keepAlive: true)
AmbientSettingsRepository ambientSettingsRepository(
  AmbientSettingsRepositoryRef ref,
) {
  throw UnimplementedError(
    'ambientSettingsRepositoryProvider must be overridden in ProviderScope',
  );
}

/// Provides the [AmbientAudioEngine].
///
/// Must be overridden in [ProviderScope] with a concrete implementation
/// (e.g. `SoLoudAmbientEngine` for production, `NoopAmbientEngine` for
/// tests).
@Riverpod(keepAlive: true)
AmbientAudioEngine ambientAudioEngine(
  AmbientAudioEngineRef ref,
) {
  throw UnimplementedError(
    'ambientAudioEngineProvider must be overridden in ProviderScope',
  );
}
