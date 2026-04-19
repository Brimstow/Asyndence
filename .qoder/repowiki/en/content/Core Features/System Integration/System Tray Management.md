# System Tray Management

<cite>
**Referenced Files in This Document**
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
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
This document explains the system tray management functionality in Ultradian Timer. It covers the cross-platform abstraction via PlatformService, the sealed PlatformMenuItem hierarchy with PlatformMenuAction and PlatformMenuSeparator, the TrayMenuBuilder pattern for constructing dynamic context menus, and the lifecycle of tray menu items and tooltips. It also documents how the timer’s current phase drives menu construction and state synchronization, and outlines cross-platform considerations, accessibility, internationalization, and troubleshooting tips.

## Project Structure
The tray management feature spans a small set of focused files:
- A platform abstraction contract (PlatformService) defines the API surface for window title, taskbar progress, tray tooltip, tray menu, and dynamic icon operations.
- A sealed menu item hierarchy (PlatformMenuItem, PlatformMenuAction, PlatformMenuSeparator) models the tray menu structure.
- A pure builder function (buildTrayMenu) generates context-sensitive menu items based on the current timer status.
- A Windows-specific implementation (WindowsPlatformService) integrates with tray_manager and related packages to render menus and handle tray events.
- A no-op implementation (NoopPlatformService) provides a safe fallback on non-Windows platforms and in tests.
- Timer status enums define the discrete states that drive menu construction.

```mermaid
graph TB
subgraph "Platform Abstraction"
PS["PlatformService<br/>interface"]
PMI["PlatformMenuItem<br/>sealed"]
PMA["PlatformMenuAction"]
PMS["PlatformMenuSeparator"]
end
subgraph "Builder"
TMB["buildTrayMenu<br/>pure function"]
end
subgraph "Windows Implementation"
WPS["WindowsPlatformService<br/>implements PlatformService"]
end
subgraph "Fallback"
NPS["NoopPlatformService<br/>implements PlatformService"]
end
subgraph "Timer State"
TS["TimerStatus<br/>enum"]
end
PS --> PMI
PMI --> PMA
PMI --> PMS
TMB --> PS
TMB --> TS
WPS --> PS
NPS --> PS
```

**Diagram sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

