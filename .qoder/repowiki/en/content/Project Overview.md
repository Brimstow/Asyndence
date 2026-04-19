# Project Overview

<cite>
**Referenced Files in This Document**
- [README.md](file://README.md)
- [pubspec.yaml](file://pubspec.yaml)
- [lib/main.dart](file://lib/main.dart)
- [lib/routing/app_router.dart](file://lib/routing/app_router.dart)
- [lib/core/platform/platform_service.dart](file://lib/core/platform/platform_service.dart)
- [lib/core/platform/platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [lib/core/platform/platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [lib/core/utils/time_format.dart](file://lib/core/utils/time_format.dart)
- [lib/features/timer/domain/repositories/timer_repository.dart](file://lib/features/timer/domain/repositories/timer_repository.dart)
- [lib/features/timer/data/timer_repository_impl.dart](file://lib/features/timer/data/timer_repository_impl.dart)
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
PULSE is a productivity application built with Flutter that implements the ultradian rhythm methodology to optimize mental clarity through structured work–break cycles. The project’s codename “PULSE” reflects the rhythmic, cyclical nature of focus and rest aligned with natural biological cycles. Its core value proposition is to automate the timing of work intervals and recovery breaks so users can sustain deep focus while preventing mental fatigue.

Target audience includes professionals, students, and knowledge workers who benefit from disciplined time management and seek a lightweight, cross-platform companion that integrates seamlessly with the desktop environment.

Scientific basis:
- Ultradian rhythms are recurring physiological cycles shorter than a 24-hour circadian cycle, commonly associated with alternating periods of high alertness and natural drowsiness.
- Structured intervals (e.g., Pomodoro-style cycles) align with these rhythms to maintain cognitive performance and reduce burnout.
- PULSE automates these cycles to minimize decision fatigue and keep users in an optimal flow state.

## Project Structure
At a high level, the application follows a layered architecture:
- Entry point initializes platform services and sets up routing and theming.
- Routing defines the primary screens: timer and settings.
- Platform abstraction encapsulates OS integrations (title bar, taskbar, tray, dynamic icon).
- Timer domain manages state and persistence abstractions.
- Utilities provide shared formatting helpers.

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart"]
end
subgraph "Routing"
ROUTER["lib/routing/app_router.dart"]
end
subgraph "Platform Layer"
PSERVICE["lib/core/platform/platform_service.dart"]
PINIT["lib/core/platform/platform_initializer.dart"]
PPROV["lib/core/platform/platform_providers.dart"]
end
subgraph "Timer Domain"
REPO_IF["lib/features/timer/domain/repositories/timer_repository.dart"]
REPO_IMPL["lib/features/timer/data/timer_repository_impl.dart"]
end
subgraph "Utilities"
TIMEFMT["lib/core/utils/time_format.dart"]
end
MAIN --> ROUTER
MAIN --> PINIT
PINIT --> PPROV
PPROV --> PSERVICE
PPROV --> REPO_IF
REPO_IF --> REPO_IMPL
PPROV --> TIMEFMT
```

**Diagram sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)
- [lib/routing/app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [lib/features/timer/domain/repositories/timer_repository.dart:7-10](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L10)
- [lib/features/timer/data/timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)
- [lib/core/utils/time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

**Section sources**
- [lib/main.dart:14-47](file://lib/main.dart#L14-L47)
- [lib/routing/app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

## Core Components
- Timer page: primary screen for controlling and observing the work–break cycle.
- Settings page: configuration surface for timer preferences.
- Platform service abstraction: OS integration contract for window title, taskbar progress, tray tooltip/menu, and dynamic icon updates.
- Platform initializer: wiring to activate the reactive sync between timer state and native platform APIs.
- Timer repository: persistence interface for session counts (MVP in-memory implementation).
- Time formatting utility: shared MM:SS formatting for UI and title bar.

Key features:
- Timer functionality: start, pause, reset, and tick-driven updates.
- System integration: live window title, tray tooltip, taskbar progress indicator, and dynamic icon rendering.
- Cross-platform support: Flutter framework enables desktop targets (Windows, macOS, Linux) and mobile (Android, iOS) with platform-specific adapters.

**Section sources**
- [lib/routing/app_router.dart:10-14](file://lib/routing/app_router.dart#L10-L14)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/features/timer/domain/repositories/timer_repository.dart:7-10](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L10)
- [lib/features/timer/data/timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)
- [lib/core/utils/time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

## Architecture Overview
PULSE adopts a reactive architecture with Riverpod for state management and a clean separation of concerns:
- Presentation: Pages and widgets driven by Riverpod providers.
- Domain: Entities and repositories define the core logic and data contracts.
- Platform: Abstraction layer for OS-specific integrations.
- Utilities: Shared helpers for formatting and common operations.

```mermaid
graph TB
subgraph "Presentation"
TIMER_PAGE["Timer Page"]
SETTINGS_PAGE["Settings Page"]
end
subgraph "Domain"
TIMER_STATE["Timer State"]
TIMER_REPO_IF["Timer Repository (Interface)"]
TIMER_REPO_IMPL["Timer Repository (In-Memory Impl)"]
end
subgraph "Platform"
PLATFORM_SERVICE["PlatformService (Abstraction)"]
PLATFORM_SYNC["Platform Sync Provider"]
end
subgraph "Utilities"
TIME_FORMAT["Time Formatter"]
end
ROUTER["GoRouter"] --> TIMER_PAGE
ROUTER --> SETTINGS_PAGE
TIMER_PAGE --> TIMER_STATE
TIMER_STATE --> TIMER_REPO_IF
TIMER_REPO_IF --> TIMER_REPO_IMPL
TIMER_STATE --> PLATFORM_SYNC
PLATFORM_SYNC --> PLATFORM_SERVICE
PLATFORM_SYNC --> TIME_FORMAT
```

**Diagram sources**
- [lib/routing/app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [lib/features/timer/domain/repositories/timer_repository.dart:7-10](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L10)
- [lib/features/timer/data/timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/utils/time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

## Detailed Component Analysis

### Timer Domain and Persistence
The timer domain centers around a stateful notifier and a repository abstraction. The MVP uses an in-memory implementation for session counts, deferring persistent storage to future phases.

```mermaid
classDiagram
class TimerRepository {
<<interface>>
+saveSessionCount(count) Future~Either~Failure, void~~
+loadSessionCount() Future~Either~Failure, int~~
}
class InMemoryTimerRepository {
-int _sessionCount
+saveSessionCount(count) Future~Either~Failure, void~~
+loadSessionCount() Future~Either~Failure, int~~
}
TimerRepository <|.. InMemoryTimerRepository
```

**Diagram sources**
- [lib/features/timer/domain/repositories/timer_repository.dart:7-10](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L10)
- [lib/features/timer/data/timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)

**Section sources**
- [lib/features/timer/domain/repositories/timer_repository.dart:7-10](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L10)
- [lib/features/timer/data/timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)

### Platform Integration Bridge
The platform sync provider reacts to timer state changes and updates native UI elements. It optimizes updates by skipping redundant renders and rebuilding menus only on status transitions.

```mermaid
sequenceDiagram
participant App as "PulseApp"
participant Init as "PlatformInitializer"
participant Sync as "platformSyncProvider"
participant Service as "PlatformService"
participant Timer as "TimerState"
App->>Init : Mount widget tree
Init->>Sync : Watch provider
Sync->>Service : updateWindowTitle(title)
Sync->>Service : updateTrayTooltip(tooltip)
Sync->>Service : updateTaskbarProgress(progress, paused)
Sync->>Service : updateDynamicIcon(pngBytes)
Timer-->>Sync : State change (every tick)
Sync->>Service : Repeat updates
Timer-->>Sync : Status change (start/pause/stop)
Sync->>Service : Rebuild tray menu
```

**Diagram sources**
- [lib/main.dart:34-46](file://lib/main.dart#L34-L46)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [lib/core/platform/platform_service.dart:10-32](file://lib/core/platform/platform_service.dart#L10-L32)

**Section sources**
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

### Timer Formatting Utility
The time formatting utility converts elapsed seconds into a human-readable MM:SS string used across the UI and title bar.

```mermaid
flowchart TD
Start(["formatMMSS(totalSeconds)"]) --> ComputeMinutes["Compute minutes = totalSeconds / 60"]
ComputeMinutes --> ComputeSeconds["Compute seconds = totalSeconds % 60"]
ComputeSeconds --> Pad["Pad both to 2-digit strings"]
Pad --> Join["Join as MM:SS"]
Join --> End(["Return formatted string"])
```

**Diagram sources**
- [lib/core/utils/time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

**Section sources**
- [lib/core/utils/time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

### Conceptual Overview
The following conceptual diagram illustrates the user journey through PULSE: launching the app, navigating to the timer, starting a session, receiving periodic feedback via system integrations, and accessing settings.

```mermaid
flowchart TD
Launch["Launch PULSE"] --> Navigate["Open Timer Page"]
Navigate --> Start["Start Work Session"]
Start --> Tick["Tick Every Second"]
Tick --> UpdateUI["Update Title/Tooltip/Taskbar/Dynamic Icon"]
UpdateUI --> BreakPoint{"Break Interval Reached?"}
BreakPoint --> |No| Tick
BreakPoint --> |Yes| Pause["Pause & Show Break"]
Pause --> Resume["Resume Work"]
Resume --> Tick
Navigate --> Settings["Open Settings"]
Settings --> Back["Return to Timer"]
```

[No sources needed since this diagram shows conceptual workflow, not actual code structure]

## Dependency Analysis
Technology stack overview:
- Framework: Flutter SDK with Riverpod for state management.
- Navigation: GoRouter.
- Persistence: shared_preferences (declared) and an in-memory timer repository (MVP).
- Desktop integrations: window_manager, windows_taskbar, tray_manager, FFI for native interop.
- Code generation: riverpod_generator, freezed, json_serializable, build_runner.
- Theming and UI: Material Design components.

Development principles reflected in the codebase:
- Separation of concerns: platform logic isolated behind an abstraction.
- Reactive updates: Riverpod providers drive UI and system integrations.
- Testability: No-op platform service enables testing on non-Windows environments.
- Extensibility: Repository pattern allows swapping persistence strategies.

```mermaid
graph TB
FLUTTER["Flutter SDK"]
RIVERPOD["Riverpod"]
GOROUTER["GoRouter"]
PREFS["shared_preferences"]
WINMGR["window_manager"]
TASKBAR["windows_taskbar"]
TRAY["tray_manager"]
FFI["ffi"]
FLUTTER --> RIVERPOD
FLUTTER --> GOROUTER
RIVERPOD --> PREFS
FLUTTER --> WINMGR
WINMGR --> TASKBAR
WINMGR --> TRAY
FLUTTER --> FFI
```

**Diagram sources**
- [pubspec.yaml:9-39](file://pubspec.yaml#L9-L39)

**Section sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)

## Performance Considerations
- Minimize redundant native updates: the platform sync provider avoids re-rendering the dynamic icon and rebuilding the tray menu when unnecessary.
- Efficient state propagation: Riverpod listeners trigger only when relevant fields change (e.g., status vs. tick).
- Lightweight persistence: in-memory storage for session counts reduces overhead until persistent storage is introduced.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common areas to inspect:
- Platform initialization: ensure the platform service is selected and initialized per OS.
- Provider wiring: confirm the platform sync provider is mounted under the app router.
- Timer repository behavior: verify session count persistence semantics and fallbacks.

**Section sources**
- [lib/main.dart:17-24](file://lib/main.dart#L17-L24)
- [lib/core/platform/platform_initializer.dart:16-19](file://lib/core/platform/platform_initializer.dart#L16-L19)
- [lib/features/timer/data/timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)

## Conclusion
PULSE delivers a focused, cross-platform productivity tool grounded in the ultradian rhythm methodology. Its architecture emphasizes modularity, reactivity, and OS integration, enabling a seamless desktop experience while keeping the core timer logic portable. The project’s design supports iterative enhancements, including persistent storage and expanded platform features, without disrupting the existing foundation.