# Data Flow and State Management

<cite>
**Referenced Files in This Document**
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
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
This document explains the unidirectional data flow architecture in Ultradian Timer. It traces how user interactions propagate through pure reducer functions to produce immutable state updates, and how those state changes trigger reactive updates to the UI and platform integrations (window title, taskbar progress, tray menu, and dynamic icon). It also documents error handling, validation, and performance optimizations along the pipeline.

## Project Structure
The timer feature is organized around a pure reducer and a Riverpod Notifier that manages a periodic ticker and dispatches events. Platform services are bridged reactively so UI and native platform surfaces stay synchronized with minimal overhead.

```mermaid
graph TB
subgraph "Presentation Layer"
UI["Widgets"]
end
subgraph "State Layer"
TN["TimerNotifier<br/>Riverpod Notifier"]
TR["timerReducer<br/>Pure function"]
TS["TimerState<br/>Immutable"]
end
subgraph "Platform Bridge"
PP["platformSyncProvider<br/>Reactive bridge"]
PS["PlatformService<br/>Interface"]
WPS["WindowsPlatformService<br/>Concrete impl"]
DIR["DynamicIconRenderer"]
TTF["TimerTitleFormatter"]
end
UI --> TN
TN --> TR
TR --> TS
TS --> PP
PP --> PS
PS --> WPS
PP --> DIR
PP --> TTF
```

**Diagram sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)

**Section sources**
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

