# Coding Standards & Conventions

<cite>
**Referenced Files in This Document**
- [analysis_options.yaml](file://analysis_options.yaml)
- [pubspec.yaml](file://pubspec.yaml)
- [main.dart](file://lib/main.dart)
- [app_router.dart](file://lib/routing/app_router.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [app_theme.dart](file://lib/core/theme/app_theme.dart)
- [either.dart](file://lib/core/utils/either.dart)
- [duration_minutes_test.dart](file://test/core/domain/value_objects/duration_minutes_test.dart)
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
This document defines the coding standards and conventions for the Ultradian Timer project. It consolidates naming conventions, formatting rules, import organization, comment standards, and architectural layer naming used across the codebase. It also documents the linter rules from analysis_options.yaml, explains their rationale, and provides guidelines for readability, maintainability, and consistency.

## Project Structure
The project follows a layered architecture:
- Entry point initializes platform services and runs the app with routing and theming.
- Routing defines top-level pages.
- Core contains cross-cutting concerns (domain, platform abstractions, theme, utilities).
- Features encapsulate domain areas (e.g., timer) with domain, presentation, and infrastructure boundaries.
- Tests mirror the feature structure and validate behavior.

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart"]
ROUTER["lib/routing/app_router.dart"]
end
subgraph "Core"
THEME["lib/core/theme/app_theme.dart"]
PLATFORM["lib/core/platform/platform_service.dart"]
INIT["lib/core/platform/platform_initializer.dart"]
FAILURE["lib/core/domain/failures/failure.dart"]
VALUEOBJ["lib/core/domain/value_objects/duration_minutes.dart"]
EITHER["lib/core/utils/either.dart"]
end
subgraph "Features"
TIMER_STATE["lib/features/timer/domain/entities/timer_state.dart"]
TIMER_WIDGET["lib/features/timer/presentation/widgets/timer_display.dart"]
end
MAIN --> ROUTER
MAIN --> THEME
MAIN --> INIT
INIT --> PLATFORM
TIMER_STATE --> VALUEOBJ
TIMER_STATE --> TIMER_WIDGET
TIMER_WIDGET --> THEME
TIMER_STATE --> FAILURE
TIMER_STATE --> EITHER
```

**Diagram sources**
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [app_theme.dart:1-53](file://lib/core/theme/app_theme.dart#L1-L53)
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

**Section sources**
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)

## Core Components
This section documents naming conventions, formatting, imports, comments, and architectural layer naming observed in the codebase.

- Naming conventions
  - Classes and sealed types: PascalCase for class names and sealed types (e.g., Failure, DurationMinutes, PlatformService).
  - Constants: UPPER_SNAKE_CASE for constants (e.g., minValue, maxValue).
  - Variables and fields: camelCase (e.g., remainingSeconds, totalSeconds).
  - Files: lower_snake_case for filenames (e.g., timer_display.dart, duration_minutes.dart).
  - Widgets: PascalCase for widget classes (e.g., TimerDisplay, PlatformInitializer).
  - Enums: PascalCase for enum names and values (observed via TimerStatus in TimerState).
  - Freezed factories: PascalCase for generated classes (e.g., TimerState, _TimerState).

- Formatting and style
  - Prefer single quotes for strings.
  - Prefer const constructors for immutable widgets and values.
  - Prefer final fields and locals to reduce mutability.
  - Prefer expression function bodies for concise logic.
  - Avoid unnecessary containers and lambdas.
  - Sort child properties last in Flutter widgets.
  - Avoid printing to console in production code.

- Imports
  - Group imports by SDK, packages, and internal libraries.
  - Internal imports use the package:path convention (e.g., package:pulse/...).
  - Re-export of Either is centralized for clean imports across the project.

- Comments
  - Use triple-slash documentation blocks for public classes and sealed types.
  - Describe intent, guarantees, and usage expectations (e.g., sealed Failure hierarchy, validated value objects).

- Architectural layer naming
  - Core: Shared domain, platform abstractions, theme, and utilities.
  - Features: Feature-scoped domains (e.g., timer) with domain, presentation, and pages.
  - Routing: Route configuration and navigation.
  - Entry point: Application bootstrap and provider setup.

- Linting rules and rationale
  - include: flutter_lints/flutter.yaml ensures consistent Flutter/Dart conventions.
  - analyzer.errors:
    - missing_return: error enforces explicit returns in functions.
    - missing_required_param: error enforces required parameters.
  - linter.rules:
    - prefer_single_quotes: improves consistency and reduces noise.
    - avoid_print: discourages noisy logging in production.
    - prefer_const_constructors: improves performance by using const.
    - prefer_const_declarations: improves performance by using const.
    - prefer_final_fields: reduces accidental mutations.
    - prefer_final_locals: reduces accidental mutations.
    - sort_child_properties_last: improves readability of widget trees.
    - use_build_context_synchronously: avoids lifecycle pitfalls.
    - unnecessary_lambdas: simplifies code.
    - prefer_expression_function_bodies: improves readability.
    - avoid_unnecessary_containers: reduces widget tree depth.
    - sized_box_for_whitespace: encourages idiomatic whitespace handling.

**Section sources**
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [app_theme.dart:1-53](file://lib/core/theme/app_theme.dart#L1-L53)
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

## Architecture Overview
The app initializes platform services, sets up Riverpod providers, and mounts a themed router. The timer feature composes domain state with presentation widgets and theme resources.

```mermaid
sequenceDiagram
participant Entry as "main.dart"
participant WM as "window_manager"
participant PS as "PlatformService"
participant App as "PulseApp"
participant Router as "GoRouter"
participant Theme as "AppTheme"
Entry->>Entry : "ensureInitialized()"
Entry->>PS : "initialize()"
alt "Windows"
Entry->>WM : "ensureInitialized()"
end
Entry->>App : "runApp(ProviderScope(...))"
App->>Router : "MaterialApp.router(routerConfig)"
App->>Theme : "dark theme"
Router-->>App : "render pages"
```

**Diagram sources**
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)
- [app_theme.dart:1-53](file://lib/core/theme/app_theme.dart#L1-L53)

## Detailed Component Analysis

### Domain Layer: Value Objects and Failures
- DurationMinutes is a validated value object with a factory that returns Either<Failure, T>, ensuring invalid durations are never propagated.
- Failure is a sealed class hierarchy for structured error handling; subclasses provide user-friendly messages.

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
class DurationMinutes {
-value int
+minValue int
+maxValue int
+create(minutes) Either~Failure, DurationMinutes~
+inSeconds int
+hashCode int
+toString() String
}
Failure <|-- StorageFailure
Failure <|-- ValidationFailure
```

**Diagram sources**
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)

**Section sources**
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)

### Platform Abstractions
- PlatformService defines the contract for platform-specific operations (window title, taskbar progress, tray menu, dynamic icon).
- PlatformInitializer is a ConsumerWidget that subscribes to platform sync and ensures the bridge is active.

```mermaid
classDiagram
class PlatformService {
<<interface>>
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
class PlatformInitializer {
+child Widget
+build(context,ref) Widget
}
class PlatformMenuItem {
<<sealed>>
}
class PlatformMenuAction {
+label String
+onTap() void
}
class PlatformMenuSeparator {
}
PlatformInitializer --> PlatformService : "consumes via provider"
PlatformMenuItem <|-- PlatformMenuAction
PlatformMenuItem <|-- PlatformMenuSeparator
```

**Diagram sources**
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)

**Section sources**
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)

### Timer Feature: State and Presentation
- TimerState is an immutable record-like entity produced by reducers; it uses freezed for concise copyWith semantics.
- TimerDisplay renders a circular progress ring and time text, with pause animations and theme-aware colors.

```mermaid
classDiagram
class TimerState {
<<freezed>>
+status TimerStatus
+remainingSeconds int
+focusDurationSeconds int
+breakDurationSeconds int
+completedSessions int
+initial(focusMinutes,breakMinutes) TimerState
}
class TimerDisplay {
+remainingSeconds int
+totalSeconds int
+status TimerStatus
+build(context) Widget
}
TimerDisplay --> TimerState : "reads fields"
```

**Diagram sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)

**Section sources**
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)

