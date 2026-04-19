# Window Title Updates

<cite>
**Referenced Files in This Document**
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [main.dart](file://lib/main.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_title_formatter_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [win32_window.cpp](file://windows/runner/win32_window.cpp)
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
This document explains how Ultradian Timer updates the application window title in real time to reflect the current timer phase and remaining time. It covers the TimerTitleFormatter logic, the integration with the timer state machine, the reactive synchronization layer, and platform-specific behaviors on Windows. It also addresses user experience benefits, accessibility considerations, localization support, and performance implications.

## Project Structure
The window title update feature spans several layers:
- A pure formatting function generates the title string from the current timer state.
- A reactive provider subscribes to timer state changes and invokes platform services.
- Platform services implement the actual window title updates and related integrations.
- The Windows implementation uses native APIs and FFI to set the title and manage icons.

```mermaid
graph TB
subgraph "Presentation Layer"
A["Timer UI<br/>TimerState"]
end
subgraph "Platform Bridge"
B["platform_providers.dart<br/>platformSyncProvider"]
C["platform_service.dart<br/>PlatformService (interface)"]
end
subgraph "Formatting"
D["timer_title_formatter.dart<br/>formatWindowTitle"]
E["time_format.dart<br/>formatMMSS"]
end
subgraph "Windows Implementation"
F["windows_platform_service.dart<br/>updateWindowTitle"]
G["windows_icon_ffi.dart<br/>setIconFromFile / wrapPngInIco"]
H["win32_window.cpp<br/>Win32 window class"]
end
A --> B
B --> C
B --> D
D --> E
C --> F
F --> H
F --> G
```

**Diagram sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)
- [windows_icon_ffi.dart:96-115](file://lib/core/platform/windows_icon_ffi.dart#L96-L115)
- [win32_window.cpp:89-107](file://windows/runner/win32_window.cpp#L89-L107)

**Section sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)

## Core Components
- TimerTitleFormatter: Pure function that converts TimerState into a human-readable window title string. It includes localized-like tokens for focus/break and pauses, and uses a shared MM:SS formatter.
- Platform Providers: A Riverpod provider that initializes platform services, sets the initial title, and listens to timer state changes to update the window title on every tick.
- Platform Service Interface: Defines the contract for updating window title, taskbar progress, tray tooltip/menu, and dynamic icons.
- Windows Platform Service: Implements the interface using window_manager and integrates with Windows taskbar and tray. It exposes updateWindowTitle to set the native window title.
- Timer State: Immutable state object with status and remaining time used by the formatter.

**Section sources**
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)

## Architecture Overview
The window title update pipeline is reactive and state-driven:
- Timer state changes trigger the platformSyncProvider listener.
- The provider calls formatWindowTitle to compute the new title.
- The provider invokes updateWindowTitle on the active PlatformService.
- On Windows, the PlatformService delegates to window_manager to set the native title.

```mermaid
sequenceDiagram
participant Timer as "Timer State Machine"
participant Provider as "platformSyncProvider"
participant Formatter as "formatWindowTitle"
participant Service as "PlatformService"
participant WinMgr as "window_manager"
Timer->>Provider : "New TimerState (every tick)"
Provider->>Formatter : "formatWindowTitle(state)"
Formatter-->>Provider : "Title string"
Provider->>Service : "updateWindowTitle(title)"
Service->>WinMgr : "setTitle(title)"
WinMgr-->>Service : "OK"
Service-->>Provider : "Done"
```

