# Core Features

<cite>
**Referenced Files in This Document**
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [user_settings.freezed.dart](file://lib/features/settings/domain/entities/user_settings.freezed.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [main.dart](file://lib/main.dart)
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
This document explains the core features of Ultradian Timer, focusing on the timer state machine, focus and break phases, session tracking, settings management, and UI components. It also covers the ultradian rhythm methodology behind the timer and how it automates work–break cycles to optimize productivity. Both beginner-friendly explanations and technical implementation details are included to help users and developers understand and customize the application effectively.

## Project Structure
The application is organized around a clean architecture with clear separation of concerns:
- Core: shared constants, utilities, and platform integrations
- Features: focused feature modules (timer and settings)
- Routing: navigation layer
- Platform integrations: dynamic icon rendering, tray menu, and window title formatting

```mermaid
graph TB
subgraph "Core"
CD["constants/timer_defaults.dart"]
TF["utils/time_format.dart"]
TT["platform/timer_title_formatter.dart"]
DIR["platform/dynamic_icon_renderer.dart"]
TMB["platform/tray_menu_builder.dart"]
AT["theme/app_typography.dart"]
end
subgraph "Features"
subgraph "Timer"
TE["domain/enums/timer_event.dart"]
TS["domain/enums/timer_status.dart"]
TR["domain/logic/timer_reducer.dart"]
end
subgraph "Settings"
US["domain/entities/user_settings.dart"]
SR["domain/repositories/settings_repository.dart"]
SPR["data/shared_prefs_settings_repository.dart"]
SN["application/settings_notifier.dart"]
end
end
subgraph "App"
MAIN["main.dart"]
end
MAIN --> TR
MAIN --> SN
TR --> TE
TR --> TS
SN --> SPR
SPR --> SR
US --> CD
TR --> TF
TT --> TF
DIR --> TR
TMB --> TR
AT --> TR
```

**Diagram sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [app_typography.dart:1-44](file://lib/core/theme/app_typography.dart#L1-L44)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [main.dart](file://lib/main.dart)

**Section sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [app_typography.dart:1-44](file://lib/core/theme/app_typography.dart#L1-L44)
- [main.dart](file://lib/main.dart)

## Core Components
This section documents the timer state machine, settings management, and UI components that form the core of Ultradian Timer.

- Timer state machine
  - States: idle, focusing, paused, breakTime, breakPaused, completed
  - Events: start, pause, resume, skip, tick, reset
  - Behavior: deterministic transitions driven by a pure reducer function
  - Session tracking: completedSessions increments after a natural break completion
  - Defaults: focusDurationMinutes and breakDurationMinutes from TimerDefaults

- Settings management
  - Entity: UserSettings with defaults sourced from TimerDefaults
  - Persistence: SharedPreferences-backed repository
  - Notifier: Riverpod-powered async notifier for loading/saving
  - Serialization: JSON encoding/decoding with fallback defaults

- UI components
  - Timer display: renders MM:SS using a shared time formatter
  - Typography: dedicated font sizes for timer display
  - Controls: buttons to trigger events (start, pause/resume, skip, reset)
  - Settings page: sliders or inputs to adjust focus/break durations

- Platform integrations
  - Dynamic icon rendering: updates the app icon based on timer state
  - Tray menu: contextual actions and state indicators
  - Window title: shows formatted time for desktop environments

**Section sources**
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)
- [app_typography.dart:1-44](file://lib/core/theme/app_typography.dart#L1-L44)
- [timer_display_test.dart:1-46](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L46)

## Architecture Overview
Ultradian Timer follows a layered architecture:
- Presentation layer: widgets and UI logic
- Domain layer: enums, state, and pure reducer logic
- Application layer: Riverpod notifiers orchestrating async operations
- Data layer: repositories and persistence
- Core layer: shared constants, utilities, and platform integrations

```mermaid
graph TB
UI["Presentation Widgets<br/>TimerDisplay, Controls"] --> APP["Application Notifiers<br/>SettingsNotifier"]
APP --> DOMAIN["Domain Logic<br/>TimerReducer, Enums"]
APP --> DATA["Data Layer<br/>SettingsRepository, SharedPrefs"]
DATA --> PERSIST["Persistence<br/>SharedPreferences"]
DOMAIN --> CORE["Core Utilities<br/>TimerDefaults, TimeFormat"]
UI --> THEME["Theme & Typography"]
UI --> PLATFORM["Platform Integrations<br/>Dynamic Icon, Tray Menu, Title Formatter"]
```

**Diagram sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)
- [app_typography.dart:1-44](file://lib/core/theme/app_typography.dart#L1-L44)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)

## Detailed Component Analysis

### Timer State Machine
The timer implements a finite state machine with explicit states and events. Transitions are handled by a pure reducer that does not perform I/O or side effects. The state captures:
- Status: current phase (idle, focusing, paused, breakTime, breakPaused, completed)
- Remaining seconds: countdown value
- Completed sessions: cumulative count of full focus–break cycles

```mermaid
classDiagram
class TimerStatus {
+idle
+focusing
+paused
+breakTime
+breakPaused
+completed
}
class TimerEvent {
+start
+pause
+resume
+skip
+tick
+reset
}
class TimerReducer {
+timerReducer(state, event) TimerState
}
TimerReducer --> TimerStatus : "reads"
TimerReducer --> TimerEvent : "reads"
```

**Diagram sources**
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)

Key transitions:
- start moves from idle to focusing with focus duration
- pause toggles focusing to paused; resume returns to focusing
- skip jumps to breakTime or to idle with session increment
- tick decrements remaining seconds; at zero transitions to next phase
- reset returns to idle with focus duration and zero sessions

```mermaid
flowchart TD
Start(["TimerReducer Entry"]) --> CheckStatus["Read current TimerStatus"]
CheckStatus --> Idle["idle"]
CheckStatus --> Focusing["focusing"]
CheckStatus --> Paused["paused"]
CheckStatus --> BreakTime["breakTime"]
CheckStatus --> BreakPaused["breakPaused"]
CheckStatus --> Completed["completed"]
Idle --> |start| SetFocus["status=focusing<br/>remaining=focusDuration"]
Focusing --> |pause| ToPaused["status=paused"]
Focusing --> |skip| ToBreak["status=breakTime<br/>remaining=breakDuration"]
Focusing --> |tick| TickFocus["remaining -= 1<br/>if <= 1 then breakTime"]
Focusing --> |reset| ResetIdle["status=idle<br/>remaining=focusDuration<br/>sessions=0"]
Paused --> |resume| BackFocus["status=focusing"]
Paused --> |skip| ToBreak2["status=breakTime<br/>remaining=breakDuration"]
Paused --> |reset| ResetIdle
BreakTime --> |pause| ToBreakPaused["status=breakPaused"]
BreakTime --> |skip| IdleInc["status=idle<br/>remaining=focusDuration<br/>sessions += 1"]
BreakTime --> |tick| TickBreak["remaining -= 1<br/>if <= 1 then completed<br/>sessions += 1"]
BreakTime --> |reset| ResetIdle
BreakPaused --> |resume| BackBreak["status=breakTime"]
BreakPaused --> |skip| IdleInc2["status=idle<br/>remaining=focusDuration<br/>sessions += 1"]
BreakPaused --> |reset| ResetIdle
Completed --> |start| RestartFocus["status=focusing<br/>remaining=focusDuration"]
Completed --> |reset| ResetIdle
ResetIdle --> End(["Exit"])
```

**Diagram sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)

Practical usage examples:
- Beginner: Start a session, let it tick automatically, then pause/resume as needed
- Power user: Use skip to move between phases quickly; reset to clear progress
- Automation: Combine tick events with a periodic scheduler to drive the state machine

Validation and bounds:
- TimerDefaults define min/max durations and default focus/break lengths
- The reducer enforces transitions regardless of external input, ensuring predictable behavior

**Section sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

### Settings Management System
UserSettings encapsulates focus and break durations with defaults sourced from TimerDefaults. The system persists settings using SharedPreferences via a repository abstraction, and exposes an async notifier for UI consumption.

```mermaid
classDiagram
class UserSettings {
+int focusMinutes
+int breakMinutes
+toJson() Map
+fromJson(json) UserSettings
+copyWith(...)
}
class SettingsRepository {
<<interface>>
+load() Future<Either<Failure, UserSettings>>
+save(settings) Future<Either<Failure, void>>
}
class SharedPrefsSettingsRepository {
-SharedPreferences _prefs
+load() Future<Either<Failure, UserSettings>>
+save(settings) Future<Either<Failure, void>>
}
class SettingsNotifier {
+build() Future<UserSettings>
+updateFocusMinutes(minutes)
+updateBreakMinutes(minutes)
}
UserSettings --> TimerDefaults : "defaults"
SettingsNotifier --> SettingsRepository : "uses"
SharedPrefsSettingsRepository ..|> SettingsRepository
```

**Diagram sources**
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [user_settings.freezed.dart:1-280](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L1-L280)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

Behavior highlights:
- Defaults: focusMinutes and breakMinutes default to TimerDefaults values
- Persistence: JSON-encoded string stored under a single key
- Validation: JSON decoding falls back to defaults if keys are missing
- UI updates: SettingsNotifier updates state immediately and persists asynchronously

Practical examples:
- Adjust focus duration to 60 minutes and break to 10 minutes
- Load saved settings on startup and apply them to the timer
- Reset to defaults by saving empty JSON or deleting the key

**Section sources**
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [user_settings.freezed.dart:1-280](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L1-L280)
- [user_settings_test.dart:1-64](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L64)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

### User Interface Components
The UI centers around the timer display and controls, with typography and platform integrations enhancing usability.

- Timer display
  - Renders remaining time in MM:SS using a shared formatter
  - Tests confirm rendering for various durations and statuses

- Typography
  - Dedicated styles for large, readable timer displays

- Controls
  - Start, pause/resume, skip, and reset buttons trigger corresponding events
  - State determines which controls are enabled

- Platform integrations
  - Dynamic icon renderer adapts the app icon based on timer state
  - Tray menu builder provides quick actions and status
  - Timer title formatter updates the window title with current time

```mermaid
sequenceDiagram
participant User as "User"
participant UI as "TimerDisplay/Controls"
participant Reducer as "TimerReducer"
participant Notifier as "SettingsNotifier"
User->>UI : Click "Start"
UI->>Reducer : dispatch(start)
Reducer-->>UI : new state (focusing)
UI-->>User : display countdown
User->>UI : Click "Pause"
UI->>Reducer : dispatch(pause)
Reducer-->>UI : new state (paused)
User->>UI : Click "Resume"
UI->>Reducer : dispatch(resume)
Reducer-->>UI : new state (focusing)
User->>UI : Click "Skip"
UI->>Reducer : dispatch(skip)
Reducer-->>UI : new state (breakTime/idle depending on context)
User->>UI : Click "Reset"
UI->>Reducer : dispatch(reset)
Reducer-->>UI : new state (idle)
Notifier->>UI : update focus/break durations
UI-->>User : reflect new durations
```

**Diagram sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_display_test.dart:1-46](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L46)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)