### Theme and Utilities
- AppTheme centralizes ThemeData creation for dark/light modes and integrates typography and colors.
- either.dart re-exports fpdart’s Either to simplify imports and enable future substitution.

```mermaid
classDiagram
class AppTheme {
<<abstract final>>
+dark() ThemeData
+light() ThemeData
}
class EitherUtil {
<<library>>
+export Either
+export Left
+export Right
}
TimerDisplay --> AppTheme : "uses colors and typography"
TimerState --> EitherUtil : "uses Either in domain logic"
```

**Diagram sources**
- [app_theme.dart:1-53](file://lib/core/theme/app_theme.dart#L1-L53)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)

**Section sources**
- [app_theme.dart:1-53](file://lib/core/theme/app_theme.dart#L1-L53)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

### Routing
- app_router.dart configures top-level routes and page builders.

```mermaid
flowchart TD
Start(["App start"]) --> RouterInit["Initialize GoRouter"]
RouterInit --> Routes["Define routes (/ -> TimerPage, /settings -> SettingsPage)"]
Routes --> Render["Render selected page"]
```

**Diagram sources**
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)

**Section sources**
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)

## Dependency Analysis
The project’s dependencies and dev dependencies are declared in pubspec.yaml. The linter configuration relies on flutter_lints and custom analyzer rules.

