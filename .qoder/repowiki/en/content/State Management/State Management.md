# State Management

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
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
This document explains the state management architecture built with Riverpod in the application. It covers:
- The Notifier-based TimerNotifier that orchestrates a pure reducer-driven state machine for timer functionality
- Immutable state updates and reactive provider updates
- Automatic ticker lifecycle management synchronized with state transitions
- The SettingsNotifier pattern for asynchronous initialization, state persistence, and cross-component sharing
- Practical patterns, performance considerations, and debugging techniques

## Project Structure
The state management is organized around two primary features:
- Timer feature: Notifier + pure reducer + immutable state
- Settings feature: AsyncNotifier + repository abstraction + persistence

```mermaid
graph TB
subgraph "App Bootstrap"
MAIN["lib/main.dart<br/>ProviderScope + app"]
end
subgraph "Timer Feature"
TN["TimerNotifier<br/>(Notifier)"]
TR["timerReducer<br/>(pure function)"]
TS["TimerState<br/>(immutable)"]
TSEvents["TimerEvent<br/>(inputs)"]
TSStatus["TimerStatus<br/>(states)"]
TDefaults["TimerDefaults<br/>(constants)"]
end
subgraph "Settings Feature"
SN["SettingsNotifier<br/>(AsyncNotifier)"]
US["UserSettings<br/>(immutable)"]
SR["SettingsRepository<br/>(interface)"]
SPR["SharedPrefsSettingsRepository<br/>(SharedPreferences)"]
end
MAIN --> TN
TN --> TR
TR --> TS
TS --> TSStatus
TN --> TDefaults
TN --> TSEvents
MAIN --> SN
SN --> US
SN --> SR
SR --> SPR
```

**Diagram sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)

## Core Components
- TimerNotifier: Riverpod Notifier that manages a 1-second ticker and delegates state transitions to a pure reducer. It exposes imperative actions (start, pause, resume, skip, reset) and keeps the reducer free of side effects.
- timerReducer: Pure function implementing a finite state machine over TimerState and TimerEvent. Returns new state instances via immutable copyWith semantics.
- TimerState: Immutable state container with fields for status, remaining seconds, configured durations, and completed sessions.
- SettingsNotifier: Riverpod AsyncNotifier that loads UserSettings asynchronously from a repository, and persists updates back to storage. It demonstrates async initialization and reactive updates.
- SettingsRepository and SharedPrefsSettingsRepository: Abstraction and implementation for persistent storage using SharedPreferences.

Key characteristics:
- Immutable updates: state is never mutated; new instances are produced via copyWith
- Reactive updates: Riverpod rebuilds consumers when provider state changes
- Lifecycle-managed ticker: starts/stops automatically based on active/inactive states

**Section sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)

## Architecture Overview
The architecture separates concerns:
- Presentation layer invokes Notifier methods
- Notifiers orchestrate side effects (ticker) and delegate pure logic to reducers
- Reducers compute new state deterministically
- Providers expose state to widgets; Riverpod handles reactive rebuilds
- SettingsNotifier integrates async initialization and persistence via repositories

```mermaid
sequenceDiagram
participant UI as "Widget"
participant TN as "TimerNotifier"
participant TR as "timerReducer"
participant TS as "TimerState"
UI->>TN : "start()/pause()/resume()/skip()/reset()"
TN->>TR : "timerReducer(state, event)"
TR-->>TN : "new TimerState"
TN->>TN : "_syncTicker(previous, current)"
alt "ticker started"
TN->>TN : "_startTicker()"
TN->>TR : "on tick -> TimerEvent.tick"
else "ticker stopped"
TN->>TN : "_stopTicker()"
end
TN-->>UI : "state change triggers rebuild"
```

**Diagram sources**
- [timer_notifier.dart:31-87](file://lib/features/timer/application/timer_notifier.dart#L31-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

## Detailed Component Analysis

### TimerNotifier Implementation
Responsibilities:
- Initialize state with default durations from TimerDefaults
- Dispatch events to the reducer and manage the ticker lifecycle
- Expose user-facing actions: start, pause, resume, skip, reset
- Synchronize ticker with active/inactive states

Ticker lifecycle:
- Starts when transitioning into focusing or breakTime
- Stops when transitioning out of those states
- Automatically dispatches TimerEvent.tick every second

```mermaid
classDiagram
class TimerNotifier {
+build() TimerState
+start(focusMinutes, breakMinutes)
+pause()
+resume()
+skip()
+reset()
-_dispatch(event)
-_syncTicker(previous, current)
-_startTicker()
-_stopTicker()
}
class TimerState {
+status
+remainingSeconds
+focusDurationSeconds
+breakDurationSeconds
+completedSessions
}
class TimerStatus {
<<enum>>
}
class TimerEvent {
<<enum>>
}
TimerNotifier --> TimerState : "manages"
TimerNotifier --> TimerStatus : "reads"
TimerNotifier --> TimerEvent : "dispatches"
```

**Diagram sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)

