# Settings Management

<cite>
**Referenced Files in This Document**
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [settings_notifier.g.dart](file://lib/features/settings/application/settings_notifier.g.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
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
This document explains the settings management system in Ultradian Timer. It covers the Riverpod-powered state management via SettingsNotifier, the SettingsRepository abstraction backed by SharedPreferences, and the UserSettings data model. It documents configuration options (focus and break durations), validation rules, default values, persistence mechanisms, data loading/saving flows, form validation patterns, UI components, and practical examples including data migration and error handling.

## Project Structure
The settings feature is organized by layers:
- Application: Riverpod providers and notifiers
- Domain: Entities and repository interface
- Data: Repository implementation backed by SharedPreferences
- Presentation: Pages and widgets for user interaction

```mermaid
graph TB
subgraph "Presentation Layer"
SP["SettingsPage<br/>renders settings UI"]
DP["DurationPicker<br/>slider widget"]
ST["SettingsTile<br/>row widget"]
end
subgraph "Application Layer"
SN["SettingsNotifier<br/>Riverpod AsyncNotifier"]
SPR["settingsRepositoryProvider<br/>provider"]
SPF["sharedPreferencesProvider<br/>provider"]
end
subgraph "Domain Layer"
US["UserSettings<br/>data model"]
SR["SettingsRepository<br/>interface"]
end
subgraph "Data Layer"
SPRImpl["SharedPrefsSettingsRepository<br/>SharedPreferences impl"]
SPref["SharedPreferences"]
end
SP --> SN
DP --> SN
ST --> SP
SN --> SPR
SPR --> SPRImpl
SPRImpl --> SPref
SPRImpl --> US
SPR --> US
SN --> US
US --> SR
```

**Diagram sources**
- [settings_page.dart:11-68](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L68)
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [settings_notifier.g.dart:55-65](file://lib/features/settings/application/settings_notifier.g.dart#L55-L65)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)

**Section sources**
- [settings_notifier.dart:1-55](file://lib/features/settings/application/settings_notifier.dart#L1-L55)
- [shared_prefs_settings_repository.dart:1-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L42)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [settings_page.dart:1-69](file://lib/features/settings/presentation/pages/settings_page.dart#L1-L69)
- [duration_picker.dart:1-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L54)
- [settings_tile.dart:1-30](file://lib/features/settings/presentation/widgets/settings_tile.dart#L1-L30)

## Core Components
- SettingsNotifier: Riverpod AsyncNotifier that loads UserSettings on startup and exposes updateFocusMinutes and updateBreakMinutes methods to persist changes.
- SettingsRepository: Abstract interface for loading and saving settings.
- SharedPrefsSettingsRepository: Implements SettingsRepository using SharedPreferences with JSON serialization.
- UserSettings: Freezed data model with defaults sourced from TimerDefaults and JSON serialization support.
- UI Widgets: SettingsPage renders the settings screen, DurationPicker provides a slider-based input, and SettingsTile offers a reusable row layout.

Key behaviors:
- Defaults: focusMinutes defaults to 90; breakMinutes defaults to 20.
- Bounds: DurationPicker enforces min/max from TimerDefaults.
- Persistence: Single JSON key stores serialized UserSettings.
- Error handling: Repository returns Either<Failure, T>; StorageFailure is mapped to user-friendly messages.

**Section sources**
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [settings_page.dart:11-68](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L68)
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)
- [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)

## Architecture Overview
The system follows a layered architecture:
- Presentation depends on Riverpod to consume SettingsNotifier.
- Application layer orchestrates loading and saving via SettingsRepository provider.
- Domain defines the entity and contract.
- Data persists via SharedPreferences with JSON encoding.

```mermaid
sequenceDiagram
participant UI as "SettingsPage"
participant RP as "Riverpod Providers"
participant SN as "SettingsNotifier"
participant SR as "SettingsRepository"
participant SP as "SharedPreferences"
UI->>RP : watch(settingsNotifierProvider)
RP->>SN : build()
SN->>SR : load()
SR->>SP : getString("user_settings")
SP-->>SR : JSON string or null
SR-->>SN : Either<Failure, UserSettings>
SN-->>UI : AsyncData(UserSettings)
UI->>SN : updateFocusMinutes(value)
SN->>SN : copyWith(focusMinutes=value)
SN->>SR : save(UserSettings)
SR->>SP : setString("user_settings", JSON)
SP-->>SR : success
SR-->>SN : Either<Failure, void>
SN-->>UI : AsyncData(new UserSettings)
```

**Diagram sources**
- [settings_page.dart:16-61](file://lib/features/settings/presentation/pages/settings_page.dart#L16-L61)
- [settings_notifier.dart:28-53](file://lib/features/settings/application/settings_notifier.dart#L28-L53)
- [shared_prefs_settings_repository.dart:20-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L20-L40)

## Detailed Component Analysis

### SettingsNotifier
Responsibilities:
- Load initial UserSettings asynchronously from the repository.
- Provide updateFocusMinutes and updateBreakMinutes methods.
- Persist updates via the repository and update in-memory state.

Implementation highlights:
- Uses Riverpod keepAlive providers for SharedPreferences and SettingsRepository.
- build() loads settings and falls back to defaults on failure.
- update* methods compute new UserSettings via copyWith and persist immediately.
- _persist updates state to AsyncData before saving to avoid inconsistent reads.

```mermaid
classDiagram
class SettingsNotifier {
+build() Future<UserSettings>
+updateFocusMinutes(minutes) Future<void>
+updateBreakMinutes(minutes) Future<void>
-_persist(settings) Future<void>
}
class SettingsRepository {
<<interface>>
+load() Future<Either<Failure, UserSettings>>
+save(settings) Future<Either<Failure, void>>
}
class SharedPrefsSettingsRepository {
-_prefs : SharedPreferences
-_key : string
+load() Future<Either<Failure, UserSettings>>
+save(settings) Future<Either<Failure, void>>
}
class UserSettings {
+int focusMinutes
+int breakMinutes
+toJson() Map
+fromJson(map) UserSettings
+copyWith(...) UserSettings
}
SettingsNotifier --> SettingsRepository : "depends on"
SharedPrefsSettingsRepository ..|> SettingsRepository : "implements"
SettingsNotifier --> UserSettings : "manages"
SharedPrefsSettingsRepository --> UserSettings : "serializes"
```

**Diagram sources**
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)

**Section sources**
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [settings_notifier.g.dart:55-65](file://lib/features/settings/application/settings_notifier.g.dart#L55-L65)

### SettingsRepository Pattern
Contract:
- load(): returns Either<Failure, UserSettings>.
- save(UserSettings): returns Either<Failure, void>.

Implementation:
- SharedPrefsSettingsRepository stores a single JSON string under the key "user_settings".
- load() returns defaults if key is missing; wraps exceptions as StorageFailure.
- save() serializes UserSettings to JSON and writes to SharedPreferences; wraps exceptions as StorageFailure.

```mermaid
flowchart TD
Start(["Load Settings"]) --> GetRaw["Read JSON string from SharedPreferences"]
GetRaw --> IsNull{"Is string null?"}
IsNull --> |Yes| ReturnDefaults["Return default UserSettings"]
IsNull --> |No| ParseJSON["Parse JSON to Map"]
ParseJSON --> FromJson["UserSettings.fromJson(map)"]
FromJson --> Done(["Return settings"])
SaveStart(["Save Settings"]) --> ToJson["Serialize UserSettings to JSON"]
ToJson --> Write["Write JSON string to SharedPreferences"]
Write --> SaveDone(["Return success"])
```

**Diagram sources**
- [shared_prefs_settings_repository.dart:20-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L20-L40)
- [user_settings.dart:18-19](file://lib/features/settings/domain/entities/user_settings.dart#L18-L19)

**Section sources**
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)

### UserSettings Data Model
- Fields: focusMinutes, breakMinutes.
- Defaults: sourced from TimerDefaults (focus: 90, break: 20).
- Serialization: toJson and fromJson for SharedPreferences storage.
- Equality: Freezed-generated equality and copyWith semantics.

Validation and defaults:
- DurationPicker enforces min/max via TimerDefaults.
- UserSettings.fromJson with empty map falls back to defaults.

**Section sources**
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings_test.dart:9-63](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L63)

### Settings Page UI and Widgets
- SettingsPage:
  - Watches settingsNotifierProvider and renders loading/error/data states.
  - Presents two DurationPicker widgets for focus and break durations.
  - Navigates back to home on close.

- DurationPicker:
  - Slider constrained by TimerDefaults min/max.
  - Displays current value in minutes.
  - Calls onChanged with rounded integer values.

- SettingsTile:
  - Reusable labeled row with a trailing widget for consistent layout.

```mermaid
sequenceDiagram
participant User as "User"
participant Page as "SettingsPage"
participant Notifier as "SettingsNotifier"
participant Repo as "SettingsRepository"
participant Store as "SharedPreferences"
User->>Page : Adjust Focus Duration
Page->>Notifier : updateFocusMinutes(newValue)
Notifier->>Notifier : state = AsyncData(newSettings)
Notifier->>Repo : save(newSettings)
Repo->>Store : setString("user_settings", JSON)
Store-->>Repo : ok
Repo-->>Notifier : success
Notifier-->>Page : updated state
Page-->>User : UI reflects new value
```

**Diagram sources**
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)

**Section sources**
- [settings_page.dart:11-68](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L68)
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)
- [settings_tile.dart:9-29](file://lib/features/settings/presentation/widgets/settings_tile.dart#L9-L29)

## Dependency Analysis
- Presentation depends on Application (SettingsNotifier) and UI widgets.
- Application depends on Domain (UserSettings) and Data (SettingsRepository).
- Data depends on SharedPreferences and the UserSettings model.
- Failure types are shared across layers for consistent error handling.

```mermaid
graph LR
UI["SettingsPage"] --> SN["SettingsNotifier"]
UI --> DP["DurationPicker"]
SN --> SR["SettingsRepository"]
SR --> SPRImpl["SharedPrefsSettingsRepository"]
SPRImpl --> SP["SharedPreferences"]
SR --> US["UserSettings"]
SN --> US
US --> TD["TimerDefaults"]
SPRImpl --> F["Failure hierarchy"]
```

**Diagram sources**
- [settings_page.dart:7-8](file://lib/features/settings/presentation/pages/settings_page.dart#L7-L8)
- [settings_notifier.dart:4-6](file://lib/features/settings/application/settings_notifier.dart#L4-L6)
- [shared_prefs_settings_repository.dart:4-8](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L4-L8)
- [user_settings.dart:3](file://lib/features/settings/domain/entities/user_settings.dart#L3)
- [failure.dart:5-9](file://lib/core/domain/failures/failure.dart#L5-L9)

**Section sources**
- [settings_notifier.dart:1-8](file://lib/features/settings/application/settings_notifier.dart#L1-L8)
- [shared_prefs_settings_repository.dart:1-8](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L8)
- [user_settings.dart:1-6](file://lib/features/settings/domain/entities/user_settings.dart#L1-L6)
- [failure.dart:1-9](file://lib/core/domain/failures/failure.dart#L1-L9)

## Performance Considerations
- Asynchronous initialization: SettingsNotifier.build performs an async load; UI shows loading until data is ready.
- Minimal writes: Each setting change triggers a single save operation; consider debouncing if frequent updates occur.
- Efficient serialization: JSON encode/decode is lightweight; avoid unnecessary re-renders by relying on Riverpod's reactive updates.
- Bounds enforcement: DurationPicker prevents invalid values, reducing retries and failed saves.

## Troubleshooting Guide
Common issues and resolutions:
- Settings fail to load:
  - Symptom: Error message shown on the settings screen.
  - Cause: SharedPreferences read failure or corrupted JSON.
  - Resolution: Repository returns StorageFailure; UI displays a user-friendly message. Clearing app data resets to defaults.

- Settings fail to save:
  - Symptom: Changes revert after restart or appear inconsistent.
  - Cause: SharedPreferences write failure.
  - Resolution: Repository returns StorageFailure; ensure device storage is writable and retry.

- Invalid configuration:
  - Symptom: Unexpected default values after load.
  - Cause: Empty or malformed JSON stored under the settings key.
  - Resolution: UserSettings.fromJson falls back to defaults; verify JSON structure.

- Migration scenarios:
  - New fields: Adding new fields to UserSettings requires updating fromJson to supply defaults for existing persisted data.
  - Schema changes: If the key or JSON structure changes, implement a migration step that reads old format, converts, and writes the new format before subsequent loads.

**Section sources**
- [shared_prefs_settings_repository.dart:20-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L20-L40)
- [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)
- [user_settings_test.dart:58-62](file://test/features/settings/domain/entities/user_settings_test.dart#L58-L62)

## Conclusion
The settings management system combines Riverpod for reactive state, a clean repository abstraction, and a simple SharedPreferences-backed persistence layer. UserSettings encapsulates configuration with sensible defaults and robust serialization. The UI provides intuitive sliders with enforced bounds, while error handling ensures graceful degradation. Together, these components deliver a reliable and user-friendly configuration experience.