```mermaid
graph TB
PUB["pubspec.yaml"]
FLUTTER_LINTS["flutter_lints"]
CORE["Core modules"]
FEATURES["Feature modules"]
TESTS["Test modules"]
PUB --> FLUTTER_LINTS
PUB --> CORE
PUB --> FEATURES
PUB --> TESTS
```

**Diagram sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)

**Section sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)

## Performance Considerations
- Prefer const constructors for immutable widgets and values to reduce allocations.
- Use expression function bodies for small logic to improve readability and potentially aid inlining.
- Avoid unnecessary containers and lambdas to keep the widget tree shallow.
- Use TweenAnimationBuilder and appropriate curves for smooth animations.
- Centralize theme and typography to minimize repeated style computations.

## Troubleshooting Guide
- If a test fails around validation bounds, inspect DurationMinutes.create behavior and ValidationFailure messages.
- If platform features behave unexpectedly, verify PlatformService initialization and PlatformInitializer subscription.
- If routing issues occur, confirm route paths and builders in app_router.dart.

**Section sources**
- [duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)
- [platform_service.dart:1-52](file://lib/core/platform/platform_service.dart#L1-L52)
- [platform_initializer.dart:1-21](file://lib/core/platform/platform_initializer.dart#L1-L21)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)

## Conclusion
The Ultradian Timer project enforces consistent naming, formatting, and architectural patterns. The linter and analyzer rules promote safety, readability, and performance. Adhering to these standards ensures maintainability across core, features, and tests.

## Appendices

### Linting Rules Reference
- include: flutter_lints/flutter.yaml
- analyzer.errors:
  - missing_return: error
  - missing_required_param: error
- linter.rules:
  - prefer_single_quotes: true
  - avoid_print: true
  - prefer_const_constructors: true
  - prefer_const_declarations: true
  - prefer_final_fields: true
  - prefer_final_locals: true
  - sort_child_properties_last: true
  - use_build_context_synchronously: true
  - unnecessary_lambdas: true
  - prefer_expression_function_bodies: true
  - avoid_unnecessary_containers: true
  - sized_box_for_whitespace: true

**Section sources**
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)