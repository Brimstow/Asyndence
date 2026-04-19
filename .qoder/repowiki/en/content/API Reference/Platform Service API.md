# Platform Service API

<cite>
**Referenced Files in This Document**
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [main.dart](file://lib/main.dart)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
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
This document provides comprehensive API documentation for the cross-platform PlatformService abstraction and its implementations. It covers the PlatformService contract, the PlatformMenuItem sealed hierarchy, Windows-specific native integration via FFI, and the fallback NoopPlatformService. It also documents initialization patterns, method invocation sequences, and error handling strategies used throughout the application.

## Project Structure
The PlatformService ecosystem resides under lib/core/platform and integrates with the broader application via Riverpod providers and a dedicated initializer widget. The Windows implementation leverages native libraries and FFI to manipulate the system tray, taskbar, and application icon.

```mermaid
graph TB
subgraph "Application"
MAIN["main.dart<br/>Entry point"]
INIT["PlatformInitializer<br/>ConsumerWidget"]
end
subgraph "Platform Abstraction"
PS["PlatformService<br/>(abstract interface)"]
PM["PlatformMenuItem<br/>(sealed)"]
PMA["PlatformMenuAction"]
PMS["PlatformMenuSeparator"]
end
subgraph "Implementations"
WPS["WindowsPlatformService"]
NPS["NoopPlatformService"]
end
subgraph "Windows Native Integration"
FFI["windows_icon_ffi.dart<br/>Win32 FFI"]
end
subgraph "Reactive Bridge"
PP["platform_providers.dart<br/>Riverpod providers"]
TMB["tray_menu_builder.dart"]
DIR["dynamic_icon_renderer.dart"]
end
MAIN --> INIT
INIT --> PP
PP --> PS
PS --> WPS
PS --> NPS
WPS --> FFI
PP --> TMB
PP --> DIR
PM --> PMA
PM --> PMS
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_icon_ffi.dart:80-168](file://lib/core/platform/windows_icon_ffi.dart#L80-L168)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)

## Core Components
This section documents the PlatformService contract and the PlatformMenuItem hierarchy.

- PlatformService (abstract interface)
  - initialize(): Future<void> — Initializes platform integrations (e.g., tray icon, tooltip, listeners).
  - updateWindowTitle(title): void — Sets the native window title.
  - updateTaskbarProgress(progress, isPaused): void — Updates Windows taskbar progress; progress is a normalized 0..1 value; isPaused controls mode.
  - clearTaskbarProgress(): void — Resets taskbar progress to no-progress mode.
  - updateTrayTooltip(tooltip): void — Sets the tray icon tooltip.
  - updateTrayMenu(items): void — Builds and applies a context menu from PlatformMenuItem entries.
  - updateDynamicIcon(pngBytes): Future<void> — Renders a dynamic icon from a 32x32 PNG and applies it to the window.
  - clearDynamicIcon(): Future<void> — Restores the original static icon.
  - dispose(): Future<void> — Cleans up native resources and listeners.

- PlatformMenuItem (sealed)
  - PlatformMenuAction(label, onTap)
    - label: String — Display text for the menu item.
    - onTap: void Function() — Callback invoked when the item is selected.
  - PlatformMenuSeparator() — Visual separator in the tray menu.

Usage examples (conceptual):
- Initialization: Construct the appropriate implementation based on platform, initialize, and override the Riverpod provider.
- Method invocation: Call updateWindowTitle/updateTaskbarProgress/updateTrayMenu/updateDynamicIcon/clearDynamicIcon as needed.
- Error handling: Expect transient failures (e.g., taskbar readiness) and handle gracefully; log non-fatal errors.

**Section sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

## Architecture Overview
The application initializes the platform service based on the host platform, wires it into Riverpod, and uses a reactive provider to synchronize UI state with native platform features.

```mermaid
sequenceDiagram
participant App as "App"
participant Main as "main.dart"
participant Provider as "platform_providers.dart"
participant Service as "PlatformService"
participant Impl as "WindowsPlatformService/NoopPlatformService"
participant Tray as "TrayManager"
participant Taskbar as "WindowsTaskbar"
participant FFI as "windows_icon_ffi.dart"
App->>Main : "main()"
Main->>Impl : "Construct platform service"
Main->>Impl : "initialize()"
Impl->>Tray : "setIcon(), setToolTip(), addListener()"
Impl->>Taskbar : "Probe progress mode"
Main->>Provider : "Override platformServiceProvider"
App->>Provider : "Mount PlatformInitializer"
Provider->>Service : "updateWindowTitle(), updateTrayTooltip()"
Provider->>Service : "updateTaskbarProgress()"
Provider->>Service : "updateTrayMenu()"
Provider->>Service : "renderIconPng() -> updateDynamicIcon()"
Service->>FFI : "wrapPngInIco(), setIconFromFile(), destroyIcon()"
App->>Service : "dispose()"
Service->>Tray : "removeListener(), destroy()"
Service->>Taskbar : "setProgressMode(noProgress)"
Service->>FFI : "destroyIcon() and cleanup temp file"
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [windows_platform_service.dart:30-152](file://lib/core/platform/windows_platform_service.dart#L30-L152)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)

## Detailed Component Analysis

### PlatformService Contract
- Purpose: Defines a stable cross-platform contract for window title, taskbar progress, tray tooltip/menu, and dynamic icon updates.
- Responsibilities:
  - Encapsulate platform differences behind a single interface.
  - Provide lifecycle hooks (initialize, dispose).
  - Accept menu items as a sealed hierarchy for type-safe construction.
- Thread-safety: Methods are not inherently async; callers should ensure UI thread safety where applicable.

Key behaviors:
- updateTaskbarProgress normalizes progress to percentage internally and switches modes based on pause state.
- updateDynamicIcon expects a 32x32 PNG; Windows implementation converts it to ICO and applies via FFI.
- clearDynamicIcon restores the original icon and cleans up tracked handles.

**Section sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)

### WindowsPlatformService Implementation
- Initialization:
  - Sets tray icon and tooltip.
  - Registers a TrayListener for click events.
  - Probes taskbar readiness; defers failing calls until successful.
- Window title: Uses window_manager to set the title.
- Taskbar progress:
  - Converts normalized progress to percentage.
  - Switches between paused and normal modes based on isPaused.
  - Retries on PlatformException and logs transient failures.
- Tray menu:
  - Converts PlatformMenuItem instances to native Menu items.
  - Supports PlatformMenuAction and PlatformMenuSeparator.
- Dynamic icon:
  - Ensures HWND resolution via FFI.
  - Wraps PNG into ICO using FFI utilities.
  - Writes ICO to a temp path and loads it into the window.
  - Manages previous icon handles for cleanup.
- Cleanup:
  - Destroys tracked dynamic icon.
  - Deletes temporary ICO file.
  - Removes tray listener and destroys tray manager.
  - Resets taskbar progress mode.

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
-_trayManager
-_taskbarReady
-_hwnd
-_currentDynamicIcon
-_tempIcoPath
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress, isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
-_tryTaskbar(action) void
-_ensureHwnd() void
-_ensureTempIcoPath() Future~String~
-_toNativeItem(item) MenuItem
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
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

**Section sources**
- [windows_platform_service.dart:30-152](file://lib/core/platform/windows_platform_service.dart#L30-L152)

### NoopPlatformService Implementation
- Purpose: Provides a safe fallback on non-Windows platforms and in tests.
- Behavior: All methods are no-ops except lifecycle hooks; ensures the app remains functional without native integrations.

**Section sources**
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### PlatformMenuItem Sealed Hierarchy
- PlatformMenuAction
  - label: String — Text shown in the tray menu.
  - onTap: void Function() — Invoked when the item is clicked.
- PlatformMenuSeparator
  - Visual divider in the tray menu.

```mermaid
classDiagram
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+label String
+onTap() void
}
class PlatformMenuSeparator
PlatformMenuItem <|-- PlatformMenuAction
PlatformMenuItem <|-- PlatformMenuSeparator
```

**Diagram sources**
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)

**Section sources**
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

### Windows Icon FFI Utilities
- findFlutterWindow(): int — Locates the Flutter window HWND by class name.
- setIconFromFile(hwnd, icoFilePath): int — Loads an icon from file and sets both big/small icon sizes; returns HICON handle.
- destroyIcon(hIcon): void — Frees a GDI icon handle.
- wrapPngInIco(pngBytes, width, height): Uint8List — Wraps PNG payload into a minimal ICO container suitable for Windows.

```mermaid
flowchart TD
Start(["wrapPngInIco(png)"]) --> BuildHeader["Write ICO header<br/>and directory entry"]
BuildHeader --> CopyPayload["Append PNG payload"]
CopyPayload --> ReturnIco["Return ICO bytes"]
```

**Diagram sources**
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)

