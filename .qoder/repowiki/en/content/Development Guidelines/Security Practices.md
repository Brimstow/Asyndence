# Security Practices

<cite>
**Referenced Files in This Document**
- [security.md](file://.agents/security.md)
- [main.dart](file://lib/main.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [pubspec.yaml](file://pubspec.yaml)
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
This document consolidates security practices for the Ultradian Timer project with a focus on application security, data protection, and secure coding practices. It covers user data storage, settings persistence, and platform integrations across Windows, Linux, macOS, iOS, and Android. It also explains secure handling of system tray permissions, taskbar access, and native OS API interactions, along with cross-platform deployment, code signing, and distribution channel considerations. Guidance is grounded in the project’s existing security guidelines and the current implementation of platform services.

## Project Structure
The application initializes platform services conditionally based on the operating system. On Windows, a dedicated service integrates with the taskbar and system tray; on other platforms, a no-op service is used. A reactive provider synchronizes UI state with native platform capabilities, including dynamic icon updates.

```mermaid
graph TB
Main["lib/main.dart<br/>Entry point"] --> Init["lib/core/platform/platform_initializer.dart<br/>Activates platform sync"]
Main --> Providers["lib/core/platform/platform_providers.dart<br/>Reactive bridge to native APIs"]
Providers --> Service["lib/core/platform/platform_service.dart<br/>Interface"]
Service --> WinSvc["lib/core/platform/windows_platform_service.dart<br/>Windows implementation"]
Service --> NoopSvc["lib/core/platform/noop_platform_service.dart<br/>Fallback"]
WinSvc --> FFI["lib/core/platform/windows_icon_ffi.dart<br/>Win32 FFI"]
Providers --> Renderer["lib/core/platform/dynamic_icon_renderer.dart<br/>Icon rendering"]
Renderer --> Spec["lib/core/platform/icon_render_spec.dart<br/>Icon spec builder"]
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_icon_ffi.dart:83-122](file://lib/core/platform/windows_icon_ffi.dart#L83-L122)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_icon_ffi.dart:83-122](file://lib/core/platform/windows_icon_ffi.dart#L83-L122)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)

## Core Components
- Platform abstraction: An interface defines operations for window title, taskbar progress, tray tooltip/menu, and dynamic icon updates. See [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33).
- Windows implementation: Integrates window_manager, windows_taskbar, and tray_manager; includes dynamic icon handling via FFI and temporary file management. See [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210).
- No-op implementation: Provides safe fallbacks for non-Windows platforms. See [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36).
- Reactive synchronization: Bridges timer state to native APIs, updating title, tooltip, taskbar progress, tray menu, and dynamic icon. See [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131).
- Dynamic icon rendering: Produces a 32x32 PNG from a specification; integrates with Windows FFI to set icons. See [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94) and [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122).
- Initialization and overrides: Entry point initializes platform service and injects it into the Riverpod provider tree. See [main.dart:14-32](file://lib/main.dart#L14-L32).

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_providers.dart:30-131](file://lib/core/platform/platform_providers.dart#L30-L131)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- [main.dart:14-32](file://lib/main.dart#L14-L32)

## Architecture Overview
The platform layer is designed as a clean abstraction with a Windows-specific implementation and a no-op fallback. The reactive provider subscribes to timer state and invokes the platform service to keep native UI synchronized. Dynamic icon updates are computed from the current timer state and applied via FFI on Windows.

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
-_taskbarReady bool
-_hwnd int
-_currentDynamicIcon int
-_tempIcoPath String?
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
PlatformService <|.. WindowsPlatformService
PlatformService <|.. NoopPlatformService
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

## Detailed Component Analysis

### Secure Dynamic Icon Update Flow (Windows)
This sequence illustrates how the application generates a dynamic icon from timer state and securely applies it on Windows using FFI.

```mermaid
sequenceDiagram
participant App as "Timer State"
participant Sync as "platform_providers.dart"
participant Renderer as "dynamic_icon_renderer.dart"
participant Service as "windows_platform_service.dart"
participant FFI as "windows_icon_ffi.dart"
App->>Sync : "New timer state"
Sync->>Renderer : "renderIconPng(spec)"
Renderer-->>Sync : "PNG bytes"
Sync->>Service : "updateDynamicIcon(pngBytes)"
Service->>FFI : "wrapPngInIco(pngBytes)"
FFI-->>Service : "ICO bytes"
Service->>Service : "Write temp ICO file"
Service->>FFI : "setIconFromFile(hwnd, tempPath)"
FFI-->>Service : "HICON handle"
Service->>Service : "Replace previous icon"
Service-->>Sync : "Success"
Sync-->>App : "Icon updated"
```

**Diagram sources**
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)

**Section sources**
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)

### Taskbar Progress Update Logic
This flowchart outlines how taskbar progress is determined and applied based on timer status and pause state.

```mermaid
flowchart TD
Start(["Timer state update"]) --> CheckStatus["Check TimerStatus"]
CheckStatus --> IdleOrCompleted{"Idle or Completed?"}
IdleOrCompleted --> |Yes| Clear["Clear taskbar progress"]
IdleOrCompleted --> |No| FocusOrBreak{"Focus or Break?"}
FocusOrBreak --> |Focus| CalcFocus["Compute progress = remaining/total"]
FocusOrBreak --> |Break| CalcBreak["Compute progress = remaining/total"]
CalcFocus --> Apply["Apply progress with paused flag if needed"]
CalcBreak --> Apply
Clear --> End(["Done"])
Apply --> End
```

**Diagram sources**
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)

**Section sources**
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)

### Tray Menu Synchronization
The tray menu is rebuilt only when the timer status changes, reducing unnecessary work and potential exposure of transient state.

```mermaid
sequenceDiagram
participant Sync as "platform_providers.dart"
participant Service as "PlatformService"
participant Tray as "Tray Manager"
Sync->>Sync : "Listen to timerNotifierProvider"
Sync->>Service : "updateTrayMenu(buildTrayMenu(status,...))"
Service->>Tray : "setContextMenu(Menu)"
Tray-->>Service : "OK"
Service-->>Sync : "Menu updated"
```

**Diagram sources**
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

**Section sources**
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

### Secure Coding Practices in Platform Services
- Avoid exposing sensitive data in logs: The Windows service logs errors using a controlled logger and avoids printing secrets. See [windows_platform_service.dart:103-105](file://lib/core/platform/windows_platform_service.dart#L103-L105).
- Resource cleanup: Temporary icon files are deleted during disposal to prevent residual data on disk. See [windows_platform_service.dart:139-145](file://lib/core/platform/windows_platform_service.dart#L139-L145).
- Safe FFI usage: Native handles are validated before use, and icon handles are destroyed appropriately. See [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122).
- Robust initialization: Taskbar readiness is probed and retried gracefully to avoid crashes on shell integration delays. See [windows_platform_service.dart:35-44](file://lib/core/platform/windows_platform_service.dart#L35-L44).

**Section sources**
- [windows_platform_service.dart:103-105](file://lib/core/platform/windows_platform_service.dart#L103-L105)
- [windows_platform_service.dart:139-145](file://lib/core/platform/windows_platform_service.dart#L139-L145)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- [windows_platform_service.dart:35-44](file://lib/core/platform/windows_platform_service.dart#L35-L44)

## Dependency Analysis
The platform layer depends on Flutter Riverpod for state management and on platform-specific plugins for Windows integration. The Windows implementation relies on FFI to interact with Win32 APIs.

```mermaid
graph TB
Pubspec["pubspec.yaml<br/>Dependencies"] --> Riverpod["flutter_riverpod"]
Pubspec --> WindowManager["window_manager"]
Pubspec --> WindowsTaskbar["windows_taskbar"]
Pubspec --> TrayManager["tray_manager"]
Pubspec --> FFI["ffi"]
Providers["platform_providers.dart"] --> Riverpod
Providers --> WindowManager
Providers --> WindowsTaskbar
Providers --> TrayManager
Providers --> FFI
WindowsSvc["windows_platform_service.dart"] --> WindowsTaskbar
WindowsSvc --> TrayManager
WindowsSvc --> WindowManager
WindowsSvc --> FFI
```

**Diagram sources**
- [pubspec.yaml:9-23](file://pubspec.yaml#L9-L23)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)

**Section sources**
- [pubspec.yaml:9-23](file://pubspec.yaml#L9-L23)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)

## Performance Considerations
- Minimize redundant icon renders: The provider tracks the last icon specification and skips re-rendering when unchanged. See [platform_providers.dart:34-44](file://lib/core/platform/platform_providers.dart#L34-L44).
- Efficient taskbar updates: Progress updates are applied only when necessary and use integer rounding to reduce churn. See [windows_platform_service.dart:56-62](file://lib/core/platform/windows_platform_service.dart#L56-L62).
- Lazy initialization: Window handle resolution occurs lazily and is cached to avoid repeated lookups. See [windows_platform_service.dart:194-198](file://lib/core/platform/windows_platform_service.dart#L194-L198).

**Section sources**
- [platform_providers.dart:34-44](file://lib/core/platform/platform_providers.dart#L34-L44)
- [windows_platform_service.dart:56-62](file://lib/core/platform/windows_platform_service.dart#L56-L62)
- [windows_platform_service.dart:194-198](file://lib/core/platform/windows_platform_service.dart#L194-L198)

## Troubleshooting Guide
- Dynamic icon not updating:
  - Verify the provider is listening and the spec is being built. See [platform_providers.dart:47-62](file://lib/core/platform/platform_providers.dart#L47-L62).
  - Confirm the Windows service is initialized and the HWND is resolved. See [windows_platform_service.dart:194-198](file://lib/core/platform/windows_platform_service.dart#L194-L198).
  - Check for errors in the FFI wrapper and ensure the ICO file is written and loaded. See [windows_platform_service.dart:89-106](file://lib/core/platform/windows_platform_service.dart#L89-L106) and [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122).
- Taskbar progress missing:
  - Ensure the service is ready and the status transitions trigger updates. See [windows_platform_service.dart:35-44](file://lib/core/platform/windows_platform_service.dart#L35-L44) and [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87).
- Tray menu not appearing:
  - Confirm the menu items are constructed and set via the tray manager. See [windows_platform_service.dart:78-81](file://lib/core/platform/windows_platform_service.dart#L78-L81) and [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107).
- Cleanup issues:
  - Ensure disposal destroys icons and deletes temporary files. See [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152).

**Section sources**
- [platform_providers.dart:47-62](file://lib/core/platform/platform_providers.dart#L47-L62)
- [windows_platform_service.dart:89-106](file://lib/core/platform/windows_platform_service.dart#L89-L106)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- [windows_platform_service.dart:35-44](file://lib/core/platform/windows_platform_service.dart#L35-L44)
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [windows_platform_service.dart:78-81](file://lib/core/platform/windows_platform_service.dart#L78-L81)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)

## Conclusion
The platform abstraction cleanly separates Windows-specific integrations from cross-platform logic, enabling secure and maintainable native UI updates. The reactive provider ensures timely synchronization of window title, tray menu, taskbar progress, and dynamic icons. The Windows implementation employs defensive programming, resource cleanup, and safe FFI usage to minimize risk. Adhering to the project’s security guidelines further strengthens the application against common threats.

## Appendices

### Security Guidelines Reference
- Biometric data handling and classification, secrets management, runtime protections, and pre-release checklist are documented in the project’s security guidelines. See [security.md:1-115](file://.agents/security.md#L1-L115).

**Section sources**
- [security.md:1-115](file://.agents/security.md#L1-L115)