**Section sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)

### Timer Reducer Logic
The reducer is a pure function mapping (TimerState, TimerEvent) to TimerState. It:
- Switches on current TimerStatus
- Handles all recognized TimerEvent variants per state
- Returns the original state for unrecognized combinations
- Uses copyWith to produce immutable updates

```mermaid
flowchart TD
Start(["Reducer Entry"]) --> CheckStatus["Read current TimerStatus"]
CheckStatus --> Idle["Idle"]
CheckStatus --> Focusing["Focusing"]
CheckStatus --> Paused["Paused"]
CheckStatus --> BreakTime["BreakTime"]
CheckStatus --> BreakPaused["BreakPaused"]
CheckStatus --> Completed["Completed"]
Idle --> Idle_Start["start -> focusing + focusDuration"]
Idle --> Idle_Other["_ -> stay idle"]
Focusing --> Focus_Pause["pause -> paused"]
Focusing --> Focus_Skip["skip -> breakTime + breakDuration"]
Focusing --> Focus_Tick["tick -> decrement or switch to breakTime"]
Focusing --> Focus_Reset["reset -> idle"]
Focusing --> Focus_Other["_ -> stay focusing"]
Paused --> Paused_Resume["resume -> focusing"]
Paused --> Paused_Skip["skip -> breakTime + breakDuration"]
Paused --> Paused_Reset["reset -> idle"]
Paused --> Paused_Other["_ -> stay paused"]
BreakTime --> Break_Pause["pause -> breakPaused"]
BreakTime --> Break_Skip["skip -> idle + increment sessions"]
BreakTime --> Break_Tick["tick -> decrement or mark completed"]
BreakTime --> Break_Reset["reset -> idle"]
BreakTime --> Break_Other["_ -> stay breakTime"]
BreakPaused --> BreakPaused_Resume["resume -> breakTime"]
BreakPaused --> BreakPaused_Skip["skip -> idle + increment sessions"]
BreakPaused --> BreakPaused_Reset["reset -> idle"]
BreakPaused --> BreakPaused_Other["_ -> stay breakPaused"]
Completed --> Completed_Start["start -> focusing + focusDuration"]
Completed --> Completed_Reset["reset -> idle"]
Completed --> Completed_Other["_ -> stay completed"]
Idle_Start --> End(["New TimerState"])
Idle_Other --> End
Focus_Pause --> End
Focus_Skip --> End
Focus_Tick --> End
Focus_Reset --> End
Focus_Other --> End
Paused_Resume --> End
Paused_Skip --> End
Paused_Reset --> End
Paused_Other --> End
Break_Pause --> End
Break_Skip --> End
Break_Tick --> End
Break_Reset --> End
Break_Other --> End
BreakPaused_Resume --> End
BreakPaused_Skip --> End
BreakPaused_Reset --> End
BreakPaused_Other --> End
Completed_Start --> End
Completed_Reset --> End
Completed_Other --> End
```

**Diagram sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

**Section sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

### Timer State Machine and Immutable Updates
- TimerState is immutable; updates are produced via copyWith
- TimerStatus enumerates all valid states
- TimerEvent enumerates all external inputs
- TimerDefaults centralizes default durations and bounds

```mermaid
classDiagram
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+initial(...)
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
class TimerEvent {
<<enum>>
start
pause
resume
skip
tick
reset
}
class TimerDefaults {
<<static>>
+int focusDurationMinutes
+int breakDurationMinutes
+int minDurationMinutes
+int maxDurationMinutes
}
TimerState --> TimerStatus : "contains"
TimerState --> TimerDefaults : "initial(...) uses"
TimerEvent --> TimerState : "drives transitions"
```

**Diagram sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

