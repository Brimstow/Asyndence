# Taskbar Integration

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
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
This document explains the Windows taskbar integration in Ultradian Timer, focusing on the updateTaskbarProgress method, progress bar visualization during timer phases, and pause state indicators. It details the Windows-specific implementation using the windows_taskbar package, how it integrates with the timer state machine, the progress calculation logic, visual feedback mechanisms, and user experience benefits. It also covers examples of taskbar state transitions during focus and break phases, performance considerations for frequent updates, and fallback behavior on non-Windows platforms.

## Project Structure
The taskbar integration spans several core modules:
- Platform abstraction: a cross-platform contract for window/taskbar/tray operations
- Windows implementation: wraps window_manager, windows_taskbar, and tray_manager
- Timer state machine: drives progress updates and pause indicators
- Platform providers: reactive bridge between timer state and native APIs

```mermaid
graph TB
subgraph "Timer Layer"
TN["TimerNotifier<br/>lib/features/timer/application/timer_notifier.dart"]
TS["TimerState<br/>lib/features/timer/domain/entities/timer_state.dart"]
TStatus["TimerStatus<br/>lib/features/timer/domain/enums/timer_status.dart"]
end
subgraph "Platform Abstraction"
PS["PlatformService<br/>lib/core/platform/platform_service.dart"]
NPS["NoopPlatformService<br/>lib/core/platform/noop_platform_service.dart"]
end
subgraph "Windows Implementation"
WPS["WindowsPlatformService<br/>lib/core/platform/windows_platform_service.dart"]
WT["windows_taskbar<br/>pubspec.yaml"]
WM["window_manager<br/>pubspec.yaml"]
TM["tray_manager<br/>pubspec.yaml"]
end
subgraph "Providers"
PP["platform_providers.dart"]
end
TN --> TS
TN --> TStatus
PP --> PS
PS --> WPS
PS --> NPS
WPS --> WT
WPS --> WM
WPS --> TM
PP --> TN
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [pubspec.yaml:20-22](file://pubspec.yaml#L20-L22)

**Section sources**
- [pubspec.yaml:20-22](file://pubspec.yaml#L20-L22)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

## Core Components
- PlatformService: abstract contract defining window title, taskbar progress, tray operations, and dynamic icon management
- WindowsPlatformService: concrete Windows implementation using window_manager, windows_taskbar, and tray_manager
- platform_providers: reactive bridge that reads timer state and invokes PlatformService methods
- Timer state machine: TimerNotifier and TimerState drive progress updates and pause indicators

Key responsibilities:
- Progress updates: platform_providers calculates progress per phase and calls updateTaskbarProgress
- Pause indicators: WindowsPlatformService maps paused states to TaskbarProgressMode.paused
- Fallback: NoopPlatformService ensures non-Windows builds remain functional

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)

## Architecture Overview
The timer state machine emits updates every second. The platform provider reacts to each state change, computes progress, and calls PlatformService.updateTaskbarProgress. On Windows, WindowsPlatformService translates progress and pause state into TaskbarProgressMode and numeric completion percentage.

```mermaid
sequenceDiagram
participant Timer as "TimerNotifier<br/>timer_notifier.dart"
participant State as "TimerState<br/>timer_state.dart"
participant Provider as "platform_providers.dart"
participant Service as "PlatformService<br/>platform_service.dart"
participant WinSvc as "WindowsPlatformService<br/>windows_platform_service.dart"
participant Taskbar as "windows_taskbar"
Timer->>State : "Tick event updates state"
Provider->>Provider : "_syncTaskbarProgress(state)"
Provider->>Service : "updateTaskbarProgress(progress, isPaused)"
Service-->>WinSvc : "WindowsPlatformService implementation"
WinSvc->>Taskbar : "setProgressMode(normal/paused/noProgress)"
WinSvc->>Taskbar : "setProgress(percentCompleted, 100)"
Taskbar-->>WinSvc : "Success or PlatformException"
```

**Diagram sources**
- [timer_notifier.dart:76-81](file://lib/features/timer/application/timer_notifier.dart#L76-L81)
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [platform_service.dart:12-15](file://lib/core/platform/platform_service.dart#L12-L15)
- [windows_platform_service.dart:52-63](file://lib/core/platform/windows_platform_service.dart#L52-L63)

## Detailed Component Analysis

### updateTaskbarProgress Method Implementation
WindowsPlatformService.updateTaskbarProgress converts the normalized progress value to a percentage and sets the taskbar progress mode based on pause state. It wraps the operation in a retry mechanism to handle transient shell unavailability.

Implementation highlights:
- Progress conversion: multiplies normalized progress by 100 and rounds to nearest integer
- Mode selection: normal for active, paused for paused states
- Numeric progress: sends completed out of 100 to windows_taskbar

```mermaid
flowchart TD
Start(["updateTaskbarProgress called"]) --> Compute["Compute completed = round(progress * 100)"]
Compute --> Mode["Select TaskbarProgressMode:<br/>paused if isPaused else normal"]
Mode --> Call["Call WindowsTaskbar.setProgressMode(mode)"]
Call --> SetProg["Call WindowsTaskbar.setProgress(completed, 100)"]
SetProg --> End(["Done"])
```

**Diagram sources**
- [windows_platform_service.dart:52-63](file://lib/core/platform/windows_platform_service.dart#L52-L63)

**Section sources**
- [windows_platform_service.dart:52-63](file://lib/core/platform/windows_platform_service.dart#L52-L63)

### Progress Calculation Logic
The platform provider computes progress differently depending on the current timer phase:
- Focusing or paused: remainingSeconds divided by focusDurationSeconds
- BreakTime or breakPaused: remainingSeconds divided by breakDurationSeconds
- Idle or completed: clears taskbar progress

This ensures the progress bar reflects the correct phase and remaining time.

```mermaid
flowchart TD
S(["TimerState received"]) --> Status{"Status"}
Status --> |idle/completed| Clear["clearTaskbarProgress()"]
Status --> |focusing/paused| FocusCalc["progress = remaining/focusDuration"]
Status --> |breakTime/breakPaused| BreakCalc["progress = remaining/breakDuration"]
FocusCalc --> Update["updateTaskbarProgress(progress, isPaused)"]
BreakCalc --> Update
Clear --> End(["Exit"])
Update --> End
```

**Diagram sources**
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)

**Section sources**
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)

### Pause State Indicators
Pause states are mapped to TaskbarProgressMode.paused, providing immediate visual feedback that the timer is suspended. The provider passes isPaused based on the current TimerStatus.

Behavior:
- paused → paused mode
- breakPaused → paused mode
- focusing/breakTime → normal mode

**Section sources**
- [windows_platform_service.dart:58-60](file://lib/core/platform/windows_platform_service.dart#L58-L60)
- [platform_providers.dart:70-85](file://lib/core/platform/platform_providers.dart#L70-L85)

### Windows-Specific Integration with windows_taskbar
The Windows implementation relies on:
- windows_taskbar for progress updates and modes
- window_manager for window title updates
- tray_manager for tray icon and menu

Integration points:
- Initialization probes taskbar readiness and caches availability
- updateTaskbarProgress sets mode and numeric progress
- clearTaskbarProgress resets to noProgress
- Error handling uses a try/catch wrapper to tolerate shell unavailability

**Section sources**
- [windows_platform_service.dart:30-44](file://lib/core/platform/windows_platform_service.dart#L30-L44)
- [windows_platform_service.dart:52-70](file://lib/core/platform/windows_platform_service.dart#L52-L70)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)
- [pubspec.yaml:20-22](file://pubspec.yaml#L20-L22)

### Timer State Machine Integration
The timer notifier manages a 1-second ticker only while actively counting down (focusing or breakTime). State transitions trigger platform updates through the provider.

```mermaid
stateDiagram-v2
[*] --> idle
idle --> focusing : "start"
focusing --> paused : "pause"
paused --> focusing : "resume"
focusing --> breakTime : "tick reaches zero"
breakTime --> breakPaused : "pause"
breakPaused --> breakTime : "resume"
breakTime --> completed : "tick reaches zero"
completed --> idle : "reset/skip"
```

**Diagram sources**
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_notifier.dart:63-74](file://lib/features/timer/application/timer_notifier.dart#L63-L74)

**Section sources**
- [timer_notifier.dart:76-81](file://lib/features/timer/application/timer_notifier.dart#L76-L81)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

### Fallback Behavior on Non-Windows Platforms
On non-Windows platforms, NoopPlatformService provides empty implementations for all platform operations, ensuring the app remains functional without taskbar integration.

**Section sources**
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

## Dependency Analysis
The taskbar integration depends on:
- windows_taskbar for Windows taskbar progress
- window_manager for window title updates
- tray_manager for tray icon and menu
- Timer state machine for progress computation

```mermaid
graph LR
PS["PlatformService"] --> WPS["WindowsPlatformService"]
PS --> NPS["NoopPlatformService"]
WPS --> WT["windows_taskbar"]
WPS --> WM["window_manager"]
WPS --> TM["tray_manager"]
PP["platform_providers.dart"] --> PS
PP --> TN["TimerNotifier"]
TN --> TS["TimerState"]
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)

