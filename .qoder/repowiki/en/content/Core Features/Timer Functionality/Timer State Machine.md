# Timer State Machine

<cite>
**Referenced Files in This Document**
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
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
10. [Appendices](#appendices)

## Introduction
This document describes the timer state machine used in the application. It documents all six timer states, the events that drive transitions, the pure functional reducer logic, immutability guarantees, and the mathematical foundation of deterministic state evolution. Practical usage examples, common sequences, and edge cases are included, along with guidance on testing and predictability benefits of the immutable state model.

## Project Structure
The timer state machine resides under the features/timer domain layer and is composed of:
- Entities: immutable state representation
- Logic: pure reducer function implementing state transitions
- Enums: state and event definitions
- Tests: exhaustive coverage of state transitions and immutability

```mermaid
graph TB
subgraph "Timer Domain"
TS["TimerState<br/>immutable entity"]
TR["timerReducer<br/>pure function"]
ST["TimerStatus<br/>states enum"]
EV["TimerEvent<br/>events enum"]
DF["TimerDefaults<br/>configuration"]
end
TS --> TR
ST --> TR
EV --> TR
DF --> TS
```

**Diagram sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

**Section sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

## Core Components
- TimerState: immutable record holding the current state with fields for status, remaining time, configured durations, and completed sessions. It provides an initial factory and a copyWith operation to produce new instances.
- TimerEvent: the set of external inputs that can trigger transitions.
- TimerStatus: the six distinct states of the timer.
- timerReducer: a pure function mapping (TimerState, TimerEvent) to TimerState, with exhaustive handling of all state-event pairs and no side effects.

Key properties and behaviors:
- Immutability: state is never mutated; transitions produce new instances via copyWith.
- Determinism: given the same state and event, the reducer always yields the same next state.
- Exhaustiveness: all state-event combinations are handled; unrecognized combinations return the current state unchanged.
- Configuration: focus and break durations come from TimerDefaults and are preserved across transitions.

**Section sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

## Architecture Overview
The state machine is a pure function of state and event. There are no side effects, I/O, or external dependencies in the reducer. The presentation layer supplies TimerEvent inputs and renders UI based on TimerState.

```mermaid
sequenceDiagram
participant UI as "UI Layer"
participant Reducer as "timerReducer"
participant State as "TimerState"
UI->>Reducer : "TimerEvent"
Reducer->>State : "copyWith(...)"
State-->>Reducer : "new TimerState"
Reducer-->>UI : "updated TimerState"
UI->>UI : "re-render based on state"
```

**Diagram sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)

## Detailed Component Analysis

### States and Properties
- idle: waiting for user to start. Remaining time equals configured focus duration. Sessions are zero.
- focusing: actively counting down focus time. Decrement by one per tick until reaching zero, then transition to breakTime.
- paused: focus paused at current remaining time. Can resume or skip.
- breakTime: break period counting down. Decrement by one per tick until reaching zero, then transition to completed.
- breakPaused: break paused at current remaining time. Can resume or skip.
- completed: natural end of a session cycle. Start again to continue.

Each state exposes:
- status: current TimerStatus
- remainingSeconds: seconds left in current phase
- focusDurationSeconds: configured focus length (preserved across transitions)
- breakDurationSeconds: configured break length (preserved across transitions)
- completedSessions: number of completed cycles

**Section sources**
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### Events and Transition Semantics
- start: begins a focus session from idle or completed; resets remaining time to focus duration.
- pause: pauses the current countdown (focus or break).
- resume: resumes a paused countdown (either focus or break).
- skip: fast-forwards to the next phase (focus→break; break→idle and increment sessions).
- tick: advances the clock by one second in the active phase; triggers automatic transitions when time reaches zero.
- reset: reverts to idle with cleared sessions and remaining time set to focus duration.

Unrecognized event-to-state combinations leave the state unchanged.

**Section sources**
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_reducer.dart:19-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L95)

### Transition Logic by State and Event
The reducer delegates to private handlers per state. Below are the rules derived from the reducer:

- From idle:
  - start → focusing with remainingSeconds = focusDurationSeconds
  - all other events → no change

