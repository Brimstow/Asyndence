# Navigation System

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [app_router.dart](file://lib/routing/app_router.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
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
This document describes the navigation system built with GoRouter. It covers route definitions, navigation patterns, deep linking support, page structure for TimerPage and SettingsPage, navigation guards, route parameters, navigation state management, programmatic navigation, and URL-based routing. It also includes examples of navigation patterns, route configuration, integration with the overall application flow, best practices for navigation UX, and performance considerations.

## Project Structure
The navigation system centers around a single router configuration that defines two primary routes: the home timer route and the settings route. Pages are thin presentation widgets that trigger navigation via GoRouter’s imperative API. Platform integrations use the router to open settings from the system tray.

```mermaid
graph TB
subgraph "App Bootstrap"
MAIN["lib/main.dart<br/>MaterialApp.router(appRouter)"]
INIT["lib/core/platform/platform_initializer.dart<br/>PlatformInitializer"]
end
subgraph "Routing"
ROUTER["lib/routing/app_router.dart<br/>GoRouter(routes)"]
end
subgraph "Pages"
TIMER["lib/features/timer/presentation/pages/timer_page.dart<br/>TimerPage"]
SETTINGS["lib/features/settings/presentation/pages/settings_page.dart<br/>SettingsPage"]
end
subgraph "Platform Integration"
PROVIDERS["lib/core/platform/platform_providers.dart<br/>platformSyncProvider"]
end
MAIN --> INIT
INIT --> ROUTER
ROUTER --> TIMER
ROUTER --> SETTINGS
TIMER --> ROUTER
SETTINGS --> ROUTER
PROVIDERS --> ROUTER
```

**Diagram sources**
- [main.dart:34-46](file://lib/main.dart#L34-L46)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [timer_page.dart:90-104](file://lib/features/timer/presentation/pages/timer_page.dart#L90-L104)
- [settings_page.dart:18-33](file://lib/features/settings/presentation/pages/settings_page.dart#L18-L33)
- [platform_providers.dart:25-63](file://lib/core/platform/platform_providers.dart#L25-L63)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)

## Core Components
- Router configuration: Defines initial location and two static routes for the timer and settings pages.
- TimerPage: The main screen with a settings gear icon that navigates to the settings route.
- SettingsPage: A settings screen with a back arrow that navigates back to the timer route.
- Programmatic navigation: Uses GoRouter’s imperative API from widgets and platform integration.
- Platform integration: Tray menu triggers navigation to settings and ensures the window is shown and focused.

**Section sources**
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [timer_page.dart:90-104](file://lib/features/timer/presentation/pages/timer_page.dart#L90-L104)
- [settings_page.dart:18-33](file://lib/features/settings/presentation/pages/settings_page.dart#L18-L33)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

## Architecture Overview
The navigation architecture is minimal and declarative. The router is configured once and passed into MaterialApp.router. Pages are stateless widgets that trigger navigation imperatively. Platform integrations use the router to open settings from the tray.

```mermaid
sequenceDiagram
participant User as "User"
participant Timer as "TimerPage"
participant Router as "GoRouter"
participant Settings as "SettingsPage"
User->>Timer : Tap Settings gear
Timer->>Router : context.go("/settings")
Router-->>Settings : Build SettingsPage
User->>Settings : Tap Back arrow
Settings->>Router : context.go("/")
Router-->>Timer : Build TimerPage
```

**Diagram sources**
- [timer_page.dart:90-104](file://lib/features/timer/presentation/pages/timer_page.dart#L90-L104)
- [settings_page.dart:18-33](file://lib/features/settings/presentation/pages/settings_page.dart#L18-L33)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

## Detailed Component Analysis

### Route Definitions and Router Configuration
- Initial location is the root path.
- Two static routes:
  - Root path renders TimerPage.
  - Settings path renders SettingsPage.
- No nested routes, guards, or parameters are defined at present.

```mermaid
flowchart TD
Start(["App Start"]) --> Init["Set initialLocation '/'"]
Init --> Routes["Define routes:<br/>- '/' → TimerPage<br/>- '/settings' → SettingsPage"]
Routes --> Ready(["Ready"])
```

**Diagram sources**
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

**Section sources**
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

### TimerPage Navigation
- Contains a settings gear icon positioned at the top-right.
- On press, invokes programmatic navigation to the settings route.
- Integrates with keyboard shortcuts and controls that manage timer state.

```mermaid
sequenceDiagram
participant User as "User"
participant Timer as "TimerPage"
participant Router as "GoRouter"
User->>Timer : Press Settings gear
Timer->>Router : context.go("/settings")
Router-->>Timer : Navigate to SettingsPage
```

**Diagram sources**
- [timer_page.dart:90-104](file://lib/features/timer/presentation/pages/timer_page.dart#L90-L104)
- [app_router.dart:10-14](file://lib/routing/app_router.dart#L10-L14)

**Section sources**
- [timer_page.dart:90-104](file://lib/features/timer/presentation/pages/timer_page.dart#L90-L104)

### SettingsPage Navigation
- Includes an AppBar with a back arrow button.
- On press, navigates back to the root route.
- Displays settings UI and reacts to asynchronous settings loading.

```mermaid
sequenceDiagram
participant User as "User"
participant Settings as "SettingsPage"
participant Router as "GoRouter"
User->>Settings : Press Back arrow
Settings->>Router : context.go("/")
Router-->>Settings : Navigate to TimerPage
```

**Diagram sources**
- [settings_page.dart:18-33](file://lib/features/settings/presentation/pages/settings_page.dart#L18-L33)
- [app_router.dart:10-14](file://lib/routing/app_router.dart#L10-L14)

**Section sources**
- [settings_page.dart:18-33](file://lib/features/settings/presentation/pages/settings_page.dart#L18-L33)

### Platform Integration and Tray Navigation
- The platform sync provider listens to timer state and updates the tray menu.
- The tray menu’s settings action triggers navigation to the settings route and brings the window to the foreground.

```mermaid
sequenceDiagram
participant Tray as "System Tray"
participant Providers as "platformSyncProvider"
participant Router as "GoRouter"
Tray->>Providers : Click "Settings"
Providers->>Router : appRouter.go("/settings")
Providers->>Providers : windowManager.show()<br/>windowManager.focus()
```

**Diagram sources**
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

**Section sources**
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

### Navigation Guards and Route Parameters
- No route guards or parameters are currently defined in the router configuration.
- The system relies on imperative navigation for page-to-page transitions.

**Section sources**
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

### Navigation State Management and Programmatic Navigation
- TimerPage and SettingsPage use GoRouter’s imperative API to navigate.
- TimerNotifier and SettingsNotifier manage application state and do not handle navigation directly.
- Platform integration uses the router to open settings from the tray.

**Section sources**
- [timer_page.dart:90-104](file://lib/features/timer/presentation/pages/timer_page.dart#L90-L104)
- [settings_page.dart:18-33](file://lib/features/settings/presentation/pages/settings_page.dart#L18-L33)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)

### URL-Based Routing
- The router supports URL-based navigation via the browser/web shell and desktop platforms.
- The current configuration exposes two paths: root and settings.
- Deep linking is not implemented; future enhancements could add path parameters or query parameters.

**Section sources**
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

## Dependency Analysis
The navigation system exhibits low coupling and clear separation of concerns:
- main.dart configures the app and injects the router.
- app_router.dart encapsulates routing logic.
- Pages depend on the router only for navigation.
- Platform integration depends on the router to open settings.

```mermaid
graph LR
MAIN["lib/main.dart"] --> ROUTER["lib/routing/app_router.dart"]
ROUTER --> TIMER["TimerPage"]
ROUTER --> SETTINGS["SettingsPage"]
PROVIDERS["platform_providers.dart"] --> ROUTER
```

**Diagram sources**
- [main.dart:34-46](file://lib/main.dart#L34-L46)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [platform_providers.dart:25-63](file://lib/core/platform/platform_providers.dart#L25-L63)

**Section sources**
- [main.dart:34-46](file://lib/main.dart#L34-L46)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [platform_providers.dart:25-63](file://lib/core/platform/platform_providers.dart#L25-L63)

## Performance Considerations
- Keep routes simple and static for predictable builds.
- Avoid heavy work in route builders; defer to providers and notifiers.
- Use imperative navigation sparingly; batch navigation calls when possible.
- For platform integrations, ensure window show/focus calls are guarded to prevent unnecessary UI churn.
- Monitor navigation frequency during timer ticks to avoid excessive rebuilds.

## Troubleshooting Guide
- Navigation does not occur:
  - Verify that the router is passed into MaterialApp.router.
  - Confirm that the route paths match the ones used in navigation calls.
- Settings gear or back arrow do not navigate:
  - Ensure context.go is invoked with the correct path.
  - Check that pages are rendered within the router’s navigator scope.
- Tray “Settings” does not open:
  - Confirm platformSyncProvider is active and listening to timer state.
  - Verify appRouter.go is called and window manager commands are executed.

**Section sources**
- [main.dart:34-46](file://lib/main.dart#L34-L46)
- [timer_page.dart:90-104](file://lib/features/timer/presentation/pages/timer_page.dart#L90-L104)
- [settings_page.dart:18-33](file://lib/features/settings/presentation/pages/settings_page.dart#L18-L33)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

## Conclusion
The navigation system uses a minimal GoRouter configuration with two static routes and imperative navigation from pages and platform integrations. The design is straightforward, maintainable, and aligned with the project’s layered architecture. Future enhancements can include route guards, parameters, and deep linking as the application evolves.