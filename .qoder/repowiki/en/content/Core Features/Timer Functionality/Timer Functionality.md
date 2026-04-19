# Timer Functionality

<cite>
**Referenced Files in This Document**
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [session_counter.dart](file://lib/features/timer/presentation/widgets/session_counter.dart)
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_defaults_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [project-state-and-phases.md](file://.agents/project-state-and-phases.md)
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
This document explains the timer functionality of Ultradian Timer, focusing on the state machine implementation, the ultradian rhythm methodology, and the UI components that enable user interaction. It covers:
- The six timer states and the events that trigger transitions
- The pure reducer logic that governs state changes
- How focus and break phases are managed and automatically switched
- Session tracking and completion semantics
- The display components, control widgets, and keyboard interaction patterns
- Practical usage examples and configuration options for focus/break durations
- The mathematical basis for optimal productivity cycles and beginner-friendly explanations of the ultradian cycle

## Project Structure
The timer feature is organized by layers:
- Domain: state model, events, statuses, and pure reducer logic
- Application: Riverpod notifier that orchestrates the ticker and dispatches events
- Presentation: widgets for display, controls, session counter, phase indicator, and the main timer page
- Core: shared defaults and platform helpers

```mermaid
graph TB
subgraph "Domain"
ES["Enums<br/>TimerEvent, TimerStatus"]
ST["Entity<br/>TimerState"]
RD["Logic<br/>timerReducer"]
end
subgraph "Application"
TN["Notifier<br/>TimerNotifier"]
end
subgraph "Presentation"
TP["Page<br/>TimerPage"]
TD["Widget<br/>TimerDisplay"]
TC["Widget<br/>TimerControls"]
SC["Widget<br/>SessionCounter"]
PI["Widget<br/>PhaseIndicator"]
end
subgraph "Core"
TDFT["Constants<br/>TimerDefaults"]
TTF["Platform<br/>timer_title_formatter"]
end
ES --> RD
ST --> RD
RD --> TN
TN --> TP
TP --> TD
TP --> TC
TP --> SC
TP --> PI
TDFT --> ST
TTF --> TP
```

**Diagram sources**
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [phase_indicator.dart:1-42](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L42)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_title_formatter.dart:1-20](file://lib/core/platform/timer_title_formatter.dart#L1-L20)

**Section sources**
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [phase_indicator.dart:1-42](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L42)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_title_formatter.dart:1-20](file://lib/core/platform/timer_title_formatter.dart#L1-L20)

## Core Components
- TimerState: immutable snapshot of the timer with status, remaining time, focus/break durations, and completed session count.
- TimerEvent: discrete inputs that drive transitions (start, pause, resume, skip, tick, reset).
- TimerStatus: the six phases (idle, focusing, paused, breakTime, breakPaused, completed).
- timerReducer: pure function implementing the state machine.
- TimerNotifier: Riverpod notifier that manages the 1-second ticker and delegates state logic to the reducer.
- Presentation widgets: TimerDisplay, TimerControls, SessionCounter, PhaseIndicator, and TimerPage.

Key behaviors:
- Pure reducer ensures deterministic state transitions with no side effects.
- TimerNotifier starts/stops the ticker based on active states (focusing, breakTime).
- Defaults define baseline durations and bounds; settings can override during idle/completed.

**Section sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

## Architecture Overview
The timer follows a clean architecture pattern:
- Domain encapsulates business rules (state, events, reducer).
- Application coordinates lifecycle and timing (ticker, dispatch).
- Presentation renders UI and exposes user actions.

```mermaid
sequenceDiagram
participant UI as "TimerPage"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant State as "TimerState"
UI->>Notifier : "start()/pause()/resume()/skip()/reset()"
Notifier->>Reducer : "timerReducer(state, event)"
Reducer-->>Notifier : "new TimerState"
Notifier->>Notifier : "_syncTicker(previous, current)"
alt "active -> inactive"
Notifier->>Notifier : "_stopTicker()"
else "inactive -> active"
Notifier->>Notifier : "_startTicker()"
loop "every 1s"
Notifier->>Reducer : "timerReducer(state, TimerEvent.tick)"
Reducer-->>Notifier : "new TimerState"
end
end
Notifier-->>UI : "state update (Riverpod)"
```

**Diagram sources**
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)

## Detailed Component Analysis

### State Machine and Pure Reducer
The reducer defines a deterministic finite state machine with six states and six events. It exhaustively handles all recognized (state, event) pairs and leaves unrecognized combinations unchanged.

States and transitions:
- idle: start → focusing; all others ignored
- focusing: pause → paused; skip → breakTime; tick → breakTime at 0/1; reset → idle
- paused: resume → focusing; skip → breakTime; reset → idle
- breakTime: pause → breakPaused; skip → idle (with session increment); tick → completed at 1; reset → idle
- breakPaused: resume → breakTime; skip → idle (with session increment); reset → idle
- completed: start → focusing; reset → idle; others ignored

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
breakTime --> completed : "tick at 1s"
completed --> focusing : "start"
idle --> idle : "reset"
focusing --> idle : "reset"
paused --> idle : "reset"
breakPaused --> idle : "reset"
breakTime --> breakTime : "tick"
completed --> completed : "tick/pause/start/reset"
```

**Diagram sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)

Implementation highlights:
- Copy-on-write via immutable state and copyWith.
- Automatic phase switching on tick when remaining seconds reach 0 or 1.
- Session increments occur only on skip from breakTime or natural completion.

**Section sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_reducer_test.dart:1-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L317)

### Timer Notifier and Ticker Lifecycle
The notifier bridges the pure reducer to Flutter:
- Starts/stops a 1-second periodic ticker based on active/inactive states.
- Dispatches events and updates state, then synchronizes the ticker.
- Allows duration overrides only when starting from idle or completed.

```mermaid
flowchart TD
Start(["Dispatch Event"]) --> Apply["Apply reducer to state"]
Apply --> Sync["Sync ticker based on status change"]
Sync --> WasActive{"Was active?"}
WasActive --> |No| ToActive{"Became active?"}
ToActive --> |Yes| StartTicker["Start 1s ticker"]
ToActive --> |No| KeepState["No ticker change"]
WasActive --> |Yes| ToInactive{"Became inactive?"}
ToInactive --> |Yes| StopTicker["Stop ticker"]
ToInactive --> |No| KeepState
StartTicker --> Tick["Periodic tick -> dispatch tick"]
Tick --> Apply
StopTicker --> End(["Done"])
KeepState --> End
```

**Diagram sources**
- [timer_notifier.dart:53-86](file://lib/features/timer/application/timer_notifier.dart#L53-L86)

**Section sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)

### Timer Display and Controls
- TimerDisplay: circular progress ring with animated progress and MM:SS text; pulses when paused.
- TimerControls: context-sensitive buttons (Start/Pause/Resume/Skip/Reset) mapped to current status.
- PhaseIndicator: animated label indicating current phase.
- SessionCounter: displays completed session count.
- TimerPage: composes widgets, wires callbacks, and provides keyboard shortcuts.

```mermaid
classDiagram
class TimerDisplay {
+int remainingSeconds
+int totalSeconds
+TimerStatus status
+build(context) Widget
}
class TimerControls {
+TimerStatus status
+onStart()
+onPause()
+onResume()
+onSkip()
+onReset()
+build(context) Widget
}
class PhaseIndicator {
+TimerStatus status
+build(context) Widget
}
class SessionCounter {
+int completedSessions
+build(context) Widget
}
class TimerPage {
+build(context) Widget
}
TimerPage --> TimerDisplay : "renders"
TimerPage --> TimerControls : "renders"
TimerPage --> PhaseIndicator : "renders"
TimerPage --> SessionCounter : "renders"
```

**Diagram sources**
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [phase_indicator.dart:1-42](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L42)
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

**Section sources**
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [phase_indicator.dart:1-42](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L42)
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

### Ultradian Rhythm Methodology
Ultradian cycles are segmented attention periods separated by brief rest intervals. The default 90-minute focus followed by a 20-minute break aligns with typical ultradian rhythms, supporting sustained concentration and recovery.

Practical usage:
- Start from idle or completed to begin a session.
- Use pause/resume to manage interruptions.
- Skip to immediately advance to the next phase when needed.
- Reset to clear progress and return to idle.

Configuration:
- Focus/break durations are configurable via settings and can be overridden at startup from idle/completed.
- Defaults and bounds are centralized in TimerDefaults.

**Section sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_notifier.dart:31-43](file://lib/features/timer/application/timer_notifier.dart#L31-L43)
- [project-state-and-phases.md:20-45](file://.agents/project-state-and-phases.md#L20-L45)

## Dependency Analysis
The domain logic depends on enums and constants; the application layer depends on the domain and integrates with Riverpod; the presentation layer depends on the application and domain.

```mermaid
graph LR
TE["TimerEvent"] --> TR["timerReducer"]
TS["TimerStatus"] --> TR
TR --> TN["TimerNotifier"]
TN --> TP["TimerPage"]
TP --> TDW["TimerDisplay"]
TP --> TCW["TimerControls"]
TP --> SCW["SessionCounter"]
TP --> PIW["PhaseIndicator"]
TDFT["TimerDefaults"] --> TS
TTF["timer_title_formatter"] --> TP
```

**Diagram sources**
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [phase_indicator.dart:1-42](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L42)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_title_formatter.dart:1-20](file://lib/core/platform/timer_title_formatter.dart#L1-L20)

**Section sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

## Performance Considerations
- Pure reducer eliminates side effects and simplifies testing and reasoning.
- Ticker runs only during active states to minimize CPU usage.
- Copy-on-write avoids mutation overhead and enables efficient Riverpod updates.
- UI animations use TweenAnimationBuilder and CustomPainter with minimal repaint cost.

## Troubleshooting Guide
Common issues and resolutions:
- Ticker not starting: ensure state transitions into focusing or breakTime; verify _syncTicker logic.
- Skipping does not increment sessions: confirm skip occurs from breakTime; session increments only on breakTime skip.
- Pausing behavior: pause from focusing goes to paused; pause from breakTime goes to breakPaused; resume returns to the appropriate phase.
- Reset behavior: reset always returns to idle with cleared sessions and resets remaining time to focus duration.
- Keyboard shortcuts: Space toggles action per status; Enter starts from idle/completed; Escape resets.

Validation references:
- State transitions and edge cases covered by unit tests for the reducer and widgets.
- Title formatting tested independently.

**Section sources**
- [timer_reducer_test.dart:1-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L317)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_defaults_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [timer_page.dart:106-132](file://lib/features/timer/presentation/pages/timer_page.dart#L106-L132)

## Conclusion
The timer subsystem implements a robust, deterministic state machine with a pure reducer, cleanly separated concerns, and responsive UI components. It supports the ultradian methodology with configurable focus/break durations, accurate session tracking, and intuitive controls. The architecture enables easy extension, testing, and maintenance.

## Appendices

### Beginner-Friendly Ultradian Cycle Explanation
- The human brain operates in cycles of focused attention separated by short recovery breaks.
- A 90-minute focus period followed by a 20-minute break aligns with most people’s natural ultradian rhythm.
- Skipping a phase lets you move forward quickly; resetting clears progress and restarts from the beginning.

### Mathematical Basis for Optimal Productivity Cycles
- Research indicates that prolonged concentration beyond one ultradian cycle leads to diminishing returns.
- Brief breaks restore alertness and improve memory consolidation.
- The 90/20 default balances deep work with recovery, but can be tuned to individual preferences.

### Practical Examples
- Starting a session: From idle or completed, press Start or use Space; optionally set focus/break minutes via settings.
- Pausing mid-focus: Press Pause; resume later with Resume.
- Skipping to break: Press Skip to jump ahead.
- Skipping out of a break: Press Skip to return to idle and start the next session.
- Resetting: Press Reset to clear sessions and return to idle.

**Section sources**
- [timer_page.dart:43-50](file://lib/features/timer/presentation/pages/timer_page.dart#L43-L50)
- [timer_notifier.dart:31-51](file://lib/features/timer/application/timer_notifier.dart#L31-L51)
- [project-state-and-phases.md:20-45](file://.agents/project-state-and-phases.md#L20-L45)