# Timer Notifier & Lifecycle

<cite>
**Referenced Files in This Document**
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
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
This document explains the TimerNotifier implementation and timer lifecycle management in the application. It focuses on how the Riverpod Notifier pattern is used to bridge a pure reducer state machine to Flutter, how the automatic ticker is managed with safe initialization and cleanup, and how the system integrates with the reducer-driven state model. It also covers tick scheduling, automatic state updates, resource management, thread-safety considerations, and performance optimization techniques. Practical usage patterns, testing strategies, and debugging approaches for timing-related issues are included.

## Project Structure
The timer feature is organized around a clear separation of concerns:
- Application layer: a Riverpod Notifier manages lifecycle and dispatches events to the reducer.
- Domain layer: a pure reducer defines state transitions and immutable state.
- Presentation layer: widgets consume the notifier’s state and trigger actions.
- Constants: shared defaults for durations.

```mermaid
graph TB
subgraph "Presentation"
TP["TimerPage<br/>consumes notifier"]
TD["TimerDisplay<br/>visual progress"]
end
subgraph "Application"
TN["TimerNotifier<br/>Riverpod Notifier"]
GEN["timer_notifier.g.dart<br/>generated provider"]
end
subgraph "Domain"
TR["timerReducer<br/>pure function"]
TS["TimerState<br/>immutable"]
ST["TimerStatus<br/>enum"]
EV["TimerEvent<br/>enum"]
DF["TimerDefaults<br/>constants"]
end
TP --> TN
TD --> TP
TN --> TR
TN --> TS
TR --> TS
TN --> ST
TN --> EV
TN --> DF
GEN --> TN
```

**Diagram sources**
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