**Section sources**
- [windows_icon_ffi.dart:80-168](file://lib/core/platform/windows_icon_ffi.dart#L80-L168)
- [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64)

### Reactive Platform Synchronization
- platform_providers.dart orchestrates synchronization between timer state and native platform features:
  - Initializes window title, tray tooltip, taskbar progress, and tray menu.
  - Rebuilds tray menu only on status changes to minimize overhead.
  - Renders dynamic icons only when the render specification changes.
  - Delegates to PlatformService for all native operations.

```mermaid
sequenceDiagram
participant Provider as "platform_providers.dart"
participant Service as "PlatformService"
participant Renderer as "dynamic_icon_renderer.dart"
participant Menu as "tray_menu_builder.dart"
Provider->>Service : "updateWindowTitle/formatWindowTitle()"
Provider->>Service : "updateTrayTooltip/formatWindowTitle()"
Provider->>Service : "updateTaskbarProgress()"
Provider->>Menu : "buildTrayMenu(status)"
Menu-->>Provider : "List<PlatformMenuItem>"
Provider->>Service : "updateTrayMenu(items)"
Provider->>Renderer : "buildIconSpec(state)"
Renderer-->>Provider : "IconRenderSpec?"
Provider->>Service : "clearDynamicIcon() or updateDynamicIcon(png)"
```

**Diagram sources**
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

**Section sources**
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)

