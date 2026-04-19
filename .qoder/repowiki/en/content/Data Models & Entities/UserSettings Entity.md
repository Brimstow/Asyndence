# UserSettings Entity

<cite>
**Referenced Files in This Document**
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [user_settings.freezed.dart](file://lib/features/settings/domain/entities/user_settings.freezed.dart)
- [user_settings.g.dart](file://lib/features/settings/domain/entities/user_settings.g.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_tile.dart](file://lib/features/settings/presentation/widgets/settings_tile.dart)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Troubleshooting Guide](#troubleshooting-guide)
9. [Conclusion](#conclusion)

## Introduction
This document describes the UserSettings immutable entity used to persist user configuration for timer durations. It covers all settings fields, default values, validation behavior, serialization patterns, immutability guarantees via the @freezed annotation, and integration with SharedPreferences through a repository and notifier layer. It also explains how the settings UI components consume and modify UserSettings, including form validation and user input handling.

## Project Structure
UserSettings resides in the settings feature domain layer and integrates with application, data, presentation, and core modules:
- Domain entity: UserSettings (immutable, serializable)
- Application layer: SettingsNotifier orchestrates loading/saving and exposes update methods
- Data layer: SharedPrefsSettingsRepository persists UserSettings to SharedPreferences
- Presentation layer: SettingsPage and widgets render and collect user input
- Core constants: TimerDefaults define default values and bounds

```mermaid
graph TB
subgraph "Domain"
US["UserSettings<br/>fields: focusMinutes, breakMinutes"]
TD["TimerDefaults<br/>defaults & bounds"]
end
subgraph "Application"
SN["SettingsNotifier<br/>Riverpod notifier"]
SR["SettingsRepository<br/>interface"]
end
subgraph "Data"
SPR["SharedPrefsSettingsRepository<br/>SharedPreferences impl"]
end
subgraph "Presentation"
SP["SettingsPage"]
DP["DurationPicker"]
ST["SettingsTile"]
end
subgraph "Core"
F["Failure hierarchy"]
end
US --> TD
SN --> SR
SR --> SPR
SPR --> US
SP --> SN
DP --> SN
ST --> SP
SPR --> F
```

**Diagram sources**
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_tile.dart](file://lib/features/settings/presentation/widgets/settings_tile.dart)
- [failure.dart:1-36](file://lib/core/domain/failures/failure.dart#L1-L36)

**Section sources**
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)

## Core Components
- UserSettings: Immutable record-like entity with two integer fields for timer durations.
- Defaults: Provided by TimerDefaults for focus and break durations.
- Serialization: Generated toJson/fromJson for JSON interchange.
- Equality and hashing: Generated for immutable comparison semantics.
- Copy semantics: Generated copyWith for functional updates.

Key behaviors verified by tests:
- Default values match TimerDefaults
- Custom values are preserved
- Equality and inequality work as expected
- copyWith preserves unchanged fields
- JSON serialization includes expected keys
- Round-trip serialization preserves values
- Deserialization with missing keys falls back to defaults

**Section sources**
- [user_settings.dart:8-20](file://lib/features/settings/domain/entities/user_settings.dart#L8-L20)
- [user_settings.freezed.dart:15-44](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L15-L44)
- [user_settings.g.dart:9-24](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L24)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings_test.dart:9-63](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L63)

## Architecture Overview
The settings lifecycle spans UI input, application state management, and persistent storage:

```mermaid
sequenceDiagram
participant UI as "SettingsPage/DurationPicker"
participant Notifier as "SettingsNotifier"
participant Repo as "SettingsRepository"
participant Store as "SharedPreferences"
UI->>Notifier : "updateFocusMinutes(minutes)"
Notifier->>Notifier : "current.copyWith(focusMinutes=minutes)"
Notifier->>Repo : "save(updatedSettings)"
Repo->>Store : "setString(key, jsonEncode(toJson()))"
Store-->>Repo : "success"
Repo-->>Notifier : "Right(null)"
Notifier-->>UI : "state updated"
Note over UI,Store : "Load path mirrors save with fromJson()"
```

**Diagram sources**
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)
- [user_settings.g.dart:19-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L19-L23)

## Detailed Component Analysis

### UserSettings Entity
UserSettings is an immutable record-like class generated by freezed. It defines:
- focusMinutes: integer representing focus duration in minutes
- breakMinutes: integer representing break duration in minutes
- Defaults: Both fields use TimerDefaults values as @Default annotations
- Equality/hashCode: Generated for structural equality
- copyWith: Generated functional copy method
- Serialization: Generated toJson/fromJson for SharedPreferences storage

```mermaid
classDiagram
class UserSettings {
+int focusMinutes
+int breakMinutes
+copyWith(...)
+toJson() Map
+toString() String
}
class TimerDefaults {
+int focusDurationMinutes
+int breakDurationMinutes
+int minDurationMinutes
+int maxDurationMinutes
}
UserSettings --> TimerDefaults : "uses defaults"
```

**Diagram sources**
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

**Section sources**
- [user_settings.dart:8-20](file://lib/features/settings/domain/entities/user_settings.dart#L8-L20)
- [user_settings.freezed.dart:15-44](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L15-L44)
- [user_settings.g.dart:9-24](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L24)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### Serialization and Persistence
- toJson: Emits a JSON map with focusMinutes and breakMinutes keys.
- fromJson: Reads numeric values and applies TimerDefaults as fallbacks when keys are missing or null.
- SharedPreferences integration: Repository stores a single JSON string under a fixed key.

```mermaid
flowchart TD
Start(["Load/Save Settings"]) --> CheckKey["Check SharedPreferences key"]
CheckKey --> HasData{"Has stored JSON?"}
HasData --> |No| UseDefaults["Construct UserSettings with defaults"]
HasData --> |Yes| ParseJSON["Parse JSON to Map"]
ParseJSON --> FromJson["UserSettings.fromJson(map)"]
FromJson --> Result["UserSettings instance"]
UseDefaults --> Result
Result --> Persist["Persist: jsonEncode(toJson()) -> setString(key, value)"]
Persist --> End(["Done"])
```

**Diagram sources**
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)
- [user_settings.g.dart:9-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L23)

**Section sources**
- [user_settings.g.dart:9-24](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L24)
- [shared_prefs_settings_repository.dart:10-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L41)

### Application Layer: SettingsNotifier
SettingsNotifier is a Riverpod keep-alive notifier that:
- Loads settings asynchronously from the repository
- Falls back to defaults on failure
- Exposes updateFocusMinutes and updateBreakMinutes methods
- Persists updates via copyWith and save

```mermaid
sequenceDiagram
participant Provider as "settingsRepositoryProvider"
participant Notifier as "SettingsNotifier"
participant Repo as "SettingsRepository"
participant Store as "SharedPreferences"
Notifier->>Provider : "watch()"
Provider-->>Notifier : "SettingsRepository"
Notifier->>Repo : "load()"
Repo->>Store : "getString(key)"
Store-->>Repo : "maybe JSON string"
Repo-->>Notifier : "Either<Failure, UserSettings>"
Notifier->>Notifier : "fold(defaults or loaded)"
Note over Notifier : "On update : copyWith -> save"
```

**Diagram sources**
- [settings_notifier.dart:22-53](file://lib/features/settings/application/settings_notifier.dart#L22-L53)
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)

**Section sources**
- [settings_notifier.dart:22-53](file://lib/features/settings/application/settings_notifier.dart#L22-L53)
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)

### Presentation Layer: Settings UI Integration
- SettingsPage composes SettingsTile entries for focus and break durations.
- DurationPicker captures user input and triggers updates via SettingsNotifier.
- SettingsTile provides a reusable layout for labeled rows with trailing controls.

```mermaid
classDiagram
class SettingsPage {
+build(context) Widget
}
class SettingsTile {
+label String
+trailing Widget
}
class DurationPicker {
+onChanged(int minutes)
}
class SettingsNotifier
SettingsPage --> SettingsTile : "renders"
SettingsPage --> DurationPicker : "interacts"
DurationPicker --> SettingsNotifier : "calls update*"
```

**Diagram sources**
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [settings_tile.dart:6-29](file://lib/features/settings/presentation/widgets/settings_tile.dart#L6-L29)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

**Section sources**
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [settings_tile.dart:6-29](file://lib/features/settings/presentation/widgets/settings_tile.dart#L6-L29)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

### Validation Rules and Bounds
- Default values: focusDurationMinutes and breakDurationMinutes come from TimerDefaults.
- Bounds: TimerDefaults defines minDurationMinutes and maxDurationMinutes, indicating the supported range for durations.
- Current UserSettings does not enforce validation during construction or copyWith. Validation is expected to occur in UI components (e.g., DurationPicker) or upstream before invoking update methods.

**Section sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings.dart:11-19](file://lib/features/settings/domain/entities/user_settings.dart#L11-L19)

### Examples: Creation, Modification, and Persistence
- Creation with defaults: Constructing UserSettings without arguments yields values from TimerDefaults.
- Custom values: Passing focusMinutes and breakMinutes overrides defaults.
- Immutability and copyWith: Use copyWith to produce a new instance with updated fields while preserving unchanged ones.
- Persistence: SettingsNotifier.updateFocusMinutes/updateBreakMinutes computes a new UserSettings via copyWith and saves it through the repository.

Note: These behaviors are validated by unit tests for equality, copyWith semantics, and JSON round-trips.

**Section sources**
- [user_settings_test.dart:9-38](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L38)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)
- [user_settings.g.dart:19-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L19-L23)

## Dependency Analysis
UserSettings depends on TimerDefaults for defaults and is consumed by the application and data layers. The application layer depends on the repository abstraction, which is implemented by SharedPrefsSettingsRepository. Presentation components depend on application state exposed by Riverpod providers.

```mermaid
graph LR
TD["TimerDefaults"] --> US["UserSettings"]
US --> SN["SettingsNotifier"]
SN --> SR["SettingsRepository"]
SR --> SPR["SharedPrefsSettingsRepository"]
SP["SettingsPage"] --> SN
DP["DurationPicker"] --> SN
ST["SettingsTile"] --> SP
SPR --> F["Failure"]
```

**Diagram sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings.dart:11-19](file://lib/features/settings/domain/entities/user_settings.dart#L11-L19)
- [settings_notifier.dart:22-53](file://lib/features/settings/application/settings_notifier.dart#L22-L53)
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:10-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L41)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_tile.dart:6-29](file://lib/features/settings/presentation/widgets/settings_tile.dart#L6-L29)
- [failure.dart:1-36](file://lib/core/domain/failures/failure.dart#L1-L36)

**Section sources**
- [user_settings.dart:11-19](file://lib/features/settings/domain/entities/user_settings.dart#L11-L19)
- [settings_notifier.dart:22-53](file://lib/features/settings/application/settings_notifier.dart#L22-L53)
- [shared_prefs_settings_repository.dart:10-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L41)

## Performance Considerations
- Immutability: copyWith creates new instances; prefer batching updates when updating multiple fields to minimize intermediate allocations.
- Serialization cost: JSON encode/decode is lightweight but avoid frequent writes during rapid UI changes; consider debouncing or throttling.
- Repository I/O: SharedPreferences operations are fast but still synchronous; cache in memory via Riverpod to reduce disk access.

## Troubleshooting Guide
Common issues and resolutions:
- Load failures: SettingsNotifier falls back to defaults when repository load fails. Inspect StorageFailure details for diagnostics.
- Save failures: Repository wraps exceptions in StorageFailure; present userMessage to the user and consider retry logic.
- Validation errors: ValidationFailure indicates invalid input (e.g., out-of-range values). Ensure UI components validate before calling update methods.

**Section sources**
- [settings_notifier.dart:28-35](file://lib/features/settings/application/settings_notifier.dart#L28-L35)
- [shared_prefs_settings_repository.dart:21-28](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L21-L28)
- [failure.dart:11-36](file://lib/core/domain/failures/failure.dart#L11-L36)

## Conclusion
UserSettings provides a concise, immutable configuration model for timer durations with robust defaults and serialization. Its integration with Riverpod and SharedPreferences enables seamless persistence and reactive UI updates. While UserSettings itself does not enforce validation, the broader architecture ensures safe defaults and clear error handling through the failure hierarchy.