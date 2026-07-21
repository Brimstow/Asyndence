import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'package:asyndence/core/data/entitlement/local_entitlement_service.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';
import 'package:asyndence/core/data/insforge/insforge_client.dart';
import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/data/sync/pull_applier.dart';
import 'package:asyndence/core/data/sync/sync_engine.dart';
import 'package:asyndence/core/data/sync/sync_providers.dart';
import 'package:asyndence/core/data/sync/sync_record.dart';
import 'package:asyndence/core/platform/ble_platform_initializer.dart';
import 'package:asyndence/core/platform/linux_platform_service.dart';
import 'package:asyndence/core/platform/macos_platform_service.dart';
import 'package:asyndence/core/platform/noop_platform_service.dart';
import 'package:asyndence/core/platform/platform_initializer.dart';
import 'package:asyndence/core/platform/platform_providers.dart';
import 'package:asyndence/core/platform/platform_service.dart';
import 'package:asyndence/core/platform/windows_platform_service.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/core/theme/app_theme.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_providers.dart';
import 'package:asyndence/features/ambient_sound/data/repositories/shared_preferences_ambient_repository.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/soloud_ambient_engine.dart';
import 'package:asyndence/features/auth/application/auth_providers.dart';
import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/data/datasources/local_biometric_datasource.dart';
import 'package:asyndence/features/biometric/data/encryption/encryption_key_manager.dart';
import 'package:asyndence/features/breathing/application/audio_providers.dart';
import 'package:asyndence/features/breathing/application/tts_runtime_providers.dart';
import 'package:asyndence/features/breathing/data/services/soloud_cue_service.dart';
import 'package:asyndence/features/breathing/data/tts_cache.dart';
import 'package:asyndence/features/recovery/application/recovery_providers.dart';
import 'package:asyndence/features/recovery/data/insforge_ai_recovery_service.dart';
import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/data/datasources/local_timer_session_datasource.dart';
import 'package:asyndence/hive_registrar.g.dart';
import 'package:asyndence/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final PlatformService service;
  if (Platform.isWindows) {
    service = WindowsPlatformService();
  } else if (Platform.isMacOS) {
    service = MacosPlatformService();
  } else if (Platform.isLinux) {
    service = LinuxPlatformService();
  } else {
    service = NoopPlatformService();
  }

  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    await windowManager.ensureInitialized();
  }
  await service.initialize();

  // Initialize Hive for local storage.
  final appDocDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocDir.path);
  Hive.registerAdapters(); // Registers all 4 adapters from hive_registrar.g.dart

  // Initialize datasources and services.
  final prefs = await SharedPreferences.getInstance();
  final entitlementService = LocalEntitlementService(prefs);
  debugPrint(
      'main: initial tier=${entitlementService.currentTier}, kDebugMode=$kDebugMode');
  // In debug builds, always override to Bio tier so all features (including
  // voice guidance) are available without manual tier override.
  if (kDebugMode && entitlementService.currentTier != ProductTier.bio) {
    await entitlementService.setTier(ProductTier.bio);
    debugPrint('main: tier after override=${entitlementService.currentTier}');
  }
  final timerSessionDatasource = LocalTimerSessionDatasource();
  await timerSessionDatasource.initialize();

  // Initialize biometric datasource (encrypted Hive boxes).
  final encryptionKeyManager = EncryptionKeyManager();
  final biometricDatasource = LocalBiometricDatasource(
    keyManager: encryptionKeyManager,
  );
  await biometricDatasource.initialize();

  // Initialize audio cue service for breathing exercises.
  final audioCueService = SoloudCueService();
  await audioCueService.initialize();

  // Ambient sound layer: SharedPreferences-backed settings repo + the
  // SoLoud-backed engine that shares the same runtime as the cue service.
  // The notifier itself drives initialize / dispose.
  final ambientRepository = SharedPreferencesAmbientRepository(prefs);
  final ambientEngine = SoLoudAmbientEngine();

  // Initialize InsForge client for backend communication.
  final insForgeConfig = InsForgeConfig.fromEnvironment();
  final tokenStorage = TokenStorage();
  final httpClient = http.Client();
  final insForgeClient = InsForgeClient(
    config: insForgeConfig,
    tokenStorage: tokenStorage,
    httpClient: httpClient,
  );

  // Initialize sync infrastructure (D5 outbox + sync engine).
  final syncRecordBox = await Hive.openBox<SyncRecord>('outbox');
  final outbox = Outbox(box: syncRecordBox);
  final pullApplier = createPullApplier(
    timerDatasource: timerSessionDatasource,
    biometricDatasource: biometricDatasource,
  );
  final syncEngine = SyncEngine(
    client: insForgeClient,
    outbox: outbox,
    prefs: prefs,
    pullApplier: pullApplier,
  );

  // Initialize BLE platform (check adapter availability).
  final bleInitResult = await BlePlatformInitializer.initialize();

  // Initialize D7: AI recovery service + voice guidance.
  final aiRecoveryService = InsForgeAiRecoveryService(
    config: insForgeConfig,
    tokenStorage: tokenStorage,
    httpClient: httpClient,
  );
  final ttsCache = TtsCache();
  await ttsCache.initialize();

  // Resolve Piper binary + model paths for the local-TTS backend. The
  // selection between providers (piper, elevenlabs, cartesia, cartesia-proxy,
  // kokoro) is made reactively by `voiceGuidanceServiceProvider` based on
  // the `UserSettings.ttsProvider` field, so this just feeds the runtime
  // dependencies into the provider scope.
  final piperExe =
      '${Directory.current.path}${Platform.pathSeparator}piper${Platform.pathSeparator}piper${Platform.pathSeparator}piper.exe';
  final piperModel =
      '${Directory.current.path}${Platform.pathSeparator}piper${Platform.pathSeparator}en_US-lessac-medium.onnx';

  runApp(
    ProviderScope(
      overrides: [
        platformServiceProvider.overrideWithValue(service),
        entitlementServiceProvider.overrideWithValue(entitlementService),
        localTimerSessionDatasourceProvider
            .overrideWithValue(timerSessionDatasource),
        localBiometricDatasourceProvider
            .overrideWith((_) async => biometricDatasource),
        audioCueServiceProvider.overrideWithValue(audioCueService),
        ambientSettingsRepositoryProvider.overrideWithValue(ambientRepository),
        ambientAudioEngineProvider.overrideWithValue(ambientEngine),
        insForgeConfigProvider.overrideWithValue(insForgeConfig),
        tokenStorageProvider.overrideWithValue(tokenStorage),
        insForgeClientProvider.overrideWithValue(insForgeClient),
        outboxProvider.overrideWithValue(outbox),
        syncEngineProvider.overrideWithValue(syncEngine),
        bleInitResultProvider.overrideWithValue(bleInitResult),
        recoveryRepositoryProvider.overrideWithValue(aiRecoveryService),
        ttsCacheProvider.overrideWithValue(ttsCache),
        ttsHttpClientProvider.overrideWithValue(httpClient),
        piperPathsProvider.overrideWithValue(
          (exePath: piperExe, modelPath: piperModel),
        ),
      ],
      child: const AsyndenceApp(),
    ),
  );
}

class AsyndenceApp extends StatelessWidget {
  const AsyndenceApp({super.key});

  @override
  Widget build(BuildContext context) => PlatformInitializer(
        child: MaterialApp.router(
          title: 'Asyndence',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          routerConfig: appRouter,
        ),
      );
}
