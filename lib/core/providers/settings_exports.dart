/// Re-exports settings application-layer symbols for cross-feature use.
///
/// Other features should import from here rather than directly from
/// `features/settings/` to comply with feature-isolation enforcement (Gate 4).
///
/// For pure read access prefer `userSettingsProvider` in
/// `core/providers/app_providers.dart` \u2014 use this barrel only when callers
/// need the full `SettingsNotifier` API (e.g. `ref.listen`, `.notifier`
/// mutators) or the `AsyncValue<UserSettings>` from `settingsNotifierProvider`.
library;

export 'package:asyndence/features/settings/application/settings_notifier.dart';
