import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/providers/app_providers.dart';
import 'package:asyndence/core/providers/auth_exports.dart';
import 'package:asyndence/core/providers/connectivity_provider.dart';
import 'package:asyndence/features/breathing/application/tts_runtime_providers.dart';
import 'package:asyndence/features/breathing/data/cartesia_voice_guidance_service.dart';
import 'package:asyndence/features/breathing/data/kokoro_voice_guidance_service.dart';
import 'package:asyndence/features/breathing/data/owner_voice_guidance_service.dart';
import 'package:asyndence/features/breathing/data/piper_voice_guidance_service.dart';
import 'package:asyndence/features/breathing/data/tts_cache.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';

part 'voice_providers.g.dart';

/// Single source of truth for the active default Cartesia voice.
///
/// Until `UserSettings.voiceId` and the tier-gated dropdown ship
/// (see [docs/specs/voice-selection-tiered.md]), this constant is the
/// only place to change the default voice everyone hears — swap it here
/// and both the direct service and the proxy-routed service pick it up.
///
/// Cartesia voice IDs are 36-char UUIDs; verify any new ID against your
/// Cartesia account via `GET https://api.cartesia.ai/voices/`.
///
/// Current value: `Victoria — Refined Coordinator` (British feminine).
const kDefaultCartesiaVoiceId = 'dc30854e-e398-4579-9dc8-16f6cb2c19b9';

/// Resolves the persisted `ttsProvider` against the current platform.
///
/// Piper is desktop-only — it spawns the bundled `piper.exe` subprocess and
/// loads an ONNX model from disk. iOS, Android, and web cannot run it (App
/// Store / Play Store rules + no subprocess on web). If a Hive snapshot
/// from a desktop install is restored on mobile, or a fresh build defaults
/// to `'piper'` on a mobile platform, this helper routes around it without
/// mutating `UserSettings` — the user's stored preference is preserved if
/// they later move back to a Piper-capable platform.
///
/// See `docs/specs/voice-offline-strategy.md` § 4.1.
@visibleForTesting
String resolveTtsProvider(String stored) {
  if (stored != 'piper') return stored;
  if (kIsWeb) return 'cartesia-proxy';
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
    case TargetPlatform.android:
    case TargetPlatform.fuchsia:
      return 'cartesia-proxy';
    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
      return stored;
  }
}

/// True when the current platform can host the bundled Piper subprocess
/// (Windows / macOS / Linux). False for iOS, Android, web, fuchsia.
///
/// Used to gate the offline auto-degrade path (§ 4.3): cloud providers
/// fall back to Piper only when Piper is actually runnable.
@visibleForTesting
bool supportsPiper() {
  if (kIsWeb) return false;
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
    case TargetPlatform.android:
    case TargetPlatform.fuchsia:
      return false;
    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
      return true;
  }
}

/// Logical providers that require an internet connection to synthesize.
/// Used by the offline auto-degrade path (§ 4.3).
const _cloudProviders = {'elevenlabs', 'cartesia', 'cartesia-proxy'};

PiperVoiceGuidanceService _buildPiper(
  VoiceGuidanceServiceRef ref,
  TtsCache cache,
) {
  final paths = ref.watch(piperPathsProvider);
  return PiperVoiceGuidanceService(
    piperExePath: paths.exePath,
    modelPath: paths.modelPath,
    cache: cache,
    lengthScale: 1.1,
  );
}

/// Builds the active [VoiceGuidanceService] based on the user-selected
/// `ttsProvider` field of `UserSettings`.
///
/// Rebuilds automatically when the user changes the TTS provider in
/// settings — the provider does `ref.watch(userSettingsProvider.select(...))`,
/// so any change to the `ttsProvider` field invalidates this provider and
/// the next `ref.read` returns the new service instance.
///
/// In **production** builds, always returns the proxy-routed
/// [VoiceGuidanceService] (default backend = ElevenLabs on the proxy).
///
/// In **debug** builds, switches between five backends per the
/// settings selection:
///   - `piper`           local subprocess (default)
///   - `elevenlabs`      direct ElevenLabs cloud (debug only — key in binary)
///   - `cartesia`        direct Cartesia Sonic-3.5 cloud (debug only)
///   - `cartesia-proxy`  Cartesia routed through the InsForge tts-proxy
///   - `kokoro`          on-device ONNX (stub — see kokoro spec)
///
/// Runtime dependencies (`ttsCacheProvider`, `ttsHttpClientProvider`,
/// `piperPathsProvider`) MUST be overridden in `main.dart`.
@Riverpod(keepAlive: true)
VoiceGuidanceService? voiceGuidanceService(VoiceGuidanceServiceRef ref) {
  final cache = ref.watch(ttsCacheProvider);
  final httpClient = ref.watch(ttsHttpClientProvider);
  final config = ref.watch(insForgeConfigProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final isOnline = ref.watch(isOnlineProvider);

  if (!kDebugMode) {
    // Production path: proxy-routed, default backend (ElevenLabs).
    // Auto-degrade to Piper if the desktop user goes offline (§ 4.3).
    // Mobile/web offline keeps the cloud service — the call site logs
    // once at warn level on first failure (§ 4.5) and the breathing
    // screen surfaces a toast (§ 4.4).
    if (!isOnline && supportsPiper()) {
      debugPrint(
        'voiceGuidanceServiceProvider: production offline — degrading '
        'to Piper until connectivity returns',
      );
      return _buildPiper(ref, cache);
    }
    return VoiceGuidanceService(
      config: config,
      tokenStorage: tokenStorage,
      httpClient: httpClient,
      cache: cache,
      voiceId: kDefaultCartesiaVoiceId,
    );
  }

  final stored = ref.watch(
    userSettingsProvider.select((s) => s.ttsProvider),
  );
  final selection = resolveTtsProvider(stored);
  if (selection != stored) {
    debugPrint(
      'voiceGuidanceServiceProvider: stored="$stored" not supported on '
      'this platform, resolved to "$selection"',
    );
  } else {
    debugPrint('voiceGuidanceServiceProvider: building for "$selection"');
  }

  // Auto-degrade cloud → Piper on desktop when offline (§ 4.3).
  // The user's persisted choice is untouched; this provider rebuilds
  // when connectivity returns and the cloud service is restored.
  if (_cloudProviders.contains(selection) && !isOnline && supportsPiper()) {
    debugPrint(
      'voiceGuidanceServiceProvider: offline + "$selection" — degrading '
      'to Piper until connectivity returns',
    );
    return _buildPiper(ref, cache);
  }

  switch (selection) {
    case 'elevenlabs':
      return OwnerVoiceGuidanceService(
        httpClient: httpClient,
        cache: cache,
      );
    case 'cartesia':
      return CartesiaVoiceGuidanceService(
        httpClient: httpClient,
        cache: cache,
        voiceId: kDefaultCartesiaVoiceId,
      );
    case 'cartesia-proxy':
      return VoiceGuidanceService(
        config: config,
        tokenStorage: tokenStorage,
        httpClient: httpClient,
        cache: cache,
        provider: 'cartesia',
        voiceId: kDefaultCartesiaVoiceId,
      );
    case 'kokoro':
      return KokoroVoiceGuidanceService(cache: cache);
    case 'piper':
    default:
      return _buildPiper(ref, cache);
  }
}
