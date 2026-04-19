# Troubleshooting & FAQ

<cite>
**Referenced Files in This Document**
- [README.md](file://README.md)
- [lib/main.dart](file://lib/main.dart)
- [lib/core/platform/platform_service.dart](file://lib/core/platform/platform_service.dart)
- [lib/core/platform/windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [lib/core/platform/noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [lib/core/platform/platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [lib/core/platform/platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [lib/core/platform/windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [lib/core/platform/dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [lib/core/platform/tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)
- [android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt](file://android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt)
- [ios/Runner/AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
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
This document provides comprehensive troubleshooting guidance for the Ultradian Timer application across Windows, macOS, Linux, Android, and iOS. It focuses on platform-specific issues, runtime errors, integration failures, performance optimization, memory management, debugging techniques, and frequently asked questions about timer functionality, settings configuration, and system integration. Diagnostic procedures, log analysis, and error reporting mechanisms are included to help resolve common user and developer problems quickly.

## Project Structure
The application is a Flutter project with platform-specific implementations under lib/core/platform and platform runners under windows/, linux/, macos/, android/, and ios/. The entry point initializes platform services conditionally and wires a reactive bridge between timer state and native platform APIs.

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart<br/>initialize platform services"]
end
subgraph "Platform Abstraction"
PS["PlatformService (interface)"]
WPS["WindowsPlatformService"]
NOP["NoopPlatformService"]
end
subgraph "Reactive Bridge"
INIT["PlatformInitializer"]
SYNC["platformSyncProvider"]
end
subgraph "Windows Native"
FFI["windows_icon_ffi.dart<br/>Win32 FFI"]
end
MAIN --> PS
PS --> WPS
PS --> NOP
INIT --> SYNC
SYNC --> PS
WPS --> FFI
```

**Diagram sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [lib/core/platform/windows_icon_ffi.dart:62-122](file://lib/core/platform/windows_icon_ffi.dart#L62-L122)

**Section sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

## Core Components
- PlatformService: An abstract interface defining native capabilities (window title, taskbar progress, tray tooltip/menu, dynamic icon updates).
- WindowsPlatformService: Implements PlatformService for Windows using window_manager, tray_manager, windows_taskbar, and Win32 FFI.
- NoopPlatformService: Provides no-op implementations for non-Windows platforms and tests.
- PlatformInitializer: A consumer widget that subscribes to platformSyncProvider to activate the reactive bridge.
- platformSyncProvider: A Riverpod provider that synchronizes timer state with native APIs (title, tooltip, taskbar progress, tray menu, dynamic icon).
- windows_icon_ffi.dart: Low-level Win32 interop for finding the Flutter window, loading icons, and destroying handles.

Key responsibilities:
- Ensure platform services are initialized early in main().
- Keep native UI synchronized with timer state via reactive subscriptions.
- Manage dynamic icon lifecycle and temporary file cleanup on Windows.

**Section sources**
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [lib/core/platform/windows_icon_ffi.dart:83-122](file://lib/core/platform/windows_icon_ffi.dart#L83-L122)

## Architecture Overview
The architecture separates platform concerns behind a common interface. On Windows, the implementation integrates with native APIs; on other platforms, a no-op service is used. A Riverpod provider reacts to timer state changes and updates the native UI accordingly.

```mermaid
sequenceDiagram
participant App as "PulseApp"
participant Init as "PlatformInitializer"
participant Sync as "platformSyncProvider"
participant Service as "PlatformService"
participant Win as "WindowsPlatformService"
participant FFI as "windows_icon_ffi.dart"
App->>Init : "build()"
Init->>Sync : "watch()"
Sync->>Service : "updateWindowTitle/formatWindowTitle"
Sync->>Service : "updateTrayTooltip"
Sync->>Service : "updateTaskbarProgress"
Sync->>Service : "updateTrayMenu/buildTrayMenu"
Sync->>Service : "renderIconPng/buildIconSpec"
Service->>Win : "updateDynamicIcon"
Win->>FFI : "wrapPngInIco/findFlutterWindow/setIconFromFile"
Win->>FFI : "destroyIcon"
Note over Win,FFI : "Cleanup temp ICO and GDI handles on dispose"
```

**Diagram sources**
- [lib/main.dart:34-46](file://lib/main.dart#L34-L46)
- [lib/core/platform/platform_initializer.dart:15-19](file://lib/core/platform/platform_initializer.dart#L15-L19)
- [lib/core/platform/platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [lib/core/platform/windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [lib/core/platform/windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)

## Detailed Component Analysis

### Windows Platform Service
WindowsPlatformService coordinates window title, taskbar progress, tray tooltip/menu, and dynamic icon updates. It probes taskbar readiness and retries on failure, manages a cached HWND, and writes temporary ICO files for dynamic icons.

Common issues and resolutions:
- Taskbar progress not updating:
  - Cause: Shell integration not ready during initialization.
  - Resolution: The implementation retries on subsequent updates; ensure the app window is shown and focused before expecting progress.
- Dynamic icon fails to update:
  - Cause: Window HWND not resolved or invalid ICO conversion.
  - Resolution: Verify the window exists, ensure PNG-to-ICO wrapping succeeds, and confirm temporary file creation and deletion.
- Tray menu not appearing:
  - Cause: Missing icon resource or listener registration.
  - Resolution: Confirm the tray icon asset path and that listeners are attached.

```mermaid
classDiagram
class PlatformService {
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
class NoopPlatformService {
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
PlatformService <|.. WindowsPlatformService
PlatformService <|.. NoopPlatformService
```

**Diagram sources**
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

**Section sources**
- [lib/core/platform/windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [lib/core/platform/windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [lib/core/platform/windows_platform_service.dart:202-208](file://lib/core/platform/windows_platform_service.dart#L202-L208)

### Dynamic Icon Rendering and FFI
Dynamic icons are generated from IconRenderSpec and wrapped into ICO format for Windows. The process includes:
- Wrapping PNG bytes into ICO container.
- Writing a temporary ICO file.
- Loading the icon via Win32 LoadImageW and sending WM_SETICON messages.
- Destroying GDI icons and cleaning up temporary files.

```mermaid
flowchart TD
Start(["Start updateDynamicIcon"]) --> EnsureHwnd["Ensure HWND via findFlutterWindow"]
EnsureHwnd --> HwndOk{"HWND valid?"}
HwndOk --> |No| Abort["Abort update"]
HwndOk --> |Yes| WrapPng["Wrap PNG bytes in ICO"]
WrapPng --> WriteTemp["Write ICO to temp path"]
WriteTemp --> LoadIcon["Load icon via LoadImageW"]
LoadIcon --> SetIcon["Send WM_SETICON to HWND"]
SetIcon --> CleanupPrev{"Previous dynamic icon?"}
CleanupPrev --> |Yes| DestroyPrev["Destroy previous HICON"]
CleanupPrev --> |No| SkipCleanup["Skip cleanup"]
DestroyPrev --> Done(["Done"])
SkipCleanup --> Done
Abort --> End(["Exit"])
Done --> End
```

**Diagram sources**
- [lib/core/platform/windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [lib/core/platform/windows_icon_ffi.dart:83-122](file://lib/core/platform/windows_icon_ffi.dart#L83-L122)
- [lib/core/platform/windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)

**Section sources**
- [lib/core/platform/windows_icon_ffi.dart:83-122](file://lib/core/platform/windows_icon_ffi.dart#L83-L122)
- [lib/core/platform/windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [lib/core/platform/windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)

### Tray Menu Builder
The tray menu is built based on the current timer status and includes actions such as Start/Pause/Resume, Skip to Break/Reset, Settings, and Quit. Tests verify menu composition across statuses.

Common issues:
- Missing actions or separators.
- Menu not updating on status changes.
- Ensure platformSyncProvider rebuilds the menu only when status changes.

**Section sources**
- [lib/core/platform/platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [test/core/platform/tray_menu_builder_test.dart:27-91](file://test/core/platform/tray_menu_builder_test.dart#L27-L91)

## Dependency Analysis
The platform abstraction isolates platform-specific code. Windows relies on window_manager, tray_manager, windows_taskbar, and Win32 FFI. Non-Windows platforms use NoopPlatformService. The reactive bridge depends on Riverpod providers and timer state.

```mermaid
graph TB
PS["PlatformService"]
WPS["WindowsPlatformService"]
NOP["NoopPlatformService"]
SYNC["platformSyncProvider"]
TIMER["TimerState"]
PS --> WPS
PS --> NOP
SYNC --> PS
SYNC --> TIMER
```

**Diagram sources**
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [lib/core/platform/platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

**Section sources**
- [lib/core/platform/platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

## Performance Considerations
- Minimize redundant icon renders:
  - The reactive bridge compares IconRenderSpec and skips rendering when unchanged.
- Reduce UI update frequency:
  - Taskbar progress and title updates occur on every tick; menu rebuilds only on status changes.
- Resource cleanup:
  - Destroy GDI icons and delete temporary ICO files on dispose to prevent leaks.
- Initialization timing:
  - Ensure window manager is initialized before attempting native integrations.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide

### Windows
Symptoms and fixes:
- Taskbar progress not visible:
  - Ensure the app window is shown and focused; the implementation retries after shell readiness.
  - Verify the timer is in a focusing/break phase with positive durations.
- Dynamic icon not updating:
  - Confirm the window HWND is found; check PNG-to-ICO wrapping and temporary file creation.
  - Validate icon handle creation and destruction.
- Tray menu missing:
  - Confirm tray icon asset path and listener registration; ensure menu rebuild triggers on status changes.
- Application exits unexpectedly:
  - Review logs for PlatformException during taskbar operations; the implementation catches and retries.

Diagnostic steps:
- Enable logging around platform service calls and FFI operations.
- Verify temporary directory accessibility and permissions.
- Confirm the executable path for restoring the original icon.

**Section sources**
- [lib/core/platform/windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [lib/core/platform/windows_platform_service.dart:202-208](file://lib/core/platform/windows_platform_service.dart#L202-L208)
- [lib/core/platform/windows_icon_ffi.dart:117-122](file://lib/core/platform/windows_icon_ffi.dart#L117-L122)

### macOS
Symptoms and fixes:
- Dock icon not updating:
  - The app uses a no-op service on non-Windows platforms; dynamic icon updates are not supported.
- Tray menu not applicable:
  - macOS uses the dock menu; ensure proper menu building and status-driven updates.
- Window management:
  - Verify window lifecycle hooks and focus behavior.

Diagnostic steps:
- Confirm platform detection and service selection.
- Validate menu builder behavior for the current timer status.

**Section sources**
- [lib/main.dart:17-19](file://lib/main.dart#L17-L19)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [lib/core/platform/platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

### Linux
Symptoms and fixes:
- Taskbar progress not visible:
  - The app uses a no-op service on non-Windows platforms; taskbar progress is not supported.
- Tray menu not present:
  - Linux desktop environments vary; ensure the tray icon is accessible and menu is rebuilt on status changes.
- Window management:
  - Validate window manager integration if enabled.

Diagnostic steps:
- Confirm platform detection and service selection.
- Check menu builder and status-driven updates.

**Section sources**
- [lib/main.dart:17-19](file://lib/main.dart#L17-L19)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### Android
Symptoms and fixes:
- Activity lifecycle issues:
  - Ensure MainActivity extends FlutterActivity and plugins are registered.
- Tray menu not applicable:
  - Android does not support system tray in the same way; rely on in-app controls.
- Window management:
  - Not applicable; no window manager integration.

Diagnostic steps:
- Verify MainActivity and plugin registration.
- Test timer controls and settings navigation.

**Section sources**
- [android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt#L1-L6)

### iOS
Symptoms and fixes:
- App delegate integration:
  - Ensure FlutterAppDelegate is used and plugin registration occurs.
- Tray menu not applicable:
  - iOS uses the dock menu; ensure proper menu building and status-driven updates.
- Window management:
  - Not applicable; no window manager integration.

Diagnostic steps:
- Verify AppDelegate and plugin registration.
- Check menu builder and status-driven updates.

**Section sources**
- [ios/Runner/AppDelegate.swift:5-16](file://ios/Runner/AppDelegate.swift#L5-L16)

### Timer Functionality
Common questions and resolutions:
- Why does the timer show “completed” but progress remains?
  - Completed status clears taskbar progress; ensure UI reflects status transitions.
- Why does the timer pause but taskbar shows normal?
  - Progress mode switches to paused when the timer is paused; verify status changes.
- How do I reset the timer?
  - Use the Reset action in the tray menu; ensure the notifier receives the reset command.

Diagnostic steps:
- Inspect timer status transitions and taskbar progress updates.
- Verify menu rebuilds only on status changes.

**Section sources**
- [lib/core/platform/platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [lib/core/platform/platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

### Settings Configuration
Common questions and resolutions:
- How do I open settings from the tray?
  - Select Settings in the tray menu; the provider navigates to /settings and focuses the window.
- Why does the window not appear after clicking Settings?
  - Ensure window manager is initialized and the window is shown and focused.

Diagnostic steps:
- Confirm router navigation and window manager focus.
- Verify platform service initialization order.

**Section sources**
- [lib/core/platform/platform_providers.dart:99-104](file://lib/core/platform/platform_providers.dart#L99-L104)

### System Integration
Common questions and resolutions:
- Why does the dynamic icon not revert to the original?
  - On Windows, the implementation restores the original icon from the executable; ensure the executable path is valid.
- Why does the app crash on exit?
  - Ensure proper disposal of dynamic icons and temporary files; verify FFI handle destruction.

Diagnostic steps:
- Check temporary file path and deletion.
- Validate handle destruction and resource cleanup.

**Section sources**
- [lib/core/platform/windows_platform_service.dart:114-126](file://lib/core/platform/windows_platform_service.dart#L114-L126)
- [lib/core/platform/windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)
- [lib/core/platform/windows_icon_ffi.dart:117-122](file://lib/core/platform/windows_icon_ffi.dart#L117-L122)

### Logging and Diagnostics
- Enable logging around platform service operations and FFI calls.
- Capture PlatformException messages for taskbar operations.
- Validate icon rendering correctness with unit tests.

Diagnostic steps:
- Review logs for “updateDynamicIcon error” and “WindowsTaskbar error”.
- Use tests to verify PNG generation and menu composition.

**Section sources**
- [lib/core/platform/windows_platform_service.dart:103-105](file://lib/core/platform/windows_platform_service.dart#L103-L105)
- [lib/core/platform/windows_platform_service.dart:185-189](file://lib/core/platform/windows_platform_service.dart#L185-L189)
- [test/core/platform/dynamic_icon_renderer_test.dart:43-100](file://test/core/platform/dynamic_icon_renderer_test.dart#L43-L100)
- [test/core/platform/tray_menu_builder_test.dart:27-91](file://test/core/platform/tray_menu_builder_test.dart#L27-L91)

### Memory Management
- Destroy GDI icons after replacing dynamic icons.
- Delete temporary ICO files on dispose.
- Avoid retaining references to HWND or icon handles unnecessarily.

**Section sources**
- [lib/core/platform/windows_icon_ffi.dart:117-122](file://lib/core/platform/windows_icon_ffi.dart#L117-L122)
- [lib/core/platform/windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)

### Step-by-Step Solutions

#### Windows: Fix Taskbar Progress Not Updating
1. Ensure the app window is shown and focused.
2. Verify timer status is focusing/break with positive durations.
3. Check for PlatformException logs and retry behavior.

**Section sources**
- [lib/core/platform/platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [lib/core/platform/windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)

#### Windows: Fix Dynamic Icon Not Updating
1. Confirm HWND resolution and icon handle creation.
2. Verify PNG-to-ICO wrapping and temporary file write.
3. Ensure previous dynamic icon is destroyed and temporary file deleted.

**Section sources**
- [lib/core/platform/windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [lib/core/platform/windows_icon_ffi.dart:83-122](file://lib/core/platform/windows_icon_ffi.dart#L83-L122)
- [lib/core/platform/windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)

#### macOS/Linux: Verify Tray Menu Behavior
1. Confirm platform detection selects NoopPlatformService.
2. Validate menu builder for the current timer status.
3. Ensure menu rebuilds only on status changes.

**Section sources**
- [lib/main.dart:17-19](file://lib/main.dart#L17-L19)
- [lib/core/platform/platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

#### Android/iOS: Confirm Plugin Registration
1. Verify MainActivity extends FlutterActivity.
2. Ensure AppDelegate registers plugins and initializes the implicit engine.

**Section sources**
- [android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt#L1-L6)
- [ios/Runner/AppDelegate.swift:5-16](file://ios/Runner/AppDelegate.swift#L5-L16)

## Conclusion
This guide consolidates platform-specific troubleshooting, performance tips, and diagnostics for the Ultradian Timer. By understanding the platform abstraction, reactive synchronization, and Windows-specific FFI operations, most issues can be resolved quickly. Use the provided diagnostic steps, logs, and tests to isolate and fix problems efficiently.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Frequently Asked Questions
- Does the app support dynamic icons on macOS/Linux?
  - No; dynamic icons are Windows-only. macOS/Linux use no-op services.
- How often does the tray menu update?
  - It rebuilds only when the timer status changes, not on every tick.
- Can I customize the tray menu?
  - The menu is built from the current timer status and actions; customization requires modifying the tray menu builder.

**Section sources**
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [lib/core/platform/platform_providers.dart:53-62](file://lib/core/platform/platform_providers.dart#L53-L62)
- [lib/core/platform/platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)