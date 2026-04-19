# Timer State Machine

<cite>
**Referenced Files in This Document**
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_state.freezed.dart](file://lib/features/timer/domain/entities/timer_state.freezed.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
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
This document explains the timer state machine implementation used in the application. It focuses on the pure reducer pattern, immutable state transitions, exhaustive state coverage, and the automatic ticker lifecycle managed by the notifier. The state machine defines six states (idle, focusing, paused, breakTime, breakPaused, completed), driven by five events (start, pause, resume, skip, tick, reset). The reducer ensures predictable state changes and is fully covered by tests that validate behavior across all states and transitions.

## Project Structure
The timer feature is organized around a domain-centric design:
- Entities define the immutable state model and its initial construction.
- Enums define the state and event vocabulary.
- Logic encapsulates the pure reducer function.
- Application integrates the reducer with a Riverpod notifier that manages the ticker lifecycle.
- Presentation renders the UI based on state and exposes user-triggered events.

```mermaid
graph TB
subgraph "Domain"
TS["TimerState<br/>immutable state"]
TE["TimerEvent<br/>events"]
ST["TimerStatus<br/>states"]
RD["timerReducer<br/>pure function"]
end
subgraph "Application"
TN["TimerNotifier<br/>Riverpod Notifier"]
TK["Ticker<br/>periodic 1s"]
end
subgraph "Presentation"
TC["TimerControls<br/>UI buttons"]
TD["TimerDisplay<br/>progress + time"]
end
TS --> RD
TE --> RD
ST --> RD
RD --> TS
TN --> RD
TN --> TK
TN --> TS
TC --> TN
TD --> TS
```

**Diagram sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_notifier.dart:22-87](file://lib/features/timer/application/timer_notifier.dart#L22-L87)
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

**Section sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_notifier.dart:22-87](file://lib/features/timer/application/timer_notifier.dart#L22-L87)
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

## Core Components
- TimerState: Immutable record holding the current status, remaining time, configured durations, and completed session count. Provides an initial factory that seeds the state with defaults or user-provided minutes.
- TimerEvent: Enumerated set of external triggers: start, pause, resume, skip, tick, reset.
- TimerStatus: Enumerated set of states: idle, focusing, paused, breakTime, breakPaused, completed.
- timerReducer: Pure function mapping (TimerState, TimerEvent) to a new TimerState. It exhaustively covers all state-event combinations and returns the current state for unrecognized combinations.
- TimerNotifier: Riverpod Notifier that orchestrates the reducer and ticker lifecycle. It dispatches events, applies reducer results, and starts/stops the ticker based on active states.

Key characteristics:
- Pure reducer: No side effects, deterministic, and exhaustive.
- Immutable state: New instances produced via copyWith; original state never mutated.
- Automatic ticker lifecycle: Starts on entering active states (focusing, breakTime), stops otherwise.

**Section sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_notifier.dart:22-87](file://lib/features/timer/application/timer_notifier.dart#L22-L87)

## Architecture Overview
The state machine sits at the heart of the timer feature. The presentation layer emits user actions, which are translated into events and fed into the reducer. The reducer computes the next state immutably. The notifier manages the ticker lifecycle and ensures the tick event is dispatched automatically while active.

```mermaid
sequenceDiagram
participant UI as "TimerControls"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant State as "TimerState"
participant Ticker as "Ticker"
UI->>Notifier : "start()"
Notifier->>State : "apply reducer(start)"
State-->>Notifier : "new state"
Notifier->>Ticker : "start periodic tick"
Ticker-->>Notifier : "tick"
Notifier->>Reducer : "reducer(state, tick)"
Reducer-->>Notifier : "next state"
Notifier->>State : "replace state"
Note over Ticker,Notifier : "Ticker stops when leaving active states"
```

**Diagram sources**
- [timer_controls.dart:33-94](file://lib/features/timer/presentation/widgets/timer_controls.dart#L33-L94)
- [timer_notifier.dart:31-87](file://lib/features/timer/application/timer_notifier.dart#L31-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

## Detailed Component Analysis

### TimerState: Immutable State Model
- Purpose: Encapsulate the entire timer state as a single immutable record.
- Fields:
  - status: Current TimerStatus.
  - remainingSeconds: Time left in the current phase.
  - focusDurationSeconds: Configured focus duration.
  - breakDurationSeconds: Configured break duration.
  - completedSessions: Count of completed focus/break cycles.
- Construction:
  - initial factory sets status to idle and seeds durations from defaults or provided minutes.
- Equality and copyWith: Freezed-generated equality and copyWith preserve unchanged fields, enabling safe immutable updates.

Validation and edge cases:
- Defaults validated in tests ensure correct initial values.
- CopyWith preserves unchanged fields, preventing accidental mutations.

**Section sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_state_test.dart:8-23](file://test/features/timer/domain/entities/timer_state_test.dart#L8-L23)
- [timer_state_test.dart:45-66](file://test/features/timer/domain/entities/timer_state_test.dart#L45-L66)

### TimerEvent and TimerStatus: Vocabulary
- TimerEvent: start, pause, resume, skip, tick, reset.
- TimerStatus: idle, focusing, paused, breakTime, breakPaused, completed.
These enums define the complete domain vocabulary for the state machine.

**Section sources**
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

### timerReducer: Pure State Machine
- Signature: (TimerState, TimerEvent) -> TimerState.
- Behavior:
  - Switches on current status and delegates to a private reducer for that state.
  - Exhaustively handles recognized events; unrecognized combinations return the current state unchanged.
- State-specific reducers:
  - idle: start -> focusing; others ignored.
  - focusing: pause -> paused; skip -> breakTime; tick decrements or transitions to breakTime; reset -> idle.
  - paused: resume -> focusing; skip -> breakTime; reset -> idle.
  - breakTime: pause -> breakPaused; skip -> idle+session++; tick decrements or transitions to completed; reset -> idle.
  - breakPaused: resume -> breakTime; skip -> idle+session++; reset -> idle.
  - completed: start -> focusing; reset -> idle.
- Reset helper: _resetToIdle resets status to idle, remainingSeconds to focusDurationSeconds, and completedSessions to 0.

Exhaustive coverage:
- Tests verify every state and event combination, including edge cases like tick at 1 second and 0 seconds.

**Section sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_reducer.dart:19-25](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L25)
- [timer_reducer.dart:27-43](file://lib/features/timer/domain/logic/timer_reducer.dart#L27-L43)
- [timer_reducer.dart:45-53](file://lib/features/timer/domain/logic/timer_reducer.dart#L45-L53)
- [timer_reducer.dart:55-73](file://lib/features/timer/domain/logic/timer_reducer.dart#L55-L73)
- [timer_reducer.dart:75-85](file://lib/features/timer/domain/logic/timer_reducer.dart#L75-L85)
- [timer_reducer.dart:87-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L87-L95)
- [timer_reducer_test.dart:15-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L47)
- [timer_reducer_test.dart:49-108](file://test/features/timer/domain/logic/timer_reducer_test.dart#L49-L108)
- [timer_reducer_test.dart:110-146](file://test/features/timer/domain/logic/timer_reducer_test.dart#L110-L146)
- [timer_reducer_test.dart:148-196](file://test/features/timer/domain/logic/timer_reducer_test.dart#L148-L196)
- [timer_reducer_test.dart:198-230](file://test/features/timer/domain/logic/timer_reducer_test.dart#L198-L230)
- [timer_reducer_test.dart:232-264](file://test/features/timer/domain/logic/timer_reducer_test.dart#L232-L264)

### TimerNotifier: Automatic Ticker Lifecycle
- Responsibilities:
  - Initialize state via TimerState.initial.
  - Expose imperative methods that map to events: start, pause, resume, skip, reset.
  - Dispatch events to the reducer and update state.
  - Synchronize ticker lifecycle based on state transitions.
- Ticker management:
  - _syncTicker determines whether to start or stop the ticker based on active states (focusing, breakTime).
  - _startTicker creates a periodic 1-second timer that dispatches tick.
  - _stopTicker cancels the ticker and clears the reference.
- Duration override:
  - start allows overriding focus/break minutes only when transitioning from idle or completed.

Predictable state changes:
- Each action is a pure dispatch through the reducer, ensuring deterministic outcomes.

**Section sources**
- [timer_notifier.dart:22-29](file://lib/features/timer/application/timer_notifier.dart#L22-L29)
- [timer_notifier.dart:31-51](file://lib/features/timer/application/timer_notifier.dart#L31-L51)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)
- [timer_notifier.dart:63-74](file://lib/features/timer/application/timer_notifier.dart#L63-L74)
- [timer_notifier.dart:76-86](file://lib/features/timer/application/timer_notifier.dart#L76-L86)

### Presentation Layer: Controls and Display
- TimerControls: Renders context-sensitive buttons based on TimerStatus and invokes callbacks.
- TimerDisplay: Shows a circular progress ring and formatted time text, adjusting colors and animations based on status.

Integration:
- The presentation layer subscribes to TimerState and calls TimerNotifier methods in response to user actions.

**Section sources**
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

### State Machine Diagram
```mermaid
stateDiagram-v2
[*] --> idle
idle --> focusing : "start"
focusing --> paused : "pause"
paused --> focusing : "resume"
focusing --> breakTime : "skip"
breakTime --> breakPaused : "pause"
breakPaused --> breakTime : "resume"
breakTime --> idle : "skip"
idle --> completed : "start -> tick to completion"
completed --> focusing : "start"
focusing --> idle : "reset"
paused --> idle : "reset"
breakTime --> idle : "reset"
breakPaused --> idle : "reset"
completed --> idle : "reset"
```

**Diagram sources**
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

### Event-Driven Updates and Predictable Transitions
- All state changes originate from TimerEvent inputs.
- The reducer is pure and exhaustive, ensuring:
  - Deterministic outcomes for every (state, event) pair.
  - No side effects in the reducer; side effects are isolated in the notifier (ticker).
- Tests validate:
  - Correct progression through a full cycle (idle -> focus -> break -> completed).
  - Accumulation of completedSessions across cycles.
  - Edge cases like tick at boundary conditions.

**Section sources**
- [timer_reducer_test.dart:266-298](file://test/features/timer/domain/logic/timer_reducer_test.dart#L266-L298)
- [timer_reducer_test.dart:300-315](file://test/features/timer/domain/logic/timer_reducer_test.dart#L300-L315)

### Examples of State Validation and Edge Case Handling
- Idle state:
  - start transitions to focusing with full focus duration.
  - Other events leave state unchanged.
- Focusing state:
  - tick decrements by 1; at 1 or 0 seconds, transitions to breakTime.
  - pause -> paused; skip -> breakTime; reset -> idle.
- Paused state:
  - resume -> focusing; skip -> breakTime; reset -> idle.
- BreakTime state:
  - tick decrements by 1; at 1 second, transitions to completed and increments completedSessions.
  - pause -> breakPaused; skip -> idle+session++; reset -> idle.
- BreakPaused state:
  - resume -> breakTime; skip -> idle+session++; reset -> idle.
- Completed state:
  - start -> focusing; reset -> idle.

**Section sources**
- [timer_reducer_test.dart:15-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L47)
- [timer_reducer_test.dart:49-108](file://test/features/timer/domain/logic/timer_reducer_test.dart#L49-L108)
- [timer_reducer_test.dart:110-146](file://test/features/timer/domain/logic/timer_reducer_test.dart#L110-L146)
- [timer_reducer_test.dart:148-196](file://test/features/timer/domain/logic/timer_reducer_test.dart#L148-L196)
- [timer_reducer_test.dart:198-230](file://test/features/timer/domain/logic/timer_reducer_test.dart#L198-L230)
- [timer_reducer_test.dart:232-264](file://test/features/timer/domain/logic/timer_reducer_test.dart#L232-L264)

### Debugging State Transitions
Recommended approaches:
- Log state transitions in the notifier around dispatch and after reducer application.
- Add assertions to verify expected state changes in tests.
- Use snapshot-style tests to capture state after sequences of events.
- Validate ticker lifecycle by asserting ticker existence during active states and absence during inactive states.

**Section sources**
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)
- [timer_notifier.dart:63-74](file://lib/features/timer/application/timer_notifier.dart#L63-L74)

## Dependency Analysis
The state machine follows a layered dependency structure:
- Domain depends on enums and entities.
- Logic depends on domain types.
- Application depends on domain and logic.
- Presentation depends on domain enums and state.

```mermaid
graph LR
E["timer_event.dart"] --> R["timer_reducer.dart"]
S["timer_status.dart"] --> R
T["timer_state.dart"] --> R
R --> N["timer_notifier.dart"]
N --> P1["timer_controls.dart"]
N --> P2["timer_display.dart"]
D["timer_defaults.dart"] --> N
D --> T
```

**Diagram sources**
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_notifier.dart:22-87](file://lib/features/timer/application/timer_notifier.dart#L22-L87)
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

**Section sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_notifier.dart:22-87](file://lib/features/timer/application/timer_notifier.dart#L22-L87)

## Performance Considerations
- Pure reducer: No I/O or side effects; fast and predictable.
- Immutable updates: copyWith is efficient for small records; keep state minimal.
- Ticker lifecycle: Starting/stopping the ticker avoids unnecessary work when inactive.
- UI rendering: TimerDisplay uses TweenAnimationBuilder for smooth updates without heavy recomputation.

## Troubleshooting Guide
Common issues and resolutions:
- Ticker not stopping: Verify _syncTicker logic and that the state transition leaves active states.
- Unexpected state after reset: Ensure reset routes to idle and completedSessions is zeroed.
- Skipping not working: Confirm skip transitions occur only from focusing to breakTime and from breakTime to idle+session++.
- Tick not decrementing: Validate that tick is dispatched only while active and that remainingSeconds is decremented correctly.

**Section sources**
- [timer_notifier.dart:63-74](file://lib/features/timer/application/timer_notifier.dart#L63-L74)
- [timer_reducer_test.dart:91-97](file://test/features/timer/domain/logic/timer_reducer_test.dart#L91-L97)
- [timer_reducer_test.dart:185-190](file://test/features/timer/domain/logic/timer_reducer_test.dart#L185-L190)
- [timer_reducer_test.dart:220-224](file://test/features/timer/domain/logic/timer_reducer_test.dart#L220-L224)

## Conclusion
The timer state machine is a robust, pure reducer implementation that guarantees predictable state transitions across six states and six events. Immutable state updates, exhaustive coverage, and automatic ticker lifecycle management combine to deliver a reliable and testable timer feature. The presentation layer remains dumb and responsive, while the application layer cleanly bridges user actions to state changes via Riverpod.