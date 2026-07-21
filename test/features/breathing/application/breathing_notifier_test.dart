import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/data/entitlement/local_entitlement_service.dart';
import 'package:asyndence/core/domain/entitlement/entitlement_service.dart';
import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/features/breathing/application/audio_providers.dart';
import 'package:asyndence/features/breathing/application/breathing_notifier.dart';
import 'package:asyndence/features/breathing/application/voice_providers.dart';
import 'package:asyndence/features/breathing/data/services/audio_cue_service.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:asyndence/features/settings/application/settings_notifier.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';

class MockAudioCueService extends Mock implements AudioCueService {}

class MockVoiceGuidanceService extends Mock implements VoiceGuidanceService {}

void main() {
  late ProviderContainer container;
  late MockAudioCueService mockAudio;

  setUpAll(() {
    registerFallbackValue(BreathingStatus.idle);
    registerFallbackValue(Uint8List(0));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    mockAudio = MockAudioCueService();
    // Stub all mock methods to avoid UnimplementedError.
    when(() => mockAudio.initialize()).thenAnswer((_) async {});
    when(() => mockAudio.playPhaseTransition(
          from: any(named: 'from'),
          to: any(named: 'to'),
        )).thenAnswer((_) async {});
    when(() => mockAudio.playSessionStart()).thenAnswer((_) async {});
    when(() => mockAudio.playSessionComplete()).thenAnswer((_) async {});
    when(() => mockAudio.playWindDownWarning()).thenAnswer((_) async {});
    when(() => mockAudio.playBytes(any())).thenAnswer((_) async {});
    when(() => mockAudio.setVolume(any())).thenAnswer((_) async {});
    when(() => mockAudio.dispose()).thenAnswer((_) async {});

    final prefs = await SharedPreferences.getInstance();
    final entitlementService = LocalEntitlementService(prefs);

    container = ProviderContainer(overrides: [
      audioCueServiceProvider.overrideWithValue(mockAudio),
      voiceGuidanceServiceProvider.overrideWithValue(null),
      entitlementServiceProvider.overrideWithValue(entitlementService),
    ]);
  });

  tearDown(() {
    // Stop any active exercise to cancel internal timers.
    final state = container.read(breathingNotifierProvider);
    if (state.isActive || state.status == BreathingStatus.paused) {
      container.read(breathingNotifierProvider.notifier).stop();
    }
    container.dispose();
  });

  group('initial state', () {
    test('starts with idle status', () {
      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.idle);
    });

    test('starts with boxBreathing pattern', () {
      final state = container.read(breathingNotifierProvider);
      expect(state.pattern.type, BreathingPatternType.boxBreathing);
    });

    test('starts with 0 elapsed seconds', () {
      final state = container.read(breathingNotifierProvider);
      expect(state.totalElapsedSeconds, 0);
    });
  });

  group('startExercise', () {
    test('transitions to inhaling', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.inhaling);
    });

    test('sets phase remaining to first phase duration', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.phaseRemainingSeconds, 4); // box breathing inhale = 4s
    });

    test('sets current cycle to 1', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.currentCycle, 1);
    });

    test('uses default cycles from pattern', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.totalCycles, 4); // boxBreathing default
    });

    test('overrides cycles when specified', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing(), cycles: 2);

      final state = container.read(breathingNotifierProvider);
      expect(state.totalCycles, 2);
    });

    test('changes pattern when starting with different one', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(resonanceBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.pattern.type, BreathingPatternType.resonanceBreathing);
    });

    test(
        'resonance breathing starts on inhale (skips no zero-duration at index 0)',
        () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(resonanceBreathing());

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.inhaling);
      expect(state.phaseRemainingSeconds, 5); // resonance inhale = 5s
    });

    test('plays session start audio cue', () async {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      // Fire-and-forget runs in a microtask. Wait for it.
      await Future<void>.delayed(Duration.zero);

      verify(() => mockAudio.playSessionStart()).called(1);
    });
  });

  group('pause', () {
    test('transitions from active to paused', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.paused);
    });

    test('preserves statusBeforePause', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();

      final state = container.read(breathingNotifierProvider);
      expect(state.statusBeforePause, BreathingStatus.inhaling);
    });
  });

  group('resume', () {
    test('restores status from before pause', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();
      container.read(breathingNotifierProvider.notifier).resume();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.inhaling);
    });

    test('clears statusBeforePause after resume', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();
      container.read(breathingNotifierProvider.notifier).resume();

      final state = container.read(breathingNotifierProvider);
      expect(state.statusBeforePause, isNull);
    });
  });

  group('skipPhase', () {
    test('advances to next phase', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      // Currently on inhale (index 0), skip to holdFull (index 1)
      container.read(breathingNotifierProvider.notifier).skipPhase();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.holdingFull);
      expect(state.currentPhaseIndex, 1);
    });

    test('plays phase transition audio cue on skip', () async {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      // Skip from inhale to holdFull.
      container.read(breathingNotifierProvider.notifier).skipPhase();

      await Future<void>.delayed(Duration.zero);

      verify(() => mockAudio.playPhaseTransition(
            from: BreathingStatus.inhaling,
            to: BreathingStatus.holdingFull,
          )).called(1);
    });
  });

  group('stop', () {
    test('returns to idle', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).stop();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.idle);
    });

    test('stop from paused returns to idle', () {
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());
      container.read(breathingNotifierProvider.notifier).pause();
      container.read(breathingNotifierProvider.notifier).stop();

      final state = container.read(breathingNotifierProvider);
      expect(state.status, BreathingStatus.idle);
    });
  });

  group('audio side effects', () {
    test('audioEnabled=false suppresses audio cues', () async {
      // Use a separate mock so calls from other containers don't leak.
      final noAudioMock = MockAudioCueService();
      when(() => noAudioMock.initialize()).thenAnswer((_) async {});
      when(() => noAudioMock.playPhaseTransition(
            from: any(named: 'from'),
            to: any(named: 'to'),
          )).thenAnswer((_) async {});
      when(() => noAudioMock.playSessionStart()).thenAnswer((_) async {});
      when(() => noAudioMock.playSessionComplete()).thenAnswer((_) async {});
      when(() => noAudioMock.playWindDownWarning()).thenAnswer((_) async {});
      when(() => noAudioMock.playBytes(any())).thenAnswer((_) async {});
      when(() => noAudioMock.setVolume(any())).thenAnswer((_) async {});
      when(() => noAudioMock.dispose()).thenAnswer((_) async {});

      final prefs = await SharedPreferences.getInstance();
      final containerNoAudio = ProviderContainer(overrides: [
        audioCueServiceProvider.overrideWithValue(noAudioMock),
        voiceGuidanceServiceProvider.overrideWithValue(null),
        entitlementServiceProvider.overrideWithValue(
          LocalEntitlementService(prefs),
        ),
        settingsNotifierProvider
            .overrideWith(() => _DisabledAudioSettingsNotifier()),
      ]);

      // Wait for settings to resolve (AsyncNotifier).
      await containerNoAudio.read(settingsNotifierProvider.future);

      containerNoAudio
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      await Future<void>.delayed(Duration.zero);

      verifyNever(() => noAudioMock.playSessionStart());
      verifyNever(() => noAudioMock.playPhaseTransition(
            from: any(named: 'from'),
            to: any(named: 'to'),
          ));

      containerNoAudio.dispose();
    });

    test('voice guidance is skipped when voice service is null', () async {
      // voiceGuidanceServiceProvider is already overridden with null.
      container
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      await Future<void>.delayed(Duration.zero);

      // Only the WAV cue should play, no TTS.
      verify(() => mockAudio.playSessionStart()).called(1);
      verifyNever(() => mockAudio.playBytes(any()));
    });

    test('voice guidance plays TTS when service is available and Bio tier',
        () async {
      final mockVoice = MockVoiceGuidanceService();
      when(() => mockVoice.preloadPhrases(any())).thenAnswer((_) async => 0);
      when(() => mockVoice.fetchAudio(any()))
          .thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));

      final containerBio = ProviderContainer(overrides: [
        audioCueServiceProvider.overrideWithValue(mockAudio),
        voiceGuidanceServiceProvider.overrideWithValue(mockVoice),
        entitlementServiceProvider.overrideWithValue(
          _BioEntitlementService(),
        ),
      ]);

      containerBio
          .read(breathingNotifierProvider.notifier)
          .startExercise(boxBreathing());

      // Wait for fire-and-forget chain: preload + playSessionStart.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      verify(() => mockVoice.preloadPhrases(any())).called(1);
      verify(() => mockAudio.playSessionStart()).called(1);

      containerBio.dispose();
    });
  });
}

/// A simple [EntitlementService] locked to Bio tier for voice guidance tests.
class _BioEntitlementService implements EntitlementService {
  @override
  ProductTier get currentTier => ProductTier.bio;

  @override
  Stream<ProductTier> get tierChanges => const Stream.empty();

  @override
  bool hasAccess(FeatureFlag feature) =>
      ProductTier.bio.includes(feature.requiredTier);
}

/// Settings notifier that returns audioEnabled = false.
class _DisabledAudioSettingsNotifier extends SettingsNotifier {
  @override
  Future<UserSettings> build() async => const UserSettings(audioEnabled: false);
}