**Section sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_notifier.g.dart:1-36](file://lib/features/timer/application/timer_notifier.g.dart#L1-L36)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

## Core Components
- TimerNotifier (Riverpod Notifier): Manages the 1-second ticker lifecycle and delegates state transitions to the reducer. It exposes imperative methods for the UI and ensures the ticker starts/stops based on active/inactive states.
- timerReducer (pure reducer): A deterministic state machine mapping (TimerState, TimerEvent) to new TimerState without side effects.
- TimerState (immutable): Holds the current status, remaining seconds, durations, and completed session count.
- TimerStatus and TimerEvent (enums): Define the finite set of states and events.
- TimerDefaults (constants): Centralized default durations and bounds.
- TimerDisplay and TimerPage: Presentation layer consuming the notifier’s state and invoking notifier methods.

Key responsibilities:
- Notifier lifecycle: initialize state, manage ticker, dispatch events, and synchronize ticker with state transitions.
- Reducer purity: exhaustive coverage of state/event pairs, predictable outcomes, and no side effects.
- Presentation: render progress and status, and forward user actions to the notifier.

**Section sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

## Architecture Overview
The system follows a unidirectional data flow:
- UI triggers actions via TimerPage.
- TimerPage reads TimerNotifier and invokes methods (start, pause, resume, skip, reset).
- TimerNotifier applies the reducer and updates state.
- TimerNotifier synchronizes the ticker based on state transitions.
- TimerDisplay renders the current state.

```mermaid
sequenceDiagram
participant UI as "TimerPage"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant State as "TimerState"
participant Ticker as "Timer.periodic"
UI->>Notifier : "start()/pause()/resume()/skip()/reset()"
Notifier->>Reducer : "timerReducer(state, event)"
Reducer-->>Notifier : "new TimerState"
Notifier->>Notifier : "_syncTicker(previous, current)"
alt "ticker should start"
Notifier->>Ticker : "Timer.periodic(1s)"
Ticker-->>Notifier : "onTick -> _dispatch(tick)"
Notifier->>Reducer : "timerReducer(newState, tick)"
Reducer-->>Notifier : "updated TimerState"
else "ticker should stop"
Notifier->>Ticker : "cancel()"
end
Notifier-->>UI : "state update (Riverpod)"
UI->>UI : "rebuild TimerDisplay"
```

**Diagram sources**
- [timer_page.dart:22-80](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L80)
- [timer_notifier.dart:31-86](file://lib/features/timer/application/timer_notifier.dart#L31-L86)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_display.dart:27-76](file://lib/features/timer/presentation/widgets/timer_display.dart#L27-L76)

## Detailed Component Analysis

### TimerNotifier (Riverpod Notifier)
Responsibilities:
- Initialize state with defaults from TimerDefaults.
- Expose imperative methods for UI actions.
- Dispatch events to the reducer and update state.
- Synchronize the 1-second ticker with active/inactive states.

Lifecycle management:
- Initialization: build() returns TimerState.initial with default durations.
- Start/Resume/Pause/Skip/Reset: map to TimerEvent variants and delegate to reducer.
- Ticker synchronization: _syncTicker checks previous/current status and starts or stops the ticker accordingly.
- Ticker creation: _startTicker cancels existing ticker, then creates a new periodic timer emitting tick events.
- Cleanup: _stopTicker cancels the timer and clears the reference.

Thread-safety and concurrency:
- Riverpod Notifier state updates are atomic from the UI thread perspective.
- The periodic timer runs on Dart’s default Timer implementation; avoid mutating state outside the reducer dispatch flow.
- The reducer is pure and side-effect free, minimizing race conditions.

```mermaid
classDiagram
class TimerNotifier {
-Timer _ticker
+build() TimerState
+start(focusMinutes, breakMinutes) void
+pause() void
+resume() void
+skip() void
+reset() void
-_dispatch(event) void
-_syncTicker(previous, current) void
-_startTicker() void
-_stopTicker() void
}
class TimerState {
+status
+remainingSeconds
+focusDurationSeconds
+breakDurationSeconds
+completedSessions
}
class TimerStatus
class TimerEvent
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
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)

### timerReducer (Pure State Machine)
Behavior:
- Exhaustive switch over TimerStatus with dedicated handlers per state.
- Each handler responds to recognized TimerEvent variants and returns a new TimerState via copyWith.
- Unrecognized combinations return the current state unchanged.
- Special transitions:
  - Focus tick at 1 second moves to breakTime with full break duration.
  - Break tick at 1 second moves to completed and increments session count.
  - Skip transitions: focus → break, break → idle with session increment.

```mermaid
flowchart TD
Start(["Reducer Entry"]) --> ReadStatus["Read current TimerStatus"]
ReadStatus --> Idle["_reduceIdle"]
ReadStatus --> Focus["_reduceFocusing"]
ReadStatus --> Paused["_reducePaused"]
ReadStatus --> Break["_reduceBreakTime"]
ReadStatus --> BreakPaused["_reduceBreakPaused"]
ReadStatus --> Completed["_reduceCompleted"]
Idle --> IdleResult{"Event handled?"}
Focus --> FocusResult{"Event handled?"}
Paused --> PausedResult{"Event handled?"}
Break --> BreakResult{"Event handled?"}
BreakPaused --> BreakPausedResult{"Event handled?"}
Completed --> CompletedResult{"Event handled?"}
IdleResult --> |Yes| NewState["Return new TimerState"]
IdleResult --> |No| KeepState["Return original state"]
FocusResult --> |Yes| NewState
FocusResult --> |No| KeepState
PausedResult --> |Yes| NewState
PausedResult --> |No| KeepState
BreakResult --> |Yes| NewState
BreakResult --> |No| KeepState
BreakPausedResult --> |Yes| NewState
BreakPausedResult --> |No| KeepState
CompletedResult --> |Yes| NewState
CompletedResult --> |No| KeepState
```

**Diagram sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

**Section sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

### TimerState (Immutable Data Model)
- Immutable record with required fields: status, remainingSeconds, focusDurationSeconds, breakDurationSeconds, completedSessions.
- Factory constructor TimerState.initial sets idle state with defaults from TimerDefaults.
- Copy semantics via copyWith ensure new instances are produced on each transition.

```mermaid
classDiagram
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+TimerState.initial(focusMinutes, breakMinutes)
}
```

**Diagram sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

**Section sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

### TimerStatus and TimerEvent (Enums)
- TimerStatus enumerates all possible states: idle, focusing, paused, breakTime, breakPaused, completed.
- TimerEvent enumerates all external inputs: start, pause, resume, skip, tick, reset.

**Section sources**
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)

### TimerDefaults (Constants)
- Provides default focus and break durations plus bounds.
- Used by TimerState.initial and can be overridden by UI actions.

**Section sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### TimerDisplay (Presentation)
- Renders a circular progress ring and formatted time text.
- Uses AnimatedBuilder/TweenAnimationBuilder for smooth progress interpolation.
- Adds a pulsing opacity effect when paused.

**Section sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

### TimerPage (Presentation Orchestration)
- Watches TimerNotifier and reads the current state.
- Reads settings asynchronously to override durations on start.
- Composes TimerDisplay, TimerControls, and SessionCounter.
- Handles keyboard shortcuts and routes to settings.

**Section sources**
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

## Dependency Analysis
- TimerNotifier depends on:
  - TimerDefaults for initial durations.
  - TimerState for immutable state representation.
  - TimerStatus and TimerEvent for state machine inputs.
  - timerReducer for pure state transitions.
- TimerPage depends on TimerNotifier and settings provider.
- TimerDisplay depends on TimerState-derived values and TimerStatus for rendering.

```mermaid
graph LR
TN["TimerNotifier"] --> TR["timerReducer"]
TN --> TS["TimerState"]
TN --> DF["TimerDefaults"]
TN --> EV["TimerEvent"]
TN --> ST["TimerStatus"]
TP["TimerPage"] --> TN
TD["TimerDisplay"] --> TP
TD --> ST
```

**Diagram sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

**Section sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

## Performance Considerations
- Ticker efficiency: A single 1-second Timer is used. It is started only during active states (focusing, breakTime) and stopped otherwise, minimizing CPU wake-ups.
- State immutability: Copying state on each transition is lightweight and avoids mutation overhead. The UI rebuilds only when state changes.
- Rendering optimization: TimerDisplay uses TweenAnimationBuilder with short durations for smooth but efficient animations.
- Memory management: _stopTicker cancels timers and drops references to prevent leaks. KeepAlive provider ensures the notifier persists across rebuilds without retaining stale timers.
- Event dispatch: _dispatch updates state and immediately syncs ticker, avoiding redundant work.
- Bounds: TimerDefaults enforces sane min/max durations to prevent excessive tick counts or UI churn.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Ticker not stopping: Verify _syncTicker logic and ensure inactive states (idle, paused, breakPaused, completed) cancel the ticker.
- Stale durations after reset: Confirm reset transitions to idle and resets completedSessions to 0; verify TimerState.initial is called when starting from idle/completed.
- Skipping behavior: Ensure skip transitions are correct: focus → break, break → idle with session increment.
- Keyboard shortcuts: Validate TimerPage shortcut handlers route to the correct notifier methods.
- Testing lifecycle: Use unit tests to assert state transitions across all (status, event) pairs and full cycles.

Testing references:
- State equality and copyWith behavior: [timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- Exhaustive reducer tests: [timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)

**Section sources**
- [timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)

## Conclusion
The TimerNotifier implementation cleanly separates concerns: the Notifier manages lifecycle and dispatches to a pure reducer, while the reducer defines deterministic state transitions. The 1-second ticker is synchronized with active states, ensuring efficient resource usage. The immutable state model and Riverpod integration provide predictable UI updates and easy testing. Following the patterns documented here yields robust, maintainable timer-based applications.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Usage Patterns
- Starting with custom durations: Call start with focusMinutes and/or breakMinutes to override defaults when starting from idle or completed.
- Controlling the timer: Use pause/resume for focus/break phases; skip to advance to the next phase; reset to return to idle.
- Presentation integration: Watch timerNotifierProvider in TimerPage and pass state to TimerDisplay and controls.

**Section sources**
- [timer_notifier.dart:31-51](file://lib/features/timer/application/timer_notifier.dart#L31-L51)
- [timer_page.dart:22-80](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L80)

### Thread Safety and Concurrency Best Practices
- Keep state mutations inside the reducer; avoid direct state writes outside _dispatch.
- Treat the periodic timer as a single event source; do not spawn additional timers.
- Prefer immutable updates and rely on Riverpod’s reactive updates for UI consistency.
- Avoid long-running synchronous work in the reducer; keep it pure and fast.

[No sources needed since this section provides general guidance]

### Platform Integration Notes
- The application initializes platform services in main; while the timer itself is platform-agnostic, ensure platform-specific integrations (e.g., Windows) are initialized before app startup.

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)