- From focusing:
  - pause → paused
  - skip → breakTime with remainingSeconds = breakDurationSeconds
  - tick:
    - if remainingSeconds ≤ 1 → breakTime with remainingSeconds = breakDurationSeconds
    - else → remainingSeconds - 1
  - reset → idle (sessions zeroed)
  - all other events → no change

- From paused:
  - resume → focusing
  - skip → breakTime with remainingSeconds = breakDurationSeconds
  - reset → idle
  - all other events → no change

- From breakTime:
  - pause → breakPaused
  - skip → idle with remainingSeconds = focusDurationSeconds and completedSessions + 1
  - tick:
    - if remainingSeconds ≤ 1 → completed with remainingSeconds = 0 and completedSessions + 1
    - else → remainingSeconds - 1
  - reset → idle (sessions zeroed)
  - all other events → no change

- From breakPaused:
  - resume → breakTime
  - skip → idle with remainingSeconds = focusDurationSeconds and completedSessions + 1
  - reset → idle
  - all other events → no change

- From completed:
  - start → focusing with remainingSeconds = focusDurationSeconds
  - reset → idle (sessions zeroed)
  - all other events → no change

**Section sources**
- [timer_reducer.dart:19-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L95)

### State Transition Diagrams
The following diagrams show all state-to-state transitions driven by events. Arrows represent transitions labeled with the triggering event(s). Self-loops indicate no-op events for that state.

```mermaid
stateDiagram-v2
[*] --> idle
idle --> focusing : "start"
idle --> idle : "pause/resume/skip/tick/reset"
focusing --> paused : "pause"
focusing --> breakTime : "skip"
focusing --> breakTime : "tick when remainingSeconds ≤ 1"
focusing --> focusing : "tick otherwise"
focusing --> idle : "reset"
paused --> focusing : "resume"
paused --> breakTime : "skip"
paused --> idle : "reset"
paused --> paused : "pause/resume/skip/tick/reset"
breakTime --> breakPaused : "pause"
breakTime --> idle : "skip"
breakTime --> completed : "tick when remainingSeconds ≤ 1"
breakTime --> breakTime : "tick otherwise"
breakTime --> idle : "reset"
breakPaused --> breakTime : "resume"
breakPaused --> idle : "skip"
breakPaused --> idle : "reset"
breakPaused --> breakPaused : "pause/resume/skip/tick/reset"
completed --> focusing : "start"
completed --> idle : "reset"
completed --> completed : "pause/resume/skip/tick/reset"
```

**Diagram sources**
- [timer_reducer.dart:19-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L95)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)

### Mathematical Foundation and Determinism
The reducer is a total function from the Cartesian product of states and events to states. It satisfies:
- Determinism: identical inputs yield identical outputs.
- Closure: all inputs map to valid states.
- Idempotence-like behavior for no-op events (e.g., applying pause while already paused leaves state unchanged).
- Predictability: transitions are explicit and exhaustive, enabling compositional reasoning.

This formalism supports equational reasoning and simplifies testing because each (state, event) pair has a single, well-defined outcome.

**Section sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

### Immutable State Pattern and copyWith
- TimerState is a freezed-generated immutable record.
- Transitions create new instances via copyWith, preserving unchanged fields.
- The _resetToIdle helper demonstrates a nuclear reset that restores idle with original focus duration and clears sessions.

Benefits:
- Predictability: no hidden mutations; state changes are explicit.
- Testability: deterministic outputs for fixed inputs; easy to assert equality and field updates.
- Thread-safety: immutable data eliminates race conditions.
- Composition: copyWith enables partial updates without reconstructing unrelated fields.

