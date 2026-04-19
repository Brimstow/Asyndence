# Platform Bindings API

<cite>
**Referenced Files in This Document**
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
- [main.dart](file://lib/main.dart)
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
This document describes the platform-specific native bindings and utility APIs used to integrate the desktop application with the host operating system on Windows. It focuses on:
- WindowsIconFFI native bindings for icon loading and window icon updates
- TimerTitleFormatter utility for dynamic window title generation
- TrayMenuBuilder API for building platform-appropriate system tray menus
- Cross-platform compatibility via a unified PlatformService abstraction
- Memory management, error handling, and lifecycle considerations

## Project Structure
The platform integration is organized around a small set of focused modules:
- Platform abstraction: PlatformService interface and WindowsPlatformService implementation
- Windows-specific FFI: WindowsIconFFI for Win32 interop
- Utilities: TimerTitleFormatter and TrayMenuBuilder for UI state formatting and menu construction
- Providers and initializer: Reactive synchronization between app state and native APIs
- Entry point: Platform selection and initialization

```mermaid
graph TB
subgraph "Entry Point"
MAIN["main.dart"]
INIT["PlatformInitializer"]
end
subgraph "Platform Abstraction"
PS["PlatformService"]
WPS["WindowsPlatformService"]
NOP["NoopPlatformService"]
end
subgraph "Windows FFI"
WFFI["WindowsIconFFI"]
end
subgraph "Utilities"
TTF["TimerTitleFormatter"]
TMB["TrayMenuBuilder"]
TF["TimeFormat"]
end
subgraph "Providers"
PP["platform_providers.dart"]
end
MAIN --> INIT
INIT --> PP
PP --> PS
PS --> WPS
PS --> NOP
WPS --> WFFI
PP --> TTF
PP --> TMB
TTF --> TF
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [windows_icon_ffi.dart:62-76](file://lib/core/platform/windows_icon_ffi.dart#L62-L76)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

## Core Components
- WindowsIconFFI: Provides native Win32 interop for finding the Flutter window HWND, loading icons from files, and destroying GDI icon handles. Includes an ICO wrapper for PNG-to-Windows-compatible format.
- TimerTitleFormatter: Pure function that generates the window title string based on the current timer state.
- TrayMenuBuilder: Pure function that builds a platform-appropriate tray menu based on the current timer status and a set of callbacks.
- PlatformService: Abstract interface defining the cross-platform contract for window title, taskbar progress, tray tooltip/menu, and dynamic icon operations.
- WindowsPlatformService: Windows implementation of PlatformService that integrates window_manager, windows_taskbar, tray_manager, and WindowsIconFFI.
- Platform providers and initializer: Reactive bridge that synchronizes app state with native APIs and initializes the selected platform service.

**Section sources**
- [windows_icon_ffi.dart:80-122](file://lib/core/platform/windows_icon_ffi.dart#L80-L122)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

## Architecture Overview
The platform layer is designed around a clean separation of concerns:
- The PlatformService interface defines the contract for all platform-specific operations.
- WindowsPlatformService implements the contract using existing Flutter plugins and native interop.
- WindowsIconFFI encapsulates Win32 calls and memory-safe marshalling.
- TimerTitleFormatter and TrayMenuBuilder are pure utilities that depend only on state and formatting helpers.
- platform_providers.dart wires state changes to native updates and manages lifecycle.

```mermaid
sequenceDiagram
participant App as "App State"
participant Prov as "platform_providers.dart"
participant PSvc as "PlatformService"
participant WPS as "WindowsPlatformService"
participant WFFI as "WindowsIconFFI"
participant Tray as "TrayManager"
participant Taskbar as "WindowsTaskbar"
App->>Prov : "Timer state update"
Prov->>PSvc : "updateWindowTitle/formatWindowTitle"
Prov->>PSvc : "updateTrayTooltip/formatWindowTitle"
Prov->>PSvc : "updateTaskbarProgress"
Prov->>PSvc : "updateTrayMenu/buildTrayMenu"
Prov->>PSvc : "updateDynamicIcon/renderIconPng/buildIconSpec"
PSvc-->>WPS : "dispatch to Windows impl"
WPS->>WFFI : "wrapPngInIco/setIconFromFile/destroyIcon"
WPS->>Tray : "setContextMenu/setIcon/setToolTip"
WPS->>Taskbar : "setProgressMode/setProgress"
```

**Diagram sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)

## Detailed Component Analysis

### WindowsIconFFI
WindowsIconFFI exposes native method signatures and utilities for icon manipulation on Windows. It loads function pointers from user32.dll and provides helpers for icon creation and memory management.

- Native constants
  - Window messages and icon sizes: WM_SETICON, ICON_BIG, ICON_SMALL
  - LoadImage flags: IMAGE_ICON, LR_LOADFROMFILE, LR_DEFAULTSIZE
- Native typedefs and function pointers
  - FindWindowW, SendMessageW, LoadImageW, DestroyIcon
  - Lazy-loaded via DynamicLibrary.open('user32.dll')
- Public APIs
  - findFlutterWindow(): Returns HWND of the Flutter window or zero if not found
  - setIconFromFile(hwnd, icoFilePath): Loads an icon from a file and applies it to both big and small icon slots; returns HICON handle for later destruction
  - destroyIcon(hIcon): Frees a GDI icon handle if non-zero
  - wrapPngInIco(pngBytes, {width, height}): Wraps PNG bytes into a Windows ICO container suitable for LoadImageW
- Parameter marshalling and memory management
  - Strings passed to Win32 are UTF-16 encoded and freed after use
  - HICON handles returned by LoadImageW must be destroyed via DestroyIcon
  - ICO wrapping constructs a minimal 1-image ICO with correct header and directory entry
- Error handling patterns
  - Zero return values indicate failure; callers should check and avoid further operations
  - Caller is responsible for freeing allocated memory (UTF-16 buffers)
- Example invocation patterns
  - Resolve HWND via findFlutterWindow(), then set icon from a temporary ICO file
  - After replacing a dynamic icon, destroy the previous HICON to prevent leaks
- Cross-platform compatibility
  - This module is Windows-only; non-Windows platforms use NoopPlatformService

```mermaid
flowchart TD
Start(["setIconFromFile Entry"]) --> ToUTF16["Convert icoFilePath to UTF-16"]
ToUTF16 --> LoadIcon["Call LoadImageW with LR_LOADFROMFILE | LR_DEFAULTSIZE"]
LoadIcon --> LoadOk{"Load successful?"}
LoadOk --> |No| FreePath["Free UTF-16 path<br/>Return 0"]
LoadOk --> |Yes| ApplyBig["SendMessage WM_SETICON ICON_BIG"]
ApplyBig --> ApplySmall["SendMessage WM_SETICON ICON_SMALL"]
ApplySmall --> ReturnHandle["Return HICON handle"]
FreePath --> End(["Exit"])
ReturnHandle --> End
```

**Diagram sources**
- [windows_icon_ffi.dart:96-115](file://lib/core/platform/windows_icon_ffi.dart#L96-L115)

**Section sources**
- [windows_icon_ffi.dart:8-26](file://lib/core/platform/windows_icon_ffi.dart#L8-L26)
- [windows_icon_ffi.dart:28-76](file://lib/core/platform/windows_icon_ffi.dart#L28-L76)
- [windows_icon_ffi.dart:80-122](file://lib/core/platform/windows_icon_ffi.dart#L80-L122)
- [windows_icon_ffi.dart:124-169](file://lib/core/platform/windows_icon_ffi.dart#L124-L169)

### TimerTitleFormatter
Generates the window title string based on the current timer state. It is a pure function and does not rely on external state.

- Inputs
  - TimerState: includes status and remainingSeconds
- Outputs
  - String: formatted window title reflecting focus/break state and pause status
- Formatting rules
  - Idle and Completed: base title
  - Focusing: includes MM:SS countdown and "Focus"
  - Paused during focusing: includes "(Paused)"
  - Break: includes MM:SS countdown and "Break"
  - Paused during break: includes "(Paused)"
- Integration
  - Used by platform_providers.dart to update window title and tray tooltip reactively
  - Uses formatMMSS from time_format.dart for consistent time formatting

```mermaid
flowchart TD
S(["formatWindowTitle Entry"]) --> Status["Read TimerStatus"]
Status --> IdleOrDone{"Idle or Completed?"}
IdleOrDone --> |Yes| Base["Return base title"]
IdleOrDone --> |No| FocusOrBreak{"Focusing or Break?"}
FocusOrBreak --> |Focusing| FStep["Format MM:SS<br/>Append 'Focus'"]
FocusOrBreak --> |Break| BStep["Format MM:SS<br/>Append 'Break'"]
FStep --> PausedF{"Paused?"}
PausedF --> |Yes| AddFP["Append ' (Paused)'"]
PausedF --> |No| DoneF["Return formatted focus"]
AddFP --> DoneF
BStep --> PausedB{"Paused?"}
PausedB --> |Yes| AddBP["Append ' (Paused)'"]
PausedB --> |No| DoneB["Return formatted break"]
AddBP --> DoneB
Base --> End(["Exit"])
DoneF --> End
DoneB --> End
```

**Diagram sources**
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

**Section sources**
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

### TrayMenuBuilder
Builds a context-sensitive tray menu based on the current timer status and a set of callbacks.

- Inputs
  - TimerStatus: determines which actions are shown
  - Callbacks: onStart, onPause, onResume, onSkip, onReset, onSettings, onQuit
- Outputs
  - List of PlatformMenuItem: actions and separators
- Behavior
  - Idle: Start, Settings, Quit
  - Focusing: Pause, Skip to Break, Reset, Settings, Quit
  - Paused: Resume, Skip to Break, Reset, Settings, Quit
  - Break: Pause, Skip Break, Reset, Settings, Quit
  - BreakPaused: Resume, Skip Break, Reset, Settings, Quit
  - Completed: Start Next, Reset, Settings, Quit
- PlatformMenuItem types
  - PlatformMenuAction: labeled action with onTap
  - PlatformMenuSeparator: visual separator

```mermaid
classDiagram
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+String label
+void Function() onTap
}
class PlatformMenuSeparator
PlatformMenuItem <|-- PlatformMenuAction
PlatformMenuItem <|-- PlatformMenuSeparator
```

**Diagram sources**
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)

### PlatformService and WindowsPlatformService
PlatformService defines the cross-platform contract for native integrations. WindowsPlatformService implements it using Flutter plugins and WindowsIconFFI.

- PlatformService contract
  - initialize, updateWindowTitle, updateTaskbarProgress, clearTaskbarProgress, updateTrayTooltip, updateTrayMenu, updateDynamicIcon, clearDynamicIcon, dispose
- WindowsPlatformService implementation
  - Integrates tray_manager, window_manager, windows_taskbar
  - Uses WindowsIconFFI for dynamic icon updates and cleanup
  - Manages HWND caching and lazy initialization
  - Handles temporary ICO file creation and deletion
  - Implements TrayListener for tray interactions
- Lifecycle and error handling
  - Initializes tray icon and tooltip, listens for tray events
  - Probes taskbar readiness and retries on failures
  - Logs errors without crashing; continues operation when possible
  - Cleans up dynamic icons and temporary files on dispose

```mermaid
classDiagram
class PlatformService {
<<interface>>
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress,isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
}
class WindowsPlatformService {
-_trayManager
-_taskbarReady
-_hwnd
-_currentDynamicIcon
-_tempIcoPath
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress,isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
+onTrayIconMouseDown() void
+onTrayIconRightMouseDown() void
}
PlatformService <|.. WindowsPlatformService
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)

