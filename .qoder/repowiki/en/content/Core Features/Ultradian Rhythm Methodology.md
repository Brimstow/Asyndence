# Ultradian Rhythm Methodology

<cite>
**Referenced Files in This Document**
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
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
This document explains the ultradian rhythm methodology implemented in Ultradian Timer. It covers the scientific basis of ultradian cycles, optimal work–break intervals grounded in research, and productivity optimization principles embedded in the application’s design. The document details the mathematical models used for focus/break duration calculations, session counting mechanisms, and productivity metrics tracking. It also documents configurable parameters (defaults, bounds, and customization), automation of the ultradian cycle to maximize mental clarity and sustained focus, practical usage examples, productivity tracking features, and customization recommendations tailored to different work styles.

## Project Structure
The timer functionality is organized around a state machine with immutable state, deterministic transitions, and a clean separation between domain logic, presentation widgets, and settings persistence. Key areas:
- Core constants define default durations and bounds.
- Timer domain encapsulates state, events, and pure reducer logic.
- Presentation widgets render the circular progress display and context-sensitive controls.
- Settings domain persists user preferences and integrates with Riverpod for reactive updates.
- Tests validate state transitions and settings behavior.

```mermaid
graph TB
subgraph "Core"
TD["TimerDefaults<br/>Default durations and bounds"]
end
subgraph "Timer Domain"
TS["TimerState<br/>Immutable state"]
TStatus["TimerStatus<br/>State enumeration"]
TR["timerReducer<br/>Pure state machine"]
end
subgraph "Presentation"
TDsp["TimerDisplay<br/>Circular progress ring"]
TC["TimerControls<br/>Context-sensitive buttons"]
end
subgraph "Settings"
US["UserSettings<br/>focusMinutes, breakMinutes"]
SR["SettingsRepository<br/>Contract"]
SPR["SharedPrefsSettingsRepository<br/>SharedPreferences impl"]
SN["SettingsNotifier<br/>Riverpod notifier"]
end
TD --> TS
TS --> TR
TR --> TS
TS --> TDsp
TS --> TC
US --> SPR
SPR --> SR
SN --> SPR
SN --> US
```

**Diagram sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)

**Section sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)

## Core Components
- TimerDefaults: Centralized defaults for focus and break durations, plus global minimum and maximum bounds.
- TimerState: Immutable snapshot of the timer with fields for status, remaining seconds, focus/break durations in seconds, and completed sessions.
- TimerStatus: Enumeration of all possible states in the ultradian cycle.
- timerReducer: Pure function mapping (state, event) pairs to new state, enforcing deterministic transitions.
- TimerDisplay: Renders a circular progress ring and formatted time text, with color-coded segments per status.
- TimerControls: Presents context-sensitive action buttons (Start, Pause/Resume, Skip, Reset) based on current status.
- UserSettings: Serializable entity storing user-configured focus and break durations with defaults sourced from TimerDefaults.
- SettingsRepository and implementations: Abstraction and SharedPreferences-backed persistence for user settings.
- SettingsNotifier: Riverpod provider managing asynchronous loading and saving of settings.

