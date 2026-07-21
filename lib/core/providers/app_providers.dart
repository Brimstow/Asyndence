import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/settings/application/settings_notifier.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';

part 'app_providers.g.dart';

/// Shared provider for accessing user settings across features.
///
/// This provider acts as a facade to prevent cross-feature imports.
/// Features should import this provider instead of directly importing
/// from the settings feature.
///
/// Example usage:
/// ```dart
/// final settings = ref.watch(userSettingsProvider);
/// ```
@riverpod
UserSettings userSettings(UserSettingsRef ref) =>
    ref.watch(settingsNotifierProvider).valueOrNull ?? const UserSettings();

