import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:pulse/core/constants/timer_defaults.dart';

part 'user_settings.freezed.dart';
part 'user_settings.g.dart';

/// Persisted user preferences for timer durations.
///
/// Serializable to JSON for SharedPreferences storage.
@freezed
abstract class UserSettings with _$UserSettings {
  const factory UserSettings({
    @Default(TimerDefaults.focusDurationMinutes) int focusMinutes,
    @Default(TimerDefaults.breakDurationMinutes) int breakMinutes,
  }) = _UserSettings;

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
}
