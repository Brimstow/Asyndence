# Frequently Asked Questions

<cite>
**Referenced Files in This Document**
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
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
This FAQ consolidates common questions about timer behavior, settings configuration, and system integration features. It focuses on:
- How the timer moves between phases and completes sessions
- How to configure durations and persist settings
- How the system integrates with the operating system (taskbar progress, tray menu, dynamic icons)
- Troubleshooting typical user scenarios and platform-specific behaviors

## Project Structure
At a high level, the application is organized into:
- Core: shared platform abstractions, platform-specific implementations, and utilities
- Features: domain models for timers and settings, plus presentation widgets
- Tests: unit tests validating timer transitions and platform integrations

```mermaid
graph TB
subgraph "Features"
A["Timer Domain<br/>timer_state.dart, timer_reducer.dart, enums"]
B["Settings Domain<br/>user_settings.dart"]
end
subgraph "Core"
C["Platform Abstractions<br/>platform_service.dart"]
D["Windows Implementation<br/>windows_platform_service.dart"]
E["Dynamic Icon Rendering<br/>dynamic_icon_renderer.dart, icon_render_spec.dart"]
F["Tray Menu Builder<br/>tray_menu_builder.dart"]
G["Utilities<br/>time_format.dart"]
end
A --> C
B --> C
C --> D
D --> E
D --> F
A --> G
```