### Platform Providers and Initializer
Reactive synchronization between app state and native APIs, plus initialization orchestration.

- platform_providers.dart
  - Exposes platformServiceProvider and platformSyncProvider
  - Synchronizes window title, tray tooltip, taskbar progress, tray menu, and dynamic icon on state changes
  - Skips redundant dynamic icon rendering when spec is unchanged
  - Builds tray menu actions wired to timer notifier and navigation
- platform_initializer.dart
  - Ensures platformSyncProvider is subscribed upon mounting the app shell

```mermaid
sequenceDiagram
participant Init as "PlatformInitializer"
participant Prov as "platform_providers.dart"
participant State as "Timer State"
participant PS as "PlatformService"
participant WPS as "WindowsPlatformService"
Init->>Prov : "Watch platformSyncProvider"
State->>Prov : "New state"
Prov->>PS : "updateWindowTitle/formatWindowTitle"
Prov->>PS : "updateTrayTooltip/formatWindowTitle"
Prov->>PS : "updateTaskbarProgress"
Prov->>PS : "updateTrayMenu(buildTrayMenu)"
Prov->>PS : "updateDynamicIcon(renderIconPng)"
PS-->>WPS : "Windows implementation"
```

**Diagram sources**
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

**Section sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

## Dependency Analysis
- Platform abstraction
  - WindowsPlatformService depends on PlatformService and WindowsIconFFI
  - NoopPlatformService provides a safe fallback on non-Windows platforms
