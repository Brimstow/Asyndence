# Data Models & Entities

<cite>
**Referenced Files in This Document**
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_state.freezed.dart](file://lib/features/timer/domain/entities/timer_state.freezed.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [user_settings.freezed.dart](file://lib/features/settings/domain/entities/user_settings.freezed.dart)
- [user_settings.g.dart](file://lib/features/settings/domain/entities/user_settings.g.dart)
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [settings_notifier.g.dart](file://lib/features/settings/application/settings_notifier.g.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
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
This document describes the application’s core data models and entities that power the timer functionality, user configuration, and platform integration. It focuses on:
- TimerState immutable structure and its Freezed-generated implementation
- TimerStatus enumeration and TimerEvent types that drive state transitions
- UserSettings model for persisted configuration
- DurationMinutes value object for validated time management
- PlatformMenuItem types used for system tray integration

It explains field definitions, validation rules, serialization patterns, immutability guarantees, and relationships between models. It also outlines transformation patterns and persistence strategies grounded in the repository’s implementation.

## Project Structure
The relevant models are organized by feature and domain concerns:
- Timer domain: entities and enums under features/timer
- Settings domain: entities and repositories under features/settings
- Core domain: value objects and constants under core
- Platform integration: platform service abstractions and tray menu builder under core/platform

```mermaid
graph TB
subgraph "Timer Domain"
TS["TimerState<br/>immutable state"]
TStatus["TimerStatus<br/>enumeration"]
TEvent["TimerEvent<br/>transitions"]
end
subgraph "Settings Domain"
US["UserSettings<br/>persisted config"]
end
subgraph "Core Domain"
DM["DurationMinutes<br/>validated value object"]
TD["TimerDefaults<br/>constants"]
end
subgraph "Platform Integration"
PMS["PlatformMenuItem<br/>sealed hierarchy"]
TMB["TrayMenuBuilder<br/>context menu"]
end
TS --> TStatus
TS --> TD
US --> TD
DM --> TD
TMB --> TStatus
TMB --> PMS
```

**Diagram sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [tray_menu_builder.dart:1-69](file://lib/core/platform/tray_menu_builder.dart#L1-L69)
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

**Section sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)
- [tray_menu_builder.dart:1-69](file://lib/core/platform/tray_menu_builder.dart#L1-L69)
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

## Core Components
This section documents the primary data models and their roles.

- TimerState: Immutable snapshot of the timer, including status, remaining seconds, configured durations, and completed sessions. It is generated via Freezed and exposes a factory initial(...) that derives seconds from minutes using TimerDefaults.
- TimerStatus: Enumeration of the six phases the timer can be in, including idle, focusing, paused, breakTime, breakPaused, and completed.
- TimerEvent: Enumeration of events that drive state transitions, including start, pause, resume, skip, tick, and reset.
- UserSettings: Serializable model for persisted user preferences (focus and break durations) with defaults sourced from TimerDefaults and JSON deserialization support.
- DurationMinutes: Value object enforcing a validated range for durations in minutes, returning Either<Failure, DurationMinutes> from a safe creation factory.
- PlatformMenuItem: Sealed hierarchy representing tray menu items: PlatformMenuAction and PlatformMenuSeparator, used by TrayMenuBuilder to produce context menus based on TimerStatus.

**Section sources**
- [timer_state.dart:8-33](file://lib/features/timer/domain/entities/timer_state.dart#L8-L33)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [duration_minutes.dart:5-48](file://lib/core/domain/value_objects/duration_minutes.dart#L5-L48)
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [tray_menu_builder.dart:4-69](file://lib/core/platform/tray_menu_builder.dart#L4-L69)

## Architecture Overview
The models integrate across layers:
- Presentation widgets consume TimerState and dispatch TimerEvent via TimerNotifier
- TimerReducer transforms events into new TimerState instances
- UserSettings integrates with SettingsNotifier and SharedPrefsSettingsRepository for persistence
- PlatformService abstracts OS integrations; TrayMenuBuilder constructs PlatformMenuItem lists based on TimerStatus

```mermaid
sequenceDiagram
participant UI as "Timer UI"
participant Notifier as "TimerNotifier"
participant Reducer as "TimerReducer"
participant State as "TimerState"
UI->>Notifier : "dispatch(TimerEvent)"
Notifier->>Reducer : "reduce(state, event)"
Reducer-->>Notifier : "new TimerState"
Notifier-->>UI : "state change notification"
UI->>UI : "re-render with TimerState"
```

**Diagram sources**
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [timer_state.dart:11-33](file://lib/features/timer/domain/entities/timer_state.dart#L11-L33)

## Detailed Component Analysis

### TimerState: Immutable Timer Snapshot
- Purpose: Encapsulates the complete, immutable state of the timer at any moment.
- Fields:
  - status: TimerStatus
  - remainingSeconds: int
  - focusDurationSeconds: int
  - breakDurationSeconds: int
  - completedSessions: int
- Construction:
  - Factory initial(...) computes seconds from focusMinutes and breakMinutes using TimerDefaults
  - Freezed-generated copyWith enables immutable updates
- Immutability and type safety:
  - Freezed generates a sealed class with private constructor and copyWith
  - Compile-time checks prevent accidental mutations
- Serialization:
  - Freezed-generated code supports equality and hashing semantics suitable for state comparison

```mermaid
classDiagram
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+initial(focusMinutes, breakMinutes)
}
class TimerStatus {
<<enum>>
+idle
+focusing
+paused
+breakTime
+breakPaused
+completed
}
TimerState --> TimerStatus : "uses"
```

**Diagram sources**
- [timer_state.dart:11-33](file://lib/features/timer/domain/entities/timer_state.dart#L11-L33)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

**Section sources**
- [timer_state.dart:8-33](file://lib/features/timer/domain/entities/timer_state.dart#L8-L33)
- [timer_state.freezed.dart](file://lib/features/timer/domain/entities/timer_state.freezed.dart)

### TimerStatus: Six Phases of the Timer
- Defines the lifecycle stages:
  - idle, focusing, paused, breakTime, breakPaused, completed
- Used by TrayMenuBuilder to tailor context menu actions and by TimerReducer to compute transitions

**Section sources**
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [tray_menu_builder.dart:16-68](file://lib/core/platform/tray_menu_builder.dart#L16-L68)

### TimerEvent: Transitions That Drive State
- Events accepted by the state machine:
  - start, pause, resume, skip, tick, reset
- These are the only inputs to the reducer; they produce new TimerState instances

**Section sources**
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)

### UserSettings: Persisted Configuration
- Purpose: Stores user preferences for focus and break durations
- Fields:
  - focusMinutes: int (default sourced from TimerDefaults)
  - breakMinutes: int (default sourced from TimerDefaults)
- Validation and defaults:
  - Defaults applied via @Default annotations
  - Duration validation enforced elsewhere (DurationMinutes) but defaults ensure sane values
- Serialization:
  - Freezed-generated copyWith and equality
  - JSON parsing via generated _$UserSettingsFromJson

```mermaid
classDiagram
class UserSettings {
+int focusMinutes
+int breakMinutes
+fromJson(json)
}
class TimerDefaults {
+focusDurationMinutes
+breakDurationMinutes
}
UserSettings --> TimerDefaults : "defaults"
```

**Diagram sources**
- [user_settings.dart:11-21](file://lib/features/settings/domain/entities/user_settings.dart#L11-L21)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)

**Section sources**
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [user_settings.freezed.dart](file://lib/features/settings/domain/entities/user_settings.freezed.dart)
- [user_settings.g.dart](file://lib/features/settings/domain/entities/user_settings.g.dart)

### DurationMinutes: Validated Time Value Object
- Purpose: Enforce a validated range for durations in minutes
- Range: minValue to maxValue (inclusive)
- Creation:
  - Static factory DurationMinutes.create returns Either<Failure, DurationMinutes>
  - On success, returns Right(DurationMinutes)
  - On failure, returns Left(ValidationFailure) with a descriptive message
- Utility:
  - inSeconds getter converts minutes to seconds
  - Equality and hashing based on underlying value
- Integration:
  - Used to derive seconds for TimerState and UserSettings defaults

```mermaid
flowchart TD
Start(["create(minutes)"]) --> CheckMin["minutes < minValue?"]
CheckMin --> |Yes| FailMin["return Left(Too Small)"]
CheckMin --> |No| CheckMax["minutes > maxValue?"]
CheckMax --> |Yes| FailMax["return Left(Too Large)"]
CheckMax --> |No| Success["return Right(DurationMinutes)"]
```

**Diagram sources**
- [duration_minutes.dart:19-33](file://lib/core/domain/value_objects/duration_minutes.dart#L19-L33)

**Section sources**
- [duration_minutes.dart:5-48](file://lib/core/domain/value_objects/duration_minutes.dart#L5-L48)

### PlatformMenuItem Types: System Tray Integration
- Sealed hierarchy:
  - PlatformMenuItem (base)
  - PlatformMenuAction: label and onTap callback
  - PlatformMenuSeparator: visual divider
- TrayMenuBuilder:
  - Produces a list of PlatformMenuItem tailored to the current TimerStatus
  - Actions include Start, Pause, Resume, Skip, Reset, Settings, Quit
- PlatformService:
  - Abstracts platform operations including updateTrayMenu(List<PlatformMenuItem>)

```mermaid
classDiagram
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+String label
+onTap()
}
class PlatformMenuSeparator
class TrayMenuBuilder {
+buildTrayMenu(status, callbacks) PlatformMenuItem[]
}
class PlatformService {
+updateTrayMenu(items)
}
PlatformMenuAction --|> PlatformMenuItem
PlatformMenuSeparator --|> PlatformMenuItem
TrayMenuBuilder --> PlatformMenuItem : "produces"
PlatformService --> PlatformMenuItem : "consumes"
```

**Diagram sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [tray_menu_builder.dart:7-69](file://lib/core/platform/tray_menu_builder.dart#L7-L69)

**Section sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [tray_menu_builder.dart:4-69](file://lib/core/platform/tray_menu_builder.dart#L4-L69)

## Dependency Analysis
Key relationships and dependencies:
- TimerState depends on TimerStatus and TimerDefaults
- TimerEvent drives TimerState transitions via TimerReducer (not shown here but implied by TimerNotifier usage)
- UserSettings depends on TimerDefaults for defaults and JSON parsing
- DurationMinutes validates inputs consumed by TimerState and UserSettings
- TrayMenuBuilder depends on TimerStatus and PlatformMenuItem types
- PlatformService abstracts platform-specific operations and consumes PlatformMenuItem lists

```mermaid
graph LR
TimerState --> TimerStatus
TimerState --> TimerDefaults
UserSettings --> TimerDefaults
DurationMinutes --> TimerState
TrayMenuBuilder --> TimerStatus
TrayMenuBuilder --> PlatformMenuItem
PlatformService --> PlatformMenuItem
```

**Diagram sources**
- [timer_state.dart:3-6](file://lib/features/timer/domain/entities/timer_state.dart#L3-L6)
- [user_settings.dart:3-6](file://lib/features/settings/domain/entities/user_settings.dart#L3-L6)
- [duration_minutes.dart:1-10](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L10)
- [tray_menu_builder.dart:1-2](file://lib/core/platform/tray_menu_builder.dart#L1-L2)
- [platform_service.dart:21-21](file://lib/core/platform/platform_service.dart#L21-L21)

**Section sources**
- [timer_state.dart:3-6](file://lib/features/timer/domain/entities/timer_state.dart#L3-L6)
- [user_settings.dart:3-6](file://lib/features/settings/domain/entities/user_settings.dart#L3-L6)
- [duration_minutes.dart:1-10](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L10)
- [tray_menu_builder.dart:1-2](file://lib/core/platform/tray_menu_builder.dart#L1-L2)
- [platform_service.dart:21-21](file://lib/core/platform/platform_service.dart#L21-L21)

## Performance Considerations
- Immutability via Freezed minimizes defensive copying overhead and simplifies reasoning; prefer copyWith for updates
- DurationMinutes validation short-circuits invalid inputs early, preventing expensive downstream errors
- PlatformMenuItem is a small sealed hierarchy; building menus is O(n) with n actions per status
- JSON serialization for UserSettings leverages generated code for speed and safety

## Troubleshooting Guide
Common issues and resolutions:
- Invalid duration values:
  - Symptom: Validation failures when creating DurationMinutes
  - Resolution: Ensure inputs are within the supported range; use DurationMinutes.create and handle Either appropriately
- TimerState drift:
  - Symptom: Remaining seconds not updating as expected
  - Resolution: Verify TimerEvent.tick is dispatched and TimerReducer applies decrement logic
- Tray menu mismatch:
  - Symptom: Wrong actions for current status
  - Resolution: Confirm TrayMenuBuilder receives the correct TimerStatus and that PlatformService.updateTrayMenu is invoked
- Settings not persisting:
  - Symptom: Preferences revert after restart
  - Resolution: Ensure SharedPrefsSettingsRepository writes and reads JSON via UserSettings.fromJson and that SettingsNotifier persists changes

**Section sources**
- [duration_minutes.dart:19-33](file://lib/core/domain/value_objects/duration_minutes.dart#L19-L33)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)

## Conclusion
The application’s data models emphasize immutability, type safety, and validated inputs:
- TimerState, TimerStatus, and TimerEvent form a robust state machine
- UserSettings persists user preferences with defaults and JSON support
- DurationMinutes enforces time bounds early and consistently
- PlatformMenuItem types enable platform-aware, context-sensitive tray menus

These patterns improve reliability, maintainability, and cross-platform compatibility.