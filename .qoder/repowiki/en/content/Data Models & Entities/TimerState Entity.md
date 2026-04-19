# TimerState Entity

<cite>
**Referenced Files in This Document**
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_state.freezed.dart](file://lib/features/timer/domain/entities/timer_state.freezed.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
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
This document explains the TimerState immutable entity and the @freezed annotation pattern used to generate immutable data structures. It covers all fields, the initial factory constructor, immutable transformations via copyWith, and how these patterns enable predictable state transitions in the timer reducer. It also documents the relationship between TimerState and TimerStatus, as well as TimerDefaults constants.

## Project Structure
TimerState resides in the domain layer under features/timer, alongside related enums and logic. The @freezed generator produces a companion file with derived methods for immutability, equality, hashing, and pattern matching.

```mermaid
graph TB
subgraph "Domain Entities"
TS["TimerState<br/>immutable data"]
TSG["TimerState.freezed.dart<br/>generated code"]
end
subgraph "Enums"
ST["TimerStatus<br/>phase enum"]
TE["TimerEvent<br/>transition events"]
end
subgraph "Constants"
TD["TimerDefaults<br/>duration defaults"]
end
subgraph "Logic"
TR["timerReducer<br/>pure state machine"]
end
TS --- TSG
TS --> ST
TS --> TD
TR --> TS
TR --> TE
TR --> ST
```

**Diagram sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_state.freezed.dart:1-284](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L1-L284)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)

**Section sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_state.freezed.dart:1-284](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L1-L284)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)

## Core Components
- TimerState: Immutable record-like entity holding the timer’s state at any moment.
- TimerStatus: Enumeration of all possible phases.
- TimerDefaults: Centralized constants for default durations.
- timerReducer: Pure function mapping (state, event) to new state using copyWith.

Key characteristics:
- Immutable: All fields are final and state updates produce new instances.
- Deterministic: Reducer exhaustively handles all state–event combinations.
- Predictable: copyWith preserves unchanged fields, ensuring minimal, explicit changes.