**Diagram sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [tray_menu_builder.dart:1-69](file://lib/core/platform/tray_menu_builder.dart#L1-L69)
- [time_format.dart:1-10](file://lib/core/utils/time_format.dart#L1-L10)

**Section sources**
- [timer_defaults.dart:1-10](file://lib/core/constants/timer_defaults.dart#L1-L10)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)

## Core Components
- Timer state machine: defines phases, events, and transitions
- Settings: persists focus/break durations
- Platform service: abstracts OS integrations (taskbar, tray, dynamic icons)
- Windows implementation: concrete platform service with FFI and taskbar/tray support
- Dynamic icon renderer: builds 32x32 PNGs for taskbar/dock
- Tray menu builder: context-sensitive menu items based on timer status

**Section sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_event.dart:1-22](file://lib/features/timer/domain/enums/timer_event.dart#L1-L22)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [tray_menu_builder.dart:1-69](file://lib/core/platform/tray_menu_builder.dart#L1-L69)

## Architecture Overview
The timer domain is a pure state machine driven by discrete events. Platform integrations are injected via an abstraction and implemented for Windows. Dynamic icons and tray menus are built reactively from the timer state.

```mermaid
sequenceDiagram
participant UI as "UI Controls"
participant Reducer as "timerReducer"
participant State as "TimerState"
participant Platform as "PlatformService"
participant Windows as "WindowsPlatformService"
UI->>Reducer : "TimerEvent (start/pause/resume/skip/tick/reset)"
Reducer-->>State : "New TimerState"
State-->>Platform : "IconRenderSpec?"
Platform-->>Windows : "updateDynamicIcon(PNG)"
State-->>Platform : "Taskbar progress"
Platform-->>Windows : "updateTaskbarProgress(progress,isPaused)"
State-->>Platform : "Tray menu items"
Platform-->>Windows : "updateTrayMenu(items)"
```

**Diagram sources**
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [icon_render_spec.dart:42-92](file://lib/core/platform/icon_render_spec.dart#L42-L92)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_platform_service.dart:83-130](file://lib/core/platform/windows_platform_service.dart#L83-L130)
- [platform_service.dart:12-32](file://lib/core/platform/platform_service.dart#L12-L32)

## Detailed Component Analysis

### Timer Behavior and Phase Transitions
- Phases: idle, focusing, paused, breakTime, breakPaused, completed
- Events: start, pause, resume, skip, tick, reset
- Transitions:
  - start from idle begins focusing
  - tick decrements remainingSeconds; at zero moves to next phase
  - pause toggles to paused or breakPaused; resume continues countdown
  - skip jumps to break (focusing) or back to idle with session increment (break)
  - reset returns to idle with cleared session count

```mermaid
stateDiagram-v2
[*] --> idle
idle --> focusing : "start"
focusing --> paused : "pause"
paused --> focusing : "resume"
focusing --> breakTime : "tick to zero"
breakTime --> breakPaused : "pause"
breakPaused --> breakTime : "resume"
breakTime --> idle : "skip"
breakTime --> completed : "tick to zero"
completed --> focusing : "start"
idle --> completed : "n/a"
note right of completed : "Session complete"
```

**Diagram sources**
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_event.dart:1-22](file://lib/features/timer/domain/enums/timer_event.dart#L1-L22)
- [timer_reducer.dart:19-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L19-L95)

**Section sources**
- [timer_state.dart:21-33](file://lib/features/timer/domain/entities/timer_state.dart#L21-L33)
- [timer_reducer_test.dart:272-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L272-L317)

### Session Tracking and Completion
- Completed sessions increment after a natural break end or skipping out of break.
- Reset clears session count and returns to idle.

**Section sources**
- [timer_reducer.dart:55-73](file://lib/features/timer/domain/logic/timer_reducer.dart#L55-L73)
- [timer_reducer_test.dart:300-317](file://test/features/timer/domain/logic/timer_reducer_test.dart#L300-L317)

### Settings Configuration: Durations and Persistence
- Defaults: focus and break durations are defined centrally.
- Validation: durations are validated to stay within minimum and maximum bounds.
- Persistence: user settings serialize focus/break minutes and default to defaults when missing.

```mermaid
flowchart TD
Start(["Open Settings"]) --> ReadDefaults["Read defaults"]
ReadDefaults --> ValidateFocus["Validate focus minutes"]
ReadDefaults --> ValidateBreak["Validate break minutes"]
ValidateFocus --> FocusOK{"Within bounds?"}
ValidateBreak --> BreakOK{"Within bounds?"}
FocusOK --> |No| FixFocus["Clamp to bounds"]
BreakOK --> |No| FixBreak["Clamp to bounds"]
FocusOK --> |Yes| Save["Persist to storage"]
BreakOK --> |Yes| Save
FixFocus --> Save
FixBreak --> Save
Save --> Apply["Apply to TimerState"]
Apply --> End(["Done"])
```

**Diagram sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [duration_minutes.dart:21-33](file://lib/core/domain/value_objects/duration_minutes.dart#L21-L33)
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)

**Section sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [duration_minutes.dart:16-17](file://lib/core/domain/value_objects/duration_minutes.dart#L16-L17)
- [duration_minutes.dart:21-33](file://lib/core/domain/value_objects/duration_minutes.dart#L21-L33)
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)

### Reset Procedures
- Soft reset: pause or break pause can be resumed; session count remains.
- Hard reset: reset returns to idle, clears session count, and reinitializes durations.

**Section sources**
- [timer_reducer.dart:97-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L97-L103)

### System Integration: Tray Menu, Taskbar Progress, Dynamic Icons
- Tray menu: context-sensitive actions change depending on the current timer status.
- Taskbar progress: updates progress percentage and mode (normal/paused/no progress).
- Dynamic icons: renders a 32x32 PNG with a progress arc and centered text; icon is restored when appropriate.

```mermaid
sequenceDiagram
participant State as "TimerState"
participant Spec as "buildIconSpec"
participant Renderer as "renderIconPng"
participant Win as "WindowsPlatformService"
participant Tray as "TrayManager"
participant Taskbar as "WindowsTaskbar"
State-->>Spec : "Build spec from status, durations, remaining"
Spec-->>Renderer : "IconRenderSpec"
Renderer-->>Win : "PNG bytes"
Win->>Win : "Wrap PNG to ICO"
Win->>Tray : "Set icon"
Win->>Taskbar : "Set progress mode and value"
State-->>Win : "Menu items from tray_menu_builder"
Win->>Tray : "Set context menu"
```

**Diagram sources**
- [icon_render_spec.dart:42-92](file://lib/core/platform/icon_render_spec.dart#L42-L92)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_platform_service.dart:30-81](file://lib/core/platform/windows_platform_service.dart#L30-L81)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-68)

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-68)
- [platform_service.dart:12-32](file://lib/core/platform/platform_service.dart#L12-L32)
- [windows_platform_service.dart:30-81](file://lib/core/platform/windows_platform_service.dart#L30-L81)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:42-92](file://lib/core/platform/icon_render_spec.dart#L42-L92)

## Dependency Analysis
- Timer domain depends on enums and constants for behavior.
- Platform service is an abstraction; Windows implementation depends on FFI and external packages.
- Dynamic icon pipeline depends on icon spec and renderer.

```mermaid
graph LR
TimerState["TimerState"] --> TimerReducer["timerReducer"]
TimerReducer --> TimerStatus["TimerStatus"]
TimerReducer --> TimerEvent["TimerEvent"]
TimerState --> PlatformService["PlatformService"]
PlatformService --> WindowsImpl["WindowsPlatformService"]
WindowsImpl --> DynamicIcon["dynamic_icon_renderer"]
WindowsImpl --> TrayMenu["tray_menu_builder"]
TimerState --> TimeFormat["time_format"]
```

**Diagram sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_reducer.dart:1-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L103)
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_event.dart:1-22](file://lib/features/timer/domain/enums/timer_event.dart#L1-L22)
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [tray_menu_builder.dart:1-69](file://lib/core/platform/tray_menu_builder.dart#L1-L69)
- [time_format.dart:1-10](file://lib/core/utils/time_format.dart#L1-L10)

**Section sources**
- [timer_reducer.dart:1-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L1-L17)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)

## Performance Considerations
- Pure reducer: state transitions are deterministic and side-effect-free, enabling reliable testing and predictable UI updates.
- Dynamic icon rendering: performed asynchronously and cached via temporary files; avoid excessive redraws by batching updates.
- Taskbar progress: updates are guarded by readiness checks on Windows; errors are logged but do not crash the app.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide

### Timer does not advance or freezes
- Verify that tick events are being dispatched regularly.
- Confirm that the state machine transitions correctly from focusing to break and from break to completed.

**Section sources**
- [timer_reducer_test.dart:272-298](file://test/features/timer/domain/logic/timer_reducer_test.dart#L272-L298)

### Skipping does not move to the next phase
- From focusing, skip should move to break; from break, skip should return to idle and increment sessions.

**Section sources**
- [timer_reducer.dart:29-43](file://lib/features/timer/domain/logic/timer_reducer.dart#L29-L43)
- [timer_reducer.dart:55-73](file://lib/features/timer/domain/logic/timer_reducer.dart#L55-L73)

### Reset does not clear sessions
- Hard reset returns to idle and clears session count; ensure reset is triggered from the intended UI.

**Section sources**
- [timer_reducer.dart:97-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L97-L103)

### Settings not applied or incorrect
- Focus/break minutes are validated against minimum and maximum bounds; invalid values are clamped.
- User settings default to central defaults when missing.

**Section sources**
- [duration_minutes.dart:21-33](file://lib/core/domain/value_objects/duration_minutes.dart#L21-L33)
- [user_settings.dart:12-20](file://lib/features/settings/domain/entities/user_settings.dart#L12-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### Tray menu shows wrong actions
- Menu items depend on the current timer status; ensure the status is updated before rebuilding the menu.

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-68)

### Taskbar progress not visible
- On Windows, taskbar updates require the window to be registered with the shell; readiness is probed and retried.

**Section sources**
- [windows_platform_service.dart:35-44](file://lib/core/platform/windows_platform_service.dart#L35-L44)
- [windows_platform_service.dart:52-70](file://lib/core/platform/windows_platform_service.dart#L52-L70)

### Dynamic icon not updating or not restoring
- Icon updates require a valid PNG; on Windows, the PNG is wrapped into an ICO and set via FFI.
- Clearing the dynamic icon restores the original application icon.

**Section sources**
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_platform_service.dart:83-130](file://lib/core/platform/windows_platform_service.dart#L83-L130)

### Title bar or window title not updating
- Title updates are delegated to the platform service; ensure initialization is complete.

**Section sources**
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)
- [platform_service.dart:10](file://lib/core/platform/platform_service.dart#L10)

## Conclusion
This FAQ distilled the essential behaviors and configurations for the timer, settings, and platform integrations. Use the referenced sections to align expectations with the implementation and resolve common issues quickly.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Quick Reference: Timer Phases and Events
- Phases: idle, focusing, paused, breakTime, breakPaused, completed
- Events: start, pause, resume, skip, tick, reset

**Section sources**
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)
- [timer_event.dart:1-22](file://lib/features/timer/domain/enums/timer_event.dart#L1-L22)

### Quick Reference: Settings Defaults and Bounds
- Defaults: focus and break durations are defined centrally.
- Bounds: durations must be within minimum and maximum limits.

**Section sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [duration_minutes.dart:16-17](file://lib/core/domain/value_objects/duration_minutes.dart#L16-L17)

### Quick Reference: Platform Integration APIs
- Taskbar progress: updateTaskbarProgress(progress, isPaused), clearTaskbarProgress
- Tray: updateTrayTooltip, updateTrayMenu
- Dynamic icon: updateDynamicIcon(pngeBytes), clearDynamicIcon

**Section sources**
- [platform_service.dart:12-32](file://lib/core/platform/platform_service.dart#L12-L32)