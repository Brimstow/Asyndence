# Error Handling & Resilience

<cite>
**Referenced Files in This Document**
- [error-handling.md](file://.agents/error-handling.md)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
- [either.dart](file://lib/core/utils/either.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [main.dart](file://lib/main.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_state.freezed.dart](file://lib/features/timer/domain/entities/timer_state.freezed.dart)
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
This document explains the project’s error handling and resilience strategy. It covers the adoption of functional programming patterns (Either/Result), structured error types, error classification, logging and observability, graceful degradation, and platform-specific handling on Windows, macOS, and Linux. It also provides debugging techniques, error reporting guidance, and practical examples for timer operations, platform integrations, and settings management.

## Project Structure
The error handling approach is implemented across several layers:
- Domain and presentation layers define structured Failure types and use Either for expected error paths.
- Platform abstraction isolates OS-specific behavior behind a unified interface.
- Windows-specific implementation integrates with native APIs via FFI and robustly handles transient failures.
- Initialization wiring ensures platform services are available early in the app lifecycle.

```mermaid
graph TB
subgraph "App Entry"
MAIN["main.dart<br/>selects platform service"]
end
subgraph "Platform Abstraction"
PS["platform_service.dart<br/>PlatformService interface"]
WIN["windows_platform_service.dart<br/>WindowsPlatformService"]
NOOP["noop_platform_service.dart<br/>NoopPlatformService"]
end
subgraph "Domain Errors"
FAIL["failure.dart<br/>Failure hierarchy"]
EITHER["either.dart<br/>Either re-export"]
end
subgraph "FFI Layer"
FFI["windows_icon_ffi.dart<br/>Win32 FFI bindings"]
end
MAIN --> PS
PS --> WIN
PS --> NOOP
WIN --> FFI
FAIL --> PS
EITHER --> FAIL
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)

## Core Components
- Structured Failure types encapsulate user-facing messaging and domain-specific context.
- Either types replace exceptions for expected error paths, enabling compositional error handling.
- PlatformService abstracts OS-specific capabilities and provides safe fallbacks.
- WindowsPlatformService implements native integrations with robust error handling and logging.
- NoopPlatformService ensures non-Windows platforms remain functional without native features.
- Initialization wiring ensures platform services are initialized before UI rendering.

Key implementation references:
- Failure hierarchy and user-facing messages: [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- Either re-export for consistent imports: [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- PlatformService interface and menu item types: [platform_service.dart:7-52](file://lib/core/platform/platform_service.dart#L7-L52)
- Windows implementation with taskbar, tray, and dynamic icon updates: [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- Noop implementation for non-Windows: [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)
- FFI for Win32 operations and icon conversion: [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)
- App initialization and platform selection: [main.dart:14-32](file://lib/main.dart#L14-L32)

**Section sources**
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [platform_service.dart:7-52](file://lib/core/platform/platform_service.dart#L7-L52)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)
- [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)
- [main.dart:14-32](file://lib/main.dart#L14-L32)

## Architecture Overview
The system separates concerns between domain logic, presentation, and platform integration:
- Domain logic returns Either<Failure, T> for predictable error propagation.
- Presentation maps Failure to user-friendly messages.
- PlatformService abstracts OS-specific behavior; WindowsPlatformService handles native APIs; NoopPlatformService provides safe no-op behavior elsewhere.
- Initialization ensures platform services are ready before UI rendering.

```mermaid
sequenceDiagram
participant App as "PulseApp"
participant Init as "PlatformInitializer"
participant Main as "main.dart"
participant PS as "PlatformService"
participant Win as "WindowsPlatformService"
participant Noop as "NoopPlatformService"
App->>Init : "build()"
Init->>PS : "watch(platformSyncProvider)"
Main->>PS : "initialize() via override"
alt "Windows"
Main->>Win : "initialize()"
Win-->>Main : "ready"
else "Non-Windows"
Main->>Noop : "initialize()"
Noop-->>Main : "ready"
end
PS-->>Init : "platform sync active"
```

**Diagram sources**
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:29-44](file://lib/core/platform/windows_platform_service.dart#L29-L44)
- [noop_platform_service.dart:8](file://lib/core/platform/noop_platform_service.dart#L8)

## Detailed Component Analysis

### Structured Error Types and Either Pattern
- Domain errors are modeled as sealed Failure subclasses with userMessage for presentation.
- Use Either<Failure, T> for expected error paths; exceptions are reserved for unexpected conditions.
- This enables compositional error handling and prevents swallowing errors.

```mermaid
classDiagram
class Failure {
<<sealed>>
+String userMessage
}
class StorageFailure {
+String? detail
+String userMessage
+toString()
}
class ValidationFailure {
+String field
+String reason
+String userMessage
+toString()
}
Failure <|-- StorageFailure
Failure <|-- ValidationFailure
```

**Diagram sources**
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)

**Section sources**
- [.agents/error-handling.md:28-90](file://.agents/error-handling.md#L28-L90)
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

### Platform Abstraction and Windows Implementation
- PlatformService defines the contract for window title, taskbar progress, tray tooltip/menu, and dynamic icon updates.
- WindowsPlatformService wraps window_manager, windows_taskbar, and tray_manager, with resilient error handling and logging.
- NoopPlatformService provides no-op behavior on non-Windows platforms.

```mermaid
classDiagram
class PlatformService {
<<interface>>
+initialize() Future~void~
+updateWindowTitle(String) void
+updateTaskbarProgress(progress,isPaused) void
+clearTaskbarProgress() void
+updateTrayTooltip(String) void
+updateTrayMenu(PlatformMenuItem[]) void
+updateDynamicIcon(Uint8List) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
}
class WindowsPlatformService {
-bool _taskbarReady
-int _hwnd
-int _currentDynamicIcon
-String? _tempIcoPath
+initialize() Future~void~
+updateWindowTitle(String) void
+updateTaskbarProgress(...) void
+clearTaskbarProgress() void
+updateTrayTooltip(String) void
+updateTrayMenu(PlatformMenuItem[]) void
+updateDynamicIcon(Uint8List) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
-_tryTaskbar(action) void
-_ensureHwnd() void
-_ensureTempIcoPath() Future~String~
}
class NoopPlatformService {
+initialize() Future~void~
+updateWindowTitle(String) void
+updateTaskbarProgress(...) void
+clearTaskbarProgress() void
+updateTrayTooltip(String) void
+updateTrayMenu(PlatformMenuItem[]) void
+updateDynamicIcon(Uint8List) Future~void~
+clearDynamicIcon() Future~void~
+dispose() Future~void~
}
PlatformService <|.. WindowsPlatformService
PlatformService <|.. NoopPlatformService
```

**Diagram sources**
- [platform_service.dart:7-52](file://lib/core/platform/platform_service.dart#L7-L52)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)

**Section sources**
- [platform_service.dart:7-52](file://lib/core/platform/platform_service.dart#L7-L52)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)

### Windows Dynamic Icon and FFI Integration
- Converts PNG to ICO and sets the application icon via Win32 APIs.
- Uses FFI to load images, send WM_SETICON messages, and destroy icons.
- Robust error handling logs failures and avoids crashing the app.

```mermaid
sequenceDiagram
participant Win as "WindowsPlatformService"
participant FFI as "windows_icon_ffi.dart"
participant OS as "Win32 API"
Win->>Win : "_ensureHwnd()"
Win->>FFI : "wrapPngInIco(pngBytes)"
FFI-->>Win : "icoBytes"
Win->>FFI : "setIconFromFile(hwnd, tempPath)"
FFI->>OS : "LoadImageW(...)"
OS-->>FFI : "HICON"
FFI->>OS : "SendMessageW(WM_SETICON, ICON_BIG/SMALL, HICON)"
OS-->>FFI : "ok"
FFI-->>Win : "newIcon handle"
Win->>FFI : "destroyIcon(previousIcon)"
FFI->>OS : "DestroyIcon(previousIcon)"
```

**Diagram sources**
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)

**Section sources**
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)

### Timer Operations and State Handling
- Timer state uses generated pattern helpers; unexpected states raise errors to surface programming mistakes.
- For expected operational errors (e.g., invalid durations), use ValidationFailure to avoid crashes and inform users.

```mermaid
flowchart TD
Start(["Timer operation"]) --> Validate["Validate inputs"]
Validate --> Valid{"Valid?"}
Valid --> |No| ReturnFail["Return Left(ValidationFailure)"]
Valid --> |Yes| RunOp["Run operation"]
RunOp --> OpOk{"Success?"}
OpOk --> |Yes| ReturnOk["Return Right(result)"]
OpOk --> |No| ReturnFail
ReturnFail --> Present["Presentation maps Failure.userMessage"]
ReturnOk --> End(["Done"])
Present --> End
```

**Diagram sources**
- [timer_state.freezed.dart:80-134](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L80-L134)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

**Section sources**
- [timer_state.freezed.dart:80-134](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L80-L134)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

### Settings Management and Storage Failures
- StorageFailure encapsulates persistence errors with optional detail for diagnostics.
- Use Either<Failure, T> to propagate storage errors without crashing the app.

**Section sources**
- [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)

## Dependency Analysis
- main.dart selects and initializes the appropriate PlatformService implementation.
- PlatformInitializer watches platformSyncProvider to keep native integrations synchronized.
- PlatformService implementations depend on external packages (window_manager, windows_taskbar, tray_manager) and Win32 FFI on Windows.

```mermaid
graph LR
MAIN["main.dart"] --> PS["PlatformService"]
PS --> WIN["WindowsPlatformService"]
PS --> NOOP["NoopPlatformService"]
WIN --> FFI["windows_icon_ffi.dart"]
INIT["platform_initializer.dart"] --> PS
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)
- [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [noop_platform_service.dart:6-37](file://lib/core/platform/noop_platform_service.dart#L6-L37)
- [windows_icon_ffi.dart:80-169](file://lib/core/platform/windows_icon_ffi.dart#L80-L169)
- [platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)

## Performance Considerations
- Prefer no-op behavior on non-Windows platforms to avoid unnecessary overhead.
- Cache window handles and temporary file paths in WindowsPlatformService to reduce repeated lookups.
- Use exponential backoff for transient platform operations and avoid retry loops without limits.
- Minimize logging in hot paths; defer expensive logging to error branches.

## Troubleshooting Guide
Common scenarios and guidance:
- Dynamic icon updates fail silently on Windows:
  - Verify window handle resolution and tray readiness.
  - Check icon conversion and file write operations.
  - Review logs for platform exceptions during taskbar operations.
  - References: [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130), [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- Taskbar progress not updating:
  - The implementation probes shell integration and retries on next update call if unavailable initially.
  - Reference: [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- Timer operations crash unexpectedly:
  - Unexpected states are surfaced as errors; ensure all states are handled with pattern matching.
  - Use ValidationFailure for invalid inputs instead of throwing.
  - References: [timer_state.freezed.dart:80-134](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L80-L134), [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)
- Settings not saved:
  - Wrap persistence calls in Either<Failure, T> and present StorageFailure messages.
  - Reference: [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)
- Logging and observability:
  - Log context for all errors; avoid sensitive data.
  - Reference: [.agents/error-handling.md:123-143](file://.agents/error-handling.md#L123-L143)

**Section sources**
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:96-122](file://lib/core/platform/windows_icon_ffi.dart#L96-L122)
- [windows_platform_service.dart:181-191](file://lib/core/platform/windows_platform_service.dart#L181-L191)
- [timer_state.freezed.dart:80-134](file://lib/features/timer/domain/entities/timer_state.freezed.dart#L80-L134)
- [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)
- [.agents/error-handling.md:123-143](file://.agents/error-handling.md#L123-L143)

## Conclusion
The project adopts a resilient, functional-first error strategy:
- Expected errors are modeled as sealed Failure types and returned via Either<Failure, T>.
- Platform integration is abstracted behind PlatformService with robust Windows-specific handling and safe no-op fallbacks.
- Graceful degradation ensures the core timer remains functional even when non-critical services fail.
- Logging and observability are emphasized to maintain visibility while protecting privacy.
- Initialization wiring guarantees platform services are ready before UI rendering.

## Appendices
- Error classification and retry strategies: [.agents/error-handling.md:15-120](file://.agents/error-handling.md#L15-L120)
- Anti-patterns to avoid: [.agents/error-handling.md:172-193](file://.agents/error-handling.md#L172-L193)
- Timer defaults and constants: [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)