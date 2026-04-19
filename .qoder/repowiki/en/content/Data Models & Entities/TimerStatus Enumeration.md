# TimerStatus Enumeration

<cite>
**Referenced Files in This Document**
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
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
This document provides comprehensive documentation for the TimerStatus enumeration that defines all possible timer states in the Ultradian Timer application. TimerStatus serves as the central state machine driver for the Pomodoro-style timer, governing focus sessions, break periods, and completion states. The documentation covers each enum value, state machine transitions, reducer logic, UI rendering behavior, and platform integration features including taskbar states and tray menu items.

## Project Structure
The TimerStatus implementation spans several layers of the application architecture:

```mermaid
graph TB
subgraph "Domain Layer"
TS[timer_status.dart<br/>TimerStatus enum]
TE[timer_event.dart<br/>TimerEvent enum]
TR[timer_reducer.dart<br/>timerReducer]
TState[timer_state.dart<br/>TimerState entity]
end
subgraph "Presentation Layer"
TD[timer_display.dart<br/>TimerDisplay widget]
TC[timer_controls.dart<br/>TimerControls widget]
end
subgraph "Platform Layer"
TTF[timer_title_formatter.dart<br/>formatWindowTitle]
PP[platform_providers.dart<br/>platformSyncProvider]
TMB[tray_menu_builder.dart<br/>buildTrayMenu]
WPS[windows_platform_service.dart<br/>WindowsPlatformService]
end
TS --> TR
TE --> TR
TR --> TState
TState --> TD
TState --> TC
TState --> TTF
TState --> PP
PP --> TMB
PP --> WPS
```

**Diagram sources**
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

**Section sources**
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

## Core Components
The TimerStatus enumeration defines six distinct states that govern the timer's behavior:

### TimerStatus Values and Behaviors

| Status Value | Description | Behavior | UI Effects |
|--------------|-------------|----------|------------|
| **idle** | No session active, waiting for user to start | No countdown, ready to begin focus session | Simple display, Start button available |
| **focusing** | Focus phase with active countdown | Decrements every tick until completion | Blue theme, pulsing effect when paused |
| **paused** | Focus phase paused by user | Preserves remaining time, no ticking | Blue theme with pulsing animation |
| **breakTime** | Break phase with active countdown | Decrements every tick until completion | Green theme, normal opacity |
| **breakPaused** | Break phase paused by user | Preserves remaining time, no ticking | Green theme with pulsing animation |
| **completed** | Session cycle complete | No countdown, ready for next session | Minimal display, Start Next button |

**Section sources**
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_display.dart:78-82](file://lib/features/timer/presentation/widgets/timer_display.dart#L78-L82)

## Architecture Overview
The timer state machine operates as a pure function that transforms state based on events:

```mermaid
stateDiagram-v2
[*] --> idle
idle --> focusing : start
focusing --> paused : pause
paused --> focusing : resume
focusing --> breakTime : tick (remainingSeconds <= 1)
breakTime --> breakPaused : pause
breakPaused --> breakTime : resume
breakTime --> completed : tick (remainingSeconds <= 1)
completed --> focusing : start
completed --> idle : reset
focusing --> breakTime : skip
breakTime --> idle : skip
paused --> breakTime : skip
breakPaused --> idle : skip
idle --> idle : reset
focusing --> idle : reset
paused --> idle : reset
breakTime --> idle : reset
breakPaused --> idle : reset
completed --> idle : reset
```

**Diagram sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_reducer_test.dart:15-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L317)

## Detailed Component Analysis

### TimerStatus Implementation
The TimerStatus enum provides the foundation for all timer behavior:

```mermaid
classDiagram
class TimerStatus {
<<enumeration>>
+idle
+focusing
+paused
+breakTime
+breakPaused
+completed
}
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+TimerState.initial()
+copyWith()
}
class TimerEvent {
<<enumeration>>
+start
+pause
+resume
+skip
+tick
+reset
}
TimerState --> TimerStatus : "has"
TimerEvent --> TimerState : "drives transitions"
```

**Diagram sources**
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_event.dart:1-22](file://lib/features/timer/domain/enums/timer_event.dart#L1-L22)

### State Machine Transitions
The timerReducer implements exhaustive state transitions:

#### Idle State Transitions
- **start** → focusing: Initializes with full focus duration
- All other events → remain idle

#### Focusing State Transitions
- **pause** → paused: Preserves remaining time
- **skip** → breakTime: Jumps to break with full break duration
- **tick** → breakTime if remainingSeconds ≤ 1, otherwise decrements by 1
- **reset** → idle: Nuclear reset with zeroed sessions

#### Paused State Transitions
- **resume** → focusing: Continues from preserved time
- **skip** → breakTime: Jumps to break with full break duration
- **reset** → idle: Resets to initial state

#### BreakTime State Transitions
- **pause** → breakPaused: Preserves remaining time
- **skip** → idle: Resets to focus with incremented session count
- **tick** → completed if remainingSeconds ≤ 1, otherwise decrements by 1
- **reset** → idle: Resets with zeroed sessions

#### BreakPaused State Transitions
- **resume** → breakTime: Continues from preserved time
- **skip** → idle: Resets to focus with incremented session count
- **reset** → idle: Resets to initial state

#### Completed State Transitions
- **start** → focusing: Restarts with full focus duration
- **reset** → idle: Resets with zeroed sessions
- All other events → remain completed

**Section sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_reducer_test.dart:15-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L15-L317)