**Section sources**
- [timer_state.dart:8-33](file://lib/features/timer/domain/entities/timer_state.dart#L8-L33)
- [timer_state.freezed.dart:15-41](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L15-L41)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

## Architecture Overview
TimerState is the single source of truth for timer state. The reducer is a pure function that switches on the current status and applies event-specific transformations using copyWith. TimerStatus defines the valid states; TimerDefaults supplies sensible defaults for initial configuration.

```mermaid
sequenceDiagram
participant UI as "UI"
participant Reducer as "timerReducer"
participant State as "TimerState"
UI->>Reducer : "TimerEvent"
Reducer->>Reducer : "switch(state.status)"
Reducer->>State : "copyWith(...updated fields...)"
State-->>Reducer : "new TimerState"
Reducer-->>UI : "new TimerState"
```

**Diagram sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:19-31](file://lib/features/timer/domain/entities/timer_state.dart#L19-L31)
- [timer_state.freezed.dart:226-278](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L226-L278)

## Detailed Component Analysis

### TimerState Entity
- Purpose: Encapsulates the timer’s immutable state at any time.
- Fields:
  - status: TimerStatus representing the current phase.
  - remainingSeconds: Countdown value in seconds.
  - focusDurationSeconds: Duration of a focus segment in seconds.
  - breakDurationSeconds: Duration of a break segment in seconds.
  - completedSessions: Count of completed focus–break cycles.
- Constructor:
  - Primary factory: Requires all fields; ensures explicit initialization.
  - Initial factory: Creates an idle state with defaults from TimerDefaults or overrides.
- Equality and hashing: Generated via @freezed for value semantics.
- Pattern matching: Generated extension methods support safe, exhaustive switching.

```mermaid
classDiagram
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+copyWith(...)
+toString()
+hashCode
+operator==()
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
class TimerDefaults {
<<static>>
+int focusDurationMinutes
+int breakDurationMinutes
+int minDurationMinutes
+int maxDurationMinutes
}
TimerState --> TimerStatus : "uses"
TimerState --> TimerDefaults : "initial() uses"
```

**Diagram sources**
- [timer_state.dart:12-31](file://lib/features/timer/domain/entities/timer_state.dart#L12-L31)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_state.freezed.dart:15-41](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L15-L41)

**Section sources**
- [timer_state.dart:8-33](file://lib/features/timer/domain/entities/timer_state.dart#L8-L33)
- [timer_state.freezed.dart:15-41](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L15-L41)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### Initial Factory and Defaults
- TimerState.initial() builds an idle state with:
  - status: TimerStatus.idle
  - remainingSeconds: focusMinutes × 60
  - focusDurationSeconds: focusMinutes × 60
  - breakDurationSeconds: breakMinutes × 60
  - completedSessions: 0
- Defaults come from TimerDefaults, enabling consistent configuration across the app.

Usage examples (paths only):
- [timer_state_test.dart:8-23](file://test/features/timer/domain/entities/timer_state_test.dart#L8-L23)

**Section sources**
- [timer_state.dart:21-31](file://lib/features/timer/domain/entities/timer_state.dart#L21-L31)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_state_test.dart:8-23](file://test/features/timer/domain/entities/timer_state_test.dart#L8-L23)

### Immutable Updates via copyWith
- copyWith returns a new TimerState with only specified fields changed.
- Unchanged fields preserve identity, minimizing accidental recomputation.
- Generated implementation ensures type safety and default preservation.

Usage examples (paths only):
- [timer_state_test.dart:45-66](file://test/features/timer/domain/entities/timer_state_test.dart#L45-L66)
- [timer_reducer.dart:19-43](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L43)

**Section sources**
- [timer_state.freezed.dart:226-278](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L226-L278)
- [timer_state_test.dart:45-66](file://test/features/timer/domain/entities/timer_state_test.dart#L45-L66)
- [timer_reducer.dart:19-43](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L43)

### Relationship with TimerStatus and TimerDefaults
- TimerStatus drives reducer branches and determines allowed transitions.
- TimerDefaults provides canonical default durations used by TimerState.initial().
- Together, they ensure consistent, configurable behavior across the timer domain.

**Section sources**
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

### TimerReducer Behavior and Predictable Transitions
The reducer is a pure function that maps (TimerState, TimerEvent) to a new TimerState. It:
- Switches on state.status to route to a dedicated handler.
- Uses copyWith to update only affected fields.
- Handles all recognized events; unrecognized combinations return the original state unchanged.

```mermaid
flowchart TD
Start(["Reducer Entry"]) --> CheckStatus["Switch on state.status"]
CheckStatus --> Idle["_reduceIdle(state,event)"]
CheckStatus --> Focusing["_reduceFocusing(state,event)"]
CheckStatus --> Paused["_reducePaused(state,event)"]
CheckStatus --> BreakTime["_reduceBreakTime(state,event)"]
CheckStatus --> BreakPaused["_reduceBreakPaused(state,event)"]
CheckStatus --> Completed["_reduceCompleted(state,event)"]
Idle --> ApplyIdle["Apply idle-specific transitions"]
Focusing --> ApplyFocusing["Apply focusing transitions"]
Paused --> ApplyPaused["Apply paused transitions"]
BreakTime --> ApplyBreakTime["Apply breakTime transitions"]
BreakPaused --> ApplyBreakPaused["Apply breakPaused transitions"]
Completed --> ApplyCompleted["Apply completed transitions"]
ApplyIdle --> CopyIdle["copyWith(...)"]
ApplyFocusing --> CopyFocusing["copyWith(...)"]
ApplyPaused --> CopyPaused["copyWith(...)"]
ApplyBreakTime --> CopyBreakTime["copyWith(...)"]
ApplyBreakPaused --> CopyBreakPaused["copyWith(...)"]
ApplyCompleted --> CopyCompleted["copyWith(...)"]
CopyIdle --> End(["New TimerState"])
CopyFocusing --> End
CopyPaused --> End
CopyBreakTime --> End
CopyBreakPaused --> End
CopyCompleted --> End
```

**Diagram sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_reducer.dart:19-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L95)
- [timer_state.freezed.dart:226-278](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L226-L278)

Examples of usage in tests (paths only):
- [timer_reducer_test.dart:15-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L47)
- [timer_reducer_test.dart:49-108](file://test/features/timer/domain/logic/timer_reducer_test.dart#L49-L108)
- [timer_reducer_test.dart:109-146](file://test/features/timer/domain/logic/timer_reducer_test.dart#L109-L146)
- [timer_reducer_test.dart:148-196](file://test/features/timer/domain/logic/timer_reducer_test.dart#L148-L196)
- [timer_reducer_test.dart:198-230](file://test/features/timer/domain/logic/timer_reducer_test.dart#L198-L230)
- [timer_reducer_test.dart:232-264](file://test/features/timer/domain/logic/timer_reducer_test.dart#L232-L264)
- [timer_reducer_test.dart:266-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L266-L316)

**Section sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_reducer_test.dart:15-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L316)

## Dependency Analysis
- TimerState depends on TimerStatus and TimerDefaults.
- timerReducer depends on TimerState, TimerEvent, and TimerStatus.
- Generated code (TimerState.freezed.dart) provides equality, hashing, and copyWith.

```mermaid
graph LR
TD["TimerDefaults"] --> TS["TimerState"]
ST["TimerStatus"] --> TS
TS --> TR["timerReducer"]
TE["TimerEvent"] --> TR
TR --> TS
```

**Diagram sources**
- [timer_state.dart:3-6](file://lib/features/timer/domain/entities/timer_state.dart#L3-L6)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:1-3](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L3)

**Section sources**
- [timer_state.dart:3-6](file://lib/features/timer/domain/entities/timer_state.dart#L3-L6)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_reducer.dart:1-3](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L3)

## Performance Considerations
- Immutability with copyWith avoids deep cloning and minimizes object churn.
- Value equality (generated) enables efficient caching and change detection.
- Pure reducer logic is deterministic and easily testable, aiding performance profiling.

## Troubleshooting Guide
Common issues and checks:
- Unexpected state transitions: Verify the current TimerStatus and the event handled in the reducer.
- Incorrect durations: Confirm TimerDefaults and TimerState.initial() parameters.
- State not updating: Ensure copyWith is called with non-null values for changed fields.
- Equality surprises: Rely on generated equality; avoid manual mutations.

Relevant references (paths only):
- [timer_state_test.dart:25-43](file://test/features/timer/domain/entities/timer_state_test.dart#L25-L43)
- [timer_reducer_test.dart:15-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L316)

**Section sources**
- [timer_state_test.dart:25-43](file://test/features/timer/domain/entities/timer_state_test.dart#L25-L43)
- [timer_reducer_test.dart:15-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L316)

## Conclusion
TimerState is a well-defined, immutable entity that centralizes timer state. The @freezed pattern delivers value equality, hashing, and copyWith with minimal boilerplate. Combined with a pure reducer and explicit enums/constants, it yields predictable, testable, and maintainable state transitions across the timer domain.