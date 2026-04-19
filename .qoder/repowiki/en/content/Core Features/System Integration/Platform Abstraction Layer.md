# Platform Abstraction Layer

<cite>
**Referenced Files in This Document**
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [timer_title_formatter.dart](file://lib/core/platform/timer_title_formatter.dart)
- [main.dart](file://lib/main.dart)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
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
10. [Appendices](#appendices)

## Introduction
This document explains the Platform Abstraction Layer used by the Ultradian Timer to integrate with native platform capabilities such as window management, taskbar progress, system tray, and dynamic application icons. The layer centers around a unified PlatformService interface and platform-specific implementations, enabling cross-platform compatibility while preserving rich native features on supported platforms. On Windows, the implementation integrates window_manager, windows_taskbar, and tray_manager, and uses a dedicated FFI layer to manage dynamic icons. On non-Windows platforms and in testing, a NoopPlatformService provides a safe fallback that does nothing, preventing runtime errors.

## Project Structure
The Platform Abstraction Layer is organized under lib/core/platform and includes:
- An interface contract (PlatformService) and menu item model
- A Windows implementation (WindowsPlatformService) that orchestrates window_manager, windows_taskbar, and tray_manager
- A no-op implementation (NoopPlatformService) for non-Windows platforms and tests
- Providers and a consumer widget that wire the platform service into the app via Riverpod
- Supporting utilities for dynamic icon rendering, menu building, and window title formatting

```mermaid
graph TB
subgraph "Core Platform"
PS["PlatformService<br/>interface"]
WPS["WindowsPlatformService"]
NPS["NoopPlatformService"]
TRAY["TrayManager"]
WM["window_manager"]
WT["windows_taskbar"]
FFI["windows_icon_ffi"]
DIR["dynamic_icon_renderer"]
SPEC["icon_render_spec"]
TMB["tray_menu_builder"]
TTF["timer_title_formatter"]
end
PS --> WPS
PS --> NPS
WPS --> TRAY
WPS --> WM
WPS --> WT
WPS --> FFI
DIR --> FFI
SPEC --> DIR
TMB --> PS
TTF --> PS
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)

**Section sources**
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [noop_platform_service.dart:1-37](file://lib/core/platform/noop_platform_service.dart#L1-L37)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [tray_menu_builder.dart:1-69](file://lib/core/platform/tray_menu_builder.dart#L1-L69)
- [timer_title_formatter.dart:1-20](file://lib/core/platform/timer_title_formatter.dart#L1-L20)

## Core Components
- PlatformService: Defines the contract for platform-specific operations including window title updates, taskbar progress, tray tooltip/menu, dynamic icon updates, and lifecycle disposal.
- WindowsPlatformService: Implements PlatformService on Windows by integrating window_manager, windows_taskbar, and tray_manager. It manages dynamic icons via a Win32 FFI layer and handles tray click events.
- NoopPlatformService: Provides a no-op implementation for non-Windows platforms and tests, ensuring the app remains functional without native integrations.
- Provider Pattern: Uses Riverpod providers to inject the appropriate PlatformService implementation at startup and to synchronize UI state with native APIs reactively.
- Utilities:
  - dynamic_icon_renderer: Renders a 32x32 PNG from an IconRenderSpec.
  - icon_render_spec: Builds the specification for dynamic icons from TimerState.
  - tray_menu_builder: Produces context-aware tray menu items based on TimerStatus.
  - timer_title_formatter: Generates window title strings from TimerState.

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)

## Architecture Overview
The architecture separates concerns into a clean abstraction layer:
- Application logic depends on PlatformService, not on platform-specific libraries.
- WindowsPlatformService adapts three native packages (window_manager, windows_taskbar, tray_manager) and bridges them to the abstraction.
- dynamic_icon_renderer and icon_render_spec encapsulate icon generation logic.
- Riverpod providers coordinate initialization and reactive updates.

```mermaid
sequenceDiagram
participant App as "App Startup"
participant Main as "main.dart"
participant Provider as "platformServiceProvider"
participant Service as "PlatformService"
participant Sync as "platformSyncProvider"
participant UI as "UI"
App->>Main : "main()"
Main->>Main : "Select WindowsPlatformService or NoopPlatformService"
Main->>Service : "initialize()"
Main->>Provider : "overrideWithValue(service)"
Main->>UI : "runApp()"
UI->>Sync : "watch(platformSyncProvider)"
Sync->>Service : "updateWindowTitle/formatWindowTitle"
Sync->>Service : "updateTrayTooltip"
Sync->>Service : "updateTaskbarProgress"
Sync->>Service : "updateTrayMenu/buildTrayMenu"
Sync->>Service : "renderIconPng/buildIconSpec/updateDynamicIcon"
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)

## Detailed Component Analysis

### PlatformService Interface Contract
PlatformService defines a stable contract for platform-specific operations:
- Initialization and disposal
- Window title updates
- Taskbar progress updates with pause semantics
- Tray tooltip and menu updates
- Dynamic icon updates and restoration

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
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+label String
+onTap() void
}
class PlatformMenuSeparator {
}
PlatformMenuItem <|-- PlatformMenuAction
PlatformMenuItem <|-- PlatformMenuSeparator
PlatformService ..> PlatformMenuItem : "menu items"
```

**Diagram sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)

**Section sources**
- [platform_service.dart:3-33](file://lib/core/platform/platform_service.dart#L3-L33)
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

### WindowsPlatformService Implementation
WindowsPlatformService integrates:
- TrayManager for icon, tooltip, and context menu
- window_manager for window title
- windows_taskbar for progress mode and progress value
- A Win32 FFI layer for dynamic icon management

Key behaviors:
- Initializes tray icon and tooltip, registers a TrayListener for mouse events
- Probes taskbar readiness and retries on failures
- Converts a 32x32 PNG to an ICO via wrapPngInIco and sets it on the window using Win32 SendMessage
- Manages temporary ICO files and cleans up GDI icons
- Handles tray right-click to pop up the context menu and left-click to show/focus the window

```mermaid
classDiagram
class WindowsPlatformService {
-_trayManager
-_taskbarReady bool
-_hwnd int
-_currentDynamicIcon int
-_tempIcoPath String
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress, isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
+onTrayIconMouseDown() void
+onTrayIconRightMouseDown() void
-_tryTaskbar(action) void
-_ensureHwnd() void
-_ensureTempIcoPath() Future~String~
-_toNativeItem(item) MenuItem
}
class TrayListener {
<<mixin>>
}
WindowsPlatformService ..> TrayListener : "with"
WindowsPlatformService ..> TrayManager : "uses"
WindowsPlatformService ..> window_manager : "uses"
WindowsPlatformService ..> windows_taskbar : "uses"
WindowsPlatformService ..> windows_icon_ffi : "uses"
```

**Diagram sources**
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)

**Section sources**
- [windows_platform_service.dart:29-152](file://lib/core/platform/windows_platform_service.dart#L29-L152)
- [windows_platform_service.dart:154-208](file://lib/core/platform/windows_platform_service.dart#L154-L208)

### NoopPlatformService Fallback
NoopPlatformService implements all PlatformService methods as no-ops. It ensures the app runs on non-Windows platforms and in tests without native integrations.

**Section sources**
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### Provider Pattern and Platform Selection
The provider pattern centralizes platform selection and synchronization:
- platformServiceProvider defaults to NoopPlatformService but is overridden at startup with the selected implementation
- platformSyncProvider listens to timer state and synchronizes native UI elements reactively
- PlatformInitializer ensures the reactive bridge is activated early in the app lifecycle

```mermaid
sequenceDiagram
participant Main as "main.dart"
participant Scope as "ProviderScope"
participant Provider as "platformServiceProvider"
participant Sync as "platformSyncProvider"
participant Service as "PlatformService"
Main->>Scope : "runApp(overrides=[platformServiceProvider])"
Scope->>Provider : "read() -> PlatformService"
Main->>Sync : "watch(platformSyncProvider)"
Sync->>Service : "updateWindowTitle/formatWindowTitle"
Sync->>Service : "updateTaskbarProgress"
Sync->>Service : "updateTrayTooltip"
Sync->>Service : "updateTrayMenu/buildTrayMenu"
Sync->>Service : "renderIconPng/buildIconSpec/updateDynamicIcon"
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

**Section sources**
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [main.dart:14-32](file://lib/main.dart#L14-L32)

### Dynamic Icon Rendering Pipeline
Dynamic icons are produced by combining icon_render_spec and dynamic_icon_renderer:
- icon_render_spec builds an IconRenderSpec from TimerState (progress, color, display text, dimmed flag)
- dynamic_icon_renderer renders a 32x32 PNG using Flutter’s UI toolkit
- WindowsPlatformService wraps the PNG in ICO and applies it to the window via FFI

```mermaid
flowchart TD
Start(["TimerState Change"]) --> BuildSpec["buildIconSpec(state)"]
BuildSpec --> IsNull{"spec == null?"}
IsNull --> |Yes| ClearIcon["service.clearDynamicIcon()"]
IsNull --> |No| Render["renderIconPng(spec)"]
Render --> UpdateIcon["service.updateDynamicIcon(pngBytes)"]
ClearIcon --> End(["Done"])
UpdateIcon --> End
```

**Diagram sources**
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

**Section sources**
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

### Tray Menu Builder
The tray menu is built based on TimerStatus and exposes actions like Start/Pause/Resume/Skip/Reset/Settings/Quit. It is pure and testable, returning PlatformMenuItem instances.

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

### Window Title Formatter
Formats the window title string based on TimerStatus and remaining time, ensuring consistency across platforms.

**Section sources**
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)

## Dependency Analysis
The Platform Abstraction Layer exhibits low coupling and high cohesion:
- Application logic depends on PlatformService, not on platform-specific packages
- WindowsPlatformService depends on window_manager, windows_taskbar, tray_manager, and windows_icon_ffi
- dynamic_icon_renderer and icon_render_spec are decoupled from platform specifics and are easily testable
- Riverpod providers isolate platform selection and synchronization concerns

```mermaid
graph LR
App["App Logic"] --> PS["PlatformService"]
PS --> WPS["WindowsPlatformService"]
PS --> NPS["NoopPlatformService"]
WPS --> WM["window_manager"]
WPS --> WT["windows_taskbar"]
WPS --> TRAY["tray_manager"]
WPS --> FFI["windows_icon_ffi"]
Sync["platformSyncProvider"] --> PS
Dir["dynamic_icon_renderer"] --> FFI
Spec["icon_render_spec"] --> Dir
TMB["tray_menu_builder"] --> PS
TTF["timer_title_formatter"] --> PS
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_title_formatter.dart:8-19](file://lib/core/platform/timer_title_formatter.dart#L8-L19)

**Section sources**
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

## Performance Considerations
- Dynamic icon updates are debounced by comparing IconRenderSpec equality to avoid unnecessary re-renders and FFI calls.
- Taskbar progress updates are guarded by a readiness probe to minimize exceptions and retries.
- Temporary ICO files are reused and deleted during disposal to reduce I/O overhead.
- Tray menu rebuilds occur only when TimerStatus changes, reducing menu construction frequency.
- FFI calls are scoped to icon operations and cleaned up promptly to prevent resource leaks.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and remedies:
- Taskbar progress not updating on Windows:
  - Verify window registration with the shell and readiness probe behavior.
  - Confirm that updateTaskbarProgress is called with correct progress and pause flags.
- Dynamic icon not changing:
  - Ensure IconRenderSpec differs from the last tracked spec.
  - Confirm that renderIconPng completes and returns valid PNG bytes.
  - Check that wrapPngInIco produces a structurally valid ICO and that setIconFromFile succeeds.
- Tray menu not appearing:
  - Verify that updateTrayMenu receives a non-empty list of PlatformMenuItem.
  - Confirm that TrayManager is initialized and the context menu is set.
- Resource leaks or stale icons:
  - Ensure dispose destroys dynamic icons and deletes temporary ICO files.
  - Confirm that the tray listener is removed and TrayManager is destroyed.

**Section sources**
- [windows_platform_service.dart:52-70](file://lib/core/platform/windows_platform_service.dart#L52-L70)
- [windows_platform_service.dart:83-130](file://lib/core/platform/windows_platform_service.dart#L83-L130)
- [windows_platform_service.dart:132-152](file://lib/core/platform/windows_platform_service.dart#L132-L152)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64)
- [dynamic_icon_renderer_test.dart:42-108](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L108)

## Conclusion
The Platform Abstraction Layer cleanly separates platform-specific behavior behind a unified interface, enabling robust cross-platform support. On Windows, it delivers native window title, taskbar progress, tray integration, and dynamic icons through a focused implementation and FFI layer. The provider pattern and reactive synchronization keep the UI in sync with timer state efficiently. The design supports future platform extensions and maintains testability and performance.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Practical Examples: Implementing a New Platform Adapter
To add a new platform adapter:
- Define a new class implementing PlatformService with stubs for all methods.
- Add a selection branch in main similar to the Windows/Noop choice.
- Initialize platform-specific dependencies and call initialize().
- Override platformServiceProvider with your new implementation in ProviderScope.
- Verify behavior with existing tests and add platform-specific tests.

Best practices:
- Keep PlatformService minimal and stable.
- Encapsulate platform-specific logic behind the interface.
- Use Riverpod providers for dependency injection and lifecycle management.
- Test dynamic icon rendering and menu building independently.

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [main.dart:17-24](file://lib/main.dart#L17-L24)
- [platform_providers.dart:21-23](file://lib/core/platform/platform_providers.dart#L21-L23)

### Strategy Pattern for Platform Switching
The strategy pattern is evident in the selection of PlatformService implementations at startup. The app chooses WindowsPlatformService on Windows and NoopPlatformService elsewhere, allowing seamless switching without altering application logic.

**Section sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)

### Extension Points for Future Platforms
- Extend PlatformService with new methods for platform-specific features.
- Implement a macOS/iOS adapter using native frameworks and FFI where necessary.
- Add Linux support by integrating with desktop notifications and taskbar APIs.
- Maintain backward compatibility by keeping PlatformService stable and evolving implementations.

[No sources needed since this section provides general guidance]