### Initialization and Lifecycle
- Entry point:
  - Selects WindowsPlatformService on Windows or NoopPlatformService elsewhere.
  - Ensures window manager initialization on Windows before initializing the service.
  - Overrides the Riverpod provider with the constructed service.
- Initializer widget:
  - Mounts platformSyncProvider to activate reactive synchronization.

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

## Dependency Analysis
- PlatformService is the central abstraction; implementations depend on platform-specific packages and FFI.
- WindowsPlatformService depends on:
  - tray_manager for tray icon and context menu.
  - window_manager for window title.
  - windows_taskbar for taskbar progress.
  - windows_icon_ffi for dynamic icon conversion and application.
- NoopPlatformService depends only on the PlatformService contract.
- platform_providers.dart composes PlatformService with UI state and menu builders.

```mermaid
graph LR
PS["PlatformService"] --> WPS["WindowsPlatformService"]
PS --> NPS["NoopPlatformService"]
WPS --> TM["tray_manager"]
WPS --> WM["window_manager"]
WPS --> WT["windows_taskbar"]
WPS --> FFI["windows_icon_ffi"]
PP["platform_providers.dart"] --> PS
PP --> TMB["tray_menu_builder.dart"]
PP --> DIR["dynamic_icon_renderer.dart"]
```

**Diagram sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)

**Section sources**
- [windows_platform_service.dart:16-209](file://lib/core/platform/windows_platform_service.dart#L16-L209)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)

## Performance Considerations
- Minimize redundant icon renders: The reactive bridge compares render specifications and skips identical frames.
- Batch UI updates: Tray menu rebuilds occur only on status changes, reducing overhead.
- Lazy initialization: HWND and temp file paths are resolved lazily to avoid unnecessary work during startup.
- Taskbar readiness probe: WindowsPlatformService retries taskbar operations and logs transient failures to avoid blocking.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and strategies:
- Taskbar progress not updating:
  - Cause: Shell integration not ready during early initialization.
  - Resolution: WindowsPlatformService probes readiness and retries; ensure initialize() completes before frequent updates.
- Dynamic icon not changing:
  - Cause: Same render specification or missing HWND.
  - Resolution: Verify IconRenderSpec changes; confirm window HWND is resolved; check FFI conversions.
- Tray menu not appearing:
  - Cause: Items not passed to updateTrayMenu or invalid PlatformMenuItem list.
  - Resolution: Ensure buildTrayMenu returns a non-empty list and updateTrayMenu is called.
- Resource leaks:
  - Cause: Unreleased HICON or leftover temp file.
  - Resolution: Call dispose() to clean up dynamic icons and temp files.

Error handling patterns:
- WindowsPlatformService catches PlatformException around taskbar calls and logs only on state transitions.
- dynamic_icon_renderer throws a StateError if PNG encoding fails; callers should handle or avoid passing invalid specs.
- Logging: Use dart:developer logs for non-fatal errors in WindowsPlatformService.

**Section sources**
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [dynamic_icon_renderer.dart:89-94](file://lib/core/platform/dynamic_icon_renderer.dart#L89-L94)

## Conclusion
The PlatformService abstraction cleanly separates cross-platform concerns from platform-specific implementations. On Windows, WindowsPlatformService integrates with tray, taskbar, and dynamic icons via FFI, while NoopPlatformService ensures graceful fallback elsewhere. The reactive provider layer synchronizes UI state with native features efficiently, with careful attention to resource management and error resilience.