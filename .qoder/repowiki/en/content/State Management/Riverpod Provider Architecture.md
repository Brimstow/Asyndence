# Riverpod Provider Architecture

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [main.dart](file://lib/main.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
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
10. [Appendices](#appendices)

## Introduction
This document explains the Riverpod provider architecture used in the application. It covers the @Riverpod annotation pattern, keepAlive providers, separation between business logic and presentation, provider hierarchy, dependency injection via ProviderScope, state lifecycle management, the relationship between notifiers and providers, automatic cleanup, performance strategies, practical usage examples, debugging techniques, and best practices for organizing providers in large applications.

## Project Structure
The application initializes platform services and wraps the app in ProviderScope. Providers are organized by feature (timer and settings), with presentation pages consuming providers and invoking notifier methods exposed to the UI.

```mermaid
graph TB
subgraph "App Initialization"
MAIN["lib/main.dart<br/>ProviderScope + overrides"]
end
subgraph "Core"
PLATFORM_PROV["lib/core/platform/platform_providers.dart<br/>platformSyncProvider"]
end
subgraph "Features"
subgraph "Timer"
TIMER_NOTIFIER["lib/features/timer/application/timer_notifier.dart<br/>TimerNotifier"]
TIMER_PAGE["lib/features/timer/presentation/pages/timer_page.dart<br/>TimerPage"]
end
subgraph "Settings"
SETTINGS_NOTIFIER["lib/features/settings/application/settings_notifier.dart<br/>SettingsNotifier"]
SETTINGS_PAGE["lib/features/settings/presentation/pages/settings_page.dart<br/>SettingsPage"]
end
end
MAIN --> TIMER_PAGE
MAIN --> SETTINGS_PAGE
TIMER_PAGE --> TIMER_NOTIFIER
SETTINGS_PAGE --> SETTINGS_NOTIFIER
PLATFORM_PROV --> TIMER_NOTIFIER
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:25-63](file://lib/core/platform/platform_providers.dart#L25-L63)
- [timer_notifier.dart:20-22](file://lib/features/timer/application/timer_notifier.dart#L20-L22)
- [timer_page.dart:18-25](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L25)
- [settings_notifier.dart:25-26](file://lib/features/settings/application/settings_notifier.dart#L25-L26)
- [settings_page.dart:11-16](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L16)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [pubspec.yaml:13-29](file://pubspec.yaml#L13-L29)

## Core Components
- TimerNotifier: A keepAlive Riverpod Notifier that manages a 1-second ticker and delegates state transitions to a pure reducer. It exposes imperative methods to the UI and cleans up timers automatically.
- SettingsNotifier: An AsyncNotifier that loads UserSettings asynchronously from SharedPreferences and persists updates.
- platformSyncProvider: A reactive bridge that listens to timer state and synchronizes platform integrations (window title, tray tooltip, taskbar progress, dynamic icon).
- TimerPage and SettingsPage: Presentation widgets that watch providers and call notifier methods.

Key characteristics:
- Separation of concerns: Notifiers encapsulate state and lifecycle; pages are presentation-only.
- keepAlive ensures long-lived providers persist across widget rebuilds and route changes.
- AsyncNotifier handles asynchronous initialization and exposes AsyncValue to the UI.

**Section sources**
- [timer_notifier.dart:20-87](file://lib/features/timer/application/timer_notifier.dart#L20-L87)
- [settings_notifier.dart:10-54](file://lib/features/settings/application/settings_notifier.dart#L10-L54)
- [platform_providers.dart:25-63](file://lib/core/platform/platform_providers.dart#L25-L63)
- [timer_page.dart:18-25](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L25)
- [settings_page.dart:11-16](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L16)

## Architecture Overview
The architecture follows a layered pattern:
- Presentation layer: ConsumerWidgets watch providers and call notifier methods.
- Application layer: Riverpod Notifiers manage state and lifecycle.
- Domain/business logic: Pure reducers and repositories are invoked by notifiers.
- Platform layer: A provider reacts to state changes and updates native integrations.

```mermaid
graph TB
UI_TIMER["TimerPage<br/>ConsumerWidget"] --> TIMER_NOTIF["TimerNotifier<br/>keepAlive"]
UI_SETTINGS["SettingsPage<br/>ConsumerWidget"] --> SETTINGS_NOTIF["SettingsNotifier<br/>AsyncNotifier + keepAlive"]
TIMER_NOTIF --> REDUCER["Pure reducer logic<br/>(invoked by notifier)"]
SETTINGS_NOTIF --> REPO["SettingsRepository<br/>(persistence)"]
SYNC["platformSyncProvider<br/>reactive bridge"] --> TIMER_NOTIF
SYNC --> PLATFORM["PlatformService<br/>(native integrations)"]
```

**Diagram sources**
- [timer_page.dart:22-25](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L25)
- [settings_page.dart:15-16](file://lib/features/settings/presentation/pages/settings_page.dart#L15-L16)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)
- [settings_notifier.dart:28-35](file://lib/features/settings/application/settings_notifier.dart#L28-L35)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

## Detailed Component Analysis

### TimerNotifier and TimerPage
- TimerNotifier is annotated with keepAlive and manages a periodic ticker. It delegates state transitions to a reducer and starts/stops the ticker based on status changes.
- TimerPage reads the current state and the notifier’s imperative methods, and wires keyboard shortcuts to actions.

```mermaid
sequenceDiagram
participant UI as "TimerPage"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant Ticker as "Timer.periodic"
UI->>UI : "watch(timerNotifierProvider)"
UI->>Notifier : "read(notifier)"
UI->>Notifier : "start()/pause()/resume()/skip()/reset()"
Notifier->>Reducer : "apply event"
Reducer-->>Notifier : "new TimerState"
Notifier->>Ticker : "start/stop based on status"
Notifier-->>UI : "state update triggers rebuild"
```

**Diagram sources**
- [timer_page.dart:22-25](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L25)
- [timer_notifier.dart:31-87](file://lib/features/timer/application/timer_notifier.dart#L31-L87)

**Section sources**
- [timer_notifier.dart:20-87](file://lib/features/timer/application/timer_notifier.dart#L20-L87)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

### SettingsNotifier and SettingsPage
- SettingsNotifier is an AsyncNotifier that loads UserSettings asynchronously and persists updates via a repository.
- SettingsPage watches the AsyncValue and renders loading/error/data states, allowing users to adjust durations.

```mermaid
sequenceDiagram
participant UI as "SettingsPage"
participant Notifier as "SettingsNotifier"
participant Repo as "SettingsRepository"
participant Prefs as "SharedPreferences"
UI->>UI : "watch(settingsNotifierProvider)"
UI->>Notifier : "read(notifier)"
UI->>Notifier : "updateFocusMinutes()/updateBreakMinutes()"
Notifier->>Repo : "save(settings)"
Repo->>Prefs : "persist"
Prefs-->>Repo : "ack"
Repo-->>Notifier : "success"
Notifier-->>UI : "AsyncValue update triggers rebuild"
```

**Diagram sources**
- [settings_page.dart:15-16](file://lib/features/settings/presentation/pages/settings_page.dart#L15-L16)
- [settings_notifier.dart:28-53](file://lib/features/settings/application/settings_notifier.dart#L28-L53)

**Section sources**
- [settings_notifier.dart:10-54](file://lib/features/settings/application/settings_notifier.dart#L10-L54)
- [settings_page.dart:11-68](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L68)

### platformSyncProvider
- This provider listens to timer state and updates native platform integrations (window title, tray tooltip, taskbar progress, dynamic icon).
- It optimizes by skipping redundant renders and rebuilding the tray menu only on status changes.

```mermaid
flowchart TD
Start(["Listen to timerNotifierProvider"]) --> UpdateTitle["Update window title and tray tooltip"]
UpdateTitle --> Progress["Compute progress ratio"]
Progress --> Taskbar["Update taskbar progress"]
Taskbar --> StatusChange{"Status changed?"}
StatusChange --> |Yes| Tray["Rebuild tray menu"]
StatusChange --> |No| SkipTray["Skip tray rebuild"]
Tray --> DynIcon["Build icon spec"]
SkipTray --> DynIcon
DynIcon --> SameSpec{"Spec changed?"}
SameSpec --> |No| End(["Idle"])
SameSpec --> |Yes| Render["Render PNG and update dynamic icon"]
Render --> End
```

**Diagram sources**
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

**Section sources**
- [platform_providers.dart:25-132](file://lib/core/platform/platform_providers.dart#L25-L132)

### Notifier vs Provider Relationship
- Providers are declared via @Riverpod and expose either a synchronous value, a Future, or a Notifier subclass.
- Notifiers encapsulate mutable state and lifecycle; consumers read the notifier via provider.notifier to call methods.
- keepAlive ensures providers remain alive across navigation and rebuilds.

```mermaid
classDiagram
class TimerNotifier {
+build() TimerState
+start()
+pause()
+resume()
+skip()
+reset()
-_syncTicker(prev, curr)
-_startTicker()
-_stopTicker()
}
class SettingsNotifier {
+build() Future~UserSettings~
+updateFocusMinutes(minutes)
+updateBreakMinutes(minutes)
-_persist(settings)
}
class TimerState
class UserSettings
class SettingsRepository
class PlatformService
TimerNotifier --> TimerState : "manages"
SettingsNotifier --> UserSettings : "loads/persists"
SettingsNotifier --> SettingsRepository : "uses"
TimerNotifier --> PlatformService : "used by sync"
```

**Diagram sources**
- [timer_notifier.dart:20-87](file://lib/features/timer/application/timer_notifier.dart#L20-L87)
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)

**Section sources**
- [timer_notifier.dart:20-87](file://lib/features/timer/application/timer_notifier.dart#L20-L87)
- [settings_notifier.dart:25-54](file://lib/features/settings/application/settings_notifier.dart#L25-L54)

## Dependency Analysis
- Dependency Injection: ProviderScope overrides platformServiceProvider with a concrete implementation during app startup.
- Feature boundaries: Timer and Settings providers are isolated; TimerPage and SettingsPage depend on their respective providers.
- Cross-cutting concern: platformSyncProvider depends on TimerNotifier and PlatformService to synchronize native UI.

```mermaid
graph LR
MAIN["lib/main.dart<br/>ProviderScope.overrides"] --> PLATFORM["platformServiceProvider"]
TIMER_PAGE["TimerPage"] --> TIMER_NOTIF["timerNotifierProvider"]
SETTINGS_PAGE["SettingsPage"] --> SETTINGS_NOTIF["settingsNotifierProvider"]
SYNC["platformSyncProvider"] --> TIMER_NOTIF
SYNC --> PLATFORM
```

**Diagram sources**
- [main.dart:27-29](file://lib/main.dart#L27-L29)
- [timer_page.dart:22-25](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L25)
- [settings_page.dart:15-16](file://lib/features/settings/presentation/pages/settings_page.dart#L15-L16)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-23](file://lib/core/platform/platform_providers.dart#L21-L23)

## Performance Considerations
- keepAlive providers: Prevents recreation across rebuilds and route changes, reducing initialization overhead.
- Conditional updates: platformSyncProvider avoids redundant work by comparing icon specs and rebuilding tray menus only on status changes.
- Taskbar progress: Computed ratios avoid unnecessary redraws and minimize platform calls.
- AsyncNotifier: Efficiently surfaces loading/error/data states without blocking the UI thread.
- Ticker control: Start/stop the 1-second timer only when active to save CPU cycles.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Verify provider initialization order: Ensure platformServiceProvider is overridden before PlatformInitializer reads it.
- Inspect AsyncValue states: In SettingsPage, handle loading, error, and data branches to detect persistence failures.
- Debug timer lifecycle: Confirm that _syncTicker starts and stops appropriately on status transitions.
- Reduce unnecessary rebuilds: Use ref.watch for state and ref.read for methods to avoid extra rebuilds.
- Logging and breakpoints: Add targeted logs around reducer invocations and platform updates to trace state changes.

**Section sources**
- [main.dart:26-31](file://lib/main.dart#L26-L31)
- [settings_page.dart:26-33](file://lib/features/settings/presentation/pages/settings_page.dart#L26-L33)
- [timer_notifier.dart:63-87](file://lib/features/timer/application/timer_notifier.dart#L63-L87)
- [platform_providers.dart:47-62](file://lib/core/platform/platform_providers.dart#L47-L62)

## Conclusion
The application demonstrates a clean Riverpod architecture with clear separation between presentation and business logic. keepAlive providers ensure stability, notifiers encapsulate state and lifecycle, and a reactive bridge synchronizes native platform integrations efficiently. Following the outlined patterns and best practices helps maintain scalability and reliability in larger applications.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Practical Examples
- Timer controls: Call notifier methods from TimerPage to start/pause/resume/skip/reset the timer.
- Settings updates: Use SettingsPage to read the notifier and update focus/break durations.
- Platform sync: Rely on platformSyncProvider to keep native UI in sync with timer state.

**Section sources**
- [timer_page.dart:40-80](file://lib/features/timer/presentation/pages/timer_page.dart#L40-L80)
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

### Best Practices
- Keep providers small and focused per feature.
- Use keepAlive for cross-screen state (e.g., timers, settings).
- Prefer AsyncNotifier for async initialization and persistence.
- Separate pure logic (reducers, repositories) from UI and platform concerns.
- Use ProviderScope overrides for dependency injection and environment-specific implementations.

[No sources needed since this section provides general guidance]