**Diagram sources**
- [platform_providers.dart:47-51](file://lib/core/platform/platform_providers.dart#L47-L51)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)

## Detailed Component Analysis

### TimerTitleFormatter
- Purpose: Convert TimerState into a concise, readable window title reflecting phase and remaining time.
- Logic:
  - Idle and Completed: Simple constant title.
  - Focusing/BreakTime: Includes MM:SS and a phase token.
  - Paused variants: Add "(Paused)" suffix.
- Localization note: Uses fixed English tokens ("Focus", "Break", "Paused") suitable for a global audience. No locale-dependent pluralization or grammar is applied.

```mermaid
flowchart TD
Start(["formatWindowTitle(state)"]) --> Status{"state.status"}
Status --> |idle| Idle["Return 'PULSE'"]
Status --> |completed| Completed["Return 'PULSE'"]
Status --> |focusing| Focus["Format MM:SS and append ' Focus'"]
Status --> |paused| FocusPaused["Format MM:SS and append ' Focus (Paused)'"]
Status --> |breakTime| Break["Format MM:SS and append ' Break'"]
Status --> |breakPaused| BreakPaused["Format MM:SS and append ' Break (Paused)'"]
Focus --> End(["Return title"])
FocusPaused --> End
Break --> End
BreakPaused --> End
Idle --> End
Completed --> End
```

**Diagram sources**
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

**Section sources**
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)
- [timer_title_formatter_test.dart:17-63](file://test/core/platform/timer_title_formatter_test.dart#L17-L63)

### Integration with Timer State Machine
- The platformSyncProvider reads the initial TimerState and immediately sets the window title.
- It then listens to timerNotifierProvider and updates the title on every state change (including every tick).
- This ensures the title reflects the current phase and remaining time continuously.

```mermaid
sequenceDiagram
participant App as "PulseApp"
participant Provider as "platformSyncProvider"
participant Timer as "Timer Notifier"
participant Formatter as "formatWindowTitle"
participant Service as "PlatformService"
App->>Provider : "Initialize (once)"
Provider->>Service : "updateWindowTitle(formatWindowTitle(initial))"
loop "Every timer tick"
Timer-->>Provider : "New TimerState"
Provider->>Formatter : "formatWindowTitle(next)"
Formatter-->>Provider : "Title"
Provider->>Service : "updateWindowTitle(title)"
end
```

**Diagram sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)

**Section sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)

### Platform Service Abstraction and Windows Implementation
- PlatformService defines the contract for native integrations.
- WindowsPlatformService implements updateWindowTitle using window_manager and integrates with tray and taskbar.
- NoopPlatformService provides a safe fallback on non-Windows platforms.

