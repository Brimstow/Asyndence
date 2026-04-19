# Architectural Principles

<cite>
**Referenced Files in This Document**
- [dry-principles.md](file://.agents/dry-principles.md)
- [modular-design.md](file://.agents/modular-design.md)
- [paradigms.md](file://.agents/paradigms.md)
- [error-handling.md](file://.agents/error-handling.md)
- [main.dart](file://lib/main.dart)
- [app_router.dart](file://lib/routing/app_router.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
- [either.dart](file://lib/core/utils/either.dart)
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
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
This document explains the architectural principles that guide the Ultradian Timer codebase. It focuses on:
- DRY (Don’t Repeat Yourself) and when to abstract versus duplicate
- Modular design with layered architecture and dependency inversion
- Functional programming paradigms applied to state machines and data transformations
- Separation of concerns across presentation, state management, application logic, domain, and infrastructure
- Practical examples of good and bad architectural decisions and their impact on maintainability and scalability

## Project Structure
The project adopts a feature-centric structure with clear layering:
- Core: shared domain models, value objects, failures, utilities, and platform abstractions
- Features: self-contained folders per feature (e.g., timer), each with domain, application, data, and presentation
- Routing: centralized navigation configuration
- Entry point: platform initialization and app bootstrap

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart"]
ROUTER["lib/routing/app_router.dart"]
end
subgraph "Features"
subgraph "Timer Feature"
TIMER_DOMAIN["features/timer/domain/*"]
TIMER_APP["features/timer/application/*"]
TIMER_PREZ["features/timer/presentation/*"]
end
end
subgraph "Core"
CORE_FAILURES["core/domain/failures/*"]
CORE_VO["core/domain/value_objects/*"]
CORE_UTILS["core/utils/*"]
CORE_PLATFORM["core/platform/*"]
end
MAIN --> ROUTER
ROUTER --> TIMER_PREZ
TIMER_PREZ --> TIMER_APP
TIMER_APP --> TIMER_DOMAIN
TIMER_DOMAIN --> CORE_VO
TIMER_APP --> CORE_FAILURES
TIMER_PREZ --> CORE_UTILS
TIMER_PREZ --> CORE_PLATFORM
TIMER_APP --> CORE_PLATFORM
```

**Diagram sources**
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [timer_notifier.dart:1-88](file://lib/features/timer/application/timer_notifier.dart#L1-L88)
- [timer_display.dart:1-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L1-L174)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

**Section sources**
- [main.dart:14-47](file://lib/main.dart#L14-L47)
- [app_router.dart:1-17](file://lib/routing/app_router.dart#L1-L17)

## Core Components
- Domain value objects and failures encapsulate invariant knowledge and error semantics in a single authoritative form
- Application logic is stateless and purely functional (reducers) with minimal side effects
- Presentation is declarative and reacts to state via reactive providers
- Infrastructure is abstracted behind interfaces, enabling platform-specific implementations

Key architectural artifacts:
- Timer state is immutable and produced by a pure reducer
- TimerNotifier coordinates timing and delegates logic to the reducer
- PlatformService abstracts native integrations; Riverpod providers bridge state to platform updates
- Either-based failures unify error handling across layers

**Section sources**
- [timer_state.dart:11-33](file://lib/features/timer/domain/entities/timer_state.dart#L11-L33)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [platform_providers.dart:25-132](file://lib/core/platform/platform_providers.dart#L25-L132)
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

## Architecture Overview
The system follows Clean Architecture-style layers with dependency direction enforced inward. Paradigms are applied intentionally:
- Declarative UI (presentation)
- Reactive state management (Riverpod)
- Functional application logic (pure reducers)
- OOP domain models and infrastructure interfaces
- Dependency inversion at module boundaries

```mermaid
graph TB
PREZ["Presentation<br/>TimerDisplay (declarative)"]
STATE["State Management<br/>TimerNotifier (reactive)"]
APP["Application Logic<br/>timerReducer (functional)"]
DOMAIN["Domain<br/>TimerState (immutable value)"]
INFRA["Infrastructure<br/>PlatformService (interface)"]
PREZ --> STATE
STATE --> APP
APP --> DOMAIN
PREZ --> INFRA
STATE --> INFRA
DOMAIN --> INFRA
```

**Diagram sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-33](file://lib/features/timer/domain/entities/timer_state.dart#L11-L33)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

## Detailed Component Analysis

### DRY Decision Framework and Anti-Patterns
The DRY guidelines define a decision tree to distinguish knowledge duplication from incidental similarity, enforce the Rule of Three, and reject anti-patterns like the God Utility, Boolean-flag abstractions, and premature generics. The cost comparison emphasizes that wrong abstractions increase cognitive load and change risk.

Practical examples:
- Good: Centralized validation rules in value objects and unified failure types
- Bad: Copy-pasting UI scaffolding across screens with different evolution paths
- Bad: A single “utils” file with unrelated helpers
- Bad: A single component handling multiple distinct modes via flags

Impact:
- Correct abstractions reduce global change risk and improve discoverability
- Premature abstractions complicate understanding and maintenance

**Section sources**
- [.agents/dry-principles.md:16-142](file://.agents/dry-principles.md#L16-L142)

### Modular Design and Dependency Inversion
Modular boundaries enforce inward dependencies:
- Presentation depends on application
- Application depends on domain
- Data implements domain interfaces from domain
- Domain remains free of framework and platform dependencies

Module creation criteria emphasize single responsibility, testability, and clear public APIs. Shared kernels contain only cross-cutting contracts and value objects.

Anti-patterns:
- Domain importing framework libraries
- Use cases referencing UI or API response types
- Cross-feature internal imports

**Section sources**
- [.agents/modular-design.md:3-124](file://.agents/modular-design.md#L3-L124)

### Functional Programming in State Machines and Data Transformation
Functional paradigms are applied consistently:
- Pure reducers transform state deterministically
- Immutable value objects carry validated domain knowledge
- Either-based failures replace exceptions for expected outcomes
- Streams orchestrate asynchronous events; futures handle one-shot operations

Patterns:
- State machine as a pure function: (State, Event) → State
- Composition over orchestration: chain small pure functions
- Streams combined for multi-source coordination

Anti-patterns:
- Impure functions masquerading as pure
- Overuse of complex abstractions that obscure intent
- Mixing paradigms within a single unit

**Section sources**
- [.agents/paradigms.md:14-172](file://.agents/paradigms.md#L14-L172)
- [timer_state.dart:11-33](file://lib/features/timer/domain/entities/timer_state.dart#L11-L33)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)
- [duration_minutes.dart:21-33](file://lib/core/domain/value_objects/duration_minutes.dart#L21-L33)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

### Layered Architecture and Separation of Concerns
Layered architecture ensures clear responsibilities:
- Presentation: declarative UI widgets and page builders
- State Management: Riverpod providers managing subscriptions and state exposure
- Application: Notifiers and reducers implementing use-case logic
- Domain: Entities, value objects, and domain interfaces
- Infrastructure: Platform adapters and platform service implementations

Dependency direction enforcement:
- Downward-only dependencies
- Interfaces defined in inner layers, implemented in outer layers
- No feature-to-feature internal imports

**Section sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-33](file://lib/features/timer/domain/entities/timer_state.dart#L11-L33)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

### Platform Abstraction and Reactive Synchronization
PlatformService defines a stable interface for native integrations. Riverpod providers react to state changes and synchronize platform surfaces (title, tray, taskbar, dynamic icon) efficiently, skipping redundant updates.

```mermaid
sequenceDiagram
participant UI as "TimerDisplay"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant Provider as "platformSyncProvider"
participant PS as "PlatformService"
UI->>Notifier : "User action"
Notifier->>Reducer : "Dispatch event"
Reducer-->>Notifier : "New TimerState"
Notifier->>Provider : "State change"
Provider->>PS : "updateWindowTitle/updateTrayTooltip"
Provider->>PS : "updateTaskbarProgress"
Provider->>PS : "updateDynamicIcon"
```

**Diagram sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_notifier.dart:53-88](file://lib/features/timer/application/timer_notifier.dart#L53-L88)
- [platform_providers.dart:25-132](file://lib/core/platform/platform_providers.dart#L25-L132)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

### Error Handling and Graceful Degradation
Structured failures unify error handling across layers. Use cases return Either<Failure, Success>, and the presentation layer maps failures to user-friendly messages. The system is designed for graceful degradation: the timer remains functional while non-critical services fail.

```mermaid
flowchart TD
Start(["Use Case Entry"]) --> TryOp["Attempt Operation"]
TryOp --> Success{"Success?"}
Success --> |Yes| ReturnRight["Return Right(result)"]
Success --> |No| MapFailure["Map to Failure subtype"]
MapFailure --> ReturnLeft["Return Left(Failure)"]
ReturnRight --> End(["Exit"])
ReturnLeft --> End
```

**Diagram sources**
- [error-handling.md:69-90](file://.agents/error-handling.md#L69-L90)
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)

**Section sources**
- [.agents/error-handling.md:1-193](file://.agents/error-handling.md#L1-L193)
- [failure.dart:5-37](file://lib/core/domain/failures/failure.dart#L5-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

## Dependency Analysis
Dependencies flow inward, with interfaces defined in inner layers and implementations in outer layers. This enforces dependency inversion and reduces coupling.

```mermaid
graph LR
PREZ["Presentation"] --> APP["Application"]
APP --> DOMAIN["Domain"]
DATA["Data"] --> DOMAIN
DOMAIN --> INFRA["Infrastructure"]
PREZ --> INFRA
APP --> INFRA
```

**Diagram sources**
- [timer_notifier.dart:21-88](file://lib/features/timer/application/timer_notifier.dart#L21-L88)
- [timer_state.dart:11-33](file://lib/features/timer/domain/entities/timer_state.dart#L11-L33)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

**Section sources**
- [.agents/modular-design.md:77-91](file://.agents/modular-design.md#L77-L91)

## Performance Considerations
- Minimize redundant platform updates by caching specs and skipping unchanged renders
- Use streams for continuous data and futures for discrete operations to avoid unnecessary overhead
- Keep reducers pure and state immutable to enable efficient equality checks and selective UI updates
- Avoid heavy computations in hot paths; defer to background isolates when necessary

## Troubleshooting Guide
Common pitfalls and remedies:
- Silent failures: ensure all errors are logged and surfaced appropriately
- Over-reliance on exceptions: prefer Either-based failures for expected outcomes
- Unmanaged subscriptions: always cancel listeners and timers; rely on lifecycle-aware providers
- Mixed paradigms within units: keep functions pure or side-effectful, not both

**Section sources**
- [.agents/error-handling.md:172-193](file://.agents/error-handling.md#L172-L193)

## Conclusion
The Ultradian Timer applies disciplined architectural principles:
- DRY is guided by a decision framework that favors knowledge consolidation only when justified
- Modular design enforces dependency direction and clear module boundaries
- Functional programming underpins state machines and data transformations
- Error handling is structured and user-focused, with graceful degradation
- The layered architecture and dependency inversion yield scalable, maintainable code