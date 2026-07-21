# Timer Functionality

<cite>
**Referenced Files in This Document**
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [break_phase.dart](file://lib/features/timer/domain/enums/break_phase.dart)
- [break_mode.dart](file://lib/features/timer/domain/enums/break_mode.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [break_phase_bridge_providers.dart](file://lib/core/providers/break_phase_bridge_providers.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [session_counter.dart](file://lib/features/timer/presentation/widgets/session_counter.dart)
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [wind_down_overlay.dart](file://lib/features/timer/presentation/widgets/wind_down_overlay.dart)
- [inline_breathing_overlay.dart](file://lib/features/timer/presentation/widgets/inline_breathing_overlay.dart)
- [ramp_up_overlay.dart](file://lib/features/timer/presentation/widgets/ramp_up_overlay.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_defaults_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [d9-structured-break-flow.md](file://docs/specs/d9-structured-break-flow.md)
- [project-state-and-phases.md](file://.agents/project-state-and-phases.md)
</cite>

## Update Summary
**Changes Made**
- Enhanced timer state machine with structured break flows including wind-down, breathing, and ramp-up phases
- Added new break phase management with BreakPhase enum and breakPhase field in TimerState
- Implemented automatic phase sequencing with phaseComplete event bridging
- Added new timer statuses: windDown and rampUp for active break phases
- Integrated breathing exercise automation with inline breathing overlay
- Enhanced pause/resume functionality with statusBeforePause tracking
- Added break mode configuration supporting structured and free break options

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
This document explains the timer functionality of Ultradian Timer, focusing on the enhanced state machine implementation with structured break flows, the ultradian rhythm methodology, and the UI components that enable user interaction. The system now supports sophisticated break phase management with automatic transitions between wind-down, breathing, and ramp-up phases, creating seamless ultradian cycles that optimize productivity and recovery.

Key enhancements include:
- Six timer states with structured break phases (idle, focusing, paused, windDown, breakTime, breakPaused, rampUp, completed)
- Four break phases (windDown, breathing, rampUp, freeBreak) managed through BreakPhase enum
- Automatic phase sequencing with phaseComplete event bridging
- Enhanced pause/resume functionality with statusBeforePause tracking
- Integration with breathing exercises for structured break mode
- Flexible break mode configuration (structured vs free break)

## Project Structure
The timer feature is organized by layers with enhanced break phase management:
- Domain: state model, events, statuses, break phases, and pure reducer logic
- Application: Riverpod notifier with bridge providers for breathing integration
- Presentation: widgets for display, controls, overlays, and the main timer page
- Core: shared defaults, bridge providers, and platform helpers

```mermaid
graph TB
subgraph "Domain"
ES["Enums<br/>TimerEvent, TimerStatus, BreakPhase, BreakMode"]
ST["Entity<br/>TimerState<br/>+breakPhase, breakMode,<br/>windDownSeconds, rampUpSeconds"]
RD["Logic<br/>timerReducer<br/>+windDown, rampUp handlers"]
end
subgraph "Application"
TN["Notifier<br/>TimerNotifier<br/>+phaseComplete, bridge"]
BP["Provider<br/>breakPhaseBridge<br/>+phaseComplete bridge"]
end
subgraph "Presentation"
TP["Page<br/>TimerPage<br/>+overlays"]
TD["Widget<br/>TimerDisplay"]
TC["Widget<br/>TimerControls"]
SC["Widget<br/>SessionCounter"]
PI["Widget<br/>PhaseIndicator"]
WDO["Overlay<br/>WindDownOverlay"]
IBO["Overlay<br/>InlineBreathingOverlay"]
RUO["Overlay<br/>RampUpOverlay"]
end
subgraph "Core"
TDFT["Constants<br/>TimerDefaults"]
TTF["Platform<br/>timer_title_formatter"]
end
ES --> RD
ST --> RD
RD --> TN
TN --> BP
TP --> TD
TP --> TC
TP --> SC
TP --> PI
TP --> WDO
TP --> IBO
TP --> RUO
TDFT --> ST
TTF --> TP
```

**Diagram sources**
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [break_phase.dart:1-18](file://lib/features/timer/domain/enums/break_phase.dart#L1-L18)
- [break_mode.dart:1-12](file://lib/features/timer/domain/enums/break_mode.dart#L1-L12)
- [timer_state.dart:1-61](file://lib/features/timer/domain/entities/timer_state.dart#L1-L61)
- [timer_reducer.dart:1-209](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L209)
- [timer_notifier.dart:1-572](file://lib/features/timer/application/timer_notifier.dart#L1-L572)
- [break_phase_bridge_providers.dart:1-42](file://lib/core/providers/break_phase_bridge_providers.dart#L1-L42)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)
- [wind_down_overlay.dart:1-55](file://lib/features/timer/presentation/widgets/wind_down_overlay.dart#L1-L55)
- [inline_breathing_overlay.dart:1-99](file://lib/features/timer/presentation/widgets/inline_breathing_overlay.dart#L1-L99)
- [ramp_up_overlay.dart:1-78](file://lib/features/timer/presentation/widgets/ramp_up_overlay.dart#L1-L78)

**Section sources**
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [break_phase.dart:1-18](file://lib/features/timer/domain/enums/break_phase.dart#L1-L18)
- [break_mode.dart:1-12](file://lib/features/timer/domain/enums/break_mode.dart#L1-L12)
- [timer_state.dart:1-61](file://lib/features/timer/domain/entities/timer_state.dart#L1-L61)
- [timer_reducer.dart:1-209](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L209)
- [timer_notifier.dart:1-572](file://lib/features/timer/application/timer_notifier.dart#L1-L572)
- [break_phase_bridge_providers.dart:1-42](file://lib/core/providers/break_phase_bridge_providers.dart#L1-L42)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

## Core Components
- TimerState: immutable snapshot with enhanced break phase support including breakPhase, breakMode, windDownSeconds, rampUpSeconds, and statusBeforePause tracking.
- TimerEvent: discrete inputs including new phaseComplete event for structured break transitions.
- TimerStatus: eight phases (idle, focusing, paused, windDown, breakTime, breakPaused, rampUp, completed) with enhanced break phase management.
- BreakPhase: four sub-phases (windDown, breathing, rampUp, freeBreak) for structured break flows.
- BreakMode: configuration between structured and free break modes.
- timerReducer: pure function implementing enhanced state machine with windDown and rampUp handlers.
- TimerNotifier: Riverpod notifier with phaseComplete method and bridge integration for breathing exercises.
- breakPhaseBridge: provider that bridges breathing completion to timer transitions.
- Enhanced presentation widgets: WindDownOverlay, InlineBreathingOverlay, RampUpOverlay for structured break visualization.

Key behaviors:
- Pure reducer ensures deterministic state transitions with no side effects.
- Enhanced pause/resume tracks statusBeforePause for precise resumption.
- Structured break mode automatically sequences wind-down → breathing → ramp-up phases.
- Free break mode maintains traditional countdown behavior.
- Breathing exercises integrate seamlessly with timer state management.

**Section sources**
- [timer_state.dart:1-61](file://lib/features/timer/domain/entities/timer_state.dart#L1-L61)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [break_phase.dart:1-18](file://lib/features/timer/domain/enums/break_phase.dart#L1-L18)
- [break_mode.dart:1-12](file://lib/features/timer/domain/enums/break_mode.dart#L1-L12)
- [timer_reducer.dart:1-209](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L209)
- [timer_notifier.dart:1-572](file://lib/features/timer/application/timer_notifier.dart#L1-L572)
- [break_phase_bridge_providers.dart:1-42](file://lib/core/providers/break_phase_bridge_providers.dart#L1-L42)

## Architecture Overview
The enhanced timer follows a clean architecture pattern with structured break integration:
- Domain encapsulates business rules with enhanced break phase management.
- Application coordinates lifecycle, timing, and bridge integration for breathing exercises.
- Presentation renders UI overlays and exposes user actions for all break phases.
- Core provides bridge providers for cross-feature communication without direct imports.

```mermaid
sequenceDiagram
participant UI as "TimerPage"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant Bridge as "breakPhaseBridge"
participant Breathing as "BreathingNotifier"
participant State as "TimerState"
UI->>Notifier : "start()/pause()/resume()/skip()/reset()/phaseComplete()"
Notifier->>Reducer : "timerReducer(state, event)"
Reducer-->>Notifier : "new TimerState"
Notifier->>Notifier : "_syncTicker(previous, current)"
alt "windDown complete"
Notifier->>Notifier : "_autoStartBreathing()"
Notifier->>Breathing : "startExercise()"
end
alt "breathing completed"
Breathing-->>Bridge : "status=completed"
Bridge->>Notifier : "phaseComplete()"
Notifier->>Reducer : "timerReducer(state, phaseComplete)"
end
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
- [timer_notifier.dart:205-247](file://lib/features/timer/application/timer_notifier.dart#L205-L247)
- [break_phase_bridge_providers.dart:25-41](file://lib/core/providers/break_phase_bridge_providers.dart#L25-L41)
- [timer_reducer.dart:55-67](file://lib/features/timer/domain/logic/timer_reducer.dart#L55-L67)

## Detailed Component Analysis

### Enhanced State Machine and Pure Reducer
The reducer defines a comprehensive deterministic finite state machine with eight states and seven events, including new structured break phase handling. It exhaustively manages all recognized (state, event) pairs with specialized handlers for windDown and rampUp phases.

Enhanced states and transitions:
- idle: start → focusing; all others ignored
- focusing: pause → paused; skip → windDown/breakTime; tick → windDown/breakTime at 0/1; reset → idle
- paused: resume → focusing/windDown/rampUp; skip → windDown/breakTime; reset → idle
- windDown: pause → paused; skip → breakTime(breathing); tick → breakTime(breathing) at 1; reset → idle
- breakTime: pause → breakPaused; skip → idle/rampUp; tick → breathing (no-op); reset → idle
- breakPaused: resume → breakTime; skip → idle; reset → idle
- rampUp: pause → paused; skip → focusing; tick → focusing at 1; reset → idle
- completed: start → focusing; reset → idle; others ignored

```mermaid
stateDiagram-v2
[*] --> idle
idle --> focusing : "start"
focusing --> paused : "pause"
paused --> focusing : "resume"
focusing --> windDown : "skip"
focusing --> breakTime : "skip (free break)"
windDown --> paused : "pause"
paused --> windDown : "resume"
windDown --> breakTime : "tick/skip"
breakTime --> breakPaused : "pause"
breakPaused --> breakTime : "resume"
breakTime --> idle : "skip (free break)"
breakTime --> rampUp : "phaseComplete"
rampUp --> paused : "pause"
paused --> rampUp : "resume"
rampUp --> focusing : "tick/skip"
completed --> focusing : "start"
idle --> idle : "reset"
focusing --> idle : "reset"
paused --> idle : "reset"
windDown --> idle : "reset"
breakPaused --> idle : "reset"
rampUp --> idle : "reset"
breakTime --> breakTime : "tick (breathing)"
```

**Diagram sources**
- [timer_reducer.dart:12-21](file://lib/features/timer/domain/logic/timer_reducer.dart#L12-L21)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)

Implementation highlights:
- Enhanced copy-on-write via immutable state with statusBeforePause tracking.
- Specialized handlers for windDown and rampUp phases with automatic phase transitions.
- Structured break mode uses breakPhase field to manage breathing exercise coordination.
- phaseComplete event bridges breathing completion to timer state progression.
- Session increments occur on structured break completion or free break skip.

**Section sources**
- [timer_reducer.dart:1-209](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L209)
- [timer_reducer_test.dart:379-657](file://test/features/timer/domain/logic/timer_reducer_test.dart#L379-L657)

### Timer Notifier and Enhanced Bridge Integration
The notifier manages the enhanced state machine with bridge integration for structured break flows:
- Coordinates 1-second periodic ticker based on active/inactive states including windDown and rampUp.
- Manages phaseComplete method for structured breathing exercise advancement.
- Integrates with breakPhaseBridge provider for automatic phase transitions.
- Handles breathing exercise coordination during pause/resume operations.
- Supports enhanced pause/resume with statusBeforePause tracking.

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
StartTicker --> SideEffects["Handle side effects"]
SideEffects --> WindDown{"windDown complete?"}
WindDown --> |Yes| AutoStartBreathing["Auto-start breathing exercise"]
WindDown --> |No| Tick["Periodic tick -> dispatch tick"]
AutoStartBreathing --> Bridge["Watch for breathing completion"]
Bridge --> PhaseComplete["Dispatch phaseComplete event"]
PhaseComplete --> Apply
Tick --> Apply
StopTicker --> End(["Done"])
KeepState --> End
```

**Diagram sources**
- [timer_notifier.dart:149-162](file://lib/features/timer/application/timer_notifier.dart#L149-L162)
- [timer_notifier.dart:205-247](file://lib/features/timer/application/timer_notifier.dart#L205-L247)
- [break_phase_bridge_providers.dart:25-41](file://lib/core/providers/break_phase_bridge_providers.dart#L25-L41)

**Section sources**
- [timer_notifier.dart:1-572](file://lib/features/timer/application/timer_notifier.dart#L1-L572)

### Enhanced Timer Display and Interactive Overlays
- TimerDisplay: circular progress ring with animated progress and MM:SS text; pulses when paused.
- TimerControls: context-sensitive buttons (Start/Pause/Resume/Skip/Reset) mapped to current status.
- PhaseIndicator: animated label indicating current phase including structured break phases.
- SessionCounter: displays completed session count.
- WindDownOverlay: passive border glow during focus approaching wind-down window.
- InlineBreathingOverlay: active breathing exercise display with pause/resume/skip controls during structured breathing.
- RampUpOverlay: ready-to-focus card during ramp-up phase with start button.
- TimerPage: composes all widgets, wires callbacks, and provides keyboard shortcuts.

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
class WindDownOverlay {
+build(context) Widget
}
class InlineBreathingOverlay {
+build(context) Widget
}
class RampUpOverlay {
+build(context) Widget
}
class TimerPage {
+build(context) Widget
}
TimerPage --> TimerDisplay : "renders"
TimerPage --> TimerControls : "renders"
TimerPage --> PhaseIndicator : "renders"
TimerPage --> SessionCounter : "renders"
TimerPage --> WindDownOverlay : "renders"
TimerPage --> InlineBreathingOverlay : "renders"
TimerPage --> RampUpOverlay : "renders"
```

**Diagram sources**
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [phase_indicator.dart:1-42](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L42)
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [wind_down_overlay.dart:1-55](file://lib/features/timer/presentation/widgets/wind_down_overlay.dart#L1-L55)
- [inline_breathing_overlay.dart:1-99](file://lib/features/timer/presentation/widgets/inline_breathing_overlay.dart#L1-L99)
- [ramp_up_overlay.dart:1-78](file://lib/features/timer/presentation/widgets/ramp_up_overlay.dart#L1-L78)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

**Section sources**
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [phase_indicator.dart:1-42](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L42)
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [wind_down_overlay.dart:1-55](file://lib/features/timer/presentation/widgets/wind_down_overlay.dart#L1-L55)
- [inline_breathing_overlay.dart:1-99](file://lib/features/timer/presentation/widgets/inline_breathing_overlay.dart#L1-L99)
- [ramp_up_overlay.dart:1-78](file://lib/features/timer/presentation/widgets/ramp_up_overlay.dart#L1-L78)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

### Enhanced Ultradian Rhythm Methodology
The structured break flow creates seamless ultradian cycles with automatic phase transitions:
- **Wind-down phase**: Preparing the nervous system for recovery (automatically configured duration)
- **Breathing phase**: Active recovery through guided breathing exercises (automatically coordinated)
- **Ramp-up phase**: Preparing for the next focus session (automatically configured duration)
- **Free break mode**: Traditional countdown for users preferring manual control

The default 90-minute focus followed by structured 120-second wind-down, 15-minute breathing, and 60-second ramp-up creates optimal ultradian cycles supporting sustained concentration and recovery.

Practical usage:
- Start from idle or completed to begin a structured session with automatic phase sequencing.
- Use pause/resume to manage interruptions with precise resumption tracking.
- Skip wind-down to immediately start breathing, skip breathing to go to ramp-up, or skip ramp-up to start focus.
- Reset to clear progress and return to idle with all breathing exercises stopped.
- Configure break mode between structured (default) and free break modes.

Configuration:
- Wind-down, breathing, and ramp-up durations are configurable via settings and snapshotted at session start.
- Break mode selection affects focus→break transition behavior.
- Defaults and bounds are centralized in TimerDefaults with enhanced structured break support.

**Section sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_notifier.dart:92-124](file://lib/features/timer/application/timer_notifier.dart#L92-L124)
- [d9-structured-break-flow.md:15-27](file://docs/specs/d9-structured-break-flow.md#L15-L27)
- [d9-structured-break-flow.md:33-84](file://docs/specs/d9-structured-break-flow.md#L33-L84)

## Dependency Analysis
The enhanced domain logic depends on expanded enums and constants; the application layer integrates bridge providers for breathing coordination; the presentation layer depends on enhanced state management and bridge integration.

```mermaid
graph LR
TE["TimerEvent"] --> TR["timerReducer"]
TS["TimerStatus"] --> TR
TB["BreakPhase"] --> TR
TM["BreakMode"] --> TR
TR --> TN["TimerNotifier"]
TN --> BP["breakPhaseBridge"]
TN --> TP["TimerPage"]
TP --> TDW["TimerDisplay"]
TP --> TCW["TimerControls"]
TP --> SCW["SessionCounter"]
TP --> PIW["PhaseIndicator"]
TP --> WDO["WindDownOverlay"]
TP --> IBO["InlineBreathingOverlay"]
TP --> RUO["RampUpOverlay"]
TDFT["TimerDefaults"] --> TS
TTF["timer_title_formatter"] --> TP
```

**Diagram sources**
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [break_phase.dart:1-18](file://lib/features/timer/domain/enums/break_phase.dart#L1-L18)
- [break_mode.dart:1-12](file://lib/features/timer/domain/enums/break_mode.dart#L1-L12)
- [timer_reducer.dart:1-209](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L209)
- [timer_notifier.dart:1-572](file://lib/features/timer/application/timer_notifier.dart#L1-L572)
- [break_phase_bridge_providers.dart:1-42](file://lib/core/providers/break_phase_bridge_providers.dart#L1-L42)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

**Section sources**
- [timer_reducer.dart:1-209](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L209)
- [timer_notifier.dart:1-572](file://lib/features/timer/application/timer_notifier.dart#L1-L572)
- [break_phase_bridge_providers.dart:1-42](file://lib/core/providers/break_phase_bridge_providers.dart#L1-L42)
- [timer_page.dart:1-134](file://lib/features/timer/presentation/pages/timer_page.dart#L1-L134)

## Performance Considerations
- Pure reducer eliminates side effects and simplifies testing and reasoning with enhanced state management.
- Ticker runs only during active states (focusing, windDown, breakTime, rampUp) to minimize CPU usage.
- Copy-on-write avoids mutation overhead and enables efficient Riverpod updates with enhanced state tracking.
- Bridge provider uses Ref.listen pattern for efficient cross-feature communication without direct imports.
- UI overlays use RepaintBoundary and optimized rendering for breathing exercise display.
- Enhanced pause/resume tracking minimizes state synchronization overhead.

## Troubleshooting Guide
Common issues and resolutions for enhanced timer functionality:
- Ticker not starting: ensure state transitions into focusing, windDown, breakTime, or rampUp; verify _syncTicker logic includes new active states.
- Structured break not progressing: confirm wind-down completion triggers breathing auto-start; verify breakPhaseBridge is watching for breathing completion.
- Breathing exercise not stopping: ensure skip during breathing transitions to ramp-up; verify _stopBreathing called on skip.
- Pause/resume precision: confirm statusBeforePause tracking enables correct resumption from windDown or rampUp.
- phaseComplete not firing: verify breakPhaseBridge conditions match TimerStatus.breakTime and BreakPhase.breathing.
- Reset behavior: reset stops all active states and breathing exercises, clears session count, and returns to idle.
- Skip behavior differences: wind-down skip → breathing; breathing skip → ramp-up; ramp-up skip → focusing; free break skip → idle.

Validation references:
- Enhanced reducer tests cover structured break transitions and phaseComplete events.
- Bridge provider tests verify phaseComplete dispatch on breathing completion.
- Overlay widget tests validate visibility and interaction during structured break phases.
- Timer notifier tests cover breathing exercise coordination and pause/resume behavior.

**Section sources**
- [timer_reducer_test.dart:379-657](file://test/features/timer/domain/logic/timer_reducer_test.dart#L379-L657)
- [break_phase_bridge_providers.dart:25-41](file://lib/core/providers/break_phase_bridge_providers.dart#L25-L41)
- [timer_notifier.dart:205-247](file://lib/features/timer/application/timer_notifier.dart#L205-L247)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_defaults_test.dart](file://test/core/platform/timer_title_formatter_test.dart)

## Conclusion
The enhanced timer subsystem implements a sophisticated, deterministic state machine with structured break flows, seamlessly integrating breathing exercises and automatic phase transitions. The system supports both traditional free break mode and advanced structured break mode with wind-down, breathing, and ramp-up phases. Enhanced pause/resume functionality with statusBeforePause tracking ensures precise resumption, while bridge providers enable clean cross-feature communication. The architecture enables easy extension, comprehensive testing, and optimal productivity support through scientifically-backed ultradian rhythm methodology.

## Appendices

### Enhanced Beginner-Friendly Ultradian Cycle Explanation
- The human brain operates in 90-minute focus cycles separated by brief recovery phases.
- **Structured mode** (default): Focus → Wind-down → Breathing → Ramp-up → Focus (all automatic)
- **Free break mode**: Focus → Traditional countdown → Focus (manual control)
- Wind-down prepares the nervous system for recovery; breathing provides active restoration; ramp-up readies the mind for the next focus session.
- Skipping allows quick navigation between phases; resetting clears progress and stops all exercises.

### Enhanced Mathematical Basis for Optimal Productivity Cycles
- Research confirms 90-minute ultradian cycles maximize cognitive performance and creativity.
- Wind-down (120 seconds) allows sympathetic nervous system transition; breathing (typically 15 minutes) activates parasympathetic recovery; ramp-up (60 seconds) prepares prefrontal cortex for next session.
- Individual optimization: adjust wind-down, breathing, and ramp-up durations based on personal recovery needs.
- Scientific support: Kleitman's Rest-Activity Cycle, Huberman Lab slow breathing research, and DeskTime productivity studies.

### Enhanced Practical Examples
- **Starting structured session**: From idle or completed, press Start; timer automatically sequences wind-down → breathing → ramp-up.
- **Pausing during wind-down**: Press Pause; resume returns to wind-down with precise timing.
- **Skipping wind-down**: Press Skip to immediately start breathing exercise.
- **Skipping breathing**: Press Skip to advance to ramp-up phase.
- **Skipping ramp-up**: Press Skip to immediately start next focus session.
- **Pausing during breathing**: Both timer and breathing pause; resume from breathing phase.
- **Switching to free break**: Change settings to free break mode for traditional countdown.
- **Resetting**: Press Reset to clear sessions, stop breathing exercises, and return to idle.

**Section sources**
- [timer_page.dart:43-50](file://lib/features/timer/presentation/pages/timer_page.dart#L43-L50)
- [timer_notifier.dart:92-124](file://lib/features/timer/application/timer_notifier.dart#L92-L124)
- [d9-structured-break-flow.md:15-27](file://docs/specs/d9-structured-break-flow.md#L15-L27)
- [d9-structured-break-flow.md:527-536](file://docs/specs/d9-structured-break-flow.md#L527-L536)