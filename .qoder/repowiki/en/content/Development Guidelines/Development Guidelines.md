# Development Guidelines

<cite>
**Referenced Files in This Document**
- [AGENTS.md](file://AGENTS.md)
- [README.md](file://README.md)
- [analysis_options.yaml](file://analysis_options.yaml)
- [lib/main.dart](file://lib/main.dart)
- [.agents/modular-design.md](file://.agents/modular-design.md)
- [.agents/dry-principles.md](file://.agents/dry-principles.md)
- [.agents/paradigms.md](file://.agents/paradigms.md)
- [.agents/error-handling.md](file://.agents/error-handling.md)
- [.agents/testing.md](file://.agents/testing.md)
- [lib/core/platform/platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [lib/core/platform/platform_initializer.dart](file://lib/core/platform/platform_initializer.dart)
- [lib/core/platform/platform_service.dart](file://lib/core/platform/platform_service.dart)
- [lib/core/platform/windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [lib/core/platform/noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [lib/core/domain/failures/failure.dart](file://lib/core/domain/failures/failure.dart)
- [lib/core/utils/either.dart](file://lib/core/utils/either.dart)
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
This document consolidates the development guidelines for the PULSE Ultradian Focus Timer project. It explains the project’s adherence to DRY principles, modular design, functional programming paradigms, and robust error handling strategies. It also documents coding standards, naming conventions, file organization, architectural decision-making criteria, code review and refactoring practices, CI/CD workflows, and team collaboration practices. The guidance is grounded in the repository’s agent-driven methodology and the actual codebase.

## Project Structure
The project follows a layered, feature-based architecture with clear dependency direction and separation of concerns. The application bootstraps platform services, initializes Riverpod providers, and mounts a declarative UI router. Platform integrations are isolated behind interfaces and injected at runtime.

```mermaid
graph TB
subgraph "Entry Point"
MAIN["lib/main.dart<br/>Bootstraps app and platform service"]
end
subgraph "Presentation Layer"
INIT["lib/core/platform/platform_initializer.dart<br/>ConsumerWidget wrapper"]
ROUTER["Routing config (routerConfig)"]
end
subgraph "State Management"
PROVIDERS["lib/core/platform/platform_providers.dart<br/>Riverpod providers for platform sync"]
end
subgraph "Domain Layer"
FAILURE["lib/core/domain/failures/failure.dart<br/>Sealed Failure hierarchy"]
EITHER["lib/core/utils/either.dart<br/>Re-export of Either"]
end
subgraph "Infrastructure Layer"
IFACE["lib/core/platform/platform_service.dart<br/>PlatformService interface"]
WIN["lib/core/platform/windows_platform_service.dart<br/>Windows implementation"]
NOOP["lib/core/platform/noop_platform_service.dart<br/>Fallback implementation"]
end
MAIN --> INIT
MAIN --> ROUTER
INIT --> PROVIDERS
PROVIDERS --> IFACE
IFACE --> WIN
IFACE --> NOOP
PROVIDERS --> FAILURE
PROVIDERS --> EITHER
```

**Diagram sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/windows_platform_service.dart:16-44](file://lib/core/platform/windows_platform_service.dart#L16-L44)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [lib/core/domain/failures/failure.dart:5-36](file://lib/core/domain/failures/failure.dart#L5-L36)
- [lib/core/utils/either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

**Section sources**
- [lib/main.dart:14-47](file://lib/main.dart#L14-L47)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)

## Core Components
- Modular design enforces dependency direction and feature isolation, with a shared kernel for cross-cutting domain types and contracts.
- DRY focuses on eliminating knowledge duplication while avoiding premature abstractions.
- Functional paradigms dominate application logic and state machines; reactive streams manage asynchronous events; OOP encapsulates infrastructure adapters; declarative UI describes state.
- Error handling uses structured failure types and the Either pattern; graceful degradation ensures core functionality remains available even when non-critical services fail.
- Testing prioritizes confidence in business logic with unit and widget tests, supplemented by integration and golden tests where appropriate.

**Section sources**
- [.agents/modular-design.md:3-124](file://.agents/modular-design.md#L3-L124)
- [.agents/dry-principles.md:1-142](file://.agents/dry-principles.md#L1-L142)
- [.agents/paradigms.md:1-172](file://.agents/paradigms.md#L1-L172)
- [.agents/error-handling.md:1-193](file://.agents/error-handling.md#L1-L193)
- [.agents/testing.md:1-195](file://.agents/testing.md#L1-L195)

## Architecture Overview
The system adheres to clean architecture principles with dependency direction inward. The UI is declarative and driven by Riverpod providers. Application logic is functional and deterministic. Domain entities and interfaces define contracts; infrastructure adapts to platform APIs. Platform services are injected via Riverpod and initialized at startup.

```mermaid
graph TB
UI["Declarative UI (MaterialApp.router)"]
STATE["Riverpod Providers"]
APP["Functional Application Logic"]
DOMAIN["Domain Entities & Interfaces"]
INFRA["PlatformService Implementations"]
UI --> STATE
STATE --> APP
APP --> DOMAIN
DOMAIN --> INFRA
```

**Diagram sources**
- [lib/main.dart:34-46](file://lib/main.dart#L34-L46)
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

## Detailed Component Analysis

### Modular Design and Feature Isolation
- Dependency Rule: Dependencies point inward; domain depends on no outer layers.
- Module boundaries: A module is justified if it has a single reason to change, can be tested independently, exposes a small public API, and deletion does not break unrelated features.
- Feature isolation: Each feature is self-contained with domain, application, data, and presentation folders. Cross-feature communication occurs via shared state/providers or events, not direct imports.
- Shared kernel: Contains domain value objects, interface contracts, error types, constants, and configuration schemas; excludes business logic, UI, framework code, and side effects.
- Package granularity: Prefer 3–15 files per package; watch for mixed concerns beyond 16 files; split when exceeding 30 files.
- Interface boundaries: Define WHAT in domain; implement HOW in outer layers.

```mermaid
flowchart TD
Start(["Feature Module"]) --> SR["Single Reason to Change?"]
SR --> |No| Merge["Merge into parent/sibling"]
SR --> |Yes| Testable["Independent Testability?"]
Testable --> |No| Merge
Testable --> |Yes| PublicAPI["Clear Public API (2-5 exports)?"]
PublicAPI --> |No| Merge
PublicAPI --> |Yes| DeleteSafe["Deletion Breaks Others?"]
DeleteSafe --> |Yes| Merge
DeleteSafe --> |No| Proceed["Create Separate Module"]
```

**Diagram sources**
- [.agents/modular-design.md:23-38](file://.agents/modular-design.md#L23-L38)

**Section sources**
- [.agents/modular-design.md:3-124](file://.agents/modular-design.md#L3-L124)

### DRY Principles and Abstraction Discipline
- DRY targets knowledge duplication, not incidental similarity.
- Decision framework: Determine if repeated code reflects the same knowledge, apply the Rule of Three, assess if the pieces change together, and evaluate current pain.
- Do abstract for business rules, configuration, domain models, algorithms, and database schemas.
- Do not abstract for UI similarities, test setup, error handling in different contexts, DTOs mapping to different endpoints, or validation logic for different fields.
- Anti-patterns: God utilities, boolean-flag abstractions, and premature generics.
- AHA principle: Avoid hasty abstractions; wait until the third occurrence to understand the true pattern.
- Smell test: Favor abstractions that eliminate complexity, have a single-concept name, and uniformly serve all consumers.

```mermaid
flowchart TD
A["See repeated code"] --> B{"Same knowledge or similar syntax?"}
B --> |Similar syntax| Stop["Stop. Leave it."]
B --> |Same knowledge| C["Rule of Three?"]
C --> |No| Leave["Leave it."]
C --> |Yes| D{"Always change together?"}
D --> |Yes| Abstract["Abstract carefully"]
D --> |No| Keep["Keep separate"]
D --> |Unsure| E{"Causing real problems now?"}
E --> |Yes| Abstract
E --> |No| Leave
```

**Diagram sources**
- [.agents/dry-principles.md:18-37](file://.agents/dry-principles.md#L18-L37)

**Section sources**
- [.agents/dry-principles.md:1-142](file://.agents/dry-principles.md#L1-L142)

### Programming Paradigms and Layer Composition
- Core principle: Match paradigm to problem type.
- Decision matrix:
  - OOP for domain entities, service interfaces, infrastructure adapters, long-lived stateful services.
  - Functional for data transformations, calculations, state machines, validation, and mappings.
  - Reactive for asynchronous event streams, real-time data, UI state subscriptions, and coordinating multiple async sources.
  - Declarative for UI layout, configuration, and describing desired outputs.
- Integration rules: Paradigms coexist within a feature with clear boundaries; do not mix paradigms within a single function or class.
- Quick reference: Ask whether you describe UI, handle events over time, transform data, or model identity/lifecycle.

```mermaid
classDiagram
class Presentation {
+"Declarative UI"
}
class StateManagement {
+"Reactive Streams"
}
class ApplicationLogic {
+"Functional Reducers"
}
class Domain {
+"Entities & Interfaces"
}
class Infrastructure {
+"Adapters & Clients"
}
Presentation --> StateManagement
StateManagement --> ApplicationLogic
ApplicationLogic --> Domain
Domain --> Infrastructure
```

**Diagram sources**
- [.agents/paradigms.md:135-156](file://.agents/paradigms.md#L135-L156)

**Section sources**
- [.agents/paradigms.md:1-172](file://.agents/paradigms.md#L1-L172)

### Error Handling and Graceful Degradation
- Philosophy: Treat errors as expected outcomes; never silently crash, swallow without logging, or show raw messages.
- Classification: Network, Auth, Validation, Platform, AI Service, and Fatal categories with tailored handling.
- Structured error types: Sealed classes for domain failures; never pass raw exceptions across layers.
- Either pattern: Use Either<Failure, Success> for expected error paths; reserve exceptions for truly unexpected failures.
- Retry strategy: Backoff-based retries for transient errors; respect rate limits; avoid retry loops without bounds.
- Graceful degradation: Core timer must remain functional; non-critical services degrade without blocking the user.
- Logging and observability: Log contextually; ship warnings and errors; avoid logging sensitive data.
- User-facing patterns: Non-intrusive banners for transient errors, subtle indicators for degraded state, clear recovery screens for critical errors, and actionable permission prompts.

```mermaid
flowchart TD
S(["Error Occurs"]) --> Classify["Classify Error Type"]
Classify --> Recoverable{"Recoverable?"}
Recoverable --> |Yes| Retry["Retry with backoff or inform user"]
Recoverable --> |No| Degrade["Graceful degradation"]
Retry --> Present["Present user-friendly message"]
Degrade --> Present
Present --> Log["Log with context"]
Log --> End(["Handled"])
```

**Diagram sources**
- [.agents/error-handling.md:15-120](file://.agents/error-handling.md#L15-L120)

**Section sources**
- [.agents/error-handling.md:1-193](file://.agents/error-handling.md#L1-L193)
- [lib/core/domain/failures/failure.dart:5-36](file://lib/core/domain/failures/failure.dart#L5-L36)
- [lib/core/utils/either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

### Platform Integration and Reactive Bridge
- PlatformService interface abstracts window title, taskbar progress, tray tooltip/menu, and dynamic icon updates.
- WindowsPlatformService implements native integrations using window_manager, windows_taskbar, and tray_manager; includes robust error handling and resource cleanup.
- NoopPlatformService provides safe fallbacks for non-Windows platforms and tests.
- PlatformInitializer is a ConsumerWidget that activates platform sync on mount.
- platform_providers.dart wires Riverpod to reactively synchronize platform state with timer state, updating UI elements efficiently and skipping redundant renders.

```mermaid
sequenceDiagram
participant App as "PulseApp"
participant Init as "PlatformInitializer"
participant Prov as "platform_providers.dart"
participant State as "TimerState"
participant PS as "PlatformService"
App->>Init : Mount widget tree
Init->>Prov : ref.watch(platformSyncProvider)
Prov->>PS : updateWindowTitle(...)
Prov->>PS : updateTaskbarProgress(...)
Prov->>PS : updateTrayTooltip(...)
Prov->>PS : updateTrayMenu(...)
Prov->>PS : updateDynamicIcon(...) (when spec changes)
Note over Prov,PS : Listens to timerNotifierProvider and syncs on state changes
```

**Diagram sources**
- [lib/main.dart:34-46](file://lib/main.dart#L34-L46)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

**Section sources**
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [lib/core/platform/windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [lib/core/platform/noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [lib/core/platform/platform_initializer.dart:10-20](file://lib/core/platform/platform_initializer.dart#L10-L20)
- [lib/core/platform/platform_providers.dart:21-63](file://lib/core/platform/platform_providers.dart#L21-L63)

### Testing Strategy and Coverage Targets
- Philosophy: Test what matters; aim for 80–90% coverage on business logic; UI coverage is secondary.
- Priority:
  1) Domain logic (timer state machine, classifiers, selectors) — must be 100% covered
  2) Application use cases — 90%+
  3) Integration points — key paths tested
  4) Widget/UI — critical flows only
- Types:
  - Unit: fast, pure functions, state machines, data transformations; mock via interfaces.
  - Widget: behavior-focused, not pixel-perfection; test interactions and conditional rendering.
  - Integration: critical end-to-end flows on real devices/emulators; use test backends.
  - Golden: design system components and custom visuals; deliberate updates.
- PULSE-specific guidance: fake streams for biometrics, test every timer state transition, mock AI services, and test cross-device sync behavior.
- CI tiers: Fast PR checks, emulator/device farm runs, and security/performance scans on releases.

```mermaid
flowchart TD
Plan["Plan Test Coverage"] --> Unit["Unit Tests (business logic)"]
Plan --> Widget["Widget Tests (UI behavior)"]
Plan --> Integration["Integration Tests (critical flows)"]
Plan --> Golden["Golden Tests (design system)"]
Unit --> CI["CI Tiers"]
Widget --> CI
Integration --> CI
Golden --> CI
```

**Diagram sources**
- [.agents/testing.md:17-195](file://.agents/testing.md#L17-L195)

**Section sources**
- [.agents/testing.md:1-195](file://.agents/testing.md#L1-L195)

### Coding Standards and Naming Conventions
- Linting and analyzer enforce:
  - Missing returns and required parameters as errors
  - Prefer single quotes, avoid print statements
  - Prefer const constructors and declarations
  - Prefer final fields and locals
  - Sort child properties last
  - Avoid unnecessary lambdas and containers
  - Prefer expression function bodies
  - Use sized box for whitespace
  - Avoid using BuildContext synchronously
- Naming:
  - Name by what they do, not how they are implemented (e.g., BiometricProvider, not SynheartWearWrapper)
  - One module, one reason to change

**Section sources**
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [AGENTS.md:69-78](file://AGENTS.md#L69-L78)

### Architectural Decision-Making Criteria
- Dependencies point inward; domain logic never imports infrastructure, UI, or framework code.
- Favor composition over inheritance; prefer interfaces plus implementations.
- Optimize for change, not reuse; code that is easy to delete is better than code that is easy to reuse.
- Name things by what they do, not how they’re implemented.
- One module, one reason to change.

**Section sources**
- [AGENTS.md:69-78](file://AGENTS.md#L69-L78)

### CI/CD and Release Workflow
- Three-pipeline architecture:
  - PR gate: unit + widget + lint + analyze
  - Staging: unit + widget + integration (emulator) + golden + device farm
  - Production: all plus security scan and performance checks
- Secrets management in CI, branch strategy, quality gates, staged rollout, and post-deploy monitoring are covered in the CI/CD agent guide.

**Section sources**
- [.agents/testing.md:187-195](file://.agents/testing.md#L187-L195)
- [AGENTS.md:53-58](file://AGENTS.md#L53-L58)

### Code Review Guidelines and Refactoring Practices
- Review for dependency direction violations and feature boundary clarity.
- Enforce paradigm purity: do not mix paradigms within a single function/class.
- Evaluate abstractions using the AHA principle and smell test; default to duplication when uncertain.
- Ensure Either pattern is used for expected error paths; avoid exceptions for recoverable cases.
- Verify Riverpod providers are reactive and lifecycle-aware; avoid unnecessary subscriptions.
- Confirm platform services are properly abstracted and injected; test both Windows and fallback implementations.

**Section sources**
- [.agents/modular-design.md:77-91](file://.agents/modular-design.md#L77-L91)
- [.agents/paradigms.md:135-159](file://.agents/paradigms.md#L135-L159)
- [.agents/dry-principles.md:100-142](file://.agents/dry-principles.md#L100-L142)
- [.agents/error-handling.md:69-90](file://.agents/error-handling.md#L69-L90)
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)

### Team Collaboration Practices
- Load the appropriate agent sub-file for the current task to keep context lean.
- Use the shared kernel for cross-feature types and contracts.
- Document module boundaries in one-sentence descriptions.
- Maintain a consistent naming scheme and adhere to linter rules.

**Section sources**
- [AGENTS.md:9-78](file://AGENTS.md#L9-L78)
- [.agents/modular-design.md:123](file://.agents/modular-design.md#L123)

## Dependency Analysis
The platform synchronization layer demonstrates clean dependency management:
- Presentation (declarative UI) depends on state management (Riverpod).
- State management depends on application logic (timer state transitions).
- Application logic depends on domain (entities and interfaces).
- Domain interfaces depend on infrastructure implementations (PlatformService).

```mermaid
graph LR
UI["UI (Declarative)"] --> SM["State Management (Reactive)"]
SM --> AL["Application Logic (Functional)"]
AL --> DM["Domain (OOP)"]
DM --> IF["Infrastructure (OOP)"]
```

**Diagram sources**
- [.agents/paradigms.md:135-156](file://.agents/paradigms.md#L135-L156)

**Section sources**
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [lib/core/platform/platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)

## Performance Considerations
- Reactive streams should handle backpressure; use operators to combine, throttle, or sample streams.
- Avoid unnecessary renders by comparing specs and skipping redundant updates.
- Keep unit tests fast; integration tests can be slower and run less frequently.
- Minimize coupling to reduce churn during refactoring; favor small, focused modules.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Silent failures: Ensure all catch blocks log errors and surface user-friendly messages.
- Raw error messages: Map failures to localized, actionable strings in the presentation layer.
- Infinite retries: Implement bounded retry with exponential backoff and respect rate limits.
- Memory leaks: Verify subscriptions are canceled and resources are disposed; confirm cleanup in platform services.
- Permission denials: Provide clear guidance and deep links to OS settings; degrade gracefully without blocking core functionality.

**Section sources**
- [.agents/error-handling.md:172-193](file://.agents/error-handling.md#L172-L193)
- [lib/core/platform/windows_platform_service.dart:133-152](file://lib/core/platform/windows_platform_service.dart#L133-L152)

## Conclusion
By adhering to DRY, modular design, functional programming, and robust error handling, the project maintains clarity, testability, and resilience. The agent-driven guidelines provide practical, context-aware advice for development, testing, and CI/CD. Following these practices ensures consistent code quality, predictable behavior, and smooth collaboration across teams.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Good vs. Bad Code Patterns
- Good: Pure reducer functions for state machines, sealed failure types with Either, Riverpod providers for reactive synchronization, and interface-based dependency inversion.
- Bad: God utilities, boolean-flag abstractions, mixing paradigms within functions, swallowing exceptions without logging, and violating dependency direction.

**Section sources**
- [.agents/paradigms.md:65-83](file://.agents/paradigms.md#L65-L83)
- [.agents/error-handling.md:69-90](file://.agents/error-handling.md#L69-L90)
- [lib/core/platform/platform_providers.dart:30-62](file://lib/core/platform/platform_providers.dart#L30-L62)
- [.agents/dry-principles.md:61-97](file://.agents/dry-principles.md#L61-L97)

### Decision Frameworks for Architectural Choices
- Modular boundaries: Single reason to change, independent testability, small public API, and non-breaking deletions.
- Paradigm selection: Describe UI? Declarative. Handle events over time? Reactive. Transform data? Functional. Model identity/lifecycle? OOP.
- Error handling: Classify, use Either, retry with backoff, and degrade gracefully.

**Section sources**
- [.agents/modular-design.md:23-38](file://.agents/modular-design.md#L23-L38)
- [.agents/paradigms.md:162-172](file://.agents/paradigms.md#L162-L172)
- [.agents/error-handling.md:15-120](file://.agents/error-handling.md#L15-L120)