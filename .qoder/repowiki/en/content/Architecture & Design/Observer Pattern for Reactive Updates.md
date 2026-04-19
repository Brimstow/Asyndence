# Observer Pattern for Reactive Updates

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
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
This document explains how the Ultradian Timer application implements the Observer pattern using Riverpod providers to achieve reactive updates across UI components, state managers, and platform services. It details the observer-subscriber relationships, how timer state changes propagate to trigger UI updates and platform integrations, and the benefits of this approach for consistency and reduced coupling. Practical performance considerations and best practices are also included.

## Project Structure
The application follows a layered architecture:
- Presentation layer widgets consume state from Riverpod providers.
- Application layer manages state transitions via a Riverpod Notifier.
- Domain layer defines immutable state and pure reducers for deterministic logic.
- Platform layer synchronizes native OS integrations with timer state.

```mermaid
graph TB
subgraph "Presentation Layer"
TD["TimerDisplay"]
TC["TimerControls"]
end
subgraph "Application Layer"
TN["TimerNotifier"]
end
subgraph "Domain Layer"
TS["TimerState"]
TR["timerReducer"]
TE["TimerEvent"]
TSt["TimerStatus"]
end
subgraph "Platform Layer"
PI["PlatformInitializer"]
PS["platformSyncProvider"]
end
TD --> TN
TC --> TN
TN --> TR
TR --> TS
TN --> TSt
TN --> TE
PI --> PS
PS --> TN
```

**Diagram sources**
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

**Section sources**
- [main.dart:1-47](file://lib/main.dart#L1-L47)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

## Core Components
- TimerNotifier: Riverpod Notifier that owns the timer lifecycle and ticker, delegates state logic to the reducer, and exposes imperative actions to the UI.
- timerReducer: Pure function implementing the finite state machine for the timer, producing new TimerState instances deterministically.
- TimerState: Immutable data structure representing the timer’s state at any moment.
- TimerStatus and TimerEvent: Enumerations defining the possible states and events.
- platformSyncProvider: Reactive provider that subscribes to TimerNotifier and updates platform integrations (window title, tray tooltip, taskbar progress, dynamic icon).
- PlatformInitializer: ConsumerWidget that triggers platform synchronization during app initialization.
- TimerDisplay and TimerControls: Presentation widgets that observe TimerNotifier and render UI accordingly.

**Section sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)

## Architecture Overview
The Observer pattern is implemented through Riverpod’s provider system:
- TimerNotifier emits state changes.
- platformSyncProvider listens to TimerNotifier and reacts to every change.
- UI widgets subscribe to TimerNotifier to rebuild when state changes.
- Platform services receive updates only when necessary (e.g., status transitions or icon spec changes).

```mermaid
sequenceDiagram
participant UI as "TimerDisplay/TimerControls"
participant TN as "TimerNotifier"
participant TR as "timerReducer"
participant PS as "platformSyncProvider"
participant OS as "PlatformService"
UI->>TN : "Invoke action (start/pause/resume/skip/reset)"
TN->>TR : "Apply TimerEvent"
TR-->>TN : "New TimerState"
TN-->>UI : "Notify subscribers (rebuild widgets)"
TN-->>PS : "Notify listener (reactive sync)"
PS->>OS : "Update window title, tray tooltip, taskbar progress"
PS->>OS : "Rebuild tray menu on status change"
PS->>OS : "Update dynamic icon when spec changes"
```

**Diagram sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)

## Detailed Component Analysis

### TimerNotifier: Observer Subject and State Orchestrator
- Responsibilities:
  - Initialize TimerState with defaults.
  - Dispatch TimerEvent instances to the reducer.
  - Manage a periodic 1-second ticker and stop it when inactive.
  - Expose imperative methods for UI controls.
- Observer pattern role:
  - Emits state changes to all subscribed observers (UI widgets and platform sync).
  - Subscribers react to each emitted state via Riverpod’s watch/listen mechanisms.

```mermaid
classDiagram
class TimerNotifier {
+TimerState build()
+void start(focusMinutes, breakMinutes)
+void pause()
+void resume()
+void skip()
+void reset()
-void _dispatch(event)
-void _syncTicker(prev, curr)
-void _startTicker()
-void _stopTicker()
}
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
}
class TimerReducer {
+TimerState timerReducer(state, event)
}
TimerNotifier --> TimerReducer : "delegates"
TimerReducer --> TimerState : "produces"
```

**Diagram sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)

**Section sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)

### platformSyncProvider: Reactive Observer Bridge
- Subscribes to TimerNotifier and updates platform integrations:
  - Window title and tray tooltip on every tick.
  - Taskbar progress based on active phase and pause state.
  - Tray menu rebuilds only when status changes.
  - Dynamic icon updates only when the render specification changes.
- Benefits:
  - Decouples UI from platform-specific logic.
  - Ensures consistency between UI and native OS integrations.
  - Minimizes unnecessary work via spec caching and conditional updates.

```mermaid
flowchart TD
Start(["TimerNotifier emits new state"]) --> UpdateTitle["Update window title and tray tooltip"]
UpdateTitle --> Progress["Compute taskbar progress<br/>based on status and remaining seconds"]
Progress --> StatusChange{"Status changed?"}
StatusChange --> |Yes| RebuildMenu["Rebuild tray menu with new actions"]
StatusChange --> |No| SkipMenu["Skip menu rebuild"]
RebuildMenu --> IconSpec["Build icon render spec"]
SkipMenu --> IconSpec
IconSpec --> SpecUnchanged{"Spec unchanged?"}
SpecUnchanged --> |Yes| End(["No-op"])
SpecUnchanged --> |No| RenderIcon["Render PNG bytes"]
RenderIcon --> UpdateIcon["Update dynamic icon"]
UpdateIcon --> End
```

