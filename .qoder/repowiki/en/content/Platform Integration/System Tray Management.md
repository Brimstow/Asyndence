# System Tray Management

<cite>
**Referenced Files in This Document**
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [main.dart](file://lib/main.dart)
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

## Introduction
This document explains the system tray integration and menu management for the application. It covers the PlatformMenuItem sealed class hierarchy, the TrayMenuBuilder that constructs context-sensitive menus based on timer state, and the platform-specific implementation for Windows. It also documents menu lifecycle, event handling, tooltip management, dynamic icon updates, menu positioning, accessibility considerations, and integration with the main application UI.

## Project Structure
The tray and platform integration spans several core files:
- Platform abstraction and menu model
- Windows-specific implementation
- Menu builder for dynamic context menus
- Riverpod providers that synchronize UI state with native platform APIs
- Timer status enumeration driving menu decisions

```mermaid
graph TB
subgraph "Core Platform"
PS["PlatformService<br/>interface"]
PM["PlatformMenuItem<br/>sealed class"]
PMA["PlatformMenuAction"]
PMS["PlatformMenuSeparator"]
TMB["TrayMenuBuilder"]
WPS["WindowsPlatformService"]
NPS["NoopPlatformService"]
end
subgraph "UI Integration"
PP["platform_providers.dart"]
MAIN["main.dart"]
TS["TimerStatus enum"]
end
PS --> WPS
PS --> NPS
PM --> PMA
PM --> PMS
TMB --> PM
PP --> PS
PP --> TMB
PP --> TS
MAIN --> PS
```

**Diagram sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:16-165](file://lib/core/platform/windows_platform_service.dart#L16-L165)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_providers.dart:21-107](file://lib/core/platform/platform_providers.dart#L21-L107)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [main.dart:17-19](file://lib/main.dart#L17-L19)

**Section sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:16-165](file://lib/core/platform/windows_platform_service.dart#L16-L165)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_providers.dart:21-107](file://lib/core/platform/platform_providers.dart#L21-L107)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [main.dart:17-19](file://lib/main.dart#L17-L19)

## Core Components
- PlatformService: Abstract interface defining window title, taskbar progress, tray tooltip, tray menu, dynamic icon, and lifecycle.
- PlatformMenuItem sealed hierarchy:
  - PlatformMenuAction: labeled clickable action with an onTap callback.
  - PlatformMenuSeparator: visual separator.
- TrayMenuBuilder: pure function that builds a list of PlatformMenuItem based on TimerStatus and action callbacks.
- WindowsPlatformService: Windows implementation using tray_manager, window_manager, and windows_taskbar.
- NoopPlatformService: No-op implementation for non-Windows platforms and tests.
- platform_providers: Riverpod providers that synchronize timer state with native platform APIs, including menu updates and dynamic icon rendering.

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:16-81](file://lib/core/platform/windows_platform_service.dart#L16-L81)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_providers.dart:30-107](file://lib/core/platform/platform_providers.dart#L30-L107)

## Architecture Overview
The system integrates Flutter UI state with native platform APIs through a clean abstraction. The timer state drives updates to window title, tray tooltip, taskbar progress, and the tray menu. On Windows, the implementation uses tray_manager for context menus and right-click activation, window_manager for window show/focus, and windows_taskbar for progress indicators.

```mermaid
sequenceDiagram
participant UI as "Timer UI"
participant RP as "platformSyncProvider"
participant PS as "PlatformService"
participant WPS as "WindowsPlatformService"
participant TM as "TrayManager"
participant WM as "window_manager"
UI->>RP : "TimerState update"
RP->>PS : "updateWindowTitle/formatWindowTitle"
RP->>PS : "updateTrayTooltip/formatWindowTitle"
RP->>PS : "updateTaskbarProgress(progress,isPaused)"
RP->>PS : "updateTrayMenu(items)"
PS->>WPS : "dispatch"
WPS->>TM : "setContextMenu(Menu)"
Note over WPS,TM : "Right-click tray icon triggers context menu"
WM-->>UI : "show() and focus()"
```

**Diagram sources**
- [platform_providers.dart:30-107](file://lib/core/platform/platform_providers.dart#L30-L107)
- [windows_platform_service.dart:77-81](file://lib/core/platform/windows_platform_service.dart#L77-L81)
- [windows_platform_service.dart:156-165](file://lib/core/platform/windows_platform_service.dart#L156-L165)
- [main.dart:17-24](file://lib/main.dart#L17-L24)

## Detailed Component Analysis

### PlatformMenuItem Sealed Hierarchy
The sealed class PlatformMenuItem defines the tray menu model:
- PlatformMenuAction: carries label and onTap callback.
- PlatformMenuSeparator: visual divider.

```mermaid
classDiagram
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+String label
+void onTap()
}
class PlatformMenuSeparator
PlatformMenuItem <|-- PlatformMenuAction
PlatformMenuItem <|-- PlatformMenuSeparator
```

**Diagram sources**
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)

**Section sources**
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)

### TrayMenuBuilder: Dynamic Menu Construction
TrayMenuBuilder produces a context-sensitive menu based on TimerStatus. It is a pure function that:
- Accepts action callbacks for start/pause/resume/skip/reset/settings/quit.
- Returns PlatformMenuItem instances appropriate to the current status.
- Ensures consistent ordering: Settings, separator, Quit at the end.

```mermaid
flowchart TD
Start(["buildTrayMenu(status, callbacks)"]) --> Switch["Switch on TimerStatus"]
Switch --> Idle["Idle menu"]
Switch --> Focusing["Focusing menu"]
Switch --> Paused["Paused menu"]
Switch --> BreakTime["Break menu"]
Switch --> BreakPaused["Break paused menu"]
Switch --> Completed["Completed menu"]
Idle --> IdleOut["Actions: Start, Settings, Quit"]
Focusing --> FocusOut["Actions: Pause, Skip to Break, Reset, Settings, Quit"]
Paused --> PauseOut["Actions: Resume, Skip to Break, Reset, Settings, Quit"]
BreakTime --> BreakOut["Actions: Pause, Skip Break, Reset, Settings, Quit"]
BreakPaused --> BreakPauseOut["Actions: Resume, Skip Break, Reset, Settings, Quit"]
Completed --> CompOut["Actions: Start Next, Reset, Settings, Quit"]
IdleOut --> End(["List<PlatformMenuItem>"])
FocusOut --> End
PauseOut --> End
BreakOut --> End
BreakPauseOut --> End
CompOut --> End
```

**Diagram sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [tray_menu_builder_test.dart:27-91](file://test/core/platform/tray_menu_builder_test.dart#L27-L91)

### WindowsPlatformService: Native Integration
WindowsPlatformService implements PlatformService and integrates:
- Tray icon initialization and tooltip.
- Right-click tray icon to pop up context menu.
- Left-click tray icon to show and focus the main window.
- Taskbar progress updates with retry logic for shell readiness.
- Dynamic icon updates by converting PNG bytes to ICO and applying to the window.

```mermaid
sequenceDiagram
participant App as "App"
participant WPS as "WindowsPlatformService"
participant TM as "TrayManager"
participant WM as "window_manager"
participant WT as "WindowsTaskbar"
App->>WPS : "initialize()"
WPS->>TM : "setIcon(...), setToolTip(...)"
WPS->>WPS : "addListener(this)"
App->>WPS : "updateTrayMenu(items)"
WPS->>WPS : "_toNativeItem(item)"
WPS->>TM : "setContextMenu(Menu)"
App->>WPS : "updateTaskbarProgress(progress,isPaused)"
WPS->>WT : "setProgressMode(...)"
WPS->>WT : "setProgress(...)"
App->>WPS : "updateDynamicIcon(pngBytes)"
WPS->>WPS : "wrapPngInIco(...), write temp ICO"
WPS->>WPS : "setIconFromFile(hwnd,tempPath)"
WPS->>WPS : "destroyIcon(previous)"
App->>WPS : "dispose()"
WPS->>WPS : "destroy temp ICO, removeListener, destroy tray"
```

**Diagram sources**
- [windows_platform_service.dart:29-81](file://lib/core/platform/windows_platform_service.dart#L29-L81)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)
- [windows_platform_service.dart:132-152](file://lib/core/platform/windows_platform_service.dart#L132-L152)

**Section sources**
- [windows_platform_service.dart:16-81](file://lib/core/platform/windows_platform_service.dart#L16-L81)
- [windows_platform_service.dart:154-165](file://lib/core/platform/windows_platform_service.dart#L154-L165)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)

### NoopPlatformService: Cross-Platform Fallback
NoopPlatformService provides a safe no-op implementation for non-Windows platforms and tests, ensuring the app remains functional without native tray support.

**Section sources**
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### Platform Providers: Lifecycle and Synchronization
The platformSyncProvider synchronizes UI state with native platform APIs:
- Updates window title and tray tooltip on every tick.
- Updates taskbar progress based on timer status and pause state.
- Rebuilds tray menu only when status changes (not every second).
- Renders and applies dynamic icons only when the spec changes.

```mermaid
flowchart TD
Init["Initial TimerState"] --> Sync["Sync to PlatformService"]
Sync --> Title["updateWindowTitle/formatWindowTitle"]
Sync --> Tooltip["updateTrayTooltip/formatWindowTitle"]
Sync --> Progress["_syncTaskbarProgress(state)"]
Sync --> Menu["_syncTrayMenu(ref,status)"]
Sync --> Icon["_syncDynamicIcon(state,lastSpec,onSpecChanged)"]
Tick["Timer tick"] --> Title
Tick --> Tooltip
Tick --> Progress
Tick --> MaybeMenu{"status changed?"}
MaybeMenu --> |No| Skip["Skip menu rebuild"]
MaybeMenu --> |Yes| Menu
Tick --> MaybeIcon{"spec changed?"}
MaybeIcon --> |No| SkipIcon["Skip icon update"]
MaybeIcon --> |Yes| Icon
```

**Diagram sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

**Section sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

### Menu Lifecycle, Event Handling, and Tooltip Management
- Lifecycle: Menus are rebuilt when TimerStatus changes. Actions are wired to timer notifier callbacks or navigation/exit actions.
- Event handling: PlatformMenuAction.onTap is invoked when the user selects a menu item. Right-click tray icon triggers context menu pop-up.
- Tooltip: Both window title and tray tooltip reflect the formatted timer title.

**Section sources**
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [windows_platform_service.dart:72-75](file://lib/core/platform/windows_platform_service.dart#L72-L75)
- [windows_platform_service.dart:162-165](file://lib/core/platform/windows_platform_service.dart#L162-L165)

### Examples of Menu Construction and Dynamic Updates
- Example: Idle status menu includes Start, Settings, Quit with separators.
- Example: Focusing status menu includes Pause, Skip to Break, Reset, Settings, Quit.
- Example: Completed status menu includes Start Next, Reset, Settings, Quit.
- Dynamic updates: Menus rebuild only on status changes; otherwise, title, tooltip, and progress update every tick.

**Section sources**
- [tray_menu_builder_test.dart:28-81](file://test/core/platform/tray_menu_builder_test.dart#L28-L81)
- [platform_providers.dart:53-56](file://lib/core/platform/platform_providers.dart#L53-L56)

### Platform-Specific Tray Behaviors
- Windows tray integration:
  - Tray icon initialization and tooltip.
  - Right-click opens context menu.
  - Left-click shows and focuses the main window.
  - Taskbar progress mode and value updates with retry logic.
  - Dynamic icon conversion from PNG to ICO and temporary file management.

**Section sources**
- [windows_platform_service.dart:30-44](file://lib/core/platform/windows_platform_service.dart#L30-L44)
- [windows_platform_service.dart:156-165](file://lib/core/platform/windows_platform_service.dart#L156-L165)
- [windows_platform_service.dart:83-130](file://lib/core/platform/windows_platform_service.dart#L83-L130)

### Menu Positioning and Accessibility
- Menu positioning: Context menu is popped up programmatically on right-click tray icon.
- Accessibility: Menu items expose labels for screen readers. Consider adding keyboard navigation and ARIA roles if extending to desktop platforms with enhanced accessibility frameworks.

**Section sources**
- [windows_platform_service.dart:163-164](file://lib/core/platform/windows_platform_service.dart#L163-L164)

### Integration with Main Application UI
- Initialization: The main entry chooses WindowsPlatformService or NoopPlatformService based on platform and initializes window manager when applicable.
- Provider override: The initialized PlatformService is overridden in the ProviderScope so all consumers read the same instance.
- Navigation: The Settings action navigates to settings route and brings the window to the foreground.

**Section sources**
- [main.dart:17-24](file://lib/main.dart#L17-L24)
- [platform_providers.dart:99-104](file://lib/core/platform/platform_providers.dart#L99-L104)

## Dependency Analysis
The following diagram shows how components depend on each other:

```mermaid
graph LR
MAIN["main.dart"] --> PS["PlatformService"]
PS --> WPS["WindowsPlatformService"]
PS --> NPS["NoopPlatformService"]
PP["platform_providers.dart"] --> PS
PP --> TMB["TrayMenuBuilder"]
PP --> TS["TimerStatus"]
TMB --> PM["PlatformMenuItem"]
PM --> PMA["PlatformMenuAction"]
PM --> PMS["PlatformMenuSeparator"]
```

**Diagram sources**
- [main.dart:17-24](file://lib/main.dart#L17-L24)
- [platform_providers.dart:21-107](file://lib/core/platform/platform_providers.dart#L21-L107)
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

**Section sources**
- [main.dart:17-24](file://lib/main.dart#L17-L24)
- [platform_providers.dart:21-107](file://lib/core/platform/platform_providers.dart#L21-L107)
- [platform_service.dart:36-51](file://lib/core/platform/platform_service.dart#L36-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

## Performance Considerations
- Minimize menu rebuilds: Rebuild tray menus only when TimerStatus changes to avoid unnecessary native calls.
- Defer dynamic icon updates: Compare IconRenderSpec to skip redundant icon rendering and conversions.
- Taskbar API resilience: Retry taskbar progress calls until the shell integration is ready to reduce failures during early startup.

**Section sources**
- [platform_providers.dart:53-56](file://lib/core/platform/platform_providers.dart#L53-L56)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)

## Troubleshooting Guide
- Context menu does not appear:
  - Ensure right-click tray icon triggers context menu pop-up.
  - Verify that updateTrayMenu was called with a non-empty list of PlatformMenuItem.
- Taskbar progress not updating:
  - Confirm that the shell integration is ready; the implementation retries on PlatformException.
  - Check that progress values are computed from valid durations.
- Dynamic icon not changing:
  - Ensure IconRenderSpec differs from the last spec to trigger updates.
  - Verify PNG-to-ICO conversion and temporary file creation succeed.
- Window not showing on tray icon click:
  - Confirm left-click tray icon handler invokes show() and focus() on the main window.

**Section sources**
- [windows_platform_service.dart:162-165](file://lib/core/platform/windows_platform_service.dart#L162-L165)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [windows_platform_service.dart:156-160](file://lib/core/platform/windows_platform_service.dart#L156-L160)

## Conclusion
The system tray integration is built around a clean abstraction (PlatformService) and a sealed menu model (PlatformMenuItem). TrayMenuBuilder creates context-sensitive menus based on TimerStatus, while platform_providers synchronize UI state with native APIs efficiently. The Windows implementation leverages tray_manager, window_manager, and windows_taskbar to deliver robust tray behavior, including dynamic icons and resilient taskbar progress updates.