- Utilities
  - TimerTitleFormatter depends on TimerState and TimeFormat
  - TrayMenuBuilder depends on TimerStatus and PlatformMenuItem
- Providers
  - platform_providers.dart orchestrates state-to-native updates and menu construction
- Entry point
  - main.dart selects WindowsPlatformService on Windows and initializes window_manager

```mermaid
graph LR
MAIN["main.dart"] --> PSel["Platform selection"]
PSel --> WPS["WindowsPlatformService"]
PSel --> NOP["NoopPlatformService"]
WPS --> WFFI["WindowsIconFFI"]
WPS --> Tray["TrayManager"]
WPS --> Taskbar["WindowsTaskbar"]
PP["platform_providers.dart"] --> PS["PlatformService"]
PP --> TTF["TimerTitleFormatter"]
PP --> TMB["TrayMenuBuilder"]
TTF --> TF["TimeFormat"]
```

**Diagram sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [windows_icon_ffi.dart:62-76](file://lib/core/platform/windows_icon_ffi.dart#L62-L76)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

**Section sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

## Performance Considerations
- Minimize redundant icon updates
  - The provider layer skips dynamic icon rendering when the render specification has not changed
- Avoid repeated HWND resolution
  - WindowsPlatformService caches the HWND and resolves it lazily
- Batch UI updates
  - Title, tooltip, and taskbar progress are updated on every tick; tray menu is rebuilt only when status changes
- Temporary file management
  - Dynamic ICO is written once per update; old files are cleaned up on dispose
- Taskbar readiness probing
  - WindowsPlatformService probes taskbar availability and retries on failure to avoid blocking startup

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Dynamic icon not updating
  - Verify HWND is resolved; the service caches HWND and resolves lazily
  - Ensure the ICO file is written successfully and LoadImageW returns a valid handle
  - Confirm previous dynamic icon is destroyed to prevent resource leaks
- Taskbar progress not visible
  - The service probes taskbar readiness and may defer updates until the shell integration is ready
  - Check for PlatformException logs and retry on next update
- Tray menu not appearing
  - Ensure the menu items are constructed from PlatformMenuItem and set via updateTrayMenu
  - Right-click tray icon to pop up the context menu
- Window title not changing
  - Confirm platformSyncProvider is watched by PlatformInitializer and state transitions occur
  - Verify TimerTitleFormatter receives a valid TimerState and formatMMSS is applied consistently
- Resource cleanup
  - On dispose, the service destroys dynamic icons and deletes temporary ICO files
  - If exceptions occur during cleanup, they are logged and the service continues

**Section sources**
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)
- [platform_providers.dart:109-131](file://lib/core/platform/platform_providers.dart#L109-L131)

## Conclusion
The platform bindings provide a robust, cross-platform abstraction for Windows desktop integration. WindowsIconFFI offers safe, memory-managed native interop for icon updates, while TimerTitleFormatter and TrayMenuBuilder deliver consistent, state-driven UI updates. The WindowsPlatformService coordinates these capabilities with lifecycle-aware resource management, ensuring reliable behavior across app states and potential transient failures.