**Section sources**
- [timer_display_test.dart:1-46](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L46)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)
- [app_typography.dart:1-44](file://lib/core/theme/app_typography.dart#L1-L44)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)

### Ultradian Rhythm Methodology
Ultradian Timer automates work–break cycles aligned with the ultradian rhythm, which promotes sustained focus and alertness through periodic rest. The methodology:
- Focus phase: sustained work within a fixed duration
- Break phase: recovery period to restore cognitive capacity
- Completed phase: marks the end of a full cycle with session counting

Implementation alignment:
- Defaults: 90-minute focus and 20-minute break align with typical ultradian cycles
- Skipping: allows manual progression between phases
- Session tracking: cumulative sessions reinforce the cycle structure

Customization:
- Users can adjust focus and break durations via settings
- Shorter cycles support deep work; longer cycles suit long tasks
- Skipping enables flexibility for meetings or interruptions

**Section sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)

## Dependency Analysis
The following diagram shows key dependencies among core components:

```mermaid
graph LR
TR["timer_reducer.dart"] --> TS["timer_status.dart"]
TR --> TE["timer_event.dart"]
TR --> TF["time_format.dart"]
TR --> CD["timer_defaults.dart"]
SN["settings_notifier.dart"] --> SPR["shared_prefs_settings_repository.dart"]
SPR --> SR["settings_repository.dart"]
US["user_settings.dart"] --> CD
US --> UGF["user_settings.freezed.dart"]
DIR["dynamic_icon_renderer.dart"] --> TR
TMB["tray_menu_builder.dart"] --> TR
TT["timer_title_formatter.dart"] --> TF
```

