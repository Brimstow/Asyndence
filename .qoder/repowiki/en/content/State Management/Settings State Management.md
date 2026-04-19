# Settings State Management

<cite>
**Referenced Files in This Document**
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [user_settings.freezed.dart](file://lib/features/settings/domain/entities/user_settings.freezed.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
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
10. [Appendices](#appendices)

## Introduction
This document explains the settings state management system used to manage user timer preferences (focus and break durations). It covers:
- The SettingsNotifier implementation with Riverpod
- The repository pattern for data persistence backed by SharedPreferences
- The UserSettings entity, default values, and JSON serialization
- Reactive updates, state synchronization, and cross-component sharing
- Examples of modifying settings, validation feedback, and debugging persistence issues

## Project Structure
The settings feature is organized by domain-driven layers:
- Domain: Entities and repository interface
- Data: Repository implementation backed by SharedPreferences
- Application: Riverpod providers and Notifier managing state
- Presentation: UI widgets and pages consuming the state

```mermaid
graph TB
subgraph "Presentation"
SP["SettingsPage"]
DP["DurationPicker"]
end
subgraph "Application"
SN["SettingsNotifier"]
SPR["sharedPreferencesProvider"]
SRP["settingsRepositoryProvider"]
end
subgraph "Data"
SPRP["SharedPrefsSettingsRepository"]
Prefs["SharedPreferences"]
end
subgraph "Domain"
US["UserSettings"]
Repo["SettingsRepository"]
TD["TimerDefaults"]
end
SP --> SN
DP --> SN
SN --> SRP
SRP --> SPRP
SPR --> Prefs
SPRP --> Prefs
SPRP --> Repo
SN --> US
US --> TD
```

**Diagram sources**
- [settings_notifier.dart:10-55](file://lib/features/settings/application/settings_notifier.dart#L10-L55)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [settings_repository.dart:1-10](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L10)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [settings_page.dart:10-69](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L69)
- [duration_picker.dart:7-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L54)

**Section sources**
- [settings_notifier.dart:10-55](file://lib/features/settings/application/settings_notifier.dart#L10-L55)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [settings_repository.dart:1-10](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L10)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [settings_page.dart:10-69](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L69)
- [duration_picker.dart:7-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L54)

## Core Components
- UserSettings: Immutable, serializable entity holding focus and break durations with defaults sourced from TimerDefaults. It supports JSON serialization and equality semantics.
- SettingsRepository: Abstract interface defining load/save operations returning Either<Failure, T>.
- SharedPrefsSettingsRepository: Implements SettingsRepository using SharedPreferences, storing a single JSON string under a fixed key.
- SettingsNotifier: Riverpod AsyncNotifier that loads initial settings asynchronously, exposes update methods, and persists changes immediately upon mutation.
- UI: SettingsPage renders DurationPicker widgets bound to the notifier’s state and invokes update handlers.

Key behaviors:
- Defaults: focus and break minutes default to TimerDefaults values.
- Persistence: Each update triggers immediate save to SharedPreferences.
- Reactive updates: Consumers watch the notifier provider to receive live updates.

**Section sources**
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [user_settings.freezed.dart:210-245](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L210-L245)
- [settings_repository.dart:5-10](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L10)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [settings_notifier.dart:22-55](file://lib/features/settings/application/settings_notifier.dart#L22-L55)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [settings_page.dart:10-69](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L69)
- [duration_picker.dart:7-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L54)

## Architecture Overview
The system follows a layered architecture:
- Presentation depends on Riverpod to consume state from SettingsNotifier.
- Application composes providers for SharedPreferences and SettingsRepository.
- Data encapsulates persistence concerns behind a clean repository interface.
- Domain defines immutable entities and the contract for persistence.

```mermaid
sequenceDiagram
participant UI as "SettingsPage"
participant Picker as "DurationPicker"
participant Notifier as "SettingsNotifier"
participant Repo as "SettingsRepository"
participant Store as "SharedPreferences"
UI->>Picker : Render with current settings
Picker->>UI : onChanged(value)
UI->>Notifier : updateFocusMinutes(value) or updateBreakMinutes(value)
Notifier->>Notifier : compute new UserSettings via copyWith
Notifier->>Repo : save(UserSettings)
Repo->>Store : setString(key, json)
Store-->>Repo : success
Repo-->>Notifier : Either<Failure, void>
Notifier->>Notifier : update state to AsyncData(newSettings)
UI-->>UI : rebuild with new state
```

**Diagram sources**
- [settings_page.dart:34-66](file://lib/features/settings/presentation/pages/settings_page.dart#L34-L66)
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)
- [shared_prefs_settings_repository.dart:31-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L31-L40)

## Detailed Component Analysis

### SettingsNotifier
Responsibilities:
- Load initial UserSettings asynchronously from the repository.
- Expose updateFocusMinutes and updateBreakMinutes methods.
- Persist changes immediately after computing the new state.
- Maintain AsyncNotifier state with Riverpod’s provider lifecycle.

Behavior highlights:
- Initial load uses repository.load; on failure, falls back to default UserSettings.
- Each update computes a new UserSettings via copyWith and persists it.
- State transitions to AsyncData(newSettings) after successful save.

```mermaid
classDiagram
class SettingsNotifier {
+build() Future~UserSettings~
+updateFocusMinutes(minutes) Future~void~
+updateBreakMinutes(minutes) Future~void~
-_persist(settings) Future~void~
}
class SettingsRepository {
<<interface>>
+load() Future~Either~Failure, UserSettings~~
+save(settings) Future~Either~Failure, void~~
}
class SharedPrefsSettingsRepository {
+load() Future~Either~Failure, UserSettings~~
+save(settings) Future~Either~Failure, void~~
}
class UserSettings {
+int focusMinutes
+int breakMinutes
+toJson() Map
+copyWith(...) UserSettings
}
SettingsNotifier --> SettingsRepository : "uses"
SharedPrefsSettingsRepository ..|> SettingsRepository
SettingsNotifier --> UserSettings : "manages"
```

**Diagram sources**
- [settings_notifier.dart:22-55](file://lib/features/settings/application/settings_notifier.dart#L22-L55)
- [settings_repository.dart:5-10](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L10)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)

**Section sources**
- [settings_notifier.dart:22-55](file://lib/features/settings/application/settings_notifier.dart#L22-L55)

### Repository Pattern and SharedPreferences Integration
- SettingsRepository defines the contract for load/save.
- SharedPrefsSettingsRepository implements load/save using SharedPreferences:
  - load reads a JSON string keyed by a constant and decodes it into UserSettings, falling back to defaults on missing data or errors.
  - save encodes UserSettings to JSON and writes it to SharedPreferences.
- Errors are wrapped in Failure via Either to keep error handling explicit.

```mermaid
flowchart TD
Start(["Load Settings"]) --> Read["Read JSON string from SharedPreferences"]
Read --> HasData{"String present?"}
HasData --> |No| ReturnDefaults["Return default UserSettings"]
HasData --> |Yes| Decode["Decode JSON to Map"]
Decode --> TryBuild["Try construct UserSettings.fromJson"]
TryBuild --> BuildOK{"Construction ok?"}
BuildOK --> |Yes| ReturnSettings["Return UserSettings"]
BuildOK --> |No| ReturnFailure["Return StorageFailure"]
ReturnDefaults --> End(["Done"])
ReturnSettings --> End
ReturnFailure --> End
```

**Diagram sources**
- [shared_prefs_settings_repository.dart:19-29](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L29)

**Section sources**
- [settings_repository.dart:5-10](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L10)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)

### UserSettings Entity, Defaults, and Validation
- Defaults: focusMinutes and breakMinutes default to TimerDefaults values.
- Equality and serialization: Freezed-generated equality and JSON conversion ensure deterministic state and persistence.
- Validation: While the entity itself does not enforce bounds, the UI enforces constraints via TimerDefaults bounds in the slider.

```mermaid
classDiagram
class UserSettings {
+int focusMinutes
+int breakMinutes
+toJson() Map
+fromJson(map) UserSettings
+copyWith(...) UserSettings
}
class TimerDefaults {
+int focusDurationMinutes
+int breakDurationMinutes
+int minDurationMinutes
+int maxDurationMinutes
}
UserSettings --> TimerDefaults : "defaults"
```

**Diagram sources**
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings.freezed.dart:210-245](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L210-L245)

**Section sources**
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings_test.dart:9-38](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L38)

### UI Integration and Reactive Updates
- SettingsPage watches the SettingsNotifier provider and renders DurationPicker widgets for focus and break durations.
- DurationPicker enforces bounds using TimerDefaults and calls onChanged with rounded integer values.
- On change, SettingsPage invokes the notifier’s update methods, which persist immediately and trigger UI rebuilds.

```mermaid
sequenceDiagram
participant Page as "SettingsPage"
participant Notifier as "SettingsNotifier"
participant Repo as "SettingsRepository"
participant Store as "SharedPreferences"
Page->>Page : render DurationPicker(s)
Page->>Notifier : updateFocusMinutes(value)
Notifier->>Repo : save(UserSettings)
Repo->>Store : setString(...)
Store-->>Repo : ack
Repo-->>Notifier : Either<Failure, void>
Notifier-->>Page : AsyncData(newSettings)
Page-->>Page : rebuild with new state
```

**Diagram sources**
- [settings_page.dart:34-66](file://lib/features/settings/presentation/pages/settings_page.dart#L34-L66)
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)

**Section sources**
- [settings_page.dart:10-69](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L69)
- [duration_picker.dart:7-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L54)

## Dependency Analysis
- SettingsNotifier depends on:
  - SharedPreferences provider (created once with keepAlive)
  - SettingsRepository provider (constructed from SharedPreferences)
- SharedPrefsSettingsRepository depends on:
  - SharedPreferences instance
  - UserSettings for serialization
- UserSettings depends on:
  - TimerDefaults for default values
- Presentation depends on:
  - SettingsNotifier provider
  - DurationPicker for constrained input

```mermaid
graph LR
SN["SettingsNotifier"] --> SPR["sharedPreferencesProvider"]
SN --> SRP["settingsRepositoryProvider"]
SRP --> SPRP["SharedPrefsSettingsRepository"]
SPRP --> Prefs["SharedPreferences"]
SPRP --> US["UserSettings"]
US --> TD["TimerDefaults"]
SP["SettingsPage"] --> SN
DP["DurationPicker"] --> SN
```

**Diagram sources**
- [settings_notifier.dart:10-20](file://lib/features/settings/application/settings_notifier.dart#L10-L20)
- [shared_prefs_settings_repository.dart:10-17](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L17)
- [user_settings.dart:12-16](file://lib/features/settings/domain/entities/user_settings.dart#L12-L16)
- [settings_page.dart:10-16](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L16)
- [duration_picker.dart:3-5](file://lib/features/settings/presentation/widgets/duration_picker.dart#L3-L5)

**Section sources**
- [settings_notifier.dart:10-20](file://lib/features/settings/application/settings_notifier.dart#L10-L20)
- [shared_prefs_settings_repository.dart:10-17](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L17)
- [user_settings.dart:12-16](file://lib/features/settings/domain/entities/user_settings.dart#L12-L16)
- [settings_page.dart:10-16](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L16)
- [duration_picker.dart:3-5](file://lib/features/settings/presentation/widgets/duration_picker.dart#L3-L5)

## Performance Considerations
- Persistence cost: Each settings change triggers a synchronous write to SharedPreferences. For frequent updates, consider debouncing or batching to reduce IO overhead.
- JSON serialization: Freezed-generated serialization is efficient; ensure settings remain small (single JSON object).
- Provider lifecycle: keepAlive ensures the SharedPreferences instance is reused across rebuilds, avoiding repeated initialization.

## Troubleshooting Guide
Common issues and resolutions:
- Settings not persisting:
  - Verify SharedPreferences key exists and contains valid JSON.
  - Confirm save returns success; inspect returned Failure for details.
- Settings revert to defaults unexpectedly:
  - Check load path for missing key or decoding errors.
  - Ensure UI respects TimerDefaults bounds to prevent invalid values.
- UI not updating after change:
  - Confirm the notifier’s state transitions to AsyncData after save.
  - Ensure consumers watch the notifier provider and rebuild on state changes.
- Error feedback:
  - StorageFailure indicates persistence problems; map userMessage to a friendly message in the UI.

**Section sources**
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)
- [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)
- [settings_notifier.dart:28-35](file://lib/features/settings/application/settings_notifier.dart#L28-L35)

## Conclusion
The settings state management system cleanly separates concerns:
- Immutable UserSettings define the persisted model.
- Riverpod’s SettingsNotifier orchestrates asynchronous loading and immediate persistence.
- SharedPrefsSettingsRepository encapsulates SharedPreferences IO with robust error handling.
- The UI remains dumb and reactive, delegating validation to TimerDefaults bounds and state updates to the notifier.

## Appendices

### Example Workflows

- Modify focus duration:
  - User adjusts DurationPicker.
  - SettingsPage calls updateFocusMinutes with rounded value.
  - SettingsNotifier computes new UserSettings via copyWith and persists via repository.
  - UI rebuilds with updated AsyncData.

- Modify break duration:
  - Similar flow using updateBreakMinutes.

- Validation feedback:
  - DurationPicker constrains input to TimerDefaults bounds.
  - If future validation rules are added to UserSettings, introduce ValidationFailure and surface userMessage in the UI.

- Debugging persistence:
  - Inspect SharedPreferences key for JSON content.
  - Log repository load/save outcomes and Failure details.
  - Verify Freezed serialization round-trip in tests.

**Section sources**
- [settings_page.dart:34-66](file://lib/features/settings/presentation/pages/settings_page.dart#L34-L66)
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)
- [user_settings_test.dart:41-63](file://test/features/settings/domain/entities/user_settings_test.dart#L41-L63)