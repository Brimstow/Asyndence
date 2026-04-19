# PlatformMenuItem Types

<cite>
**Referenced Files in This Document**
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [tray_menu_builder.dart](file://lib/core/platform/tray_menu_builder.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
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
This document explains the PlatformMenuItem sealed class hierarchy used to build system tray menus across platforms. It covers the sealed class pattern, the concrete implementations, and how they integrate with platform-specific services. It also documents the behavior of each menu item type, how to create and register them, and how they adapt to different operating systems.

## Project Structure
The tray menu system is implemented in a cross-platform way:
- A shared sealed class defines the menu item model.
- A builder constructs context-sensitive menus based on the current timer state.
- Platform-specific services render and handle the menu items.

```mermaid
graph TB
subgraph "Shared Model"
PMI["PlatformMenuItem<br/>sealed"]
PMA["PlatformMenuAction"]
PMS["PlatformMenuSeparator"]
end
subgraph "Builder"
BTM["buildTrayMenu()<br/>returns List<PlatformMenuItem>"]
end
subgraph "Windows Implementation"
WPS["WindowsPlatformService"]
TRAY["TrayManager"]
end
subgraph "Non-Windows/Test"
NOPS["NoopPlatformService"]
end
PMI --> PMA
PMI --> PMS
BTM --> PMI
WPS --> TRAY
WPS --> PMI
NOPS --> PMI
```

**Diagram sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:16](file://lib/core/platform/windows_platform_service.dart#L16)
- [noop_platform_service.dart:6](file://lib/core/platform/noop_platform_service.dart#L6)

**Section sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [windows_platform_service.dart:16](file://lib/core/platform/windows_platform_service.dart#L16)
- [noop_platform_service.dart:6](file://lib/core/platform/noop_platform_service.dart#L6)

## Core Components
- PlatformMenuItem: Sealed base class for tray menu items.
- PlatformMenuAction: A clickable menu item with a label and an event handler.
- PlatformMenuSeparator: A visual separator used to group related actions.

These types are defined in the shared model and consumed by the builder and platform services.

**Section sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

## Architecture Overview
The system uses a sealed class hierarchy to guarantee exhaustive handling of menu items. The builder produces a list of PlatformMenuItem instances based on the current timer state. Platform services consume these items and translate them into native UI constructs.

```mermaid
sequenceDiagram
participant Caller as "Timer UI"
participant Builder as "buildTrayMenu()"
participant Items as "List<PlatformMenuItem>"
participant PS as "PlatformService.updateTrayMenu"
participant Win as "WindowsPlatformService"
participant Tray as "TrayManager"
Caller->>Builder : "Provide TimerStatus and callbacks"
Builder-->>Items : "Return PlatformMenuAction and PlatformMenuSeparator"
Caller->>PS : "Pass List<PlatformMenuItem>"
PS->>Win : "Dispatch to platform impl"
Win->>Tray : "Set context menu with native items"
Tray-->>Caller : "Menu ready"
```

**Diagram sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:21](file://lib/core/platform/platform_service.dart#L21)
- [windows_platform_service.dart:78-81](file://lib/core/platform/windows_platform_service.dart#L78-L81)

## Detailed Component Analysis

### Sealed Class Pattern and Exhaustiveness
- PlatformMenuItem is sealed, ensuring all subclasses are declared in this file.
- PlatformMenuAction and PlatformMenuSeparator are the only two subclasses.
- Pattern matching via switch expressions guarantees exhaustive coverage when handling PlatformMenuItem instances.

Benefits:
- Prevents missing cases when rendering or reacting to menu selections.
- Encourages adding new item types by extending the sealed class rather than introducing ad-hoc variants.

**Section sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

### PlatformMenuAction
- Purpose: A single selectable item in the tray menu.
- Properties:
  - label: Display text for the menu item.
  - onTap: Callback invoked when the user selects the item.
- Behavior:
  - Rendering: Translated to a native menu item by platform services.
  - Event handling: The provided callback is executed when the user clicks the item.

Usage example (conceptual):
- Create a PlatformMenuAction with a label and an onTap handler.
- Add it to the list returned by buildTrayMenu for the desired timer state.
- Pass the list to PlatformService.updateTrayMenu.

**Section sources**
- [platform_service.dart:40-46](file://lib/core/platform/platform_service.dart#L40-L46)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)

### PlatformMenuSeparator
- Purpose: Visually separate groups of actions in the tray menu.
- Behavior:
  - Rendering: Converted to a native separator by platform services.
  - Interaction: Not interactive; acts as a layout aid.

Usage example (conceptual):
- Insert PlatformMenuSeparator between logical groups of actions.
- Ensures the menu remains readable across all timer states.

**Section sources**
- [platform_service.dart:48-51](file://lib/core/platform/platform_service.dart#L48-L51)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)

### Menu Item Creation and Registration
- Creation:
  - Use PlatformMenuAction to define clickable items.
  - Use PlatformMenuSeparator to group items.
- Registration:
  - Build a list of PlatformMenuItem for the current timer state.
  - Call PlatformService.updateTrayMenu with the list.
- Platform adaptation:
  - WindowsPlatformService converts PlatformMenuItem to native tray items.
  - NoopPlatformService ignores tray updates on non-Windows platforms.

Example flow (conceptual):
- buildTrayMenu receives the current TimerStatus and a set of callbacks.
- It returns a list containing PlatformMenuAction and PlatformMenuSeparator instances.
- PlatformService.updateTrayMenu applies the list to the native tray.

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:21](file://lib/core/platform/platform_service.dart#L21)
- [windows_platform_service.dart:78-81](file://lib/core/platform/windows_platform_service.dart#L78-L81)
- [noop_platform_service.dart:26](file://lib/core/platform/noop_platform_service.dart#L26)

### Relationship with Platform-Specific Implementations
- Shared model:
  - PlatformMenuItem, PlatformMenuAction, PlatformMenuSeparator are defined once.
- Windows:
  - WindowsPlatformService translates PlatformMenuItem to native tray items and wires click events to the provided callbacks.
- Non-Windows/test:
  - NoopPlatformService provides a no-op implementation, allowing the rest of the app to function without tray support.

```mermaid
classDiagram
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+String label
+onTap()
}
class PlatformMenuSeparator
PlatformMenuItem <|-- PlatformMenuAction
PlatformMenuItem <|-- PlatformMenuSeparator
```

**Diagram sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)

**Section sources**
- [platform_service.dart:35-51](file://lib/core/platform/platform_service.dart#L35-L51)
- [windows_platform_service.dart:16](file://lib/core/platform/windows_platform_service.dart#L16)
- [noop_platform_service.dart:6](file://lib/core/platform/noop_platform_service.dart#L6)

### Timer-State-Based Menu Construction
The builder creates context-sensitive menus based on the current timer state. It returns a list of PlatformMenuItem instances appropriate for the given state.

Key behaviors:
- Different states yield different sets of actions.
- A consistent trailing group includes Settings, a separator, and Quit across states.
- Skip actions vary by state to reflect the current phase (e.g., skipping to break vs. skipping the break).

```mermaid
flowchart TD
Start(["buildTrayMenu(status)"]) --> Switch["Switch on TimerStatus"]
Switch --> Idle["Idle"]
Switch --> Focus["Focusing"]
Switch --> Paused["Paused"]
Switch --> Break["Break Time"]
Switch --> BreakPaused["Break Paused"]
Switch --> Completed["Completed"]
Idle --> IdleOut["Actions: Start, Settings, Quit"]
Focus --> FocusOut["Actions: Pause, Skip to Break, Reset, Settings, Quit"]
Paused --> PausedOut["Actions: Resume, Skip to Break, Reset, Settings, Quit"]
Break --> BreakOut["Actions: Pause, Skip Break, Reset, Settings, Quit"]
BreakPaused --> BreakPausedOut["Actions: Resume, Skip Break, Reset, Settings, Quit"]
Completed --> CompletedOut["Actions: Start Next, Reset, Settings, Quit"]
IdleOut --> End(["Return List<PlatformMenuItem>"])
FocusOut --> End
PausedOut --> End
BreakOut --> End
BreakPausedOut --> End
CompletedOut --> End
```

**Diagram sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [tray_menu_builder_test.dart:27-91](file://test/core/platform/tray_menu_builder_test.dart#L27-L91)

### Windows-Specific Rendering and Event Wiring
- Conversion:
  - WindowsPlatformService maps PlatformMenuItem to native tray items.
  - PlatformMenuAction becomes a native menu item with a label and click handler.
  - PlatformMenuSeparator becomes a native separator.
- Event handling:
  - Clicking a native item invokes the corresponding onTap callback supplied by the caller.
- Context menu:
  - The platform service sets the tray’s context menu using the converted items.

```mermaid
sequenceDiagram
participant App as "App"
participant Builder as "buildTrayMenu()"
participant PS as "PlatformService"
participant Win as "WindowsPlatformService"
participant Tray as "TrayManager"
participant Native as "Native MenuItem"
App->>Builder : "Build items for current state"
Builder-->>App : "List<PlatformMenuItem>"
App->>PS : "updateTrayMenu(items)"
PS->>Win : "Dispatch items"
Win->>Win : "_toNativeItem(item)"
Win-->>Tray : "Set context menu"
Tray-->>Native : "Render native items"
Native-->>App : "Invoke onTap() on click"
```

**Diagram sources**
- [windows_platform_service.dart:78-81](file://lib/core/platform/windows_platform_service.dart#L78-L81)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)

**Section sources**
- [windows_platform_service.dart:78-81](file://lib/core/platform/windows_platform_service.dart#L78-L81)
- [windows_platform_service.dart:169-176](file://lib/core/platform/windows_platform_service.dart#L169-L176)

## Dependency Analysis
- The builder depends on the sealed class hierarchy to produce strongly typed menu items.
- Platform services depend on PlatformMenuItem to render native menus.
- WindowsPlatformService depends on the tray manager library to set context menus and handle mouse events.
- NoopPlatformService provides a minimal implementation for non-Windows environments.

```mermaid
graph LR
Builder["buildTrayMenu()"] --> |produces| PMI["PlatformMenuItem"]
PMI --> PMA["PlatformMenuAction"]
PMI --> PMS["PlatformMenuSeparator"]
PS["PlatformService"] --> |consumes| PMI
Win["WindowsPlatformService"] --> |implements| PS
Nop["NoopPlatformService"] --> |implements| PS
Win --> Tray["TrayManager"]
```

**Diagram sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:21](file://lib/core/platform/platform_service.dart#L21)
- [windows_platform_service.dart:16](file://lib/core/platform/windows_platform_service.dart#L16)
- [noop_platform_service.dart:6](file://lib/core/platform/noop_platform_service.dart#L6)

**Section sources**
- [tray_menu_builder.dart:7-68](file://lib/core/platform/tray_menu_builder.dart#L7-L68)
- [platform_service.dart:21](file://lib/core/platform/platform_service.dart#L21)
- [windows_platform_service.dart:16](file://lib/core/platform/windows_platform_service.dart#L16)
- [noop_platform_service.dart:6](file://lib/core/platform/noop_platform_service.dart#L6)

## Performance Considerations
- The builder is a pure function that returns immutable menu items, enabling easy testing and avoiding side effects.
- Platform conversion is straightforward and linear in the number of items.
- On Windows, tray updates occur synchronously during setContextMenu, so keep the item count reasonable for responsiveness.

## Troubleshooting Guide
- Menu does not appear on non-Windows platforms:
  - Expected behavior. NoopPlatformService intentionally ignores tray updates.
- Clicking menu items does nothing:
  - Ensure the provided callbacks are non-noop and correctly wired to the builder.
- Windows tray errors:
  - The Windows implementation logs taskbar readiness issues and retries. Verify the window is registered with the shell and tray initialization completes.

**Section sources**
- [noop_platform_service.dart:26](file://lib/core/platform/noop_platform_service.dart#L26)
- [windows_platform_service.dart:178-191](file://lib/core/platform/windows_platform_service.dart#L178-L191)

## Conclusion
The PlatformMenuItem sealed class hierarchy provides a robust, extensible foundation for system tray menus. By separating concerns between menu construction, platform abstraction, and native rendering, the system remains maintainable and adaptable across platforms. The sealed class pattern ensures exhaustive handling, while platform services translate the shared model into native experiences.