**Section sources**
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [tray_menu_builder.dart:1-69](file://lib/core/platform/tray_menu_builder.dart#L1-L69)
- [windows_platform_service.dart:1-210](file://lib/core/platform/windows_platform_service.dart#L1-L210)
- [noop_platform_service.dart:1-36](file://lib/core/platform/noop_platform_service.dart#L1-L36)
- [timer_status.dart:1-20](file://lib/features/timer/domain/enums/timer_status.dart#L1-L20)

## Core Components
- PlatformService: Defines the cross-platform contract for tray operations, including updating the tray tooltip and menu, and managing dynamic icons.
- PlatformMenuItem sealed hierarchy: Provides a type-safe way to represent tray menu items. PlatformMenuAction carries a label and an onTap callback; PlatformMenuSeparator renders a visual divider.
- buildTrayMenu: A pure function that constructs a list of PlatformMenuItem instances based on the current TimerStatus, ensuring deterministic, testable behavior.
- WindowsPlatformService: Implements PlatformService on Windows using tray_manager and related packages, translating PlatformMenuItem instances into native menu items and handling tray interactions.
- NoopPlatformService: Implements PlatformService on non-Windows platforms and in tests, providing no-op behavior to avoid runtime errors.

Key responsibilities:
- Menu construction: Determined by TimerStatus and a set of callbacks for actions.
- Event handling: WindowsPlatformService translates native tray clicks into PlatformMenuAction.onTap invocations.
- Tooltip management: updateTrayTooltip sets the tray tooltip text.
- Lifecycle: WindowsPlatformService manages dynamic icon resources and cleans up on dispose.

**Section sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:72-81](file://lib/core/platform/windows_platform_service.dart#L72-L81)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

## Architecture Overview
The tray architecture separates concerns across abstraction, construction, and platform implementation:
- Abstraction: PlatformService defines the API surface.
- Construction: buildTrayMenu produces PlatformMenuItem lists based on TimerStatus.
- Platform binding: WindowsPlatformService converts PlatformMenuItem to native items and wires tray events.
- Fallback: NoopPlatformService ensures non-Windows environments remain functional.

```mermaid
sequenceDiagram
participant UI as "Timer UI"
participant Builder as "buildTrayMenu"
participant PS as "PlatformService"
participant Impl as "WindowsPlatformService"
participant Tray as "System Tray"
UI->>Builder : Request menu for current TimerStatus
Builder-->>UI : List<PlatformMenuItem>
UI->>PS : updateTrayMenu(items)
PS->>Impl : updateTrayMenu(items)
Impl->>Impl : Convert to native menu items
Impl->>Tray : Set context menu
Tray-->>Impl : Right-click triggers pop-up
Impl->>Tray : Pop up context menu
Tray-->>Impl : Click action
Impl->>Impl : Invoke PlatformMenuAction.onTap
```

**Diagram sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:19-21](file://lib/core/platform/platform_service.dart#L19-L21)
- [windows_platform_service.dart:77-81](file://lib/core/platform/windows_platform_service.dart#L77-L81)
- [windows_platform_service.dart:163-165](file://lib/core/platform/windows_platform_service.dart#L163-L165)

## Detailed Component Analysis

### PlatformMenuItem Sealed Hierarchy
The sealed class PlatformMenuItem models tray menu items. Two concrete implementations exist:
- PlatformMenuAction: Holds a label and an onTap callback invoked when the user selects the item.
- PlatformMenuSeparator: Renders a visual separator in the tray menu.

```mermaid
classDiagram
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+String label
+onTap() void
}
class PlatformMenuSeparator
PlatformMenuItem <|-- PlatformMenuAction
PlatformMenuItem <|-- PlatformMenuSeparator
```

**Diagram sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

**Section sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

### TrayMenuBuilder Pattern
The buildTrayMenu function is a pure function that takes the current TimerStatus and a set of callbacks, returning a list of PlatformMenuItem instances tailored to the current phase. It uses a switch expression over TimerStatus to select the appropriate menu composition, inserting separators between logical groups.

```mermaid
flowchart TD
Start(["buildTrayMenu(status, callbacks)"]) --> Switch["Switch on TimerStatus"]
Switch --> Idle["Idle: Start, Settings, Quit"]
Switch --> Focusing["Focusing: Pause, Skip to Break, Reset, Settings, Quit"]
Switch --> Paused["Paused: Resume, Skip to Break, Reset, Settings, Quit"]
Switch --> BreakTime["BreakTime: Pause, Skip Break, Reset, Settings, Quit"]
Switch --> BreakPaused["BreakPaused: Resume, Skip Break, Reset, Settings, Quit"]
Switch --> Completed["Completed: Start Next, Reset, Settings, Quit"]
Idle --> Out["Return PlatformMenuItem list"]
Focusing --> Out
Paused --> Out
BreakTime --> Out
BreakPaused --> Out
Completed --> Out
```

**Diagram sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

### Windows Platform Integration
WindowsPlatformService implements PlatformService and integrates with tray_manager and related packages. It:
- Initializes the tray icon and tooltip during initialization.
- Converts PlatformMenuItem instances to native MenuItem objects and sets the context menu.
- Handles tray right-click to pop up the context menu.
- Translates native tray left-click into bringing the window to the foreground.
- Manages dynamic icon updates and cleanup, including temporary file handling and icon handle management.

```mermaid
sequenceDiagram
participant Impl as "WindowsPlatformService"
participant Tray as "TrayManager"
participant Native as "Native Menu"
Impl->>Tray : setIcon("assets/app_icon.ico")
Impl->>Tray : setToolTip("PULSE")
Impl->>Impl : updateTrayMenu(items)
Impl->>Native : map PlatformMenuItem -> MenuItem
Impl->>Tray : setContextMenu(Menu(items))
Tray-->>Impl : onTrayIconRightMouseDown()
Impl->>Tray : popUpContextMenu()
Tray-->>Impl : onTrayIconMouseDown()
Impl->>Impl : show() and focus()
```

**Diagram sources**
- [windows_platform_service.dart:29-44](file://lib/core/platform/windows_platform_service.dart#L29-L44)
- [windows_platform_service.dart:77-81](file://lib/core/platform/windows_platform_service.dart#L77-L81)
- [windows_platform_service.dart:163-165](file://lib/core/platform/windows_platform_service.dart#L163-L165)
- [windows_platform_service.dart:156-160](file://lib/core/platform/windows_platform_service.dart#L156-L160)

**Section sources**
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

### NoopPlatformService Behavior
NoopPlatformService implements PlatformService on non-Windows platforms and in tests. All methods are no-ops, preventing crashes while still allowing the rest of the application to compile and run.

**Section sources**
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### Menu Item Lifecycle and Event Handling
- Construction: buildTrayMenu produces PlatformMenuItem lists based on TimerStatus and binds action callbacks.
- Synchronization: The UI invokes PlatformService.updateTrayMenu with the constructed list whenever the timer state changes.
- Event handling: On Windows, clicking a PlatformMenuAction triggers the associated onTap callback after conversion to a native MenuItem.
- Tooltip lifecycle: PlatformService.updateTrayTooltip updates the tray tooltip text whenever the timer state or UI text changes.

```mermaid
sequenceDiagram
participant Timer as "Timer State"
participant Builder as "buildTrayMenu"
participant PS as "PlatformService"
participant Win as "WindowsPlatformService"
participant Tray as "System Tray"
Timer->>Builder : New status
Builder-->>Timer : PlatformMenuItem[]
Timer->>PS : updateTrayMenu(items)
PS->>Win : updateTrayMenu(items)
Win->>Tray : Apply native menu
Tray-->>Win : User clicks action
Win->>Timer : Invoke bound callback
```

**Diagram sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:19-21](file://lib/core/platform/platform_service.dart#L19-L21)
- [windows_platform_service.dart:77-81](file://lib/core/platform/windows_platform_service.dart#L77-L81)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:19-21](file://lib/core/platform/platform_service.dart#L19-L21)
- [windows_platform_service.dart:77-81](file://lib/core/platform/windows_platform_service.dart#L77-L81)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)

### Tooltip Management
- updateTrayTooltip is part of PlatformService and is implemented by WindowsPlatformService to set the tray tooltip text.
- The tooltip should reflect the current timer state or a concise status summary to aid quick identification without requiring a window open.

**Section sources**
- [platform_service.dart:19](file://lib/core/platform/platform_service.dart#L19)
- [windows_platform_service.dart:73-75](file://lib/core/platform/windows_platform_service.dart#L73-L75)

### Dynamic Menu Updates Based on Timer State
- The builder switches over TimerStatus to include relevant actions and separators.
- Typical patterns:
  - Idle: Start, Settings, Quit.
  - Focusing/BreakTime: Pause, Skip to Break/Skip Break, Reset, Settings, Quit.
  - Paused/BreakPaused: Resume, Skip to Break/Skip Break, Reset, Settings, Quit.
  - Completed: Start Next, Reset, Settings, Quit.
- Separators group logical sections (e.g., actions, settings, quit).

**Section sources**
- [tray_menu_builder.dart:16-68](file://lib/core/platform/tray_menu_builder.dart#L16-L68)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)

### Cross-Platform Compatibility Considerations
- Windows: Full tray integration via tray_manager and related packages; dynamic icon updates supported.
- Non-Windows and tests: NoopPlatformService prevents runtime errors and allows development/testing without tray features.
- Initialization: WindowsPlatformService initializes the tray icon and tooltip during startup; non-Windows platforms skip this.

**Section sources**
- [windows_platform_service.dart:29-44](file://lib/core/platform/windows_platform_service.dart#L29-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### Accessibility and Internationalization
- Accessibility:
  - Ensure labels are concise and meaningful for screen readers.
  - Prefer consistent keyboard navigation cues where available.
- Internationalization:
  - Labels are currently hardcoded strings; expose localized strings via a localization layer and pass translated labels to buildTrayMenu.
  - Keep label lengths reasonable to prevent truncation on smaller trays.

[No sources needed since this section provides general guidance]

## Dependency Analysis
The tray subsystem exhibits low coupling and clear separation of concerns:
- PlatformService abstracts platform differences.
- buildTrayMenu depends only on TimerStatus and action callbacks.
- WindowsPlatformService depends on tray_manager and related packages but encapsulates platform specifics.
- NoopPlatformService provides a minimal implementation for non-Windows environments.

```mermaid
graph LR
TS["TimerStatus"] --> TMB["buildTrayMenu"]
TMB --> PMI["PlatformMenuItem"]
PMI --> PS["PlatformService"]
PS --> WPS["WindowsPlatformService"]
PS --> NPS["NoopPlatformService"]
```

**Diagram sources**
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

**Section sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

## Performance Considerations
- Pure builder: buildTrayMenu is a pure function, avoiding side effects and enabling fast, repeatable menu generation.
- Minimal conversions: WindowsPlatformService maps PlatformMenuItem to native items efficiently; avoid unnecessary rebuilds by caching the last menu list when possible.
- Icon updates: Dynamic icon updates involve file I/O and native handle management; batch updates and reuse temporary files to reduce overhead.
- Taskbar updates: WindowsPlatformService guards taskbar calls with readiness checks to minimize exceptions and retries.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Tray icon missing on Windows:
  - Verify initialization called and icon asset path is correct.
  - Confirm tray manager listeners are registered.
- Context menu not appearing:
  - Ensure updateTrayMenu is invoked with a non-empty list.
  - Confirm right-click event wiring and popUpContextMenu invocation.
- Dynamic icon not updating:
  - Check PNG-to-ICO conversion and temporary file creation.
  - Validate window handle resolution and icon handle management.
- Taskbar progress not visible:
  - Confirm taskbar readiness probe succeeded; retry on next update call.
- No-op behavior on non-Windows:
  - Expected; no tray features will be active outside Windows.

**Section sources**
- [windows_platform_service.dart:29-44](file://lib/core/platform/windows_platform_service.dart#L29-L44)
- [windows_platform_service.dart:77-81](file://lib/core/platform/windows_platform_service.dart#L77-L81)
- [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)

## Conclusion
Ultradian Timer’s tray management is built around a clean abstraction (PlatformService), a pure builder (buildTrayMenu), and a robust Windows implementation (WindowsPlatformService). The sealed menu item hierarchy ensures type safety, while dynamic menu construction keeps the tray synchronized with the timer’s current phase. The design cleanly supports cross-platform operation and provides a foundation for future enhancements such as localization and advanced accessibility features.

## Appendices

### API Surface Summary
- PlatformService:
  - initialize(): Initialize platform integrations.
  - updateWindowTitle(title): Update the main window title.
  - updateTaskbarProgress(progress, isPaused): Update Windows taskbar progress.
  - clearTaskbarProgress(): Clear Windows taskbar progress.
  - updateTrayTooltip(tooltip): Set tray tooltip text.
  - updateTrayMenu(items): Set tray context menu.
  - updateDynamicIcon(pngBytes): Update dynamic tray icon.
  - clearDynamicIcon(): Restore static tray icon.
  - dispose(): Release platform resources.
- PlatformMenuItem:
  - PlatformMenuAction(label, onTap): Clickable menu item.
  - PlatformMenuSeparator(): Visual divider.

**Section sources**
- [platform_service.dart:7-51](file://lib/core/platform/platform_service.dart#L7-L51)

### Test Coverage Highlights
- buildTrayMenu produces expected labels and separator counts for each TimerStatus.
- Tests validate menu composition without side effects, leveraging no-op callbacks.

**Section sources**
- [tray_menu_builder_test.dart:27-45](file://test/core/platform/tray_menu_builder_test.dart#L27-L45)