**Section sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### SettingsNotifier Pattern and Persistence
SettingsNotifier:
- Loads UserSettings asynchronously from a repository
- Persists updates via repository.save and reflects the new state immediately
- Demonstrates async initialization and reactive updates

Persistence strategy:
- SettingsRepository defines load/save contract
- SharedPrefsSettingsRepository stores JSON under a single key
- UserSettings is serializable and uses defaults from TimerDefaults

```mermaid
sequenceDiagram
participant UI as "Widget"
participant SN as "SettingsNotifier"
participant SR as "SettingsRepository"
participant SPR as "SharedPreferences"
UI->>SN : "updateFocusMinutes()/updateBreakMinutes()"
SN->>SN : "copyWith(new value)"
SN->>SR : "save(UserSettings)"
SR->>SPR : "setString(key, json)"
SPR-->>SR : "success"
SR-->>SN : "Either<Success>"
SN-->>UI : "state change triggers rebuild"
```

**Diagram sources**
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:19-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L41)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)

**Section sources**
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:19-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L41)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)

### Cross-Component State Sharing
- TimerNotifier and SettingsNotifier are exposed as Riverpod providers
- Consumers watch providers to receive reactive updates
- TimerNotifier’s keepAlive ensures state survives route changes
- SettingsNotifier’s async initialization is handled via AsyncNotifier

Practical usage patterns:
- Use NotifierProvider for TimerNotifier to expose imperative controls
- Use AsyncNotifierProvider for SettingsNotifier to handle loading and errors
- Combine providers in widgets to coordinate timer and settings

**Section sources**
- [timer_notifier.g.dart:21-31](file://lib/features/timer/application/timer_notifier.g.dart#L21-L31)
- [settings_notifier.dart:11-20](file://lib/features/settings/application/settings_notifier.dart#L11-L20)

## Dependency Analysis
Provider relationships and dependencies:
- TimerNotifier depends on TimerState, TimerEvent, TimerStatus, and TimerDefaults
- TimerNotifier delegates state transitions to timerReducer
- SettingsNotifier depends on UserSettings, SettingsRepository, and SharedPreferences
- SettingsRepository is implemented by SharedPrefsSettingsRepository

```mermaid
graph LR
TN["TimerNotifier"] --> TR["timerReducer"]
TR --> TS["TimerState"]
TS --> TStatus["TimerStatus"]
TN --> TDefaults["TimerDefaults"]
SN["SettingsNotifier"] --> US["UserSettings"]
SN --> SR["SettingsRepository"]
SR --> SPR["SharedPrefsSettingsRepository"]
```

**Diagram sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)
- [user_settings.dart:11-20](file://lib/features/settings/domain/entities/user_settings.dart#L11-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)

**Section sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)

## Performance Considerations
- Immutable updates: Using copyWith avoids deep cloning overhead and enables efficient Riverpod diffing
- KeepAlive providers: Ensures timers and settings remain active across navigation
- Ticker lifecycle: Starting/stopping the ticker only during active states prevents unnecessary work
- Async initialization: SettingsNotifier defers UI rendering until initial load completes
- Event granularity: Pure reducer reduces branching complexity and improves testability

## Troubleshooting Guide
Common issues and remedies:
- Ticker not stopping: Verify _syncTicker logic checks both previous and current states and cancels when leaving active states
- State not updating: Ensure state mutations occur via copyWith and that Notifier state is reassigned after reducer invocation
- Async load failures: SettingsNotifier falls back to default UserSettings on failure; confirm repository exceptions are handled and surfaced appropriately
- JSON serialization errors: Validate UserSettings serialization/deserialization and SharedPreferences key consistency
- Provider not rebuilding: Confirm consumers are watching the correct provider and that state changes are triggered by immutable updates

**Section sources**
- [timer_notifier.dart:53-87](file://lib/features/timer/application/timer_notifier.dart#L53-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [settings_notifier.dart:28-35](file://lib/features/settings/application/settings_notifier.dart#L28-L35)
- [shared_prefs_settings_repository.dart:19-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L41)

## Conclusion
The state management architecture cleanly separates concerns:
- Pure reducers encapsulate state transitions
- Notifiers manage side effects and lifecycle
- Immutable state updates enable predictable, reactive UI
- Riverpod providers unify cross-component state sharing and lifecycle
This design yields a maintainable, testable, and performant state layer suitable for complex interactive features like timers and settings.