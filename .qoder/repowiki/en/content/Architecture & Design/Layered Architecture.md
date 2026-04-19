# Layered Architecture

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_router.dart](file://lib/routing/app_router.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_theme.dart](file://lib/core/theme/app_theme.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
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
This document explains the layered architecture used in Ultradian Timer. The system is organized into three distinct layers:
- Presentation layer: UI widgets and pages that render state and capture user interactions.
- Domain layer: Business logic, state entities, and value objects that encapsulate core rules and guarantees.
- Infrastructure layer: Platform services and integrations that bridge the app to native OS capabilities.

The architecture enforces clear responsibility boundaries and communication via well-defined interfaces. This improves maintainability, testability, and scalability by isolating concerns and enabling independent evolution of each layer.

## Project Structure
The application entry point configures platform services and routing, while feature pages live under features. Platform synchronization is orchestrated by Riverpod providers and exposed through a thin initializer wrapper.

```mermaid
graph TB
subgraph "Presentation Layer"
TimerPage["TimerPage<br/>(features/timer/presentation/pages)"]
SettingsPage["SettingsPage<br/>(features/settings/presentation/pages)"]
Router["GoRouter<br/>(routing/app_router.dart)"]
end
subgraph "Domain Layer"
TimerState["TimerState<br/>(features/timer/domain/entities)"]
TimerStatus["TimerStatus<br/>(features/timer/domain/enums)"]
DurationVO["DurationMinutes<br/>(core/domain/value_objects)"]
Defaults["TimerDefaults<br/>(core/constants)"]
end
subgraph "Infrastructure Layer"
PlatformService["PlatformService<br/>(core/platform)"]
WindowsService["WindowsPlatformService<br/>(core/platform)"]
Providers["platformSyncProvider<br/>(core/platform)"]
Init["PlatformInitializer<br/>(core/platform)"]
end
TimerPage --> Router
SettingsPage --> Router
Router --> TimerPage
Router --> SettingsPage
TimerPage --> TimerState
TimerState --> TimerStatus
TimerPage --> DurationVO
TimerState --> Defaults
Providers --> PlatformService
PlatformService --> WindowsService
Init --> Providers
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)

**Section sources**
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)

## Core Components
- Presentation layer
  - Pages: TimerPage and SettingsPage are routed and rendered by GoRouter.
  - Theme and typography: AppTheme and AppColors define visual design tokens.
- Domain layer
  - Entities: TimerState models the core state machine and timing data.
  - Enums: TimerStatus enumerates valid states.
  - Value objects: DurationMinutes enforces validated numeric durations with Either-based creation.
  - Constants: TimerDefaults centralizes default values.
- Infrastructure layer
  - PlatformService defines the abstraction for native OS integrations.
  - WindowsPlatformService implements the abstraction for Windows.
  - platformSyncProvider bridges domain state to platform updates reactively.
  - PlatformInitializer wires the reactive bridge into the widget tree.

Benefits:
- Separation of concerns: UI, business rules, and platform integrations are isolated.
- Testability: Domain logic and presentation can be unit-tested independently; platform behavior is replaceable via interfaces.
- Scalability: New platforms can be added by implementing PlatformService; UI and domain remain unchanged.

**Section sources**
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [app_theme.dart](file://lib/core/theme/app_theme.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

## Architecture Overview
The layered architecture ensures clean data flow:
- Presentation depends on domain entities and enums to render state and trigger actions.
- Domain encapsulates business rules and guarantees (e.g., validated durations).
- Infrastructure consumes domain state and invokes platform APIs to reflect state in the OS.

```mermaid
graph TB
subgraph "Presentation"
UI["Widgets/Pages"]
Router["Routing"]
end
subgraph "Domain"
State["Entities (TimerState)"]
Rules["Business Rules & Guarantees"]
VO["Value Objects (DurationMinutes)"]
end
subgraph "Infrastructure"
PS["PlatformService (interface)"]
WS["WindowsPlatformService (impl)"]
Sync["platformSyncProvider"]
end
UI --> State
UI --> Router
State --> Rules
Rules --> VO
State --> Sync
Sync --> PS
PS --> WS
```

**Diagram sources**
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)

## Detailed Component Analysis

### Presentation Layer
- Pages: TimerPage and SettingsPage are mapped by GoRouter. They depend on domain entities and enums to render state and on navigation to move between views.
- Routing: appRouter defines initial location and route builders for each page.
- Theme: AppTheme, AppColors, and AppTypography provide consistent visual design.

Responsibilities:
- Render UI from domain state.
- Translate user interactions into actions that mutate domain state.
- Navigate between views.

**Section sources**
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [app_theme.dart](file://lib/core/theme/app_theme.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)

### Domain Layer
- TimerState: Central entity representing the timer’s current state, including remaining seconds, focus/break durations, and status.
- TimerStatus: Enumerates valid states (idle, focusing, paused, breakTime, breakPaused, completed).
- DurationMinutes: Value object enforcing min/max bounds and returning Either<Failure, DurationMinutes> on creation, preventing invalid durations from propagating.
- TimerDefaults: Provides default values for durations and other constants.

Responsibilities:
- Enforce business invariants.
- Provide immutable state entities.
- Encapsulate validation and derived computations.

```mermaid
classDiagram
class DurationMinutes {
+int value
+static minValue
+static maxValue
+create(minutes) Either
+inSeconds() int
}
class TimerState {
+remainingSeconds
+focusDurationSeconds
+breakDurationSeconds
+status
}
class TimerStatus {
<<enum>>
}
DurationMinutes ..> TimerState : "used by"
TimerStatus --> TimerState : "status field"
```

**Diagram sources**
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)

**Section sources**
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)

### Infrastructure Layer
- PlatformService: Abstract interface defining OS integration operations (window title, taskbar progress, tray tooltip/menu, dynamic icon).
- WindowsPlatformService: Concrete implementation for Windows using window_manager, WindowsTaskbar, and tray_manager.
- platformSyncProvider: Reactive provider that reads TimerState and calls PlatformService methods to synchronize the OS UI.
- PlatformInitializer: ConsumerWidget that subscribes to platformSyncProvider to activate the reactive bridge.

```mermaid
classDiagram
class PlatformService {
<<interface>>
+initialize() void
+updateWindowTitle(title) void
+updateTaskbarProgress(progress, isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) void
+clearDynamicIcon() void
+dispose() void
}
class WindowsPlatformService {
+initialize() void
+updateWindowTitle(title) void
+updateTaskbarProgress(progress, isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) void
+clearDynamicIcon() void
+dispose() void
}
class PlatformInitializer {
+build(context, ref) Widget
}
PlatformService <|.. WindowsPlatformService : "implements"
PlatformInitializer --> PlatformService : "consumes"
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

```mermaid
sequenceDiagram
participant UI as "Timer UI"
participant State as "TimerState"
participant Sync as "platformSyncProvider"
participant PS as "PlatformService"
participant Impl as "WindowsPlatformService"
UI->>State : "User triggers action"
State-->>Sync : "State change detected"
Sync->>PS : "updateWindowTitle/format"
Sync->>PS : "updateTaskbarProgress"
Sync->>PS : "updateTrayMenu/buildTrayMenu"
Sync->>PS : "renderIconPng/buildIconSpec"
PS->>Impl : "updateDynamicIcon(calls)"
Impl-->>PS : "success"
PS-->>Sync : "completed"
Sync-->>UI : "OS UI reflects state"
```

**Diagram sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

### Data Flow Between Layers
- Presentation reads domain state and dispatches actions.
- Domain encapsulates business rules and produces state transitions.
- Infrastructure consumes domain state and updates native OS surfaces.

```mermaid
flowchart TD
Start(["User Interaction"]) --> Present["Presentation Layer"]
Present --> Domain["Domain Layer"]
Domain --> Infra["Infrastructure Layer"]
Infra --> OS["OS Surfaces<br/>Window Title/Taskbar/Tray/Dynamic Icon"]
OS --> Present
```

[No sources needed since this diagram shows conceptual workflow, not actual code structure]

## Dependency Analysis
Key dependencies:
- main.dart initializes platform services and injects them into the Riverpod provider scope.
- app_router maps routes to presentation pages.
- platformSyncProvider depends on platformServiceProvider and TimerState.
- WindowsPlatformService depends on platform_service abstractions and native packages.

```mermaid
graph LR
Main["main.dart"] --> Providers["platform_providers.dart"]
Providers --> PSvc["platform_service.dart"]
PSvc --> WinSvc["windows_platform_service.dart"]
Main --> Router["app_router.dart"]
Router --> TimerPage["timer_page.dart"]
Router --> SettingsPage["settings_page.dart"]
TimerPage --> State["timer_state.dart"]
State --> Status["timer_status.dart"]
State --> VO["duration_minutes.dart"]
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

## Performance Considerations
- Reactive synchronization: platformSyncProvider listens to TimerState and updates OS surfaces efficiently, skipping redundant icon renders and rebuilding menus only on status changes.
- Early exits: WindowsPlatformService guards taskbar readiness and defers operations until Shell integration is available.
- Resource cleanup: WindowsPlatformService disposes dynamic icons and temporary files during shutdown.

Recommendations:
- Keep domain entities immutable to simplify reactive updates.
- Minimize UI rebuilds by structuring state selectors and providers to avoid unnecessary propagation.
- Cache derived values (e.g., icon specs) to reduce repeated computation.

**Section sources**
- [platform_providers.dart:47-62](file://lib/core/platform/platform_providers.dart#L47-L62)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)

## Troubleshooting Guide
Common issues and mitigations:
- Taskbar progress not updating: Verify platformSyncProvider is subscribed via PlatformInitializer and that WindowsTaskbar readiness is achieved.
- Dynamic icon errors: Check that PNG-to-ICO conversion succeeds and that the window HWND is resolved; ensure temporary file paths are writable.
- Tray menu not appearing: Confirm platformSyncProvider rebuilds the menu on status changes and that menu items are mapped to native types.

Operational checks:
- Initialization order: Ensure PlatformService.initialize is called before attempting to update OS surfaces.
- Logging: WindowsPlatformService logs exceptions when taskbar operations fail; review logs for transient failures.

**Section sources**
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:47-62](file://lib/core/platform/platform_providers.dart#L47-L62)
- [windows_platform_service.dart:30-44](file://lib/core/platform/windows_platform_service.dart#L30-L44)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)

## Conclusion
Ultradian Timer’s layered architecture cleanly separates presentation, domain, and infrastructure concerns. By defining strong interfaces (PlatformService), encapsulating business rules (TimerState, DurationMinutes), and orchestrating OS updates reactively (platformSyncProvider), the system achieves improved maintainability, testability, and scalability. This structure allows independent evolution of UI, business logic, and platform integrations while preserving robust behavior across platforms.