```mermaid
classDiagram
class PlatformService {
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress, isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
}
class WindowsPlatformService {
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress, isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
}
class NoopPlatformService {
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress, isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
}
PlatformService <|.. WindowsPlatformService
PlatformService <|.. NoopPlatformService
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)

### Windows-Specific Title Bar Behavior and Dynamic Icons
- The Windows implementation uses window_manager to set the native window title.
- The dynamic icon system converts a 32x32 PNG to ICO and applies it to both big and small icon slots via Win32 SendMessage.
- The Win32 window class loads the application icon from the executable resource.

```mermaid
sequenceDiagram
participant Service as "WindowsPlatformService"
participant FFI as "windows_icon_ffi.dart"
participant Win32 as "win32_window.cpp"
participant WMgr as "window_manager"
Service->>FFI : "wrapPngInIco(png)"
FFI-->>Service : "icoBytes"
Service->>FFI : "setIconFromFile(hwnd, tempIcoPath)"
FFI->>Win32 : "LoadImageW + SendMessage"
Win32-->>FFI : "HICON"
FFI-->>Service : "Success"
Service->>WMgr : "setTitle(title)"
WMgr-->>Service : "OK"
```

**Diagram sources**
- [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)
- [windows_icon_ffi.dart:96-115](file://lib/core/platform/windows_icon_ffi.dart#L96-L115)
- [win32_window.cpp:89-107](file://windows/runner/win32_window.cpp#L89-L107)
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)

**Section sources**
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)
- [windows_icon_ffi.dart:96-115](file://lib/core/platform/windows_icon_ffi.dart#L96-L115)
- [win32_window.cpp:89-107](file://windows/runner/win32_window.cpp#L89-L107)

## Dependency Analysis
- TimerTitleFormatter depends on TimerState and TimerStatus, and reuses formatMMSS for consistent time formatting.
- Platform providers depend on the formatter and the PlatformService abstraction.
- WindowsPlatformService depends on window_manager and implements the native title update.
- The main entry point selects the WindowsPlatformService on Windows and injects it into the provider tree.

```mermaid
graph LR
TimerState["TimerState"] --> Formatter["formatWindowTitle"]
TimerStatus["TimerStatus"] --> Formatter
Formatter --> Providers["platformSyncProvider"]
Providers --> Service["PlatformService"]
Service --> WinSvc["WindowsPlatformService"]
WinSvc --> WindowManager["window_manager"]
Main["main.dart"] --> WinSvc
```

**Diagram sources**
- [timer_title_formatter.dart:1-3](file://lib/core/platform/timer_title_formatter.dart#L1-L3)
- [platform_providers.dart:10-12](file://lib/core/platform/platform_providers.dart#L10-L12)
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)
- [main.dart:17-19](file://lib/main.dart#L17-L19)

**Section sources**
- [timer_title_formatter.dart:1-3](file://lib/core/platform/timer_title_formatter.dart#L1-L3)
- [platform_providers.dart:10-12](file://lib/core/platform/platform_providers.dart#L10-L12)
- [windows_platform_service.dart:47-49](file://lib/core/platform/windows_platform_service.dart#L47-L49)
- [main.dart:17-19](file://lib/main.dart#L17-L19)

## Performance Considerations
- Real-time updates: The title is updated on every timer tick, ensuring minimal latency but requiring efficient formatting.
- Formatting cost: formatWindowTitle is a pure switch expression and formatMMSS performs simple arithmetic and padding—both negligible.
- Rendering cost: On Windows, updateWindowTitle calls window_manager.setTitle each tick. This is lightweight but still occurs frequently.
- Optimization opportunities:
  - Debounce title updates if the remaining time does not change visually (e.g., within a short interval) to reduce redundant calls.
  - Batch updates with other UI refreshes to avoid extra work.
  - Avoid unnecessary conversions if the computed title string is identical to the previous one.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Title not updating on non-Windows platforms:
  - Cause: NoopPlatformService is used by default.
  - Fix: Ensure the platform service is overridden on Windows and that PlatformInitializer is placed above the app router.
  - References: [main.dart:17-19](file://lib/main.dart#L17-L19), [noop_platform_service.dart:11](file://lib/core/platform/noop_platform_service.dart#L11)
- Title not updating on Windows:
  - Verify the platformSyncProvider is mounted via PlatformInitializer.
  - Confirm window_manager is initialized before use.
  - References: [platform_providers.dart:17-23](file://lib/core/platform/platform_providers.dart#L17-L23), [main.dart:21-23](file://lib/main.dart#L21-L23)
- Incorrect time formatting:
  - Ensure remainingSeconds is accurate and formatMMSS pads single-digit seconds.
  - References: [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9), [timer_title_formatter_test.dart:57-62](file://test/core/platform/timer_title_formatter_test.dart#L57-L62)
- Title shows wrong phase:
  - Verify TimerStatus transitions and TimerState.remainingSeconds are correct.
  - References: [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20), [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- Dynamic icon interfering with title:
  - Dynamic icon updates are separate from title updates; check icon conversion and Win32 icon application logs.
  - References: [windows_icon_ffi.dart:96-115](file://lib/core/platform/windows_icon_ffi.dart#L96-L115), [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)

**Section sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)
- [noop_platform_service.dart:11](file://lib/core/platform/noop_platform_service.dart#L11)
- [platform_providers.dart:17-23](file://lib/core/platform/platform_providers.dart#L17-L23)
- [main.dart:21-23](file://lib/main.dart#L21-L23)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)
- [timer_title_formatter_test.dart:57-62](file://test/core/platform/timer_title_formatter_test.dart#L57-L62)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [windows_icon_ffi.dart:96-115](file://lib/core/platform/windows_icon_ffi.dart#L96-L115)
- [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)

## Conclusion
Ultradian Timer’s window title updates are implemented as a pure, testable formatter integrated with a reactive provider that synchronizes with the timer state machine. On Windows, the title is set via window_manager, while the system remains extensible to other platforms through the PlatformService abstraction. The approach delivers immediate visibility of timer status, supports accessibility by exposing concise textual state, and can be optimized further with debouncing or batching if needed.