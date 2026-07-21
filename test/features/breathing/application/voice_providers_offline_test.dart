import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/core/providers/auth_exports.dart';
import 'package:asyndence/core/providers/connectivity_provider.dart';
import 'package:asyndence/features/breathing/application/tts_runtime_providers.dart';
import 'package:asyndence/features/breathing/application/voice_providers.dart';
import 'package:asyndence/features/breathing/data/cartesia_voice_guidance_service.dart';
import 'package:asyndence/features/breathing/data/owner_voice_guidance_service.dart';
import 'package:asyndence/features/breathing/data/piper_voice_guidance_service.dart';
import 'package:asyndence/features/breathing/data/tts_cache.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';
import 'package:asyndence/features/settings/application/settings_notifier.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';

/// Settings notifier whose `build` returns a fixed [UserSettings].
class _StubSettingsNotifier extends SettingsNotifier {
  _StubSettingsNotifier(this._fixed);
  final UserSettings _fixed;
  @override
  Future<UserSettings> build() async => _fixed;
}

/// Mocktail-backed token storage. Voice service tests construct services
/// but never invoke them, so no method stubs are required.
class _MockTokenStorage extends Mock implements TokenStorage {}

void main() {
  // ---------------------------------------------------------------------------
  // Pure-function tests — platform mocked via debugDefaultTargetPlatformOverride.
  // ---------------------------------------------------------------------------
  group('resolveTtsProvider', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('passes through non-piper values unchanged', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(resolveTtsProvider('cartesia-proxy'), 'cartesia-proxy');
      expect(resolveTtsProvider('elevenlabs'), 'elevenlabs');
      expect(resolveTtsProvider('cartesia'), 'cartesia');
      expect(resolveTtsProvider('kokoro'), 'kokoro');
    });

    test('keeps "piper" on desktop platforms', () {
      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.linux,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(
          resolveTtsProvider('piper'),
          'piper',
          reason: 'Piper should stay piper on $platform',
        );
      }
    });

    test('rewrites "piper" to "cartesia-proxy" on iOS / Android / fuchsia', () {
      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.fuchsia,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(
          resolveTtsProvider('piper'),
          'cartesia-proxy',
          reason: 'Piper should fall back to cloud on $platform',
        );
      }
    });
  });

  group('supportsPiper', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('returns true on desktop platforms', () {
      for (final platform in [
        TargetPlatform.windows,
        TargetPlatform.macOS,
        TargetPlatform.linux,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(supportsPiper(), isTrue, reason: '$platform should support');
      }
    });

    test('returns false on mobile platforms', () {
      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.fuchsia,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        expect(supportsPiper(), isFalse,
            reason: '$platform should NOT support');
      }
    });
  });

  // ---------------------------------------------------------------------------
  // Provider integration — auto-degrade + platform-aware default.
  //
  // Runs in debug mode (kDebugMode is true under flutter test), exercising
  // the switch-statement branch of voiceGuidanceServiceProvider.
  // ---------------------------------------------------------------------------
  group('voiceGuidanceServiceProvider', () {
    late Directory tempDir;
    late TtsCache cache;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      tempDir = await Directory.systemTemp.createTemp('voice_offline_test_');
      cache = TtsCache(cacheDir: tempDir);
      await cache.initialize();
    });

    tearDown(() async {
      debugDefaultTargetPlatformOverride = null;
      await tempDir.delete(recursive: true);
    });

    /// Builds a container with the runtime overrides every voice service
    /// needs, plus a fixed connectivity stream and stub settings.
    ProviderContainer buildContainer({
      required bool isOnline,
      required UserSettings settings,
    }) =>
        ProviderContainer(overrides: [
          ttsCacheProvider.overrideWithValue(cache),
          ttsHttpClientProvider.overrideWithValue(http.Client()),
          piperPathsProvider.overrideWithValue((
            exePath: '/fake/piper.exe',
            modelPath: '/fake/model.onnx',
          )),
          insForgeConfigProvider.overrideWithValue(
            const InsForgeConfig(
              baseUrl: 'https://test.insforge.app',
              apiKey: 'test-key',
            ),
          ),
          tokenStorageProvider.overrideWithValue(_MockTokenStorage()),
          connectivityStreamProvider
              .overrideWith((ref) => Stream<bool>.value(isOnline)),
          settingsNotifierProvider
              .overrideWith(() => _StubSettingsNotifier(settings)),
        ]);

    test(
      '§ 4.3: cloud + offline + desktop → PiperVoiceGuidanceService',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        final container = buildContainer(
          isOnline: false,
          settings: const UserSettings(ttsProvider: 'cartesia-proxy'),
        );
        addTearDown(container.dispose);
        await container.read(settingsNotifierProvider.future);
        // Wait for the connectivityStreamProvider to seed its first value.
        await container.read(connectivityStreamProvider.future);

        final service = container.read(voiceGuidanceServiceProvider);
        expect(service, isA<PiperVoiceGuidanceService>());
      },
    );

    test(
      '§ 4.3: cloud + offline + iOS → cloud VoiceGuidanceService '
      '(no Piper available, toast handled by UI)',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        final container = buildContainer(
          isOnline: false,
          settings: const UserSettings(ttsProvider: 'cartesia-proxy'),
        );
        addTearDown(container.dispose);
        await container.read(settingsNotifierProvider.future);
        await container.read(connectivityStreamProvider.future);

        final service = container.read(voiceGuidanceServiceProvider);
        expect(service, isA<VoiceGuidanceService>());
        expect(service, isNot(isA<PiperVoiceGuidanceService>()));
        expect(service, isNot(isA<CartesiaVoiceGuidanceService>()));
        expect(service, isNot(isA<OwnerVoiceGuidanceService>()));
      },
    );

    test(
      '§ 4.1: persisted ttsProvider="piper" on iOS → cloud, not Piper',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        final container = buildContainer(
          isOnline: true,
          settings: const UserSettings(ttsProvider: 'piper'),
        );
        addTearDown(container.dispose);
        await container.read(settingsNotifierProvider.future);
        await container.read(connectivityStreamProvider.future);

        final service = container.read(voiceGuidanceServiceProvider);
        expect(service, isA<VoiceGuidanceService>());
        expect(service, isNot(isA<PiperVoiceGuidanceService>()));
      },
    );

    test(
      'cloud + online + desktop → cloud service (no degrade)',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        final container = buildContainer(
          isOnline: true,
          settings: const UserSettings(ttsProvider: 'cartesia-proxy'),
        );
        addTearDown(container.dispose);
        await container.read(settingsNotifierProvider.future);
        await container.read(connectivityStreamProvider.future);

        final service = container.read(voiceGuidanceServiceProvider);
        expect(service, isA<VoiceGuidanceService>());
        expect(service, isNot(isA<PiperVoiceGuidanceService>()));
      },
    );
  });
}
