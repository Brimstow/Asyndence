# Data Models

<cite>
**Referenced Files in This Document**
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [user_settings.freezed.dart](file://lib/features/settings/domain/entities/user_settings.freezed.dart)
- [user_settings.g.dart](file://lib/features/settings/domain/entities/user_settings.g.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
- [duration_minutes_test.dart](file://test/core/domain/value_objects/duration_minutes_test.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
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
This document explains the settings data models used to capture and persist user preferences for timer durations. It focuses on:
- The UserSettings immutable data structure, including default values and the copyWith pattern
- The DurationMinutes value object, validation rules, and bounds checking
- Immutability benefits, serialization support, and Freezed code generation integration
- The relationship between UserSettings and DurationMinutes, validation constraints, and data integrity guarantees
- Practical usage examples, validation scenarios, and best practices for working with immutable settings data

## Project Structure
The settings data models live in the features/settings domain layer and integrate with presentation and persistence layers:
- Entities define the data contracts and serialization
- Application layer orchestrates loading/saving via Riverpod and repositories
- Presentation layer renders duration pickers and updates settings
- Core constants provide shared defaults and bounds

```mermaid
graph TB
subgraph "Domain"
US["UserSettings<br/>immutable entity"]
DM["DurationMinutes<br/>value object"]
TD["TimerDefaults<br/>constants"]
end
subgraph "Application"
SN["SettingsNotifier<br/>Riverpod notifier"]
SR["SharedPrefsSettingsRepository<br/>persistence"]
end
subgraph "Presentation"
SP["SettingsPage<br/>UI"]
DP["DurationPicker<br/>slider widget"]
end
SP --> DP
DP --> SN
SN --> SR
SR --> US
US --> TD
DM --> TD
```

**Diagram sources**
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [settings_page.dart:11-68](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L68)
- [duration_picker.dart:10-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L54)

**Section sources**
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [settings_page.dart:11-68](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L68)
- [duration_picker.dart:10-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L54)

## Core Components
- UserSettings: Immutable settings entity with focusMinutes and breakMinutes, defaulting to TimerDefaults values, and supporting JSON serialization and copyWith.
- DurationMinutes: A validated value object enforcing inclusive bounds [minValue, maxValue], returning Either<Failure, DurationMinutes>.
- TimerDefaults: Centralized constants for focusDurationMinutes, breakDurationMinutes, and global bounds used across the app.
- Failure: Sealed failure hierarchy enabling structured error handling with user-friendly messages.

Key characteristics:
- Immutability ensures predictable state transitions and safe concurrent access
- Freezed generates copyWith, equality, hashing, and toString
- JsonSerializable supports seamless persistence and round-trip conversions
- Bounds checking prevents invalid durations from entering the system

**Section sources**
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [user_settings.freezed.dart:16-44](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L16-L44)
- [user_settings.g.dart:9-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L23)
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [failure.dart:5-36](file://lib/core/domain/failures/failure.dart#L5-L36)

## Architecture Overview
The settings data model sits at the center of a clean architecture flow:
- Presentation captures user input via DurationPicker and invokes SettingsNotifier
- SettingsNotifier loads current UserSettings from SharedPrefsSettingsRepository and persists updates
- UserSettings serializes to/from JSON for SharedPreferences storage
- DurationMinutes enforces validation at the boundaries of the domain

```mermaid
sequenceDiagram
participant UI as "SettingsPage"
participant Picker as "DurationPicker"
participant Notifier as "SettingsNotifier"
participant Repo as "SharedPrefsSettingsRepository"
participant Store as "SharedPreferences"
UI->>Picker : Render sliders with current values
Picker->>Notifier : updateFocusMinutes(value) / updateBreakMinutes(value)
Notifier->>Notifier : copyWith(new value)
Notifier->>Repo : save(UserSettings)
Repo->>Store : setString("user_settings", json)
Store-->>Repo : ok
Repo-->>Notifier : Either.Right(void)
Notifier-->>UI : AsyncData(UserSettings)
```

**Diagram sources**
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)
- [shared_prefs_settings_repository.dart:31-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L31-L40)

## Detailed Component Analysis

### UserSettings: Immutable Entity with Freezed
- Definition: An abstract class with a single named constructor and a sealed private implementation generated by Freezed.
- Defaults: focusMinutes and breakMinutes default to TimerDefaults values via @Default annotations.
- Equality and hashing: Generated via Freezed; equality compares field values; hash uses runtimeType and fields.
- Serialization: JsonSerializable generates fromJson and toJson; fromJson applies defaults when keys are missing.
- Copy pattern: copyWith returns a new instance with replaced fields while preserving others.

Benefits:
- Predictable state transitions and thread-safe reads
- Clear intent for updates via copyWith
- Automatic JSON round-trips for persistence

Usage patterns:
- Construct with defaults: const UserSettings()
- Override specific fields: const UserSettings(focusMinutes: 45)
- Persist via toJson and restore via fromJson
- Update atomically using copyWith

**Section sources**
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [user_settings.freezed.dart:16-44](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L16-L44)
- [user_settings.freezed.dart:212-245](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L212-L245)
- [user_settings.g.dart:9-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L23)
- [timer_defaults.dart:6-7](file://lib/core/constants/timer_defaults.dart#L6-L7)

### DurationMinutes: Validated Value Object
- Purpose: Encapsulate a validated integer representing minutes with strict bounds.
- Bounds: minValue = 1, maxValue = 240 (inclusive), enforced by static create factory.
- Validation: Returns Either<Failure, DurationMinutes>, preventing invalid values from propagating.
- Derived computations: inSeconds multiplies value by 60.
- Equality and hashing: Based on underlying value.

Validation scenarios covered by tests:
- Valid values at boundaries (1 and 240)
- Invalid zero and negative values
- Values above maximum (241)
- Failure messages include field name for user feedback

Integration:
- While UserSettings stores raw minutes, DurationMinutes can be used in domain logic requiring validated durations.

**Section sources**
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [duration_minutes_test.dart:8-50](file://test/core/domain/value_objects/duration_minutes_test.dart#L8-L50)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

### TimerDefaults: Centralized Constants
- Provides focusDurationMinutes, breakDurationMinutes, and global bounds minDurationMinutes/maxDurationMinutes.
- Ensures consistency across UI, domain, and persistence layers.

**Section sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### Serialization and Persistence Flow
- UserSettings.toJson and fromJson enable JSON serialization for SharedPreferences.
- SettingsNotifier loads settings asynchronously and falls back to defaults on failure.
- SharedPrefsSettingsRepository persists UserSettings as a JSON string under a single key.

```mermaid
flowchart TD
Start(["Load Settings"]) --> TryLoad["Read JSON string from SharedPreferences"]
TryLoad --> HasData{"String exists?"}
HasData --> |Yes| Parse["Parse JSON to Map"]
Parse --> FromJson["UserSettings.fromJson(Map)"]
HasData --> |No| UseDefaults["Construct UserSettings() with defaults"]
FromJson --> Done(["Return UserSettings"])
UseDefaults --> Done
```

**Diagram sources**
- [shared_prefs_settings_repository.dart:20-29](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L20-L29)
- [user_settings.g.dart:9-17](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L17)

**Section sources**
- [user_settings.g.dart:9-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L23)
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)
- [settings_notifier.dart:28-35](file://lib/features/settings/application/settings_notifier.dart#L28-L35)

### Presentation Integration
- SettingsPage displays two DurationPicker widgets bound to focusMinutes and breakMinutes.
- DurationPicker enforces TimerDefaults bounds and emits rounded integer values.
- On change, SettingsNotifier.updateFocusMinutes/updateBreakMinutes apply copyWith and persist.

```mermaid
sequenceDiagram
participant Page as "SettingsPage"
participant Focus as "DurationPicker(Focus)"
participant Break as "DurationPicker(Break)"
participant Notifier as "SettingsNotifier"
Page->>Focus : value = settings.focusMinutes
Page->>Break : value = settings.breakMinutes
Focus->>Notifier : updateFocusMinutes(newValue)
Break->>Notifier : updateBreakMinutes(newValue)
Notifier->>Notifier : copyWith(field = newValue)
Notifier->>Notifier : persist(UserSettings)
```

**Diagram sources**
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

**Section sources**
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

## Dependency Analysis
- UserSettings depends on TimerDefaults for defaults and Freezed-generated code for equality, copyWith, and serialization.
- DurationMinutes depends on Failure for validation errors and is independent of UserSettings but can complement domain logic.
- SettingsNotifier depends on SharedPrefsSettingsRepository and UserSettings for state management.
- SharedPrefsSettingsRepository depends on UserSettings and JSON utilities for persistence.
- Presentation widgets depend on TimerDefaults for slider bounds and SettingsNotifier for state updates.

```mermaid
graph LR
TD["TimerDefaults"] --> US["UserSettings"]
US --> FZ["Freezed Codegen"]
US --> G["JsonSerializable Codegen"]
SN["SettingsNotifier"] --> SR["SharedPrefsSettingsRepository"]
SR --> US
DP["DurationPicker"] --> TD
SP["SettingsPage"] --> DP
SP --> SN
```

**Diagram sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [user_settings.freezed.dart:16-44](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L16-L44)
- [user_settings.g.dart:9-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L23)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)

**Section sources**
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)

## Performance Considerations
- Immutability: Copy operations are lightweight and avoid defensive copying overhead; equality checks leverage generated code for speed.
- Serialization: JsonSerializable minimizes reflection and parsing costs; defaults in fromJson reduce branching.
- Persistence: SharedPreferences writes are asynchronous; batch updates where possible to minimize IO.
- UI responsiveness: DurationPicker rounds slider values to integers; keep rebuild scope minimal by passing only changed values.

## Troubleshooting Guide
Common issues and resolutions:
- Invalid settings loaded from storage: SettingsNotifier falls back to defaults on failure; verify repository load path and JSON format.
- Unexpected equality or hash collisions: Ensure only focusMinutes and breakMinutes differ; Freezed equality compares field values.
- Serialization mismatches: Confirm keys focusMinutes and breakMinutes are present; fromJson applies defaults when missing.
- Validation failures: DurationMinutes.create returns Left on invalid values; surface userMessage from Failure to the UI.

**Section sources**
- [settings_notifier.dart:31-34](file://lib/features/settings/application/settings_notifier.dart#L31-L34)
- [shared_prefs_settings_repository.dart:20-29](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L20-L29)
- [user_settings.g.dart:9-17](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L17)
- [duration_minutes_test.dart:24-41](file://test/core/domain/value_objects/duration_minutes_test.dart#L24-L41)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

## Conclusion
The settings data models establish a robust, immutable foundation for timer preferences:
- UserSettings encapsulates defaults, equality, serialization, and copy semantics via Freezed
- DurationMinutes enforces strict bounds and integrates with the Failure hierarchy for clear error reporting
- The application layer coordinates persistence and UI updates safely and efficiently
Adhering to these patterns ensures data integrity, predictable behavior, and maintainable code across the application.