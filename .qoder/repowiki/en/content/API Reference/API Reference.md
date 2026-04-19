# API Reference

<cite>
**Referenced Files in This Document**
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_notifier.g.dart](file://lib/features/timer/application/timer_notifier.g.dart)
- [timer_state.freezed.dart](file://lib/features/timer/domain/entities/timer_state.freezed.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [user_settings.g.dart](file://lib/features/settings/domain/entities/user_settings.g.dart)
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
This API reference documents the public interfaces and components used by the application’s platform abstraction, timer state management, and settings persistence. It covers:
- PlatformService interface and its implementations
- TimerNotifier public methods and state properties
- SettingsNotifier API endpoints and repository contract
- WindowsPlatformService native bindings and FFI helpers
- Riverpod provider APIs and state management contracts

The goal is to provide precise method signatures, parameter descriptions, return values, and usage examples for all public classes, methods, enums, and configuration options.

## Project Structure
The relevant modules are organized by feature and platform abstraction:
- Core platform abstractions under lib/core/platform
- Timer domain and UI under lib/features/timer
- Settings domain and UI under lib/features/settings
- Riverpod providers under lib/core/platform and feature folders

```mermaid
graph TB
subgraph "Core Platform"
PS["PlatformService<br/>interface"]
WPS["WindowsPlatformService"]
NPS["NoopPlatformService"]
FFI["WindowsIconFFI<br/>native bindings"]
PP["platform_providers.dart<br/>Riverpod providers"]
PI["PlatformInitializer<br/>widget"]
end
subgraph "Timer Feature"
TN["TimerNotifier<br/>Riverpod Notifier"]
TS["TimerState<br/>freezed model"]
TStatus["TimerStatus<br/>enum"]
TEvent["TimerEvent<br/>enum"]
end
subgraph "Settings Feature"
SN["SettingsNotifier<br/>AsyncNotifier"]
SR["SettingsRepository<br/>interface"]
US["UserSettings<br/>JSON serializable"]
end
PS --> WPS
PS --> NPS
WPS --> FFI
PP --> PS
PI --> PP
PP --> TN
TN --> TS
TN --> TStatus
TN --> TEvent
SN --> SR
SN --> US
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [windows_icon_ffi.dart:83-168](file://lib/core/platform/windows_icon_ffi.dart#L83-L168)
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [platform_initializer.dart:10-21](file://lib/core/platform/platform_initializer.dart#L10-L21)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [timer_state.freezed.dart:212-245](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L212-L245)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [user_settings.g.dart:9-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L23)

**Section sources**
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [settings_notifier.dart:1-55](file://lib/features/settings/application/settings_notifier.dart#L1-L55)

## Core Components
This section documents the primary public APIs and their contracts.

- PlatformService interface
  - Purpose: Abstracts platform-specific operations for window title, taskbar progress, tray tooltip/menu, and dynamic application icon.
  - Methods:
    - initialize(): Future<void>
    - updateWindowTitle(title: String): void
    - updateTaskbarProgress(progress: double, isPaused: bool): void
    - clearTaskbarProgress(): void
    - updateTrayTooltip(tooltip: String): void
    - updateTrayMenu(items: List<PlatformMenuItem>): void
    - updateDynamicIcon(pngBytes: Uint8List): Future<void>
    - clearDynamicIcon(): Future<void>
    - dispose(): Future<void>
  - Enums/Classes:
    - PlatformMenuItem sealed class
      - PlatformMenuAction(label: String, onTap: VoidCallback)
      - PlatformMenuSeparator()

- WindowsPlatformService
  - Implements PlatformService with Windows-specific integrations.
  - Key behaviors:
    - Initializes tray icon and tooltip, listens to tray events.
    - Probes taskbar readiness and retries on failure.
    - Converts PNG to ICO and sets dynamic icon via native bindings.
    - Cleans up dynamic icon and temporary files on dispose.

- NoopPlatformService
  - No-op implementation for non-Windows platforms and tests.

- TimerNotifier (Riverpod Notifier)
  - Manages a 1-second ticker and delegates state transitions to timerReducer.
  - Public methods:
    - start(focusMinutes?: int, breakMinutes?: int): void
    - pause(): void
    - resume(): void
    - skip(): void
    - reset(): void
  - Internal state: TimerState (initially loaded from defaults).

- SettingsNotifier (Riverpod AsyncNotifier)
  - Loads UserSettings asynchronously from SharedPreferences-backed repository.
  - Public methods:
    - updateFocusMinutes(minutes: int): Future<void>
    - updateBreakMinutes(minutes: int): Future<void>

- SettingsRepository (interface)
  - load(): Future<Either<Failure, UserSettings>>
  - save(settings: UserSettings): Future<Either<Failure, void>>

- Riverpod Providers
  - platformServiceProvider: Provider<PlatformService>
  - platformSyncProvider: Provider<void>
  - timerNotifierProvider: NotifierProvider<TimerNotifier, TimerState>
  - sharedPreferencesProvider: Future<SharedPreferences>
  - settingsRepositoryProvider: SettingsRepository

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)

## Architecture Overview
The platform abstraction is injected via a Riverpod Provider and synchronized reactively to the TimerNotifier state. The Windows implementation uses native Win32 APIs via FFI to manage the dynamic icon and taskbar progress.

```mermaid
sequenceDiagram
participant UI as "UI Layer"
participant Timer as "TimerNotifier"
participant Sync as "platformSyncProvider"
participant PS as "PlatformService"
participant Win as "WindowsPlatformService"
participant FFI as "WindowsIconFFI"
UI->>Timer : "start()/pause()/resume()/skip()/reset()"
Timer->>Timer : "_dispatch(event)"
Timer-->>Sync : "state change"
Sync->>PS : "updateWindowTitle/formatWindowTitle(state)"
Sync->>PS : "updateTrayTooltip/formatWindowTitle(state)"
Sync->>PS : "updateTaskbarProgress(progress,isPaused)"
alt "dynamic icon needed"
Sync->>PS : "updateDynamicIcon(pngBytes)"
PS->>Win : "forward call"
Win->>FFI : "wrapPngInIco()/setIconFromFile()"
FFI-->>Win : "HICON handle"
Win-->>PS : "success/failure"
end
```

**Diagram sources**
- [platform_providers.dart:30-132](file://lib/core/platform/platform_providers.dart#L30-L132)
- [windows_platform_service.dart:29-152](file://lib/core/platform/windows_platform_service.dart#L29-L152)
- [windows_icon_ffi.dart:83-168](file://lib/core/platform/windows_icon_ffi.dart#L83-L168)
- [timer_notifier.dart:53-87](file://lib/features/timer/application/timer_notifier.dart#L53-L87)

## Detailed Component Analysis

### PlatformService Interface
- Purpose: Define cross-platform contract for window/taskbar/tray operations.
- Methods:
  - initialize(): Initialize platform integrations.
  - updateWindowTitle(title: String): Set native window title.
  - updateTaskbarProgress(progress: double, isPaused: bool): Update taskbar progress percentage and mode.
  - clearTaskbarProgress(): Stop progress indication.
  - updateTrayTooltip(tooltip: String): Update tray tooltip.
  - updateTrayMenu(items: List<PlatformMenuItem>): Build and set tray menu.
  - updateDynamicIcon(pngBytes: Uint8List): Set dynamic icon from PNG bytes.
  - clearDynamicIcon(): Restore static icon.
  - dispose(): Release resources.

- PlatformMenuItem variants:
  - PlatformMenuAction(label: String, onTap: VoidCallback)
  - PlatformMenuSeparator()

Usage example (conceptual):
- Inject PlatformService via platformServiceProvider.
- Call initialize() during app startup.
- On timer state changes, call updateWindowTitle/updateTaskbarProgress/updateTrayTooltip/updateTrayMenu/updateDynamicIcon accordingly.

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

### WindowsPlatformService Implementation
- Responsibilities:
  - Initialize tray icon and tooltip, register tray listener.
  - Probe taskbar readiness and retry failed calls.
  - Convert PNG to ICO and set dynamic icon via native bindings.
  - Clean up dynamic icon and temporary files on dispose.
- Key methods:
  - initialize(): Future<void>
  - updateWindowTitle(title: String): void
  - updateTaskbarProgress(progress: double, isPaused: bool): void
  - clearTaskbarProgress(): void
  - updateTrayTooltip(tooltip: String): void
  - updateTrayMenu(items: List<PlatformMenuItem>): void
  - updateDynamicIcon(pngBytes: Uint8List): Future<void>
  - clearDynamicIcon(): Future<void>
  - dispose(): Future<void>
- Private helpers:
  - _tryTaskbar(action): Retry taskbar calls and track readiness.
  - _ensureHwnd(): Resolve and cache Flutter window HWND.
  - _ensureTempIcoPath(): Provide stable temp ICO path.
  - _toNativeItem(item): Convert PlatformMenuItem to native tray item.

```mermaid
classDiagram
class PlatformService {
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
-_taskbarReady
-_hwnd
-_currentDynamicIcon
-_tempIcoPath
+initialize() Future~void~
+updateWindowTitle(title) void
+updateTaskbarProgress(progress,isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(tooltip) void
+updateTrayMenu(items) void
+updateDynamicIcon(pngBytes) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
-_tryTaskbar(action) void
-_ensureHwnd() void
-_ensureTempIcoPath() Future~String~
-_toNativeItem(item) MenuItem
}
PlatformService <|.. WindowsPlatformService
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

**Section sources**
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

### WindowsIconFFI Native Bindings
- Purpose: Provide low-level Win32 interop for dynamic icon management.
- Functions:
  - findFlutterWindow(): int — locate Flutter HWND by class name.
  - setIconFromFile(hwnd: int, icoFilePath: String): int — load ICO from file and set both big/small icons.
  - destroyIcon(hIcon: int): void — release GDI icon handle.
  - wrapPngInIco(pngBytes: Uint8List, width: int = 32, height: int = 32): Uint8List — build ICO container around PNG.
- Constants:
  - WM_SETICON, ICON_BIG, ICON_SMALL, IMAGE_ICON, LR_LOADFROMFILE, LR_DEFAULTSIZE.

```mermaid
flowchart TD
Start(["updateDynamicIcon Entry"]) --> EnsureHwnd["_ensureHwnd()"]
EnsureHwnd --> HwndOk{"hwnd != 0?"}
HwndOk --> |No| Exit["Return (no-op)"]
HwndOk --> |Yes| Wrap["wrapPngInIco(pngBytes)"]
Wrap --> TempPath["_ensureTempIcoPath()"]
TempPath --> WriteFile["Write ICO to temp path"]
WriteFile --> LoadIcon["setIconFromFile(hwnd, tempPath)"]
LoadIcon --> NewIcon{"newIcon != 0?"}
NewIcon --> |No| Exit
NewIcon --> |Yes| CleanupPrev["destroyIcon(previous) if exists"]
CleanupPrev --> TrackNew["Track new HICON"]
TrackNew --> Exit
```

**Diagram sources**
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:83-168](file://lib/core/platform/windows_icon_ffi.dart#L83-L168)

**Section sources**
- [windows_icon_ffi.dart:83-168](file://lib/core/platform/windows_icon_ffi.dart#L83-L168)

### NoopPlatformService
- Purpose: Safe fallback for non-Windows platforms and tests.
- Behavior: No-op implementations for all PlatformService methods.

**Section sources**
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

### TimerNotifier (Riverpod Notifier)
- Responsibilities:
  - Manage a 1-second ticker and dispatch TimerEvent.tick.
  - Delegate state transitions to timerReducer.
  - Expose public actions: start, pause, resume, skip, reset.
- Public methods:
  - start(focusMinutes?: int, breakMinutes?: int): void
  - pause(): void
  - resume(): void
  - skip(): void
  - reset(): void
- Internal state: TimerState (initially from defaults).
- Lifecycle:
  - build(): TimerState
  - _syncTicker(prevStatus, currentStatus): start/stop ticker based on active states.

```mermaid
sequenceDiagram
participant UI as "UI"
participant TN as "TimerNotifier"
participant TR as "timerReducer"
participant Ticker as "Timer.periodic"
UI->>TN : "start()/pause()/resume()/skip()/reset()"
TN->>TR : "apply TimerEvent"
TR-->>TN : "new TimerState"
TN->>TN : "_syncTicker(prev,current)"
alt "ticker started"
TN->>Ticker : "Timer.periodic(1s)"
Ticker-->>TN : "tick -> TimerEvent.tick"
TN->>TR : "apply TimerEvent.tick"
TR-->>TN : "updated TimerState"
end
```

**Diagram sources**
- [timer_notifier.dart:53-87](file://lib/features/timer/application/timer_notifier.dart#L53-L87)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)

**Section sources**
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)

### Timer State Model and Enums
- TimerState (sealed class via freezed):
  - Fields: status, remainingSeconds, focusDurationSeconds, breakDurationSeconds, completedSessions
  - Methods: copyWith(), when(), whenOrNull(), equality/hashCode/toString()
- TimerStatus (enum):
  - idle, focusing, paused, breakTime, breakPaused, completed
- TimerEvent (enum):
  - start, pause, resume, skip, tick, reset

**Section sources**
- [timer_state.freezed.dart:212-245](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L212-L245)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)

### SettingsNotifier (Riverpod AsyncNotifier)
- Responsibilities:
  - Load UserSettings asynchronously from SharedPreferences-backed repository.
  - Persist updates via repository and keep UI in sync.
- Public methods:
  - build(): Future<UserSettings>
  - updateFocusMinutes(minutes: int): Future<void>
  - updateBreakMinutes(minutes: int): Future<void>
- Internal persistence:
  - _persist(settings): update state to AsyncData(settings) then save via repository.

```mermaid
sequenceDiagram
participant UI as "UI"
participant SN as "SettingsNotifier"
participant Repo as "SettingsRepository"
participant SP as "SharedPreferences"
UI->>SN : "updateFocusMinutes()/updateBreakMinutes()"
SN->>SN : "copyWith(new minutes)"
SN->>SN : "state = AsyncData(settings)"
SN->>Repo : "save(settings)"
Repo-->>SN : "Either<Failure,void>"
SN-->>UI : "UI re-renders with new settings"
```

**Diagram sources**
- [settings_notifier.dart:28-54](file://lib/features/settings/application/settings_notifier.dart#L28-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

**Section sources**
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)
- [user_settings.g.dart:9-23](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L23)

### Riverpod Provider APIs
- platformServiceProvider: Provider<PlatformService>
  - Default: NoopPlatformService
  - Override in main() with initialized PlatformService
- platformSyncProvider: Provider<void>
  - Activates reactive synchronization between TimerNotifier and PlatformService
  - Updates window title, tray tooltip, taskbar progress, and dynamic icon
  - Rebuilds tray menu only on status changes
- timerNotifierProvider: NotifierProvider<TimerNotifier, TimerState>
  - Bridges pure reducer logic to Flutter UI
- sharedPreferencesProvider: Future<SharedPreferences>
- settingsRepositoryProvider: SettingsRepository

Usage example (conceptual):
- Wrap MaterialApp.router with PlatformInitializer to activate platformSyncProvider.
- Inject platformServiceProvider via ProviderScope and override with WindowsPlatformService on Windows.
- Subscribe to timerNotifierProvider in UI to render TimerState and trigger TimerNotifier actions.

**Section sources**
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [platform_initializer.dart:10-21](file://lib/core/platform/platform_initializer.dart#L10-L21)
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)

## Dependency Analysis
The platform abstraction is decoupled from UI via Riverpod providers. TimerNotifier depends on timerReducer and TimerState. SettingsNotifier depends on SettingsRepository and SharedPreferences.

```mermaid
graph TB
PS["PlatformService"] --> WPS["WindowsPlatformService"]
PS --> NPS["NoopPlatformService"]
PP["platform_providers.dart"] --> PS
PI["PlatformInitializer"] --> PP
PP --> TN["TimerNotifier"]
TN --> TS["TimerState"]
TN --> TR["timerReducer"]
SN["SettingsNotifier"] --> SR["SettingsRepository"]
SN --> US["UserSettings"]
SN --> SP["SharedPreferences"]
```

**Diagram sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)

**Section sources**
- [platform_providers.dart:21-132](file://lib/core/platform/platform_providers.dart#L21-L132)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)

## Performance Considerations
- Taskbar readiness probing avoids repeated failures by caching readiness and logging transient errors.
- Dynamic icon rendering is skipped when IconRenderSpec remains unchanged to reduce GPU and disk I/O.
- Temporary ICO file is deleted on dispose to prevent resource leaks.
- TimerTicker is started only in active states (focusing, breakTime) to minimize CPU usage.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Taskbar progress not updating:
  - Verify initialize() was called and taskbar readiness probe succeeded.
  - Check for PlatformException and review logs; the implementation retries on next update.
- Dynamic icon not changing:
  - Ensure PNG bytes are valid 32x32 PNG and updateDynamicIcon is invoked.
  - Confirm HWND resolution and temp ICO path creation succeed.
- Tray menu not appearing:
  - Ensure updateTrayMenu is called with PlatformMenuItem instances.
  - Verify tray listener registration and right-click handler.
- Settings not persisting:
  - Confirm SharedPreferences initialization and repository save operations complete.
  - Inspect Either<Failure,void> outcomes after save.

**Section sources**
- [windows_platform_service.dart:37-43](file://lib/core/platform/windows_platform_service.dart#L37-L43)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [windows_platform_service.dart:84-106](file://lib/core/platform/windows_platform_service.dart#L84-L106)
- [settings_notifier.dart:49-53](file://lib/features/settings/application/settings_notifier.dart#L49-L53)

## Conclusion
The application’s platform abstraction cleanly separates UI from native integrations via PlatformService and Riverpod providers. TimerNotifier encapsulates timing logic while delegating state transitions to a pure reducer. SettingsNotifier provides asynchronous persistence backed by a repository interface. WindowsPlatformService and WindowsIconFFI deliver robust native capabilities with careful resource management and defensive retries.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### API Summary Tables

- PlatformService Methods
  - initialize(): initializes platform integrations
  - updateWindowTitle(title: String): sets native window title
  - updateTaskbarProgress(progress: double, isPaused: bool): updates progress and mode
  - clearTaskbarProgress(): stops progress indication
  - updateTrayTooltip(tooltip: String): updates tray tooltip
  - updateTrayMenu(items: List<PlatformMenuItem>): sets tray menu
  - updateDynamicIcon(pngBytes: Uint8List): sets dynamic icon from PNG
  - clearDynamicIcon(): restores static icon
  - dispose(): releases resources

- WindowsPlatformService Methods
  - initialize(), updateWindowTitle(), updateTaskbarProgress(), clearTaskbarProgress(), updateTrayTooltip(), updateTrayMenu(), updateDynamicIcon(), clearDynamicIcon(), dispose()

- TimerNotifier Methods
  - start(focusMinutes?: int, breakMinutes?: int), pause(), resume(), skip(), reset()

- SettingsNotifier Methods
  - build(): Future<UserSettings>, updateFocusMinutes(minutes: int), updateBreakMinutes(minutes: int)

- Riverpod Providers
  - platformServiceProvider: Provider<PlatformService>
  - platformSyncProvider: Provider<void>
  - timerNotifierProvider: NotifierProvider<TimerNotifier, TimerState>
  - sharedPreferencesProvider: Future<SharedPreferences>
  - settingsRepositoryProvider: SettingsRepository

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [timer_notifier.dart:22-88](file://lib/features/timer/application/timer_notifier.dart#L22-L88)
- [settings_notifier.dart:26-54](file://lib/features/settings/application/settings_notifier.dart#L26-L54)
- [timer_notifier.g.dart:22-31](file://lib/features/timer/application/timer_notifier.g.dart#L22-L31)