**Section sources**
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_state_test.dart:45-66](file://test/features/timer/domain/entities/timer_state_test.dart#L45-L66)
- [timer_reducer.dart:97-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L97-L103)

### Practical Examples and Common Sequences
- Full session cycle:
  - idle → focusing (start) → countdown → breakTime (final tick) → completed
- Skipping phases:
  - focusing → breakTime (skip)
  - breakTime → idle (skip) and increment sessions
- Pausing and resuming:
  - focusing → paused → focusing (resume)
  - breakTime → breakPaused → breakTime (resume)
- Resetting:
  - Any state → idle (reset), sessions cleared

These sequences are validated by tests covering each state’s behavior under all events.

**Section sources**
- [timer_reducer_test.dart:15-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L47)
- [timer_reducer_test.dart:49-108](file://test/features/timer/domain/logic/timer_reducer_test.dart#L49-L108)
- [timer_reducer_test.dart:109-146](file://test/features/timer/domain/logic/timer_reducer_test.dart#L109-L146)
- [timer_reducer_test.dart:148-196](file://test/features/timer/domain/logic/timer_reducer_test.dart#L148-L196)
- [timer_reducer_test.dart:198-230](file://test/features/timer/domain/logic/timer_reducer_test.dart#L198-L230)
- [timer_reducer_test.dart:232-264](file://test/features/timer/domain/logic/timer_reducer_test.dart#L232-L264)
- [timer_reducer_test.dart:266-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L266-L316)

### Edge Cases
- Tick at boundary:
  - focusing remainingSeconds = 1 or 0 → transition to breakTime
  - breakTime remainingSeconds = 1 → transition to completed
- No-op events:
  - Applying pause to paused state, resume to focusing, etc., leaves state unchanged
- Skipping with sessions:
  - breakTime skip increments completedSessions and returns to idle with focus duration
- Reset behavior:
  - reset returns to idle regardless of current state and clears sessions

**Section sources**
- [timer_reducer_test.dart:65-77](file://test/features/timer/domain/logic/timer_reducer_test.dart#L65-L77)
- [timer_reducer_test.dart:165-171](file://test/features/timer/domain/logic/timer_reducer_test.dart#L165-L171)
- [timer_reducer_test.dart:137-145](file://test/features/timer/domain/logic/timer_reducer_test.dart#L137-L145)
- [timer_reducer_test.dart:226-229](file://test/features/timer/domain/logic/timer_reducer_test.dart#L226-L229)

## Dependency Analysis
The state machine depends on:
- TimerStatus and TimerEvent enums for state and event definitions
- TimerDefaults for initial durations
- Freezed-generated copyWith for immutability

```mermaid
graph LR
EV["TimerEvent"] --> TR["timerReducer"]
ST["TimerStatus"] --> TR
DF["TimerDefaults"] --> TS["TimerState"]
TS --> TR
TR --> TS
```

**Diagram sources**
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

**Section sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

## Performance Considerations
- Pure function: O(1) time per transition; no I/O overhead.
- Immutability: copying small records is efficient; avoid unnecessary intermediate states in UI loops.
- Tick frequency: keep tick events at one-second intervals to minimize churn.
- Testing: exhaustive test coverage ensures correctness without performance regressions.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Unexpected state after event:
  - Verify the current state and event combination is handled by the reducer.
  - Confirm that no-op events are expected for the current state.
- Sessions not incrementing:
  - Ensure skip from breakTime or breakPaused occurs to return to idle and increment sessions.
- Timer stuck:
  - Check for missing tick events or incorrect remainingSeconds handling.
- Reset not working:
  - reset always returns to idle with focus duration and zero sessions.

Validation:
- Use existing tests as references for expected outcomes.
- Add targeted unit tests for custom durations and edge cases.

**Section sources**
- [timer_reducer_test.dart:15-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L47)
- [timer_reducer_test.dart:148-196](file://test/features/timer/domain/logic/timer_reducer_test.dart#L148-L196)
- [timer_reducer_test.dart:232-264](file://test/features/timer/domain/logic/timer_reducer_test.dart#L232-L264)

## Conclusion
The timer state machine is a pure, deterministic finite state automaton with six states and six events. Its design emphasizes immutability, exhaustive transitions, and predictable behavior. The reducer’s mathematical simplicity enables robust testing, compositional reasoning, and maintainable UI logic.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### A. Initial State and Defaults
- TimerState.initial sets status to idle and initializes remainingSeconds, focusDurationSeconds, and breakDurationSeconds from TimerDefaults.
- Defaults define focusDurationMinutes, breakDurationMinutes, and bounds for validation.

**Section sources**
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### B. Exhaustive Transition Coverage
- Tests verify each state’s response to all events, including no-op cases and boundary ticks.
- Full cycle tests demonstrate end-to-end progression across all states.

**Section sources**
- [timer_reducer_test.dart:15-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L47)
- [timer_reducer_test.dart:266-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L266-L316)