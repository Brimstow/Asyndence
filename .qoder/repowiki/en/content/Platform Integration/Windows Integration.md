# Windows Integration

<cite>
**Referenced Files in This Document**
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [main.cpp](file://windows/runner/main.cpp)
- [flutter_window.h](file://windows/runner/flutter_window.h)
- [flutter_window.cpp](file://windows/runner/flutter_window.cpp)
- [win32_window.h](file://windows/runner/win32_window.h)
- [win32_window.cpp](file://windows/runner/win32_window.cpp)
- [utils.h](file://windows/runner/utils.h)
- [utils.cpp](file://windows/runner/utils.cpp)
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
This document explains the Windows-specific platform integrations for the project. It focuses on the WindowsPlatformService implementation, covering:
- Taskbar progress visualization via the Windows Taskbar plugin
- Dynamic icon rendering and system tray management via tray_manager
- Window title updates integrated with window_manager
- Native Windows API FFI bindings for icon handling and window management
- PNG-to-ICO conversion logic for dynamic icons
- Timer title formatting for Windows display
- Integration with the window_manager package
- Configuration requirements, performance considerations, and troubleshooting

## Project Structure
The Windows platform integration spans Dart code in the Flutter app and C++/Win32 code in the Windows runner. The key areas are:
- Dart platform service and FFI bindings
- Title formatting utilities
- Provider-based synchronization with the timer state
- Windows runner for window creation and message loop

```mermaid
graph TB
subgraph "Dart App"
PS["WindowsPlatformService<br/>lib/core/platform/windows_platform_service.dart"]
FFI["WindowsIconFFI<br/>lib/core/platform/windows_icon_ffi.dart"]
PT["TimerTitleFormatter<br/>lib/core/platform/timer_title_formatter.dart"]
PF["PlatformProviders<br/>lib/core/platform/platform_providers.dart"]
DIR["DynamicIconRenderer<br/>lib/core/platform/dynamic_icon_renderer.dart"]
end
subgraph "Windows Runner (C++)"
MAIN["main.cpp"]
FW["FlutterWindow<br/>flutter_window.cpp/.h"]
WW["Win32Window<br/>win32_window.cpp/.h"]
UTL["Utils<br/>utils.cpp/.h"]
end
PS --> FFI
PS --> PT
PF --> PS
PF --> PT
PF --> DIR
PS --> |"window_manager"| PF
PS --> |"tray_manager"| PF
PS --> |"windows_taskbar"| PF
FW --> WW
MAIN --> FW
FW --> UTL
```

**Diagram sources**
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [timer_title_formatter.dart:1-19](file://lib/core/platform/timer_title_formatter.dart#L1-L19)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [win32_window.cpp:1-296](file://windows/runner/win32_window.cpp#L1-L296)
- [utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)

**Section sources**
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [flutter_window.cpp:1-72](file://windows/runner/flutter_window.cpp#L1-L72)
- [win32_window.cpp:1-296](file://windows/runner/win32_window.cpp#L1-L296)
- [utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)

## Core Components
- WindowsPlatformService: Orchestrates window title updates, taskbar progress, system tray tooltip/menu, and dynamic icon updates. It integrates with window_manager, tray_manager, and windows_taskbar.
- WindowsIconFFI: Provides FFI bindings to Windows APIs for finding the Flutter window HWND, loading icons from files, and destroying GDI icon handles. Includes a PNG-to-ICO wrapper for dynamic icons.
- TimerTitleFormatter: Produces a Windows-friendly window title string from the current timer state.
- PlatformProviders: Reactively synchronizes timer state to native platform APIs, updating title, tooltip, taskbar progress, tray menu, and dynamic icon.
- DynamicIconRenderer: Generates a 32x32 PNG icon with a circular track, progress arc, and centered countdown text.
- Windows Runner: Creates the Win32 window, hosts the Flutter view, and manages the message loop and DPI/theme handling.

**Section sources**
- [windows_platform_service.dart:12-210](file://lib/core/platform/windows_platform_service.dart#L12-L210)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [timer_title_formatter.dart:1-19](file://lib/core/platform/timer_title_formatter.dart#L1-L19)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [win32_window.cpp:123-150](file://windows/runner/win32_window.cpp#L123-L150)

## Architecture Overview
The Windows integration follows a layered approach:
- UI state is owned by Riverpod providers and flows into PlatformService.
- PlatformService delegates to platform-specific packages and FFI.
- FFI interacts with native Windows APIs to set icons and manage window properties.
- The Windows runner creates and manages the underlying Win32 window and Flutter view.

```mermaid
sequenceDiagram
participant Timer as "Timer State"
participant Providers as "PlatformProviders"
participant Service as "WindowsPlatformService"
participant WM as "window_manager"
participant TT as "windows_taskbar"
participant TM as "tray_manager"
participant FFI as "WindowsIconFFI"
participant Win as "Win32 Window"
Timer->>Providers : "New state"
Providers->>Service : "updateWindowTitle/formatWindowTitle()"
Service->>WM : "setTitle(title)"
Providers->>Service : "updateTrayTooltip()"
Service->>TM : "setToolTip(tooltip)"
Providers->>Service : "updateTaskbarProgress(progress,isPaused)"
Service->>TT : "setProgressMode/setProgress()"
Providers->>Service : "updateTrayMenu(items)"
Service->>TM : "setContextMenu(Menu)"
Providers->>Service : "renderIconPng(spec)"
Service->>FFI : "wrapPngInIco(png)"
Service->>FFI : "setIconFromFile(hwnd,tempIco)"
FFI->>Win : "LoadImageW + SendMessageW(WM_SETICON)"
Service->>FFI : "destroyIcon(handle)"
```

**Diagram sources**
- [platform_providers.dart:30-132](file://lib/core/platform/platform_providers.dart#L30-L132)
- [windows_platform_service.dart:30-210](file://lib/core/platform/windows_platform_service.dart#L30-L210)
- [windows_icon_ffi.dart:80-122](file://lib/core/platform/windows_icon_ffi.dart#L80-L122)
- [flutter_window.cpp:12-48](file://windows/runner/flutter_window.cpp#L12-L48)

## Detailed Component Analysis

### WindowsPlatformService
Responsibilities:
- Initializes tray icon and tooltip, registers tray listener
- Probes taskbar readiness and retries on failures
- Updates window title via window_manager
- Updates taskbar progress with pause-aware mode
- Clears taskbar progress when idle/completed
- Builds and applies tray menu from platform menu items
- Manages dynamic icon lifecycle: converts PNG to ICO, writes temp file, sets icon, destroys old icon, cleans up resources

Key behaviors:
- Uses a cached HWND resolved via FFI to avoid repeated lookups
- Ensures a stable temp ICO path for dynamic icons
- Gracefully handles PlatformException from taskbar API during shell initialization

```mermaid
classDiagram
class PlatformService {
<<interface>>
+initialize()
+updateWindowTitle(title)
+updateTaskbarProgress(progress,isPaused)
+clearTaskbarProgress()
+updateTrayTooltip(tooltip)
+updateTrayMenu(items)
+updateDynamicIcon(pngBytes)
+clearDynamicIcon()
+dispose()
}
class WindowsPlatformService {
-_trayManager
-_taskbarReady
-_hwnd
-_currentDynamicIcon
-_tempIcoPath
+initialize()
+updateWindowTitle(title)
+updateTaskbarProgress(progress,isPaused)
+clearTaskbarProgress()
+updateTrayTooltip(tooltip)
+updateTrayMenu(items)
+updateDynamicIcon(pngBytes)
+clearDynamicIcon()
+dispose()
-_tryTaskbar(action)
-_ensureHwnd()
-_ensureTempIcoPath()
}
PlatformService <|.. WindowsPlatformService
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

**Section sources**
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

### WindowsIconFFI
Responsibilities:
- Find the Flutter window HWND using FindWindowW
- Load an icon from a file path using LoadImageW
- Send WM_SETICON to both small and big icon slots
- Destroy GDI icons using DestroyIcon
- Wrap PNG bytes into a minimal ICO container for Windows consumption

Implementation highlights:
- Uses DynamicLibrary.open('user32.dll') and lookupFunction for FFI
- Encodes class name and file paths as UTF-16 for Win32 APIs
- Builds a 6-byte header + 16-byte directory entry + PNG payload ICO

```mermaid
flowchart TD
Start(["wrapPngInIco(pngBytes)"]) --> Calc["Compute header + entry sizes<br/>and total buffer size"]
Calc --> BuildHdr["Write ICO header<br/>(reserved=0,type=1,count=1)"]
BuildHdr --> BuildEntry["Write directory entry<br/>(width,height,planes,bpp,size,offset)"]
BuildEntry --> CopyPNG["Copy PNG payload into buffer"]
CopyPNG --> Return["Return Uint8List (ICO)"]
%% Icon set flow
SetStart(["setIconFromFile(hwnd,path)"]) --> Load["LoadImageW(file, type=ICON, flags)"]
Load --> Ok{"hIcon != 0?"}
Ok --> |No| SetReturn["Return 0"]
Ok --> |Yes| SendBig["SendMessage(hwnd, WM_SETICON, ICON_BIG, hIcon)"]
SendBig --> SendSmall["SendMessage(hwnd, WM_SETICON, ICON_SMALL, hIcon)"]
SendSmall --> SetReturn2["Return hIcon"]
```

**Diagram sources**
- [windows_icon_ffi.dart:124-169](file://lib/core/platform/windows_icon_ffi.dart#L124-L169)
- [windows_icon_ffi.dart:92-115](file://lib/core/platform/windows_icon_ffi.dart#L92-L115)

**Section sources**
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)

### Timer Title Formatting
Responsibilities:
- Produce a concise, Windows-friendly window title reflecting timer status and remaining time
- Uses a simple MM:SS formatter for display

Integration:
- Applied by PlatformProviders to update window title and tray tooltip on every tick
- Status-specific suffixes indicate focus/break and paused state

```mermaid
flowchart TD
In(["TimerState"]) --> Switch{"TimerStatus"}
Switch --> |idle/completed| Idle["Title: 'PULSE'"]
Switch --> |focusing/paused| Focus["Title: 'PULSE — MM:SS Focus' (+ '(Paused)' if paused)"]
Switch --> |breakTime/breakPaused| Break["Title: 'PULSE — MM:SS Break' (+ '(Paused)' if paused)"]
```

**Diagram sources**
- [timer_title_formatter.dart:1-19](file://lib/core/platform/timer_title_formatter.dart#L1-L19)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)

**Section sources**
- [timer_title_formatter.dart:1-19](file://lib/core/platform/timer_title_formatter.dart#L1-L19)
- [time_format.dart:1-9](file://lib/core/utils/time_format.dart#L1-L9)

### PlatformProviders Integration
Responsibilities:
- Bridge Riverpod timer state to native platform APIs
- Synchronize window title, tray tooltip, taskbar progress, tray menu, and dynamic icon
- Optimize by skipping redundant updates (menu rebuild only on status change, icon render only when spec changes)

Key flows:
- Initial state sync
- Tick-based updates for title, tooltip, and progress
- Conditional rebuild of tray menu and dynamic icon

**Section sources**
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

### Dynamic Icon Renderer
Responsibilities:
- Render a 32x32 PNG with a dark circular background, track ring, progress arc, and centered countdown text
- Support dimmed arcs for paused states
- Convert the rendered image to PNG bytes for FFI conversion and icon setting

Optimization:
- Uses a fixed size optimized for taskbar/dock visibility
- Efficient drawing pipeline with Canvas/PictureRecorder

**Section sources**
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)

### Windows Runner (Win32 Window)
Responsibilities:
- Create the Win32 window with proper DPI scaling and theme support
- Host the Flutter view and forward messages
- Provide the HWND for FFI-based icon updates

Highlights:
- DPI scaling helpers and theme update via registry and DWM attributes
- Window class registration and message handling
- Embeds the Flutter view and shows the window on first frame

**Section sources**
- [win32_window.cpp:123-150](file://windows/runner/win32_window.cpp#L123-L150)
- [win32_window.cpp:282-295](file://windows/runner/win32_window.cpp#L282-L295)
- [flutter_window.cpp:12-48](file://windows/runner/flutter_window.cpp#L12-L48)
- [main.cpp:8-43](file://windows/runner/main.cpp#L8-L43)

## Dependency Analysis
- PlatformService is implemented by WindowsPlatformService and consumed by PlatformProviders
- WindowsPlatformService depends on:
  - window_manager for window title and visibility
  - tray_manager for tray icon, tooltip, and context menu
  - windows_taskbar for taskbar progress
  - WindowsIconFFI for HWND resolution and icon manipulation
- WindowsIconFFI depends on user32.dll exports and uses Dart FFI
- PlatformProviders depend on timer state and build tray menus and icon specs
- Windows runner depends on Flutter engine and Win32 APIs

```mermaid
graph LR
Providers["PlatformProviders"] --> Service["WindowsPlatformService"]
Service --> WM["window_manager"]
Service --> TT["windows_taskbar"]
Service --> TM["tray_manager"]
Service --> FFI["WindowsIconFFI"]
FFI --> User32["user32.dll"]
Providers --> Timer["Timer State"]
Providers --> Formatter["TimerTitleFormatter"]
Providers --> Renderer["DynamicIconRenderer"]
Runner["Windows Runner"] --> FlutterView["Flutter View"]
```

**Diagram sources**
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [flutter_window.cpp:12-48](file://windows/runner/flutter_window.cpp#L12-L48)

**Section sources**
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)

## Performance Considerations
- Taskbar progress updates: The service sets progress mode and value every tick; consider batching if UI updates become frequent.
- Dynamic icon rendering: Rendering occurs only when the IconRenderSpec changes; ensure specs are stable across ticks to minimize work.
- FFI calls: Each dynamic icon update performs file I/O and GDI operations; reuse handles where possible and clean up promptly.
- DPI and theme: The runner handles DPI scaling and theme updates; keep these paths fast to avoid jank during resize or theme changes.
- Tray menu rebuild: Rebuilding the menu is avoided when the timer status remains unchanged, reducing overhead.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common Windows-specific issues and resolutions:
- Taskbar progress not visible:
  - The service probes taskbar readiness and retries on PlatformException; ensure the window is fully registered with the shell before first use.
  - Verify that progress mode transitions are correct for paused vs normal states.
- Dynamic icon not updating:
  - Confirm HWND is resolved (cached) and not zero; the service lazily finds the window via FFI.
  - Ensure the temp ICO path exists and is writable; the service creates a stable path under the system temp directory.
  - Validate that the ICO bytes produced by wrapPngInIco are valid and written to disk before loading.
- Icon not restored after clearing:
  - The service attempts to restore the icon from the executable’s embedded resource; ensure the EXE contains an icon resource.
- Tray menu not responding:
  - Verify tray manager initialization and that the context menu is rebuilt only on status changes.
- Console output missing:
  - The runner attaches or creates a console when available; ensure debugging output is visible in the console window.

**Section sources**
- [windows_platform_service.dart:30-44](file://lib/core/platform/windows_platform_service.dart#L30-L44)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:80-122](file://lib/core/platform/windows_icon_ffi.dart#L80-L122)
- [utils.cpp:10-22](file://windows/runner/utils.cpp#L10-L22)

## Conclusion
The Windows integration leverages a clean separation of concerns:
- PlatformProviders reactively synchronize UI state to native APIs
- WindowsPlatformService encapsulates platform-specific logic and FFI
- Dynamic icon rendering and PNG-to-ICO conversion are optimized for performance
- The Windows runner provides a robust foundation for window creation and message handling

This design supports reliable taskbar progress, system tray management, dynamic icon updates, and accurate window titles tailored for Windows environments.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Configuration Requirements
- Assets:
  - System tray icon asset path configured in the platform service initialization
- Dependencies:
  - window_manager, tray_manager, windows_taskbar, and platform-specific plugins
- Build:
  - Ensure the Windows runner is built and deployed with the Flutter app

**Section sources**
- [windows_platform_service.dart:30-33](file://lib/core/platform/windows_platform_service.dart#L30-L33)

### Example Native API Usage
- Finding the Flutter window HWND:
  - Uses FindWindowW with the runner’s window class name
- Setting icons:
  - Uses LoadImageW to load an ICO from file and SendMessageW with WM_SETICON for both sizes
- Destroying icons:
  - Uses DestroyIcon to release GDI resources

**Section sources**
- [windows_icon_ffi.dart:80-122](file://lib/core/platform/windows_icon_ffi.dart#L80-L122)