### UI State Rendering
TimerStatus directly influences UI behavior through conditional rendering:

#### TimerDisplay Widget
The display widget uses TimerStatus for:
- **Progress ring color**: Focus states (focusing/paused) use blue, break states (breakTime/breakPaused) use green
- **Opacity animation**: Paused states trigger pulsing opacity effect
- **Text color**: Matches the progress ring color scheme

#### TimerControls Widget
Button visibility and behavior depends on TimerStatus:
- **idle**: Show Start button only
- **focusing**: Show Pause, Skip, and Reset buttons
- **paused**: Show Resume and Reset buttons
- **breakTime**: Show Pause and Skip buttons
- **breakPaused**: Show Resume and Reset buttons
- **completed**: Show Start Next and Reset buttons

**Section sources**
- [timer_display.dart:78-82](file://lib/features/timer/presentation/widgets/timer_display.dart#L78-L82)
- [timer_display.dart:33-76](file://lib/features/timer/presentation/widgets/timer_display.dart#L33-L76)
- [timer_controls.dart:33-94](file://lib/features/timer/presentation/widgets/timer_controls.dart#L33-L94)

### Platform Integration Features
TimerStatus drives multiple platform integrations:

#### Taskbar Progress
Windows taskbar progress reflects current state:
- **idle/completed**: No progress indicator
- **focusing/paused**: Progress shows focus phase completion
- **breakTime/breakPaused**: Progress shows break phase completion
- **isPaused flag**: Determines progress mode (normal vs paused)

#### Window Title and Tooltip
Title formatting varies by state:
- **idle/completed**: Simple "PULSE" branding
- **focusing**: Shows remaining time with "Focus" suffix
- **paused**: Shows remaining time with "(Paused)" suffix
- **breakTime/breakPaused**: Shows remaining time with "Break" suffix

#### Tray Menu Items
Context-sensitive tray menu based on TimerStatus:
- **idle**: Start, Settings, Quit actions
- **focusing/paused**: Pause/Skip/Reset actions
- **breakTime/breakPaused**: Pause/Skip/Reset actions
- **completed**: Start Next/Reset actions

**Section sources**
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [tray_menu_builder.dart:16-68](file://lib/core/platform/tray_menu_builder.dart#L16-L68)
- [windows_platform_service.dart:52-70](file://lib/core/platform/windows_platform_service.dart#L52-L70)

## Dependency Analysis
The TimerStatus implementation demonstrates clean separation of concerns:

```mermaid
graph LR
subgraph "Core Dependencies"
TS[timer_status.dart]
TE[timer_event.dart]
TD[timer_display.dart]
TC[timer_controls.dart]
end
subgraph "Platform Dependencies"
TTF[timer_title_formatter.dart]
PP[platform_providers.dart]
TMB[tray_menu_builder.dart]
WPS[windows_platform_service.dart]
end
subgraph "State Management"
TR[timer_reducer.dart]
TState[timer_state.dart]
TDeps[timer_defaults.dart]
end
TS --> TR
TE --> TR
TR --> TState
TState --> TD
TState --> TC
TState --> TTF
TState --> PP
PP --> TMB
PP --> WPS
TState --> TDeps
```

**Diagram sources**
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

### Key Dependencies
- **TimerStatus ↔ TimerState**: Direct relationship for state representation
- **TimerEvent ↔ timerReducer**: Event-driven state transitions
- **TimerStatus ↔ UI Widgets**: Conditional rendering logic
- **TimerStatus ↔ Platform Services**: Native integration features
- **TimerDefaults**: Configuration for duration values

**Section sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

## Performance Considerations
The timer implementation prioritizes performance through several mechanisms:

### Pure Functions
- **timerReducer**: Stateless, deterministic transformations
- **formatWindowTitle**: Pure function with no side effects
- **buildTrayMenu**: Pure function with no side effects

### Efficient Platform Updates
- **Reactive synchronization**: Platform updates only occur on state changes
- **Icon caching**: Dynamic icon rendering skips unchanged specs
- **Conditional menu rebuilding**: Tray menus only rebuild when status changes

### Memory Efficiency
- **Immutable state**: Freezed entities prevent accidental mutations
- **Minimal allocations**: Pattern matching avoids unnecessary object creation

## Troubleshooting Guide

### Common State Issues
1. **Timer stuck in paused state**: Verify pause/resume events are properly dispatched
2. **Break not transitioning to completed**: Check remainingSeconds logic in timerReducer
3. **UI not updating**: Ensure platformSyncProvider is properly initialized

### Testing Strategies
The comprehensive test suite validates:
- **State transitions**: All possible (state, event) combinations
- **Edge cases**: Zero seconds, boundary conditions
- **Session accumulation**: Multi-session behavior
- **Platform integration**: Title formatting and menu building

### Debugging Tips
- Use test assertions to verify expected state transitions
- Monitor platform service calls for proper synchronization
- Validate UI rendering with different TimerStatus values
- Test event ordering and timing scenarios

**Section sources**
- [timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)

## Conclusion
The TimerStatus enumeration provides a robust foundation for the timer's state machine, enabling predictable behavior across all application layers. Its clean separation from UI and platform concerns ensures maintainability while supporting rich native integrations. The comprehensive test coverage and reactive architecture deliver reliable behavior across Windows platforms with minimal performance overhead.

The six-state model effectively captures the Pomodoro technique's essential phases while providing flexibility for user interactions through the associated TimerEvent system. This design enables future enhancements while maintaining backward compatibility and clear behavioral expectations.