import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/breathing/data/services/audio_cue_service.dart';

part 'audio_providers.g.dart';

/// Provides the [AudioCueService] instance.
///
/// Must be overridden in [ProviderScope] with a pre-initialized instance.
/// Same pattern as [localTimerSessionDatasourceProvider].
@Riverpod(keepAlive: true)
AudioCueService audioCueService(AudioCueServiceRef ref) {
  throw UnimplementedError(
    'audioCueServiceProvider must be overridden in ProviderScope',
  );
}
