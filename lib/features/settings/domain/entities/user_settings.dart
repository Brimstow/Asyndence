import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:pulse/core/constants/timer_defaults.dart';

part 'user_settings.freezed.dart';
part 'user_settings.g.dart';

/// Persisted user preferences for timer durations.
///
/// Serializable to JSON for SharedPreferences storage.
/// Sync fields are nullable — populated when the sync engine is active.
@freezed
abstract class UserSettings with _$UserSettings {
  const factory UserSettings({
    @Default(TimerDefaults.focusDurationMinutes) int focusMinutes,
    @Default(TimerDefaults.breakDurationMinutes) int breakMinutes,

    // Breathing & audio settings
    @Default(true) bool audioEnabled,
    @Default(true) bool visualCuesEnabled,
    @Default(0.7) double audioVolume,
    @Default(120) int windDownSeconds,
    @Default(60) int rampUpSeconds,
    String? preferredBreathingPattern,

    // Sync fields — nullable so existing code using const UserSettings() works.
    String? id,
    DateTime? updatedAt,
    String? deviceId,
    DateTime? serverUpdatedAt,
  }) = _UserSettings;

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
}
