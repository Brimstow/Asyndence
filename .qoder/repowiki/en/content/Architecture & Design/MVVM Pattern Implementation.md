# MVVM Pattern Implementation

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [session_counter.dart](file://lib/features/timer/presentation/widgets/session_counter.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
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
This document explains how the Ultradian Timer application implements the MVVM (Model-View-ViewModel) pattern using Riverpod Notifier. In this architecture:
- Model: Immutable state entities and pure logic that define the application's data and behavior.
- View: Flutter widgets that render the UI and emit user interactions.
- ViewModel: Riverpod Notifier that mediates between the Model and the View, managing reactive state updates and lifecycle events.

The implementation emphasizes immutability, pure reducers, and reactive updates through Riverpod providers, enabling clear separation of concerns and improved testability.

## Project Structure
The application follows a layered structure:
- Application layer: Riverpod Notifier that orchestrates state transitions and manages timers.
- Domain layer: Entities, enums, and pure reducer logic that define the model.
- Presentation layer: Widgets that render the UI and bind to the ViewModel provider.

```mermaid
graph TB
subgraph "Presentation Layer"
TimerPage["TimerPage<br/>Widget tree"]
TimerDisplay["TimerDisplay<br/>Widget"]
TimerControls["TimerControls<br/>Widget"]
PhaseIndicator["PhaseIndicator<br/>Widget"]
SessionCounter["SessionCounter<br/>Widget"]
end
subgraph "Application Layer"
TimerNotifier["TimerNotifier<br/>Riverpod Notifier"]
TimerProvider["timerNotifierProvider<br/>Riverpod Provider"]
end
subgraph "Domain Layer"
TimerState["TimerState<br/>Immutable Entity"]
TimerEvent["TimerEvent<br/>Enums"]
TimerStatus["TimerStatus<br/>Enums"]
TimerReducer["timerReducer<br/>Pure Function"]
end
TimerPage --> TimerControls
TimerPage --> TimerDisplay
TimerPage --> PhaseIndicator
TimerPage --> SessionCounter
TimerControls --> TimerNotifier
TimerDisplay --> TimerNotifier
PhaseIndicator --> TimerNotifier
SessionCounter --> TimerNotifier
TimerNotifier --> TimerState
TimerNotifier --> TimerReducer
TimerReducer --> TimerState
TimerProvider --> TimerNotifier
```

**Diagram sources**
- [timer_page.dart:57-89](file://lib/features/timer/presentation/pages/timer_page.dart#L57-L89)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [session_counter.dart](file://lib/features/timer/presentation/widgets/session_counter.dart)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)
- [timer_page.dart:57-89](file://lib/features/timer/presentation/pages/timer_page.dart#L57-L89)

## Core Components
- TimerNotifier (ViewModel): A Riverpod Notifier that:
  - Initializes TimerState with default durations.
  - Exposes imperative methods (start, pause, resume, skip, reset) that dispatch pure events to the reducer.
  - Manages a 1-second ticker and synchronizes it with active states.
  - Updates state immutably via the reducer and triggers reactive UI updates.

- TimerState (Model): An immutable entity representing the timer's state, including status, remaining time, durations, and completed sessions. It provides a factory constructor for initial state and supports copyWith for immutable updates.

- TimerEvent and TimerStatus (Model): Enumerations that define the valid inputs and states of the timer state machine.

- timerReducer (Model logic): A pure function that computes the next TimerState given the current state and an event, ensuring deterministic behavior and easy testing.

- Timer Page and Widgets (View): Render the UI and call ViewModel methods in response to user interactions. They subscribe to the ViewModel provider to receive reactive updates.

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)
- [timer_page.dart:57-89](file://lib/features/timer/presentation/pages/timer_page.dart#L57-L89)

## Architecture Overview
The MVVM flow connects user interactions to UI updates through the ViewModel:

```mermaid
sequenceDiagram
participant User as "User"
participant Controls as "TimerControls"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant State as "TimerState"
participant UI as "TimerPage/Widgets"
User->>Controls : Tap action (Start/Pause/Resume/Skip/Reset)
Controls->>Notifier : Call ViewModel method
Notifier->>Reducer : Dispatch TimerEvent with current state
Reducer-->>Notifier : New TimerState (immutable)
Notifier->>Notifier : Sync ticker (start/stop)
Notifier-->>UI : Provider update (reactive rebuild)
UI-->>User : Updated UI reflecting new state
```

**Diagram sources**
- [timer_notifier.dart:31-57](file://lib/features/timer/application/timer_notifier.dart#L31-L57)
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)
- [timer_page.dart:73-80](file://lib/features/timer/presentation/pages/timer_page.dart#L73-L80)

## Detailed Component Analysis

### TimerNotifier (ViewModel)
Responsibilities:
- Initialize TimerState with defaults from TimerDefaults.
- Expose methods that dispatch events to the reducer.
- Manage a 1-second ticker and synchronize it with active states.
- Keep UI-bound logic out of the reducer, maintaining a clear separation.

Key behaviors:
- start: Optionally override durations when starting from idle or completed, then dispatch start.
- pause/resume/skip/reset: Dispatch corresponding events.
- _dispatch: Applies reducer logic and synchronizes ticker.
- _syncTicker: Starts/stops ticker based on state transitions.
- _startTicker/_stopTicker: Manage periodic tick events.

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
class TimerEvent {
<<enumeration>>
start
pause
resume
skip
tick
reset
}
TimerNotifier --> TimerState : "manages"
TimerNotifier --> TimerEvent : "dispatches"
```

**Diagram sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)

### TimerState (Model)
Characteristics:
- Immutable entity with required fields for status, timing, and session metrics.
- Factory initial(...) sets default durations from TimerDefaults.
- Copy semantics via copyWith enable safe, immutable updates.

```mermaid
classDiagram
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+initial(focusMinutes, breakMinutes) TimerState
}
```

**Diagram sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

**Section sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

### TimerEvent and TimerStatus (Model)
- TimerEvent enumerates all user-driven and system-triggered actions.
- TimerStatus enumerates all possible states of the timer.

```mermaid
classDiagram
class TimerEvent {
<<enumeration>>
+start
+pause
+resume
+skip
+tick
+reset
}
class TimerStatus {
<<enumeration>>
+idle
+focusing
+paused
+breakTime
+breakPaused
+completed
}
```

**Diagram sources**
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

**Section sources**
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

### timerReducer (Model Logic)
Behavior:
- Pure function that computes the next TimerState based on the current state and event.
- Handles transitions across all states and ensures deterministic behavior.
- Used by TimerNotifier to update state immutably.

```mermaid
flowchart TD
Start(["Dispatch TimerEvent"]) --> Reduce["Apply timerReducer(state, event)"]
Reduce --> NextState{"New TimerState?"}
NextState --> |Yes| Update["Update ViewModel state"]
NextState --> |No| NoChange["Keep current state"]
Update --> TickerSync["Sync ticker (start/stop)"]
NoChange --> End(["Rebuild UI if needed"])
TickerSync --> End
```

**Diagram sources**
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)

**Section sources**
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)

### Views (Timer Page and Widgets)
- TimerPage composes TimerDisplay, TimerControls, PhaseIndicator, and SessionCounter.
- Widgets consume the ViewModel provider and render based on TimerState.
- TimerControls invokes ViewModel methods passed as callbacks.

```mermaid
graph TB
TimerPage["TimerPage"]
TimerDisplay["TimerDisplay"]
TimerControls["TimerControls"]
PhaseIndicator["PhaseIndicator"]
SessionCounter["SessionCounter"]
TimerPage --> TimerDisplay
TimerPage --> TimerControls
TimerPage --> PhaseIndicator
TimerPage --> SessionCounter
```

**Diagram sources**
- [timer_page.dart:57-89](file://lib/features/timer/presentation/pages/timer_page.dart#L57-L89)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [session_counter.dart](file://lib/features/timer/presentation/widgets/session_counter.dart)

**Section sources**
- [timer_page.dart:57-89](file://lib/features/timer/presentation/pages/timer_page.dart#L57-L89)

## Dependency Analysis
The system exhibits low coupling and high cohesion:
- ViewModel depends only on the reducer and TimerState, keeping UI logic out of the model.
- Domain logic is pure and testable, independent of Flutter.
- Presentation widgets depend on the ViewModel provider, enabling easy replacement of the ViewModel.

```mermaid
graph LR
TimerPage["TimerPage"] --> TimerNotifier["TimerNotifier"]
TimerControls["TimerControls"] --> TimerNotifier
TimerDisplay["TimerDisplay"] --> TimerNotifier
PhaseIndicator["PhaseIndicator"] --> TimerNotifier
SessionCounter["SessionCounter"] --> TimerNotifier
TimerNotifier --> TimerState["TimerState"]
TimerNotifier --> TimerReducer["timerReducer"]
TimerReducer --> TimerState
```

**Diagram sources**
- [timer_page.dart:57-89](file://lib/features/timer/presentation/pages/timer_page.dart#L57-L89)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:30-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L30-L67)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

## Performance Considerations
- Immutability: Using immutable state reduces accidental mutations and simplifies debugging.
- Reactive updates: Riverpod efficiently rebuilds only affected parts of the UI when state changes.
- Ticker control: Starting/stopping the ticker based on active states minimizes unnecessary work.
- Pure reducer: Deterministic logic enables easy caching and avoids side effects during state computation.

## Troubleshooting Guide
Common issues and resolutions:
- UI not updating after actions:
  - Verify that ViewModel methods call the reducer and update state.
  - Ensure widgets are subscribed to the ViewModel provider.
- Ticker not stopping:
  - Confirm _syncTicker handles transitions from active to inactive states.
- Incorrect state transitions:
  - Review reducer logic for the specific event and state combination.
  - Add or consult unit tests to validate expected behavior.

Testing references:
- TimerState equality and copyWith behavior are validated in tests.
- TimerReducer transitions across all states and events are covered by tests.

**Section sources**
- [timer_state_test.dart:1-67](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L67)
- [timer_reducer_test.dart:38-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L38-L317)

## Conclusion
The Ultradian Timer implements MVVM cleanly with Riverpod Notifier as the ViewModel:
- The Model remains pure and immutable, with TimerState and timerReducer encapsulating all business logic.
- The ViewModel mediates UI interactions, manages the ticker, and updates state reactively.
- The View binds to the ViewModel provider, enabling responsive UI updates without tight coupling.

This design improves testability, maintainability, and separation of concerns, making it easier to evolve features and ensure correctness across the application.