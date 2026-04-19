# Runtime Errors & Exceptions

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
- [either.dart](file://lib/core/utils/either.dart)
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
This document provides comprehensive troubleshooting guidance for runtime errors and exceptions encountered during application execution. It focuses on:
- Platform service initialization failures
- Timer state management errors
- Settings persistence issues
- UI rendering problems
- Riverpod provider errors
- Timer notification failures
- Platform abstraction layer issues
- Native library loading problems
- Memory leaks, performance degradation, and stability issues

It also covers debugging techniques using Flutter DevTools, logging analysis, and error boundary implementations, with concrete diagnostic procedures mapped to the codebase.

## Project Structure
The application initializes platform services, wires Riverpod providers, and synchronizes UI with native platform APIs. Key runtime concerns arise at startup, in the platform abstraction layer, and in the timer notifier’s ticker lifecycle.

```mermaid
graph TB
A["main.dart<br/>Application bootstrap"] --> B["PlatformInitializer<br/>(reactive activation)"]
A --> C["PlatformService override<br/>(Windows vs Noop)"]
C --> D["WindowsPlatformService<br/>(Windows)"]
C --> E["NoopPlatformService<br/>(non-Windows)"]
B --> F["platformSyncProvider<br/>(Riverpod)"]
F --> G["TimerNotifier<br/>(Ticker + State)"]
G --> H["timerReducer<br/>(Pure state machine)"]
F --> I["Dynamic Icon Sync<br/>(PNG → ICO)"]
F --> J["Taskbar/Tray Sync"]
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

**Section sources**
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [platform_providers.dart:17-63](file://lib/core/platform/platform_providers.dart#L17-L63)

## Core Components
- PlatformService abstraction defines cross-platform contracts for window title, taskbar progress, tray tooltip/menu, dynamic icon updates, and disposal.
- WindowsPlatformService implements platform-specific integrations and guards against transient shell unavailability.
- NoopPlatformService provides safe fallbacks for non-Windows environments.
- PlatformInitializer activates the reactive bridge between timer state and native APIs.
- platformSyncProvider orchestrates synchronization of UI and native state.
- TimerNotifier manages a periodic ticker and delegates state transitions to timerReducer.
- Failure and Either utilities support structured error handling and user-facing messaging.

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:25-132](file://lib/core/platform/platform_providers.dart#L25-L132)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

## Architecture Overview
The runtime error surface spans three layers:
- Initialization and platform wiring
- State management and reactive synchronization
- Native integration and resource management

```mermaid
sequenceDiagram
participant App as "PulseApp"
participant Init as "PlatformInitializer"
participant Prov as "platformSyncProvider"
participant TN as "TimerNotifier"
participant Red as "timerReducer"
participant PS as "PlatformService"
App->>Init : "Mount widget"
Init->>Prov : "Watch provider"
Prov->>PS : "Initialize native APIs"
Prov->>TN : "Subscribe to state changes"
TN->>Red : "Dispatch events"
Red-->>TN : "New TimerState"
TN->>Prov : "Notify state change"
Prov->>PS : "Update window/title/tray/taskbar"
```

**Diagram sources**
- [main.dart:34-46](file://lib/main.dart#L34-L46)
- [platform_initializer.dart:16-19](file://lib/core/platform/platform_initializer.dart#L16-L19)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

## Detailed Component Analysis

### Platform Abstraction Layer
Common issues:
- Initialization failures on Windows due to shell integration readiness
- Taskbar progress exceptions during early window registration
- Dynamic icon update failures due to missing HWND or invalid PNG bytes
- Tray menu and tooltip updates failing silently on unsupported platforms

Diagnostic steps:
- Verify platform selection and initialization order
- Confirm window manager readiness before invoking native APIs
- Inspect logs for platform exceptions during taskbar operations
- Validate dynamic icon pipeline (PNG → ICO, temp file write, OS icon handle)

```mermaid
classDiagram
class PlatformService {
+initialize() void
+updateWindowTitle(title) void
+updateTaskbarProgress(progress,isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) void
+clearDynamicIcon() void
+dispose() void
}
class WindowsPlatformService {
-_trayManager
-_taskbarReady
-_hwnd
-_currentDynamicIcon
-_tempIcoPath
+initialize() void
+updateWindowTitle(title) void
+updateTaskbarProgress(progress,isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) void
+clearDynamicIcon() void
+dispose() void
-_tryTaskbar(action) void
-_ensureHwnd() void
-_ensureTempIcoPath() String
}
class NoopPlatformService {
+initialize() void
+updateWindowTitle(title) void
+updateTaskbarProgress(progress,isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) void
+clearDynamicIcon() void
+dispose() void
}
PlatformService <|.. WindowsPlatformService
PlatformService <|.. NoopPlatformService
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

**Section sources**
- [windows_platform_service.dart:29-44](file://lib/core/platform/windows_platform_service.dart#L29-L44)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)
- [noop_platform_service.dart:8-36](file://lib/core/platform/noop_platform_service.dart#L8-L36)

### Timer State Management
Common issues:
- Ticker lifecycle mismatches causing missed ticks or resource leaks
- Incorrect state transitions leading to inconsistent UI and native updates
- Reset logic not reverting to idle cleanly

Diagnostic steps:
- Confirm ticker start/stop on active/inactive state transitions
- Validate reducer exhaustiveness for all (state, event) pairs
- Ensure completed session counts and remaining seconds update correctly

```mermaid
flowchart TD
Start(["Dispatch Event"]) --> CheckActive["Is state active?<br/>focusing or breakTime"]
CheckActive --> |Yes| StartTicker["Start ticker if absent"]
CheckActive --> |No| StopTicker["Cancel ticker if present"]
StartTicker --> Reduce["Apply timerReducer"]
StopTicker --> Reduce
Reduce --> UpdateUI["platformSyncProvider updates native state"]
UpdateUI --> End(["Render"])
```

**Diagram sources**
- [timer_notifier.dart:63-74](file://lib/features/timer/application/timer_notifier.dart#L63-L74)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [platform_providers.dart:47-62](file://lib/core/platform/platform_providers.dart#L47-L62)

**Section sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:12-33](file://lib/features/timer/domain/entities/timer_state.dart#L12-L33)

### Settings Persistence Failures
Common issues:
- Storage failures when writing or reading preferences
- Validation failures for invalid inputs

Diagnostic steps:
- Inspect user-facing messages for storage and validation failures
- Verify preference keys and types align with underlying storage
- Log serialization/deserialization errors

```mermaid
classDiagram
class Failure {
<<sealed>>
+userMessage String
}
class StorageFailure {
+detail String?
+userMessage String
+toString() String
}
class ValidationFailure {
+field String
+reason String
+userMessage String
+toString() String
}
Failure <|-- StorageFailure
Failure <|-- ValidationFailure
```

**Diagram sources**
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)

**Section sources**
- [failure.dart:11-37](file://lib/core/domain/failures/failure.dart#L11-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

### UI Rendering Problems
Common issues:
- Dynamic icon rendering not updating due to unchanged specs
- Tray menu not rebuilding when status changes
- Taskbar progress not reflecting paused state

Diagnostic steps:
- Confirm spec equality checks prevent unnecessary renders
- Verify status change detection triggers menu rebuild
- Ensure progress mode and value updates align with paused state

**Section sources**
- [platform_providers.dart:109-131](file://lib/core/platform/platform_providers.dart#L109-L131)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)

## Dependency Analysis
Key dependencies and potential error sources:
- main.dart depends on platform service selection and window manager initialization
- PlatformInitializer depends on platformSyncProvider
- platformSyncProvider depends on TimerNotifier and platform service
- TimerNotifier depends on timerReducer and Timer ticker

```mermaid
graph LR
M["main.dart"] --> P["PlatformService impl"]
M --> PI["PlatformInitializer"]
PI --> PP["platformSyncProvider"]
PP --> TN["TimerNotifier"]
TN --> TR["timerReducer"]
PP --> PS["PlatformService"]
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_providers.dart:30-63](file://lib/core/platform/platform_providers.dart#L30-L63)

## Performance Considerations
- Ticker management: Ensure ticker starts only in active states and stops otherwise to avoid unnecessary work.
- Icon rendering: Skip redundant renders by comparing IconRenderSpec to avoid repeated PNG-to-ICO conversions.
- Taskbar updates: Use progress mode and value updates conditionally to minimize native calls.
- Logging: Prefer targeted logs for transient failures (e.g., taskbar readiness) to reduce overhead.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide

### Platform Service Initialization Failures (Windows)
Symptoms:
- Taskbar progress mode fails with platform exceptions during early startup
- Dynamic icon updates appear ineffective

Root causes:
- Shell integration not ready when initializing taskbar APIs
- Missing window handle (HWND) for dynamic icon operations

Diagnostics:
- Check initialization path and readiness probes for taskbar APIs
- Verify window handle resolution before dynamic icon operations
- Review logs for platform exceptions during taskbar operations

Solutions:
- Retry taskbar operations after ensuring window registration
- Guard dynamic icon updates when HWND is unavailable
- Ensure tray icon and tooltip are set during initialization

**Section sources**
- [windows_platform_service.dart:29-44](file://lib/core/platform/windows_platform_service.dart#L29-L44)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)
- [windows_platform_service.dart:194-198](file://lib/core/platform/windows_platform_service.dart#L194-L198)

### Timer State Management Errors
Symptoms:
- Timer not advancing or skipping ticks
- UI inconsistent with native updates

Root causes:
- Incorrect ticker lifecycle management
- Missing state transitions in reducer

Diagnostics:
- Confirm ticker start/stop on state transitions
- Validate reducer logic for all states and events
- Check completed session counts and remaining seconds

Solutions:
- Ensure ticker cancellation and restart on state changes
- Add missing cases to reducer and unit-test all transitions
- Reset cleanly to idle when necessary

**Section sources**
- [timer_notifier.dart:63-74](file://lib/features/timer/application/timer_notifier.dart#L63-L74)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:12-33](file://lib/features/timer/domain/entities/timer_state.dart#L12-L33)

### Settings Persistence Issues
Symptoms:
- Settings not saved or restored
- Validation errors reported to users

Root causes:
- Storage backend failures
- Invalid input values

Diagnostics:
- Map StorageFailure and ValidationFailure to user-friendly messages
- Verify preference keys and types
- Log serialization/deserialization errors

Solutions:
- Retry writes with exponential backoff
- Normalize inputs and provide clear validation messages
- Fall back to defaults on persistent failures

**Section sources**
- [failure.dart:11-37](file://lib/core/domain/failures/failure.dart#L11-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

### UI Rendering Problems
Symptoms:
- Dynamic icon not updating
- Tray menu not reflecting status changes
- Taskbar progress not paused

Root causes:
- Spec equality preventing renders
- Status change detection not triggering menu rebuild
- Progress mode not aligned with paused state

Diagnostics:
- Compare IconRenderSpec before rendering
- Verify status change detection
- Confirm progress mode and value updates

Solutions:
- Allow spec changes when rendering is necessary
- Trigger menu rebuild only on status changes
- Align progress mode with paused state

**Section sources**
- [platform_providers.dart:109-131](file://lib/core/platform/platform_providers.dart#L109-L131)
- [platform_providers.dart:89-107](file://lib/core/platform/platform_providers.dart#L89-L107)
- [platform_providers.dart:65-87](file://lib/core/platform/platform_providers.dart#L65-L87)

### Riverpod Provider Errors
Symptoms:
- Provider not updating native state
- Missing reactive bridge activation

Root causes:
- Provider not watched during mount
- Platform service not overridden

Diagnostics:
- Ensure PlatformInitializer watches platformSyncProvider
- Verify platformServiceProvider override in main
- Confirm provider subscriptions and rebuilds

Solutions:
- Place PlatformInitializer above MaterialApp.router
- Override platformServiceProvider with initialized instance
- Add logging around provider reads and updates

**Section sources**
- [platform_initializer.dart:16-19](file://lib/core/platform/platform_initializer.dart#L16-L19)
- [platform_providers.dart:21-23](file://lib/core/platform/platform_providers.dart#L21-L23)
- [main.dart:26-31](file://lib/main.dart#L26-L31)

### Timer Notification Failures
Symptoms:
- No audible or visual notifications at state transitions

Root causes:
- Missing notification logic in reducer or notifier
- Notifications not triggered by state changes

Diagnostics:
- Trace state transitions and confirm notification points
- Verify notification scheduling outside platform sync

Solutions:
- Integrate notification logic in reducer or notifier
- Schedule notifications on state changes (e.g., completion)
- Test notifications across platform differences

**Section sources**
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)

### Platform Abstraction Layer Issues
Symptoms:
- Noop implementations mask real problems
- Mixed platform behavior

Root causes:
- Incorrect platform selection
- Missing platform-specific features

Diagnostics:
- Confirm platform detection and service selection
- Validate Noop fallbacks do not hide errors
- Test platform-specific features per OS

Solutions:
- Enforce explicit platform checks
- Provide platform-specific feature flags
- Add capability probing for optional features

**Section sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### Native Library Loading Problems
Symptoms:
- Dynamic icon operations fail silently
- Tray or taskbar operations throw platform exceptions

Root causes:
- Missing or incompatible native libraries
- Incorrect resource paths or permissions

Diagnostics:
- Verify native library availability and versions
- Check temp file creation and deletion paths
- Inspect OS icon handle management

Solutions:
- Bundle required native resources with app
- Validate file paths and permissions
- Implement graceful fallbacks for missing features

**Section sources**
- [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)
- [windows_platform_service.dart:202-208](file://lib/core/platform/windows_platform_service.dart#L202-L208)

### Debugging Techniques
- Flutter DevTools
  - Use the debugger to inspect provider state and widget tree
  - Monitor timeline for jank and long frames
  - Inspect memory usage and isolate the source of leaks
- Logging
  - Enable logs for platform service operations and exceptions
  - Filter logs by category (e.g., PlatformService) for focused diagnostics
- Error Boundaries
  - Wrap critical UI sections with error boundaries to capture exceptions
  - Display user-friendly messages and log stack traces for support

**Section sources**
- [windows_platform_service.dart:103-105](file://lib/core/platform/windows_platform_service.dart#L103-L105)
- [windows_platform_service.dart:185-189](file://lib/core/platform/windows_platform_service.dart#L185-L189)

### Memory Leaks and Stability
- Ticker leaks
  - Ensure ticker cancellation on state transitions and widget disposal
- Resource leaks
  - Dispose platform services and delete temporary files
- Stability
  - Guard native operations with try/catch and readiness checks
  - Avoid blocking the UI thread with heavy computations

**Section sources**
- [timer_notifier.dart:83-86](file://lib/features/timer/application/timer_notifier.dart#L83-L86)
- [windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)

## Conclusion
This guide consolidates actionable diagnostics and solutions for runtime errors across platform initialization, timer state management, settings persistence, UI rendering, Riverpod providers, and native integrations. By following the outlined procedures, using Flutter DevTools effectively, and applying structured error handling, most issues can be identified and resolved quickly while maintaining application stability and performance.