## Core Components
- TimerNotifier: Manages the 1-second ticker lifecycle and dispatches events to the reducer. It exposes imperative methods for UI actions and delegates all logic to the reducer.
- timerReducer: A pure, exhaustive state machine that maps (TimerState, TimerEvent) to a new TimerState without side effects.
- TimerState: An immutable record holding the current timer model, including status, remaining time, durations, and completed sessions.
- Platform bridge: A reactive provider that listens to TimerState changes and updates native platform surfaces (title, taskbar progress, tray menu, dynamic icon).
- PlatformService and WindowsPlatformService: Abstractions and concrete implementation for window title, taskbar progress, tray tooltip/menu, and dynamic icon updates.

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:5-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L5-L17)
- [timer_state.dart:8-32](file://lib/features/timer/domain/entities/timer_state.dart#L8-L32)
- [platform_providers.dart:25-63](file://lib/core/platform/platform_providers.dart#L25-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

## Architecture Overview
The data flow is strictly unidirectional:
1. User interacts with UI widgets.
2. TimerNotifier receives commands and dispatches TimerEvent instances.
3. timerReducer computes the next TimerState purely from the current state and event.
4. TimerNotifier updates its internal state with the new TimerState.
5. platformSyncProvider reacts to state changes and updates platform services.
6. UI rebuilds reactively from the updated TimerState.

```mermaid
sequenceDiagram
participant User as "User"
participant UI as "Widgets"
participant TN as "TimerNotifier"
participant Red as "timerReducer"
participant State as "TimerState"
participant Bridge as "platformSyncProvider"
participant PS as "PlatformService"
User->>UI : "Tap Start/Pause/Skip/Reset"
UI->>TN : "Call action method"
TN->>TN : "_dispatch(event)"
TN->>Red : "timerReducer(state, event)"
Red-->>TN : "new TimerState"
TN->>TN : "state = new TimerState"
TN-->>Bridge : "Rebuilds dependent providers"
Bridge->>PS : "updateWindowTitle/updateTaskbarProgress/updateTrayMenu/updateDynamicIcon"
PS-->>User : "Visual feedback on desktop"
```

**Diagram sources**
- [timer_notifier.dart:31-57](file://lib/features/timer/application/timer_notifier.dart#L31-L57)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [platform_providers.dart:46-62](file://lib/core/platform/platform_providers.dart#L46-L62)

## Detailed Component Analysis

### TimerNotifier: Event Dispatch and Ticker Lifecycle
- Responsibilities:
  - Initialize state from defaults.
  - Expose user-facing methods (start, pause, resume, skip, reset).
  - Dispatch events to the reducer and manage the 1-second ticker.
  - Start or stop the ticker based on active/inactive state transitions.
- Key behaviors:
  - _dispatch(event) applies the reducer and triggers ticker synchronization.
  - _syncTicker starts the ticker only when entering active states (focusing or breakTime) and stops it otherwise.
  - _startTicker creates a periodic timer emitting TimerEvent.tick.
  - _stopTicker cancels the ticker and clears the reference.

```mermaid
flowchart TD
Start(["Dispatch Event"]) --> Apply["Apply reducer to compute new state"]
Apply --> UpdateState["Update notifier state"]
UpdateState --> SyncTicker["Compare previous vs current status"]
SyncTicker --> Active{"Entering active state?"}
Active --> |Yes| StartTick["Start 1-second ticker"]
Active --> |No| PausedOrInactive["Cancel ticker if present"]
StartTick --> End(["Done"])
PausedOrInactive --> End
```

**Diagram sources**
- [timer_notifier.dart:53-86](file://lib/features/timer/application/timer_notifier.dart#L53-L86)

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)

### timerReducer: Pure State Machine
- Characteristics:
  - Pure function: no side effects, no I/O.
  - Exhaustive pattern matching over TimerStatus and TimerEvent.
  - Returns the unchanged state for unrecognized combinations.
  - Uses immutable copyWith to produce new instances.
- Behavior highlights:
  - Idle → start: enter focusing with full focus duration.
  - Focusing/paused → tick: decrement or transition to breakTime at zero.
  - BreakTime/breakPaused → tick: decrement or transition to completed at zero.
  - skip transitions: focus→breakTime, break→idle with session increment.
  - reset returns to idle with cleared sessions.
  - completed → start restarts focusing with full focus duration.

```mermaid
flowchart TD
S["TimerState"] --> E["TimerEvent"]
E --> R["timerReducer(S,E)"]
R --> N["New TimerState"]
subgraph "States"
IDLE["idle"]
FOCUS["focusing"]
PAUSED["paused"]
BREAK["breakTime"]
BREAKPAUSED["breakPaused"]
COMPLETED["completed"]
end
S --> IDLE
S --> FOCUS
S --> PAUSED
S --> BREAK
S --> BREAKPAUSED
S --> COMPLETED
```

**Diagram sources**
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_event.dart:1-23](file://lib/features/timer/domain/enums/timer_event.dart#L1-L23)

**Section sources**
- [timer_reducer.dart:5-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L5-L103)
- [timer_state.dart:8-32](file://lib/features/timer/domain/entities/timer_state.dart#L8-L32)

### TimerState: Immutable Model
- Immutable record with required fields: status, remainingSeconds, focusDurationSeconds, breakDurationSeconds, completedSessions.
- Factory constructor initializes idle state with defaults or user-provided minutes.
- copyWith ensures immutability—every change produces a new instance.

```mermaid
classDiagram
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
+int completedSessions
+TimerState.initial(...)
+copyWith(...)
}
```

**Diagram sources**
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

**Section sources**
- [timer_state.dart:8-32](file://lib/features/timer/domain/entities/timer_state.dart#L8-L32)

### Platform Bridge: Reactive UI and Native Integrations
- platformSyncProvider:
  - Initializes platform surfaces with the current state.
  - Listens to TimerState changes and updates:
    - Window title and tray tooltip via formatWindowTitle.
    - Taskbar progress based on remaining time and status.
    - Tray menu built from current status and bound actions.
    - Dynamic icon via renderIconPng, skipping redundant renders.
- WindowsPlatformService:
  - Implements native operations: window title, taskbar progress, tray tooltip/menu, dynamic icon.
  - Robust error handling for taskbar readiness and icon updates.
  - Cleanup of temporary files and icon handles during dispose.

```mermaid
sequenceDiagram
participant TN as "TimerNotifier"
participant BR as "platformSyncProvider"
participant PS as "PlatformService"
participant WPS as "WindowsPlatformService"
participant ICON as "DynamicIconRenderer"
TN-->>BR : "State change"
BR->>PS : "updateWindowTitle/formatWindowTitle"
BR->>PS : "updateTaskbarProgress(progress,isPaused)"
BR->>PS : "updateTrayMenu(buildTrayMenu)"
BR->>ICON : "renderIconPng(spec)"
ICON-->>BR : "PNG bytes"
BR->>PS : "updateDynamicIcon(bytes)"
PS-->>WPS : "Native call"
```

**Diagram sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [windows_platform_service.dart:29-152](file://lib/core/platform/windows_platform_service.dart#L29-L152)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)

**Section sources**
- [platform_providers.dart:25-132](file://lib/core/platform/platform_providers.dart#L25-L132)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [timer_title_formatter.dart:1-20](file://lib/core/platform/timer_title_formatter.dart#L1-L20)

## Dependency Analysis
- TimerNotifier depends on:
  - timerReducer for state transitions.
  - TimerState for immutable model.
  - TimerDefaults for initial durations.
- platformSyncProvider depends on:
  - TimerNotifier state stream.
  - TimerTitleFormatter for window/tray text.
  - Tray menu builder and router for menu actions.
  - DynamicIconRenderer for PNG generation.
  - PlatformService abstraction for native updates.
- PlatformService implementations depend on platform SDKs (window manager, taskbar, tray, icon FFI).

```mermaid
graph LR
TN["TimerNotifier"] --> TR["timerReducer"]
TR --> TS["TimerState"]
TN --> TD["TimerDefaults"]
BR["platformSyncProvider"] --> TN
BR --> TTF["TimerTitleFormatter"]
BR --> DYN["DynamicIconRenderer"]
BR --> PS["PlatformService"]
PS --> WPS["WindowsPlatformService"]
```

**Diagram sources**
- [timer_notifier.dart:1-11](file://lib/features/timer/application/timer_notifier.dart#L1-L11)
- [timer_reducer.dart:1-3](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L3)
- [timer_state.dart:1-6](file://lib/features/timer/domain/entities/timer_state.dart#L1-L6)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [platform_providers.dart:1-15](file://lib/core/platform/platform_providers.dart#L1-L15)
- [platform_service.dart:1-6](file://lib/core/platform/platform_service.dart#L1-L6)
- [windows_platform_service.dart:1-10](file://lib/core/platform/windows_platform_service.dart#L1-L10)

**Section sources**
- [timer_notifier.dart:1-11](file://lib/features/timer/application/timer_notifier.dart#L1-L11)
- [timer_reducer.dart:1-3](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L3)
- [platform_providers.dart:1-15](file://lib/core/platform/platform_providers.dart#L1-L15)

## Performance Considerations
- Immutability and copyWith:
  - New TimerState instances are created per transition; keep payload minimal and avoid unnecessary deep copies.
- Reactive updates:
  - platformSyncProvider throttles expensive updates:
    - Tray menu rebuilds only on status changes.
    - Dynamic icon updates are skipped when IconRenderSpec is unchanged.
- Ticker lifecycle:
  - TimerNotifier starts the 1-second ticker only when active (focusing or breakTime), minimizing CPU usage.
- Platform readiness:
  - WindowsPlatformService retries taskbar operations if shell integration is not ready yet, avoiding blocking initialization.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Symptom: Taskbar progress not updating.
  - Verify that the ticker is running (active states) and that platformSyncProvider is listening to state changes.
  - Check Windows taskbar readiness and logs for PlatformException failures.
- Symptom: Dynamic icon not changing.
  - Ensure IconRenderSpec differs between updates; the bridge skips identical specs.
  - Confirm renderIconPng completes and returns valid PNG bytes.
- Symptom: Tray menu not reflecting current state.
  - Confirm platformSyncProvider rebuilds the menu only on status changes; verify the status field changed.
- Symptom: Reset does not clear sessions.
  - The reset event should return to idle with completedSessions zeroed; confirm _resetToIdle is invoked by the reducer.

**Section sources**
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [timer_reducer.dart:97-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L97-L103)
- [timer_reducer_test.dart:38-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L38-L317)

## Conclusion
Ultradian Timer’s data flow follows a strict unidirectional pipeline: user actions are translated into events, processed by a pure reducer to produce immutable state updates, and propagated reactively to both the UI and platform services. The design emphasizes predictability, testability, and performance through immutability, exhaustive state machines, and targeted reactive updates.