**Section sources**
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [user_settings.dart:1-20](file://lib/features/settings/domain/entities/user_settings.dart#L1-L20)
- [settings_repository.dart:1-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L9)
- [shared_prefs_settings_repository.dart:1-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L41)
- [settings_notifier.dart:1-54](file://lib/features/settings/application/settings_notifier.dart#L1-L54)

## Architecture Overview
The application follows a unidirectional data flow:
- Presentation widgets emit user actions as events.
- A pure reducer computes the next TimerState deterministically.
- TimerState drives UI rendering via TimerDisplay and controls via TimerControls.
- Settings are loaded asynchronously and fed into TimerState initialization, enabling persistent customization.

```mermaid
sequenceDiagram
participant UI as "TimerControls"
participant Reducer as "timerReducer"
participant State as "TimerState"
participant Display as "TimerDisplay"
UI->>Reducer : "TimerEvent (start/pause/resume/skip/reset/tick)"
Reducer-->>State : "New TimerState"
State-->>Display : "remainingSeconds, totalSeconds, status"
Display-->>UI : "Visual feedback (progress ring, color, pause pulse)"
```

**Diagram sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)

## Detailed Component Analysis

### Scientific Basis and Productivity Principles
- Ultradian cycles: Human cognitive performance follows natural ~90–120 minute cycles of heightened focus followed by decline. The methodology aligns work–rest intervals with these biological rhythms to sustain high-quality output.
- Optimal intervals: The default focus duration of 90 minutes and break duration of 20 minutes balance deep work with recovery, minimizing mental fatigue while preserving momentum.
- Sustained focus: By ending focus periods predictably and automatically transitioning to short breaks, the system prevents “attention residue” and supports continuous productivity.
- Session counting: Tracking completed sessions quantifies adherence to the methodology and enables reflection on productivity trends.

These principles are reflected in the state machine’s deterministic transitions and the default durations.

**Section sources**
- [timer_defaults.dart:6-9](file://lib/core/constants/timer_defaults.dart#L6-L9)
- [timer_reducer_test.dart:266-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L266-L316)

### Mathematical Models and Calculations
- Duration conversion: Durations in minutes are converted to seconds for internal arithmetic.
- Progress calculation: Progress fraction equals remainingSeconds divided by totalSeconds, used to animate the circular progress ring.
- Transition thresholds: Transitions occur when remainingSeconds reaches 1 second, ensuring a clean boundary between focus and break, and break and completion.
- Session increment: Completed sessions increment upon natural break completion or explicit skip from break.

```mermaid
flowchart TD
Start(["Focus countdown"]) --> Tick["Tick: remainingSeconds = remainingSeconds - 1"]
Tick --> Threshold{"remainingSeconds <= 1?"}
Threshold --> |Yes| ToBreak["Switch to breakTime<br/>remainingSeconds = breakDurationSeconds"]
Threshold --> |No| Tick
ToBreak --> BreakTick["Break tick: remainingSeconds = remainingSeconds - 1"]
BreakTick --> BreakThreshold{"remainingSeconds <= 1?"}
BreakThreshold --> |Yes| Completed["Set status to completed<br/>increment completedSessions"]
BreakThreshold --> |No| BreakTick
```

**Diagram sources**
- [timer_reducer.dart:34-70](file://lib/features/timer/domain/logic/timer_reducer.dart#L34-L70)
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)

**Section sources**
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [timer_reducer.dart:34-70](file://lib/features/timer/domain/logic/timer_reducer.dart#L34-L70)

### Session Counting Mechanism
- completedSessions increments when:
  - Breaking naturally (break countdown reaches zero).
  - Skipping from break to idle, completing a full cycle.
- Resetting returns completedSessions to zero and reverts to idle with full focus duration.

```mermaid
stateDiagram-v2
[*] --> idle
idle --> focusing : "start"
focusing --> breakTime : "tick until 1 sec -> transition"
breakTime --> completed : "tick until 1 sec -> transition"
breakTime --> idle : "skip break"
completed --> focusing : "start"
[*] --> idle
```

**Diagram sources**
- [timer_reducer.dart:19-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L95)
- [timer_reducer_test.dart:159-171](file://test/features/timer/domain/logic/timer_reducer_test.dart#L159-L171)

**Section sources**
- [timer_reducer_test.dart:159-171](file://test/features/timer/domain/logic/timer_reducer_test.dart#L159-L171)
- [timer_reducer_test.dart:178-183](file://test/features/timer/domain/logic/timer_reducer_test.dart#L178-L183)
- [timer_reducer_test.dart:243-247](file://test/features/timer/domain/logic/timer_reducer_test.dart#L243-L247)

### Productivity Metrics Tracking
- Completed sessions: Tracks how many full focus–break cycles were completed.
- Time formatting: Utility ensures consistent MM:SS display for readability.
- Persistence: SettingsNotifier loads and saves user preferences, enabling long-term tracking of preferred durations.

```mermaid
classDiagram
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
}
class UserSettings {
+int focusMinutes
+int breakMinutes
}
class SettingsNotifier {
+build() UserSettings
+updateFocusMinutes(minutes)
+updateBreakMinutes(minutes)
}
TimerState --> UserSettings : "initialized with"
SettingsNotifier --> UserSettings : "loads/saves"
```

**Diagram sources**
- [timer_state.dart:12-31](file://lib/features/timer/domain/entities/timer_state.dart#L12-L31)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)

**Section sources**
- [timer_state.dart:12-31](file://lib/features/timer/domain/entities/timer_state.dart#L12-L31)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)

### Configurable Parameters and Bounds
- Defaults:
  - Focus duration: 90 minutes
  - Break duration: 20 minutes
- Global bounds:
  - Minimum duration: 1 minute
  - Maximum duration: 240 minutes
- Customization:
  - UserSettings stores focusMinutes and breakMinutes with defaults sourced from TimerDefaults.
  - SettingsNotifier exposes updateFocusMinutes and updateBreakMinutes for runtime changes.
  - Settings are persisted via SharedPrefsSettingsRepository and loaded asynchronously by SettingsNotifier.

```mermaid
classDiagram
class TimerDefaults {
+int focusDurationMinutes
+int breakDurationMinutes
+int minDurationMinutes
+int maxDurationMinutes
}
class UserSettings {
+int focusMinutes
+int breakMinutes
}
class SettingsRepository {
+load() UserSettings
+save(settings) void
}
class SharedPrefsSettingsRepository {
+load() UserSettings
+save(settings) void
}
TimerDefaults <.. UserSettings : "defaults"
SettingsRepository <|.. SharedPrefsSettingsRepository
UserSettings --> SettingsRepository : "saved via"
```

**Diagram sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)

**Section sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

### Automation of the Ultradian Cycle
- Automatic transitions:
  - Focus to break when remainingSeconds reaches 1.
  - Break to completed when remainingSeconds reaches 1.
  - Completed to focusing on next start.
- User overrides:
  - Skip events allow moving directly to break or idle.
  - Pause/resume toggles enable intentional breaks within focus or break phases.
- Visual feedback:
  - TimerDisplay animates progress and pulses opacity when paused.
  - Color coding distinguishes focus vs. break phases.

```mermaid
sequenceDiagram
participant User as "User"
participant Controls as "TimerControls"
participant Reducer as "timerReducer"
participant State as "TimerState"
participant Display as "TimerDisplay"
User->>Controls : "Start"
Controls->>Reducer : "start"
Reducer-->>State : "focusing with focusDurationSeconds"
loop Every second
User->>Controls : "tick"
Controls->>Reducer : "tick"
alt Focus period ends
Reducer-->>State : "breakTime with breakDurationSeconds"
State-->>Display : "progress to break"
else Break period ends
Reducer-->>State : "completed, increment sessions"
end
end
User->>Controls : "Pause/Resume/Skip/Reset"
Controls->>Reducer : "corresponding event"
Reducer-->>State : "new state"
State-->>Display : "visual update"
```

**Diagram sources**
- [timer_controls.dart:33-94](file://lib/features/timer/presentation/widgets/timer_controls.dart#L33-L94)
- [timer_reducer.dart:19-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L95)
- [timer_display.dart:33-76](file://lib/features/timer/presentation/widgets/timer_display.dart#L33-L76)

**Section sources**
- [timer_reducer.dart:27-43](file://lib/features/timer/domain/logic/timer_reducer.dart#L27-L43)
- [timer_reducer.dart:55-73](file://lib/features/timer/domain/logic/timer_reducer.dart#L55-L73)
- [timer_display.dart:33-76](file://lib/features/timer/presentation/widgets/timer_display.dart#L33-L76)

### Practical Examples and Usage Scenarios
- Standard session:
  - Start focus, let the clock tick automatically to break, then resume next focus after a short break.
- Skipping mid-session:
  - Skip from focus to break to take a recovery period early.
  - Skip from break to idle to restart the cycle immediately.
- Resetting:
  - Reset returns to idle with full focus duration and clears completed sessions.
- Customizing durations:
  - Adjust focusMinutes and breakMinutes via SettingsNotifier; values persist across sessions.

**Section sources**
- [timer_reducer_test.dart:65-77](file://test/features/timer/domain/logic/timer_reducer_test.dart#L65-L77)
- [timer_reducer_test.dart:85-89](file://test/features/timer/domain/logic/timer_reducer_test.dart#L85-L89)
- [timer_reducer_test.dart:178-183](file://test/features/timer/domain/logic/timer_reducer_test.dart#L178-L183)
- [timer_reducer_test.dart:243-247](file://test/features/timer/domain/logic/timer_reducer_test.dart#L243-L247)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

### Customization Recommendations by Work Style
- Deep work creators (writers, programmers): Increase focus duration moderately (e.g., 100–110 minutes) and keep a short break (15–20 minutes) to minimize context switching.
- Knowledge workers (researchers, analysts): Use the default 90/20 split; adjust break slightly longer (20–25 minutes) if recovery is needed before returning to analysis.
- Creative professionals: Consider shorter focus (75–85 minutes) with a rejuvenating 20-minute break to maintain inspiration.
- Boundaries and consistency: Keep focus and break durations within the global bounds (1–240 minutes) to maintain system stability and usability.

[No sources needed since this section provides general guidance]

## Dependency Analysis
The following diagram shows key dependencies among timer and settings components:

```mermaid
graph LR
TD["TimerDefaults"] --> TS["TimerState"]
TS --> TR["timerReducer"]
TR --> TS
TS --> TDsp["TimerDisplay"]
TS --> TC["TimerControls"]
US["UserSettings"] --> SPR["SharedPrefsSettingsRepository"]
SR["SettingsRepository"] --> SPR
SN["SettingsNotifier"] --> SPR
SN --> US
```

**Diagram sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_controls.dart:1-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L1-L137)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)

**Section sources**
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [shared_prefs_settings_repository.dart:13-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L13-L41)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)

## Performance Considerations
- Pure reducer: Deterministic state transitions eliminate side effects and reduce complexity.
- Immutable state: Copy-on-write via copyWith minimizes accidental mutations and simplifies debugging.
- Efficient rendering: TimerDisplay uses TweenAnimationBuilder for smooth progress interpolation and CustomPainter for lightweight canvas drawing.
- Persistence: Settings are cached in memory and saved asynchronously to SharedPreferences to avoid blocking the UI thread.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Settings not loading:
  - Verify SharedPreferences availability and key correctness in SharedPrefsSettingsRepository.
  - Confirm SettingsNotifier.build completes successfully and falls back to default UserSettings on failure.
- Unexpected state transitions:
  - Review timerReducer branches for the current status and ensure events are dispatched correctly.
  - Use tests as behavioral specifications for expected transitions.
- Display anomalies:
  - Check progress calculation and ensure totalSeconds is greater than zero before computing progress.
  - Confirm pause pulse animation triggers only during paused states.

**Section sources**
- [shared_prefs_settings_repository.dart:19-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L41)
- [settings_notifier.dart:26-35](file://lib/features/settings/application/settings_notifier.dart#L26-L35)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_reducer_test.dart:38-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L38-L47)
- [timer_display.dart:28-76](file://lib/features/timer/presentation/widgets/timer_display.dart#L28-L76)

## Conclusion
Ultradian Timer implements a scientifically grounded methodology aligned with human ultradian cycles. Its deterministic state machine, clear session accounting, and customizable durations enable users to automate sustainable focus–break patterns. With robust persistence, responsive UI, and test-driven behavior, the application supports productivity optimization across diverse work styles while maintaining simplicity and reliability.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Appendix A: Timer Lifecycle Reference
- idle → focusing on start
- focusing → breakTime on tick threshold
- breakTime → completed on tick threshold
- breakTime → idle on skip
- completed → focusing on start
- reset returns to idle with full focus duration and zero sessions

**Section sources**
- [timer_reducer_test.dart:266-316](file://test/features/timer/domain/logic/timer_reducer_test.dart#L266-L316)

### Appendix B: Settings Serialization Reference
- UserSettings.toJson and fromJson preserve focusMinutes and breakMinutes.
- Defaults are applied when keys are missing during deserialization.

**Section sources**
- [user_settings_test.dart:41-63](file://test/features/settings/domain/entities/user_settings_test.dart#L41-L63)
- [user_settings.dart:18-19](file://lib/features/settings/domain/entities/user_settings.dart#L18-L19)