**Diagram sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [user_settings.freezed.dart:1-280](file://lib/features/settings/domain/entities/user_settings.freezed.dart#L1-L280)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)

**Section sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)

## Performance Considerations
- Pure reducer: state transitions are constant-time and side-effect free, minimizing overhead
- Minimal UI rebuilds: Riverpod notifier updates only changed parts of the UI
- Efficient formatting: MM:SS formatting is O(1) and lightweight
- Persistence: JSON encode/decode is fast; SharedPreferences caching reduces disk I/O
- Platform integrations: icon and tray updates are throttled to reduce redraw frequency

## Troubleshooting Guide
Common issues and resolutions:
- Settings not persisting
  - Verify SharedPreferences availability and key correctness
  - Confirm save operation completes without exceptions
  - Check failure handling in the repository wrapper

- Unexpected timer behavior
  - Ensure events are dispatched in the correct order
  - Validate state transitions using unit tests as reference
  - Confirm defaults are applied when JSON keys are missing

- UI not reflecting settings
  - Ensure SettingsNotifier is initialized and watched by widgets
  - Confirm asynchronous build completes before rendering

- Platform title/icon not updating
  - Verify platform service initialization
  - Check that state changes trigger updates in platform integrations

**Section sources**
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)

## Conclusion
Ultradian Timer delivers a robust, configurable timer that automates ultradian rhythm-based work–break cycles. Its pure state machine ensures predictable behavior, while Riverpod-powered settings enable seamless customization. Platform integrations enhance usability across devices. By combining simplicity with extensibility, the application supports both beginners and power users in optimizing productivity through structured timing.

## Appendices

### Configuration Options and Defaults
- Focus duration: default sourced from TimerDefaults
- Break duration: default sourced from TimerDefaults
- Min/max bounds: enforced via TimerDefaults
- Persistence key: single JSON string under a fixed key

**Section sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)

### Practical Examples
- Start a session: dispatch start from idle; countdown begins
- Pause/resume: toggle pause during focusing or break phases
- Skip phases: move directly to break or idle with session increment
- Reset: return to idle with fresh focus duration and zero sessions
- Customize durations: update settings via SettingsNotifier; persisted immediately

**Section sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)