**Diagram sources**
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

**Section sources**
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

### UI Observers: TimerDisplay and TimerControls
- TimerDisplay:
  - Observes remainingSeconds, totalSeconds, and status to render a circular progress ring and formatted time text.
  - Adds smooth animations and pause-state opacity pulsing.
- TimerControls:
  - Receives callbacks from TimerNotifier and renders context-sensitive buttons based on TimerStatus.

```mermaid
sequenceDiagram
participant TN as "TimerNotifier"
participant TD as "TimerDisplay"
participant TC as "TimerControls"
TN-->>TD : "Emit TimerState (remainingSeconds, totalSeconds, status)"
TD->>TD : "Compute progress and colors"
TD-->>TD : "Rebuild with animated progress ring"
TN-->>TC : "Emit TimerState (status)"
TC->>TC : "Switch on status to build buttons"
TC-->>TC : "Rebuild with appropriate actions"
```

**Diagram sources**
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)

**Section sources**
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)

### Timer State Machine: Deterministic Transitions
- Pure reducer maps (TimerState, TimerEvent) to new TimerState.
- Exhaustive coverage of all state and event combinations ensures predictable behavior.
- Immutable state prevents accidental mutations and simplifies debugging.

```mermaid
flowchart TD
Idle["idle"] --> |start| Focusing["focusing"]
Focusing --> |pause| Paused["paused"]
Focusing --> |skip| BreakTime["breakTime"]
Focusing --> |tick| FocusingTick{"remainingSeconds <= 1?"}
FocusingTick --> |Yes| BreakTime
FocusingTick --> |No| Focusing
Paused --> |resume| Focusing["focusing"]
Paused --> |skip| BreakTime
BreakTime --> |pause| BreakPaused["breakPaused"]
BreakTime --> |skip| Idle
BreakTime --> |tick| BreakTick{"remainingSeconds <= 1?"}
BreakTick --> |Yes| Completed["completed"]
BreakTick --> |No| BreakTime
BreakPaused --> |resume| BreakTime["breakTime"]
BreakPaused --> |skip| Idle
Completed --> |start| Focusing
Idle --> |reset| Idle
Focusing --> |reset| Idle
Paused --> |reset| Idle
BreakTime --> |reset| Idle
BreakPaused --> |reset| Idle
Completed --> |reset| Idle
```

**Diagram sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

**Section sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

### Initialization and Scope
- Application bootstraps Riverpod ProviderScope and injects a platform service implementation.
- PlatformInitializer reads platformSyncProvider to activate the observer chain before the app routes.

```mermaid
sequenceDiagram
participant Main as "main()"
participant Scope as "ProviderScope"
participant App as "PulseApp"
participant Init as "PlatformInitializer"
participant Sync as "platformSyncProvider"
Main->>Scope : "Override platformServiceProvider"
Main->>App : "Run app"
App->>Init : "Wrap with PlatformInitializer"
Init->>Sync : "watch(platformSyncProvider)"
Sync-->>Sync : "Subscribe to TimerNotifier"
```

**Diagram sources**
- [main.dart:1-47](file://lib/main.dart#L1-L47)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

**Section sources**
- [main.dart:1-47](file://lib/main.dart#L1-L47)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)

## Dependency Analysis
- Coupling:
  - UI widgets depend only on TimerNotifier’s observable state, not on reducer internals.
  - Platform layer depends only on TimerState and TimerStatus, not on UI.
- Cohesion:
  - TimerNotifier encapsulates timing and dispatch logic.
  - timerReducer encapsulates state transition logic.
  - platformSyncProvider encapsulates platform synchronization logic.
- External dependencies:
  - Riverpod for reactive state management.
  - Freezed for immutable state modeling.

```mermaid
graph LR
TN["TimerNotifier"] --> TR["timerReducer"]
TN --> TS["TimerState"]
PS["platformSyncProvider"] --> TN
TD["TimerDisplay"] --> TN
TC["TimerControls"] --> TN
PS --> OS["PlatformService"]
```

**Diagram sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)

**Section sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

## Performance Considerations
- Efficient updates:
  - platformSyncProvider conditionally rebuilds the tray menu only on status changes.
  - Dynamic icon updates are skipped when the render specification is unchanged.
  - Taskbar progress updates compute progress per tick but avoid unnecessary redraws.
- Ticker control:
  - TimerNotifier starts/stops the 1-second ticker only when active states transition occur.
- Keep-alive providers:
  - Using keepAlive reduces churn for long-lived state like settings and timers.
- Best practices:
  - Keep state immutable and pure to enable fast equality checks and minimal rebuilds.
  - Use selective listening (e.g., listen only on status changes for menus) to reduce work.
  - Avoid heavy work in listeners; delegate to lightweight platform service calls.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Symptoms: UI not updating after timer actions
  - Verify that TimerNotifier is emitting new state and UI is watching the provider.
  - Confirm that PlatformInitializer is placed above the router in the widget tree.
- Symptoms: Platform integrations not reflecting state
  - Ensure platformSyncProvider is being watched during initialization.
  - Check that the platform service implementation supports the target OS features.
- Symptoms: Excessive CPU usage
  - Confirm the ticker is stopped when not in active states.
  - Validate that dynamic icon rendering is gated by spec changes.

**Section sources**
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)

## Conclusion
The Observer pattern in Ultradian Timer is implemented through Riverpod providers, enabling a clean separation of concerns:
- TimerNotifier acts as the subject, emitting state changes.
- UI widgets and platform observers react to these changes automatically.
- The reducer ensures deterministic, testable state transitions.
- Platform integrations remain decoupled and efficient, updating only when necessary.
This design improves maintainability, reduces coupling, and scales predictably as new observers are added.