**Section sources**
- [pubspec.yaml:20-22](file://pubspec.yaml#L20-L22)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)

## Performance Considerations
- Update frequency: The timer ticks every second; platform updates occur on every state change, minimizing unnecessary work
- Conditional updates: platform_providers skips redundant dynamic icon updates when the render spec does not change
- Error tolerance: WindowsPlatformService retries taskbar calls on PlatformException, avoiding crashes and reducing user-visible failures
- Ready caching: The service probes taskbar readiness once and caches the result to avoid repeated failures

Recommendations:
- Keep progress calculations lightweight (single division and rounding)
- Avoid excessive polling; rely on the existing 1-second tick
- Log errors only when the service is not ready to prevent noise

**Section sources**
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [windows_platform_service.dart:30-44](file://lib/core/platform/windows_platform_service.dart#L30-L44)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)

## Troubleshooting Guide
Common issues and resolutions:
- Taskbar progress not updating
  - Verify initialization succeeded; the service probes taskbar readiness during initialize and toggles internal readiness
  - Ensure the window is registered with the Windows Shell before making progress calls
- Paused state not reflected
  - Confirm the provider passes isPaused based on TimerStatus.paused or TimerStatus.breakPaused
  - Check that TaskbarProgressMode.paused is being set
- PlatformException errors
  - The service catches PlatformException and logs only when previously ready; subsequent calls retry until successful
- Non-Windows behavior
  - NoopPlatformService intentionally performs no operations; this is expected

Platform-specific limitations:
- Availability: windows_taskbar requires a compatible Windows environment
- Shell integration: early calls may fail if the window is not fully registered; the service handles retries transparently

**Section sources**
- [windows_platform_service.dart:30-44](file://lib/core/platform/windows_platform_service.dart#L30-L44)
- [windows_platform_service.dart:58-60](file://lib/core/platform/windows_platform_service.dart#L58-L60)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)

## Conclusion
Ultradian Timer’s Windows taskbar integration provides clear, real-time feedback on timer progress and pause states. The WindowsPlatformService translates normalized progress and pause flags into TaskbarProgressMode and numeric completion, while the platform provider ties these updates to the timer state machine. Robust error handling and fallbacks ensure reliability across platforms and environments.