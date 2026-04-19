# Integration Testing

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [app_router.dart](file://lib/routing/app_router.dart)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [timer_title_formatter_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)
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
This document provides comprehensive integration testing guidance for validating end-to-end behavior across timer state management, settings persistence, and platform service coordination. It focuses on how Riverpod providers orchestrate timer state, how platform services synchronize UI and native system indicators, and how settings influence runtime behavior. The goal is to enable reliable testing of cross-component communication, reactive updates, and platform-specific integrations.

## Project Structure
The application is a Flutter project structured around:
- Core platform abstractions and providers for native integrations
- Timer domain, application logic, and presentation widgets
- Settings domain and persistence
- Routing configuration

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart"]
end
subgraph "Platform Layer"
PS["PlatformService (interface)"]
WPS["WindowsPlatformService"]
NOPS["NoopPlatformService"]
PI["PlatformInitializer"]
PP["platform_providers.dart"]
end
subgraph "Timer Layer"
TN["TimerNotifier (Riverpod)"]
TR["timerReducer"]
TS["TimerState"]
TD["TimerDefaults"]
end
subgraph "Routing"
AR["app_router.dart"]
end
MAIN --> PI
PI --> PP
PP --> PS
MAIN --> TN
TN --> TR
TR --> TS
PP --> TN
PP --> TS
MAIN --> AR
PS --> WPS
PS --> NOPS
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

## Core Components
- Timer state machine: immutable state with a pure reducer and a Riverpod notifier that manages the 1-second ticker lifecycle.
- Platform service abstraction: a Riverpod-managed service that synchronizes window title, taskbar progress, tray tooltip/menu, and dynamic icon with timer state.
- Initialization and wiring: main wires platform service selection and exposes it via a Riverpod provider; a consumer widget activates the platform sync bridge.

Key integration touchpoints:
- TimerNotifier dispatches events and toggles the ticker; platform sync listens to state changes and invokes platform service methods.
- WindowsPlatformService implements native integrations; NoopPlatformService provides a safe fallback for non-Windows environments and tests.
- PlatformInitializer ensures the reactive bridge is active after providers are established.

**Section sources**
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

## Architecture Overview
The integration architecture centers on Riverpod’s provider model to coordinate timer state and platform synchronization. The diagram below maps actual source files and their interactions.

```mermaid
sequenceDiagram
participant App as "PulseApp<br/>lib/main.dart"
participant Scope as "ProviderScope<br/>lib/main.dart"
participant Init as "PlatformInitializer<br/>lib/core/platform/platform_initializer.dart"
participant Prov as "platformSyncProvider<br/>lib/core/platform/platform_providers.dart"
participant TN as "TimerNotifier<br/>lib/features/timer/application/timer_notifier.dart"
participant Red as "timerReducer<br/>lib/features/timer/domain/logic/timer_reducer.dart"
participant State as "TimerState<br/>lib/features/timer/domain/entities/timer_state.dart"
participant PS as "PlatformService<br/>lib/core/platform/platform_service.dart"
participant Win as "WindowsPlatformService<br/>lib/core/platform/windows_platform_service.dart"
App->>Scope : "Initialize providers"
Scope->>PS : "Override platformServiceProvider"
Scope->>Init : "Render PlatformInitializer"
Init->>Prov : "Watch platformSyncProvider"
Prov->>TN : "Read timerNotifierProvider"
Prov->>PS : "Call updateWindowTitle/updateTrayTooltip"
Prov->>PS : "Call updateTaskbarProgress"
Prov->>PS : "Call updateTrayMenu"
Prov->>PS : "Call updateDynamicIcon"
TN->>Red : "Dispatch events"
Red-->>TN : "New TimerState"
TN-->>Prov : "State change triggers listener"
Prov->>PS : "Re-sync on every tick/status change"
Win-->>PS : "Windows implementations"
```

**Diagram sources**
- [main.dart:26-31](file://lib/main.dart#L26-L31)
- [platform_initializer.dart:16-19](file://lib/core/platform/platform_initializer.dart#L16-L19)
- [platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [windows_platform_service.dart:47-81](file://lib/core/platform/windows_platform_service.dart#L47-L81)

## Detailed Component Analysis

### Timer State Management Integration
Testing timer state transitions requires validating:
- Event-driven state changes via the reducer
- Ticker lifecycle tied to active states
- Immutable state copies and status transitions

Recommended integration tests:
- End-to-end session flow: idle → focusing → break → completed and reset behavior
- Pause/resume transitions and skip behavior
- Duration override on start/reset
- Reactive UI updates through TimerNotifier

```mermaid
flowchart TD
Start(["TimerNotifier.start()"]) --> CheckStatus{"Status is idle/completed?"}
CheckStatus --> |Yes| Override["Override focus/break from params"]
CheckStatus --> |No| DispatchStart["Dispatch TimerEvent.start"]
Override --> DispatchStart
DispatchStart --> Reduce["timerReducer(state, start)"]
Reduce --> NewState["New TimerState (focusing)"]
NewState --> SyncTicker["Sync ticker: start"]
SyncTicker --> Tick["Periodic tick"]
Tick --> ReduceTick["timerReducer(state, tick)"]
ReduceTick --> Transition{"Remaining <= 1?"}
Transition --> |Yes| BreakOrComplete["Transition to break/completed"]
Transition --> |No| Tick
BreakOrComplete --> SyncTicker
AnyEvent["pause/resume/skip/reset"] --> ReduceAny["timerReducer(state, event)"]
ReduceAny --> NewState2["New TimerState"]
NewState2 --> SyncTicker
```

**Diagram sources**
- [timer_notifier.dart:31-57](file://lib/features/timer/application/timer_notifier.dart#L31-L57)
- [timer_reducer.dart:9-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L95)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)

**Section sources**
- [timer_notifier.dart:31-87](file://lib/features/timer/application/timer_notifier.dart#L31-L87)
- [timer_reducer.dart:9-95](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L95)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)

### Settings Persistence Workflows
Testing settings persistence involves:
- Serializing/deserializing UserSettings
- Defaulting to TimerDefaults when unspecified
- Ensuring persisted values influence timer initialization

Recommended integration tests:
- Save/load settings and verify initial timer state reflects persisted durations
- Validation of min/max bounds and default fallbacks
- Cross-session continuity of settings

**Section sources**
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### Platform Service Coordination
Platform service integration ties timer state to native UI:
- Window title and tray tooltip updates
- Taskbar progress and pause state
- Tray menu rebuild on status changes
- Dynamic icon rendering and caching

```mermaid
sequenceDiagram
participant Prov as "platformSyncProvider<br/>lib/core/platform/platform_providers.dart"
participant TN as "TimerNotifier<br/>lib/features/timer/application/timer_notifier.dart"
participant PS as "PlatformService<br/>lib/core/platform/platform_service.dart"
participant Win as "WindowsPlatformService<br/>lib/core/platform/windows_platform_service.dart"
TN-->>Prov : "State change (every tick/status)"
Prov->>PS : "updateWindowTitle/formatWindowTitle"
Prov->>PS : "updateTrayTooltip/formatWindowTitle"
Prov->>PS : "updateTaskbarProgress(progress, isPaused)"
Prov->>PS : "updateTrayMenu(buildTrayMenu(...))"
Prov->>PS : "renderIconPng/buildIconSpec"
Prov->>PS : "updateDynamicIcon(pngBytes) or clearDynamicIcon()"
Win-->>PS : "Windows implementations"
```

**Diagram sources**
- [platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [platform_service.dart:10-32](file://lib/core/platform/platform_service.dart#L10-L32)
- [windows_platform_service.dart:47-130](file://lib/core/platform/windows_platform_service.dart#L47-L130)

**Section sources**
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### Presentation Widget Integration
Timer controls and display widgets integrate with timer state and navigation:
- Controls show appropriate buttons per status and invoke callbacks
- Display renders formatted time based on remaining/total seconds
- Navigation to settings page via router

```mermaid
sequenceDiagram
participant UI as "TimerControls<br/>test/features/.../timer_controls_test.dart"
participant Router as "app_router.dart"
participant Page as "SettingsPage"
participant PSync as "platformSyncProvider"
UI->>UI : "Render with status"
UI->>UI : "Tap Start/Pause/Resume"
UI->>PSync : "Invoke notifier actions"
UI->>Router : "Navigate to /settings"
Router->>Page : "Build SettingsPage"
```

**Diagram sources**
- [timer_controls_test.dart:14-134](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L14-L134)
- [timer_display_test.dart:14-65](file://test/features/timer/presentation/widgets/timer_display_test.dart#L14-L65)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)

**Section sources**
- [timer_controls_test.dart:14-134](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L14-L134)
- [timer_display_test.dart:14-65](file://test/features/timer/presentation/widgets/timer_display_test.dart#L14-L65)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

### Platform-Specific Integration Tests
Platform-specific tests validate:
- Dynamic icon rendering and caching logic
- Icon render spec generation and equality checks
- Timer title formatter behavior
- Tray menu builder and Windows FFI integration

Recommended tests:
- Verify icon spec equality to skip redundant renders
- Validate tray menu rebuild on status transitions
- Confirm Windows FFI conversions and temporary file handling
- Test title formatting across states

**Section sources**
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [timer_title_formatter_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)

## Dependency Analysis
The following diagram highlights key dependencies among providers, services, and components involved in integration testing.

```mermaid
graph LR
MAIN["lib/main.dart"] --> PSProv["platform_providers.dart"]
MAIN --> PI["platform_initializer.dart"]
PI --> PSProv
PSProv --> PSvc["platform_service.dart"]
PSProv --> TN["timer_notifier.dart"]
TN --> TR["timer_reducer.dart"]
TR --> TS["timer_state.dart"]
PSvc --> WPS["windows_platform_service.dart"]
PSvc --> NOPS["noop_platform_service.dart"]
MAIN --> AR["app_router.dart"]
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

## Performance Considerations
- Minimize redundant platform updates: the platform sync skips dynamic icon updates when the render spec is unchanged and rebuilds tray menus only on status changes.
- Control ticker lifecycle: the notifier starts/stops the 1-second ticker only during active timer states to reduce CPU usage.
- Avoid unnecessary provider recompositions: keep state immutable and use efficient equality checks for icon specs.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common integration issues and remedies:
- Platform service not initialized: ensure PlatformInitializer is placed under ProviderScope and that platformServiceProvider is overridden with a concrete implementation.
- Taskbar progress not updating: verify Windows taskbar readiness and that the notifier transitions into active states to start the ticker.
- Dynamic icon not changing: confirm the icon render spec differs between ticks; otherwise, updates are intentionally skipped.
- Tray menu not reflecting state: ensure status changes occur so the tray menu rebuild condition triggers.

**Section sources**
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:47-62](file://lib/core/platform/platform_providers.dart#L47-L62)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [timer_notifier.dart:63-74](file://lib/features/timer/application/timer_notifier.dart#L63-L74)

## Conclusion
This integration testing guide outlines how to validate timer state transitions, settings persistence, and platform service coordination across components. By leveraging Riverpod providers, pure reducers, and platform abstractions, the system achieves clear separation of concerns and predictable reactive updates. Use the recommended patterns to construct end-to-end scenarios that exercise cross-component communication, reactive state updates, and platform-specific behaviors.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### End-to-End Testing Scenarios

- Timer session lifecycle
  - Start from idle, tick until focus completes, transition to break, tick until completed, then reset.
  - Validate window title, tray tooltip, taskbar progress, and dynamic icon updates at each step.

- Settings persistence validation
  - Save user settings with custom focus/break minutes, restart app, and verify timer initializes with persisted values.

- Platform service integration
  - Verify tray menu rebuilds only on status changes and that dynamic icon updates are skipped when the render spec is unchanged.

- Navigation and system integration
  - Navigate to settings, adjust durations, and confirm the timer respects new values on next session.

[No sources needed since this section provides general guidance]