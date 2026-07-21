import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/features/settings/application/settings_notifier.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';

/// Tests for SettingsNotifier — covers every update* mutator including
/// clamping, whitelisting, and persistence round-trip via the real
/// SharedPrefsSettingsRepository on top of the in-memory mock store.
void main() {
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer();
    // Resolve sharedPreferencesProvider's future before SettingsNotifier reads
    // it via requireValue (settings_notifier.dart line 19).
    await container.read(sharedPreferencesProvider.future);
    await container.read(settingsNotifierProvider.future);
  });

  tearDown(() => container.dispose());

  SettingsNotifier notifier() =>
      container.read(settingsNotifierProvider.notifier);
  UserSettings current() =>
      container.read(settingsNotifierProvider).requireValue;

  group('build', () {
    test('returns default UserSettings when prefs is empty', () {
      expect(current(), const UserSettings());
    });

    test('returns persisted settings on subsequent reads', () async {
      await notifier().updateFocusMinutes(75);
      // Spin up a fresh container against the same SharedPreferences mock.
      final fresh = ProviderContainer();
      addTearDown(fresh.dispose);
      await fresh.read(sharedPreferencesProvider.future);
      final loaded = await fresh.read(settingsNotifierProvider.future);
      expect(loaded.focusMinutes, 75);
    });
  });

  group('integer mutators (no clamp)', () {
    test('updateFocusMinutes stores raw value', () async {
      await notifier().updateFocusMinutes(45);
      expect(current().focusMinutes, 45);
    });

    test('updateBreakMinutes stores raw value', () async {
      await notifier().updateBreakMinutes(7);
      expect(current().breakMinutes, 7);
    });
  });

  group('boolean mutators', () {
    test('updateAudioEnabled toggles flag', () async {
      await notifier().updateAudioEnabled(false);
      expect(current().audioEnabled, isFalse);
      await notifier().updateAudioEnabled(true);
      expect(current().audioEnabled, isTrue);
    });

    test('updateVisualCuesEnabled toggles flag', () async {
      await notifier().updateVisualCuesEnabled(false);
      expect(current().visualCuesEnabled, isFalse);
    });

    test('updateEnablePersonalPatterns toggles flag', () async {
      await notifier().updateEnablePersonalPatterns(true);
      expect(current().enablePersonalPatterns, isTrue);
    });

    test('updateBreakCommentaryEnabled toggles flag', () async {
      await notifier().updateBreakCommentaryEnabled(false);
      expect(current().breakCommentaryEnabled, isFalse);
    });
  });

  group('clamped mutators', () {
    test('updateAudioVolume clamps below 0', () async {
      await notifier().updateAudioVolume(-1.5);
      expect(current().audioVolume, 0.0);
    });

    test('updateAudioVolume clamps above 1', () async {
      await notifier().updateAudioVolume(2.0);
      expect(current().audioVolume, 1.0);
    });

    test('updateAudioVolume preserves valid value', () async {
      await notifier().updateAudioVolume(0.42);
      expect(current().audioVolume, 0.42);
    });

    test('updateWindDownSeconds clamps to [0, 300]', () async {
      await notifier().updateWindDownSeconds(-10);
      expect(current().windDownSeconds, 0);
      await notifier().updateWindDownSeconds(999);
      expect(current().windDownSeconds, 300);
      await notifier().updateWindDownSeconds(45);
      expect(current().windDownSeconds, 45);
    });

    test('updateRampUpSeconds clamps to [0, 180]', () async {
      await notifier().updateRampUpSeconds(-5);
      expect(current().rampUpSeconds, 0);
      await notifier().updateRampUpSeconds(500);
      expect(current().rampUpSeconds, 180);
      await notifier().updateRampUpSeconds(60);
      expect(current().rampUpSeconds, 60);
    });

    test('updateStructuredBreakMinutes clamps minimum at 1', () async {
      await notifier().updateStructuredBreakMinutes(0);
      expect(current().structuredBreakMinutes, 1);
    });

    test('updateStructuredBreakMinutes accepts mid-range value', () async {
      await notifier().updateStructuredBreakMinutes(15);
      expect(current().structuredBreakMinutes, 15);
    });
  });

  group('string mutators', () {
    test('updatePreferredBreathingPattern accepts named pattern', () async {
      await notifier().updatePreferredBreathingPattern('boxBreathing');
      expect(current().preferredBreathingPattern, 'boxBreathing');
    });

    test('updatePreferredBreathingPattern accepts null', () async {
      await notifier().updatePreferredBreathingPattern('boxBreathing');
      await notifier().updatePreferredBreathingPattern(null);
      expect(current().preferredBreathingPattern, isNull);
    });

    test('updateTtsProvider stores raw value', () async {
      await notifier().updateTtsProvider('cartesia');
      expect(current().ttsProvider, 'cartesia');
    });

    test('updateBreakMode stores raw value', () async {
      await notifier().updateBreakMode('free');
      expect(current().breakMode, 'free');
    });
  });

  group('updateBreakCommentaryTone — whitelist', () {
    test('accepts "clinical"', () async {
      await notifier().updateBreakCommentaryTone('clinical');
      expect(current().breakCommentaryTone, 'clinical');
    });

    test('accepts "coach"', () async {
      await notifier().updateBreakCommentaryTone('coach');
      expect(current().breakCommentaryTone, 'coach');
    });

    test('accepts "calm"', () async {
      await notifier().updateBreakCommentaryTone('calm');
      expect(current().breakCommentaryTone, 'calm');
    });

    test('rejects unknown value, falls back to "coach"', () async {
      await notifier().updateBreakCommentaryTone('shouty');
      expect(current().breakCommentaryTone, 'coach');
    });

    test('rejects empty string, falls back to "coach"', () async {
      await notifier().updateBreakCommentaryTone('');
      expect(current().breakCommentaryTone, 'coach');
    });
  });

  group('persistence', () {
    test('writes settings to SharedPreferences after every mutator', () async {
      await notifier().updateFocusMinutes(50);
      await notifier().updateBreakMinutes(8);
      await notifier().updateTtsProvider('elevenlabs');

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('user_settings');
      expect(raw, isNotNull);
      expect(raw, contains('"focusMinutes":50'));
      expect(raw, contains('"breakMinutes":8'));
      expect(raw, contains('"ttsProvider":"elevenlabs"'));
    });
  });
}
