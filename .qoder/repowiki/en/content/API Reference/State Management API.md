# State Management API

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [settings_notifier.g.dart](file://lib/features/settings/application/settings_notifier.g.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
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
This document provides detailed API documentation for Riverpod state management components in the application. It covers:
- TimerNotifier class methods, state properties, and event handling patterns
- SettingsNotifier API including configuration methods, state updates, and reactive subscriptions
- Provider registration system and dependency injection patterns
- Method signatures, parameter descriptions, return values, and usage examples
- The relationship between notifiers, state objects, and UI components
- Proper subscription patterns and best practices for reactive updates

## Project Structure
The state management layer is organized around Riverpod providers and pure functional reducers:
- Timer state management: Notifier-based provider with a pure reducer driving state transitions
- Settings state management: AsyncNotifier-based provider managing asynchronous persistence
- Domain entities and enums define immutable state and events
- Providers are registered at the application entry point with dependency overrides

```mermaid
graph TB
subgraph "Application Entry"
MAIN["main.dart<br/>ProviderScope + overrides"]
end
subgraph "Timer Layer"
TN["TimerNotifier<br/>(Notifier)"]
TR["timerReducer<br/>(pure function)"]
TS["TimerState<br/>(immutable)"]
TE["TimerEvent<br/>(sealed enum)"]
TSt["TimerStatus<br/>(sealed enum)"]
TNP["timerNotifierProvider<br/>(NotifierProvider)"]
end
subgraph "Settings Layer"
SN["SettingsNotifier<br/>(AsyncNotifier)"]
US["UserSettings<br/>(immutable)"]
SR["SettingsRepository<br/>(interface)"]
SRP["settingsRepositoryProvider<br/>(Provider)"]
SPP["sharedPreferencesProvider<br/>(FutureProvider)"]
SNP["settingsNotifierProvider<br/>(AsyncNotifierProvider)"]
end
MAIN --> TNP
MAIN --> SNP
TN --> TR
TR --> TS
TN --> TS
TN --> TE
TN --> TSt
SN --> US
SN --> SR
SRP --> SR
SPP --> SR
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)
- [settings_notifier.g.dart:14-65](file://lib/features/settings/application/settings_notifier.g.dart#L14-L65)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)

## Core Components
This section documents the primary state management APIs and their responsibilities.

### TimerNotifier API
Responsibilities:
- Manage a periodic 1-second ticker
- Delegate all state logic to the pure reducer
- Expose clean methods for the presentation layer

Key methods and behavior:
- build(): Initializes TimerState with default durations
- start({focusMinutes, breakMinutes}): Starts the timer; allows overriding durations when idle or completed
- pause(): Pauses the current countdown
- resume(): Resumes a paused countdown
- skip(): Skips the current phase
- reset(): Resets to idle, clearing session count
- Internal event dispatch and ticker synchronization

State properties:
- TimerState: Immutable snapshot of the timer at any moment
- TimerStatus: Enumerates all possible states
- TimerEvent: Enumerates all events that drive transitions

Event handling pattern:
- Methods dispatch TimerEvent values to the reducer
- Reducer computes the next TimerState immutably
- Ticker lifecycle synchronized based on active/inactive state transitions

Usage examples:
- Starting a timer with custom durations
- Pausing/resuming during focus or break
- Skipping phases or resetting the session

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

### SettingsNotifier API
Responsibilities:
- Load persisted user settings asynchronously
- Update and persist settings changes
- Provide reactive subscriptions for UI components

Key methods and behavior:
- build(): Loads initial settings from repository; defaults to empty settings on failure
- updateFocusMinutes(minutes): Updates focus duration and persists
- updateBreakMinutes(minutes): Updates break duration and persists
- Internal _persist(settings): Updates state and saves to repository

State representation:
- AsyncNotifier<UserSettings>: Reactive state with AsyncData snapshots
- UserSettings: Immutable preferences with defaults

Provider dependencies:
- sharedPreferencesProvider: FutureProvider for SharedPreferences
- settingsRepositoryProvider: Provider for SettingsRepository implementation

Usage examples:
- Subscribing to settings for reactive UI updates
- Updating focus or break durations
- Handling async loading and error fallbacks

**Section sources**
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)
- [settings_notifier.g.dart:14-65](file://lib/features/settings/application/settings_notifier.g.dart#L14-L65)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

## Architecture Overview
The state management architecture separates concerns:
- Pure reducer drives state transitions deterministically
- Notifiers orchestrate side effects (ticker) and delegate logic
- Providers encapsulate dependency injection and lifecycle
- Freezed entities ensure immutability and value equality

```mermaid
sequenceDiagram
participant UI as "UI Component"
participant TN as "TimerNotifier"
participant TR as "timerReducer"
participant ST as "TimerState"
UI->>TN : start({focusMinutes?, breakMinutes?})
TN->>TR : timerReducer(state, TimerEvent.start)
TR-->>TN : TimerState (next)
TN->>TN : _syncTicker(previous, current)
TN-->>UI : state change (reactive update)
UI->>TN : pause()
TN->>TR : timerReducer(state, TimerEvent.pause)
TR-->>TN : TimerState (next)
TN->>TN : _syncTicker(previous, current)
TN-->>UI : state change (reactive update)
```

**Diagram sources**
- [timer_notifier.dart:31-57](file://lib/features/timer/application/timer_notifier.dart#L31-L57)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

## Detailed Component Analysis

### TimerNotifier Class
The TimerNotifier is a Riverpod Notifier that manages a 1-second ticker and delegates state transitions to a pure reducer.

```mermaid
classDiagram
class TimerNotifier {
+TimerState build()
+void start(focusMinutes, breakMinutes)
+void pause()
+void resume()
+void skip()
+void reset()
-void _dispatch(TimerEvent)
-void _syncTicker(TimerStatus, TimerStatus)
-void _startTicker()
-void _stopTicker()
}
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+factory initial(focusMinutes, breakMinutes)
}
class TimerEvent {
<<enum>>
start
pause
resume
skip
tick
reset
}
class TimerStatus {
<<enum>>
idle
focusing
paused
breakTime
breakPaused
completed
}
TimerNotifier --> TimerState : "manages"
TimerNotifier --> TimerEvent : "dispatches"
TimerNotifier --> TimerStatus : "transitions"
```

**Diagram sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

Method signatures and behavior:
- build(): Returns initial TimerState with configured durations
- start({focusMinutes, breakMinutes}): Overrides durations when idle/completed; dispatches start
- pause(): Dispatches pause
- resume(): Dispatches resume
- skip(): Dispatches skip
- reset(): Dispatches reset
- _dispatch(event): Applies reducer and synchronizes ticker
- _syncTicker(prev, curr): Starts/stops ticker based on active states
- _startTicker(): Creates periodic 1-second timer emitting tick
- _stopTicker(): Cancels ticker

Usage examples:
- Initialize with defaults and start a session
- Pause/resume during focus/break
- Skip phases or reset to idle

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)

### SettingsNotifier Class
The SettingsNotifier is a Riverpod AsyncNotifier that loads and persists UserSettings.

```mermaid
classDiagram
class SettingsNotifier {
+Future~UserSettings~ build()
+Future~void~ updateFocusMinutes(int)
+Future~void~ updateBreakMinutes(int)
-Future~void~ _persist(UserSettings)
}
class UserSettings {
+int focusMinutes
+int breakMinutes
+factory fromJson(Map)
}
class SettingsRepository {
<<interface>>
+Future~Either~ load()
+Future~Either~ save(UserSettings)
}
SettingsNotifier --> UserSettings : "manages"
SettingsNotifier --> SettingsRepository : "depends on"
```

**Diagram sources**
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

Method signatures and behavior:
- build(): Loads settings via repository; falls back to defaults on failure
- updateFocusMinutes(minutes): Updates focus duration and persists
- updateBreakMinutes(minutes): Updates break duration and persists
- _persist(settings): Updates AsyncData and saves to repository

Provider dependencies:
- sharedPreferencesProvider: FutureProvider<SharedPreferences>
- settingsRepositoryProvider: Provider<SettingsRepository>

Usage examples:
- Subscribe to settings for reactive UI updates
- Update durations and persist immediately
- Handle async loading and error scenarios gracefully

**Section sources**
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)
- [settings_notifier.g.dart:14-65](file://lib/features/settings/application/settings_notifier.g.dart#L14-L65)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

### Timer Reducer Logic
The reducer is a pure function mapping (TimerState, TimerEvent) to the next TimerState. It exhaustively handles all state and event combinations.

```mermaid
flowchart TD
Start(["Reducer Entry"]) --> CheckStatus["Read current TimerStatus"]
CheckStatus --> Idle["idle"]
CheckStatus --> Focusing["focusing"]
CheckStatus --> Paused["paused"]
CheckStatus --> BreakTime["breakTime"]
CheckStatus --> BreakPaused["breakPaused"]
CheckStatus --> Completed["completed"]
Idle --> Idle_Start["on start -> focusing<br/>remaining = focusDuration"]
Idle --> Idle_Other["other events -> stay idle"]
Focusing --> Focus_Pause["on pause -> paused"]
Focusing --> Focus_Skip["on skip -> breakTime<br/>remaining = breakDuration"]
Focusing --> Focus_Tick["on tick -> decrement or breakTime"]
Focusing --> Focus_Reset["on reset -> idle"]
Paused --> Pause_Resume["on resume -> focusing"]
Paused --> Pause_Skip["on skip -> breakTime"]
Paused --> Pause_Reset["on reset -> idle"]
BreakTime --> Break_Pause["on pause -> breakPaused"]
BreakTime --> Break_Skip["on skip -> idle<br/>+1 session"]
BreakTime --> Break_Tick["on tick -> decrement or completed"]
BreakTime --> Break_Reset["on reset -> idle"]
BreakPaused --> BreakPaused_Resume["on resume -> breakTime"]
BreakPaused --> BreakPaused_Skip["on skip -> idle<br/>+1 session"]
BreakPaused --> BreakPaused_Reset["on reset -> idle"]
Completed --> Completed_Start["on start -> focusing<br/>remaining = focusDuration"]
Completed --> Completed_Reset["on reset -> idle"]
Completed --> Completed_Other["other events -> stay completed"]
Idle_Start --> End(["Next TimerState"])
Idle_Other --> End
Focus_Pause --> End
Focus_Skip --> End
Focus_Tick --> End
Focus_Reset --> End
Pause_Resume --> End
Pause_Skip --> End
Pause_Reset --> End
Break_Pause --> End
Break_Skip --> End
Break_Tick --> End
Break_Reset --> End
BreakPaused_Resume --> End
BreakPaused_Skip --> End
BreakPaused_Reset --> End
Completed_Start --> End
Completed_Reset --> End
Completed_Other --> End
```

**Diagram sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

**Section sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

## Dependency Analysis
Providers and dependencies are registered at the application entry point and wired through Riverpod’s dependency graph.

```mermaid
graph LR
PS["sharedPreferencesProvider<br/>FutureProvider"] --> SR["settingsRepositoryProvider<br/>Provider"]
SR --> SN["SettingsNotifier<br/>AsyncNotifier"]
TN["TimerNotifier<br/>Notifier"] --> TR["timerReducer"]
MAIN["main.dart<br/>ProviderScope + overrides"] --> TN
MAIN --> SN
```

**Diagram sources**
- [main.dart:26-31](file://lib/main.dart#L26-L31)
- [settings_notifier.g.dart:14-43](file://lib/features/settings/application/settings_notifier.g.dart#L14-L43)
- [timer_notifier.g.dart:21-31](file://lib/features/timer/application/timer_notifier.g.dart#L21-L31)

Provider registration and overrides:
- Application bootstraps ProviderScope
- Overrides platform-specific services
- Registers timer and settings providers

Subscription patterns:
- UI subscribes to providers using Consumer or hooks
- Reacts to state changes automatically
- Uses keepAlive to maintain state across navigation

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [settings_notifier.g.dart:14-65](file://lib/features/settings/application/settings_notifier.g.dart#L14-L65)
- [timer_notifier.g.dart:21-31](file://lib/features/timer/application/timer_notifier.g.dart#L21-L31)

## Performance Considerations
- KeepAlive providers prevent unnecessary reloads across navigation
- Pure reducer ensures deterministic updates and minimal re-computation
- Ticker is started only when active (focusing or breakTime), reducing CPU usage
- AsyncNotifier defers UI rendering until async load completes
- Freezed entities enable efficient equality checks and selective updates

## Troubleshooting Guide
Common issues and resolutions:
- Timer does not start: Verify state is idle or completed before calling start; ensure durations are valid
- Timer stuck on pause: Confirm pause/resume events are dispatched in the correct order
- Settings not persisting: Check repository save operation and error handling in _persist
- Async settings not updating UI: Ensure subscription to AsyncData and handle loading/error states
- Ticker not stopping: Verify _syncTicker logic and state transitions

Best practices:
- Always dispatch TimerEvent through _dispatch to ensure ticker synchronization
- Use copyWith to create new TimerState instances immutably
- Handle AsyncData.valueOrNull safely when updating settings
- Keep UI reactive by subscribing to providers rather than polling

**Section sources**
- [timer_notifier.dart:53-86](file://lib/features/timer/application/timer_notifier.dart#L53-L86)
- [settings_notifier.dart:49-53](file://lib/features/settings/application/settings_notifier.dart#L49-L53)

## Conclusion
The state management system leverages Riverpod’s Notifier and AsyncNotifier to separate side effects from business logic. Pure reducers guarantee predictable state transitions, while providers encapsulate dependency injection and lifecycle. This design enables reactive UI updates, robust error handling, and maintainable code.