# Platform Integration

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [timer_title_formatter_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)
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
This document explains the platform integration capabilities of the application, focusing on the platform abstraction layer that enables cross-platform behavior while leveraging native features. On Windows, the system integrates with the taskbar, system tray, and window decorations. The design uses a strategy pattern to select platform-specific services at runtime, with a no-op fallback for unsupported platforms. The Windows implementation includes dynamic icon rendering, FFI-based icon updates, and robust fallbacks for shell integration readiness.

## Project Structure
The platform integration is implemented under a dedicated core package with clear separation of concerns:
- Abstraction: a single PlatformService interface defines the contract for window title, taskbar progress, tray tooltip/menu, and dynamic icon operations.
- Strategy selection: main.dart chooses WindowsPlatformService on Windows and NoopPlatformService elsewhere.
- Providers: Riverpod providers orchestrate reactive synchronization between the timer state and native APIs.
- Windows-specific implementation: WindowsPlatformService wraps window_manager, tray_manager, and windows_taskbar, and uses FFI for dynamic icon updates.
- Rendering pipeline: IconRenderSpec describes what to render; dynamic_icon_renderer builds a 32x32 PNG; windows_icon_ffi wraps it into an ICO and applies it via Win32.

```mermaid
graph TB
subgraph "Entry Point"
MAIN["main.dart<br/>Strategy selection"]
end
subgraph "Abstraction Layer"
PS["PlatformService<br/>(interface)"]
NOOP["NoopPlatformService"]
end
subgraph "Windows Implementation"
WIN["WindowsPlatformService"]
FFI["windows_icon_ffi.dart<br/>Win32 FFI + ICO builder"]
RENDER["dynamic_icon_renderer.dart<br/>32x32 PNG renderer"]
SPEC["icon_render_spec.dart<br/>IconRenderSpec builder"]
end
subgraph "Reactive Bridge"
INIT["PlatformInitializer"]
SYNC["platform_providers.dart<br/>platformSyncProvider"]
TITLE["timer_title_formatter.dart"]
MENU["tray_menu_builder.dart"]
end
MAIN --> PS
PS --> NOOP
PS --> WIN
INIT --> SYNC
SYNC --> PS
SYNC --> TITLE
SYNC --> MENU
SYNC --> SPEC
SPEC --> RENDER
RENDER --> FFI
WIN --> FFI
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [windows_icon_ffi.dart:80-168](file://lib/core/platform/windows_icon_ffi.dart#L80-L168)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

## Core Components
- PlatformService: Defines the cross-platform contract for window title, taskbar progress, tray tooltip/menu, and dynamic icon operations. Includes a sealed PlatformMenuItem hierarchy for tray actions and separators.
- NoopPlatformService: Provides no-op implementations for non-Windows platforms and tests.
- WindowsPlatformService: Implements PlatformService on Windows using window_manager, tray_manager, and windows_taskbar. Handles dynamic icon updates via FFI and ICO wrapping.
- PlatformProviders: A Riverpod provider that initializes and synchronizes platform state reactively with the timer state, updating title, tooltip, taskbar progress, tray menu, and dynamic icon.
- PlatformInitializer: A consumer widget that triggers the provider subscription to activate the reactive bridge.
- Dynamic Icon Pipeline: IconRenderSpec describes rendering intent; dynamic_icon_renderer draws a 32x32 PNG; windows_icon_ffi wraps PNG into ICO and applies it via Win32.
- Utilities: timer_title_formatter builds window titles; tray_menu_builder constructs context menus based on timer status.

**Section sources**
- [platform_service.dart:7-52](file://lib/core/platform/platform_service.dart#L7-L52)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

## Architecture Overview
The architecture follows a strategy pattern:
- At startup, main.dart selects WindowsPlatformService on Windows and NoopPlatformService otherwise.
- PlatformInitializer subscribes to platformSyncProvider, which reacts to timer state changes and invokes PlatformService methods.
- On Windows, WindowsPlatformService delegates to native libraries for window/title, taskbar progress, and tray operations, and uses FFI for dynamic icon updates.

```mermaid
sequenceDiagram
participant App as "PulseApp"
participant Init as "PlatformInitializer"
participant Sync as "platformSyncProvider"
participant PS as "PlatformService"
participant Win as "WindowsPlatformService"
participant Tray as "TrayManager"
participant Taskbar as "WindowsTaskbar"
participant WinMgr as "window_manager"
participant FFI as "windows_icon_ffi"
App->>Init : Build widget tree
Init->>Sync : Subscribe (watch)
Sync->>PS : updateWindowTitle(...)
Sync->>PS : updateTrayTooltip(...)
Sync->>PS : updateTaskbarProgress(...)
Sync->>PS : updateTrayMenu(...)
Sync->>PS : clearDynamicIcon()/updateDynamicIcon(...)
PS->>Win : Delegate (Windows)
Win->>WinMgr : setTitle(...)
Win->>Taskbar : setProgressMode/setProgress(...)
Win->>Tray : setIcon/setToolTip/setContextMenu(...)
Win->>FFI : wrapPngInIco(...) and setIconFromFile(...)
Win->>FFI : destroyIcon(...)
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)
- [windows_platform_service.dart:29-152](file://lib/core/platform/windows_platform_service.dart#L29-L152)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)

## Detailed Component Analysis

### Platform Abstraction and Strategy Pattern
- PlatformService defines the contract for all platform-specific operations.
- Strategy selection in main.dart instantiates WindowsPlatformService on Windows and NoopPlatformService elsewhere.
- Riverpod’s platformServiceProvider holds the active implementation; it defaults to NoopPlatformService until overridden.

```mermaid
classDiagram
class PlatformService {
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
class NoopPlatformService {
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
PlatformService <|.. NoopPlatformService
PlatformService <|.. WindowsPlatformService
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)

**Section sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)

### Windows Implementation Details
- Taskbar progress: Uses windows_taskbar with mode normal/paused/noProgress based on timer status. Includes a readiness probe and retry mechanism.
- System tray: Initializes icon and tooltip, listens for tray events, and sets context menus built from PlatformMenuItem.
- Window management: Uses window_manager to set the window title.
- Dynamic icon rendering: Converts a 32x32 PNG to an ICO via windows_icon_ffi and applies it to the window via Win32 messages. Manages GDI icon handles and temporary files.

```mermaid
flowchart TD
Start(["updateTaskbarProgress"]) --> Mode["Determine mode:<br/>paused vs normal"]
Mode --> Apply["Apply WindowsTaskbar.setProgressMode(...)"]
Apply --> SetVal["Apply WindowsTaskbar.setProgress(value,total)"]
SetVal --> End(["Done"])
RetryStart(["First call or failure"]) --> Probe["Probe taskbar readiness"]
Probe --> Ready{"Ready?"}
Ready --> |Yes| Proceed["Proceed with updates"]
Ready --> |No| Delay["Mark not ready<br/>Retry on next update"]
```

**Diagram sources**
- [windows_platform_service.dart:52-70](file://lib/core/platform/windows_platform_service.dart#L52-L70)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)

**Section sources**
- [windows_platform_service.dart:29-152](file://lib/core/platform/windows_platform_service.dart#L29-L152)

### Dynamic Icon Rendering Pipeline
- IconRenderSpec: Pure data describing progress, phase color, display text, and dimming state.
- buildIconSpec: Translates TimerState into IconRenderSpec, skipping rendering for completed state.
- renderIconPng: Draws a 32x32 PNG with a dark circular background, track ring, progress arc, and centered text.
- wrapPngInIco: Packs PNG bytes into a minimal ICO container for Windows LoadImageW compatibility.
- setIconFromFile: Loads the ICO via Win32 LoadImageW and sends WM_SETICON to both big/small icon slots.

```mermaid
sequenceDiagram
participant Sync as "platformSyncProvider"
participant Spec as "buildIconSpec"
participant Render as "renderIconPng"
participant FFI as "wrapPngInIco"
participant Win as "setIconFromFile"
Sync->>Spec : Build IconRenderSpec
Spec-->>Sync : IconRenderSpec?
alt spec != null
Sync->>Render : renderIconPng(spec)
Render-->>Sync : PNG bytes
Sync->>FFI : wrapPngInIco(PNG)
FFI-->>Sync : ICO bytes
Sync->>Win : setIconFromFile(hwnd, temp.ico)
else spec == null
Sync->>Win : clearDynamicIcon (restore exe icon)
end
```

**Diagram sources**
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)

**Section sources**
- [icon_render_spec.dart:9-40](file://lib/core/platform/icon_render_spec.dart#L9-L40)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)

### Tray Menu Construction
- buildTrayMenu: Returns a context-sensitive menu based on TimerStatus, including actions like Start/Pause/Resume/Skip/Reset/Settings/Quit.

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

### Title Formatting
- formatWindowTitle: Produces a concise window title reflecting the current timer status and remaining time.

**Section sources**
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)

## Dependency Analysis
- Runtime selection depends on Dart’s Platform checks and window_manager initialization on Windows.
- WindowsPlatformService depends on:
  - tray_manager for tray icon/tooltip/context menu
  - windows_taskbar for taskbar progress
  - window_manager for window title
  - windows_icon_ffi for dynamic icon updates
- The reactive bridge depends on Riverpod timers and state providers to trigger updates.

```mermaid
graph LR
MAIN["main.dart"] --> PSel["Platform selection"]
PSel --> NOOP["NoopPlatformService"]
PSel --> WIN["WindowsPlatformService"]
WIN --> TRAY["tray_manager"]
WIN --> TASK["windows_taskbar"]
WIN --> WIND["window_manager"]
WIN --> FFI["windows_icon_ffi"]
SYNC["platform_providers.dart"] --> PServ["PlatformService"]
PServ --> WIN
SYNC --> TITLE["timer_title_formatter"]
SYNC --> MENU["tray_menu_builder"]
SYNC --> SPEC["icon_render_spec"]
SPEC --> RENDER["dynamic_icon_renderer"]
RENDER --> FFI
```

**Diagram sources**
- [main.dart:17-23](file://lib/main.dart#L17-L23)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)

**Section sources**
- [main.dart:17-23](file://lib/main.dart#L17-L23)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)

## Performance Considerations
- Dynamic icon updates are skipped when IconRenderSpec does not change to avoid unnecessary work.
- Taskbar progress updates are guarded by readiness checks to minimize exceptions and retries.
- Temporary ICO files are cleaned up during disposal to prevent disk bloat.
- GDI icon handles are tracked and destroyed appropriately to prevent resource leaks.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and remedies:
- Taskbar progress not visible:
  - The Windows implementation probes taskbar readiness and may defer updates until the shell integration is ready. Subsequent updates will succeed after the first successful call.
- Dynamic icon not changing:
  - Ensure the incoming PNG bytes represent a valid 32x32 PNG and that the window handle is resolved. Verify that the ICO wrapper and file write succeed.
- Tray menu not appearing:
  - Confirm that the tray icon is set and the context menu is rebuilt when the timer status changes.
- Resource cleanup:
  - On dispose, dynamic icons are destroyed and temporary ICO files are deleted. If cleanup fails silently, check logs for errors.

**Section sources**
- [windows_platform_service.dart:35-43](file://lib/core/platform/windows_platform_service.dart#L35-L43)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [timer_title_formatter_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)

## Conclusion
The platform integration layer cleanly separates cross-platform behavior from Windows-specific enhancements. The strategy pattern ensures graceful fallback on non-Windows platforms, while the Windows implementation delivers rich integrations: taskbar progress, system tray management, window title updates, and dynamic icons. The reactive bridge keeps native UI synchronized with the timer state efficiently and safely.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Configuration Options and Behavior Summary
- Platform selection:
  - Windows: WindowsPlatformService is used; requires window_manager initialization.
  - Other platforms: NoopPlatformService is used; all native operations are no-ops.
- Dynamic icon:
  - Requires a 32x32 PNG payload; internally wrapped into ICO and applied via Win32.
- Taskbar progress:
  - Modes: noProgress, paused, normal; toggled based on timer status.
- Tray:
  - Static icon and tooltip set at initialization; context menu rebuilt on status changes.

**Section sources**
- [main.dart:17-23](file://lib/main.dart#L17-L23)
- [windows_platform_service.dart:29-81](file://lib/core/platform/windows_platform_service.dart#L29-L81)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)