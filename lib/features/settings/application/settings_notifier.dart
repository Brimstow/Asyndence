import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/constants/timer_defaults.dart';
import 'package:asyndence/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';
import 'package:asyndence/features/settings/domain/repositories/settings_repository.dart';

part 'settings_notifier.g.dart';

/// Provides the SharedPreferences instance.
@Riverpod(keepAlive: true)
Future<SharedPreferences> sharedPreferences(SharedPreferencesRef ref) =>
    SharedPreferences.getInstance();

/// Provides the settings repository.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(SettingsRepositoryRef ref) {
  final prefs = ref.watch(sharedPreferencesProvider).requireValue;
  return SharedPrefsSettingsRepository(prefs);
}

/// Manages loading and saving user settings.
///
/// AsyncNotifier because initial load is async (SharedPreferences).
@Riverpod(keepAlive: true)
class SettingsNotifier extends _$SettingsNotifier {
  @override
  Future<UserSettings> build() async {
    final repo = ref.watch(settingsRepositoryProvider);
    final result = await repo.load();
    return result.fold(
      (failure) => const UserSettings(),
      (settings) => settings,
    );
  }

  Future<void> updateFocusMinutes(int minutes) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(focusMinutes: minutes);
    await _persist(updated);
  }

  Future<void> updateBreakMinutes(int minutes) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(breakMinutes: minutes);
    await _persist(updated);
  }

  Future<void> updateAudioEnabled(bool enabled) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(audioEnabled: enabled);
    await _persist(updated);
  }

  Future<void> updateVisualCuesEnabled(bool enabled) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(visualCuesEnabled: enabled);
    await _persist(updated);
  }

  Future<void> updateAudioVolume(double volume) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(audioVolume: volume.clamp(0.0, 1.0));
    await _persist(updated);
  }

  Future<void> updateWindDownSeconds(int seconds) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(windDownSeconds: seconds.clamp(0, 300));
    await _persist(updated);
  }

  Future<void> updateRampUpSeconds(int seconds) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(rampUpSeconds: seconds.clamp(0, 180));
    await _persist(updated);
  }

  Future<void> updatePreferredBreathingPattern(String? pattern) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(preferredBreathingPattern: pattern);
    await _persist(updated);
  }

  Future<void> updateEnablePersonalPatterns(bool enabled) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(enablePersonalPatterns: enabled);
    await _persist(updated);
  }

  Future<void> updateTtsProvider(String provider) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(ttsProvider: provider);
    await _persist(updated);
  }

  Future<void> updateBreakMode(String mode) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(breakMode: mode);
    await _persist(updated);
  }

  Future<void> updateStructuredBreakMinutes(int minutes) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(
      structuredBreakMinutes:
          minutes.clamp(1, TimerDefaults.maxDurationMinutes),
    );
    await _persist(updated);
  }

  Future<void> updateBreakCommentaryEnabled(bool enabled) async {
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(breakCommentaryEnabled: enabled);
    await _persist(updated);
  }

  Future<void> updateBreakCommentaryTone(String tone) async {
    // Whitelist known tones — never persist a value the scheduler can't parse.
    final safeTone =
        const {'clinical', 'coach', 'calm'}.contains(tone) ? tone : 'coach';
    final current = state.valueOrNull ?? const UserSettings();
    final updated = current.copyWith(breakCommentaryTone: safeTone);
    await _persist(updated);
  }

  Future<void> _persist(UserSettings settings) async {
    state = AsyncData(settings);
    final repo = ref.read(settingsRepositoryProvider);
    await repo.save(settings);
  }
}
