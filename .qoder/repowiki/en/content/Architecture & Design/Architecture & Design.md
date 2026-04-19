# Architecture & Design

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [pubspec.yaml](file://pubspec.yaml)
- [README.md](file://README.md)
- [modular-design.md](file://.agents/modular-design.md)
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
This document describes the architecture and design of the Ultradian Timer system (“PULSE”). It focuses on the layered architecture separating presentation, domain, and infrastructure concerns; the MVVM pattern with Riverpod state management; the Strategy pattern for platform abstraction; and the Observer pattern for reactive updates. It also documents core design principles such as immutability, functional programming concepts, and clean separation of concerns, along with system context diagrams, technology stack rationale, and cross-cutting concerns like state management, navigation, and platform integration.

## Project Structure
The project follows a Flutter application layout with a clear separation of concerns:
- Entry point initializes platform services and Riverpod providers, then mounts the app with routing and theming.
- The application is structured around three primary areas: core, features, and routing. While the directories are not present in the current snapshot, the modular design agent outlines a disciplined package structure and dependency direction enforcement.

```mermaid
graph TB
subgraph "Application Layer"
A["lib/main.dart<br/>App bootstrap and provider wiring"]
B["lib/routing/<...><br/>Router config"]
C["lib/core/<...><br/>Shared domain and platform abstractions"]
D["lib/features/<...><br/>Feature modules (not present in snapshot)"]
end
subgraph "Platform Layer"
E["WindowsPlatformService<br/>(Strategy impl)"]
F["NoopPlatformService<br/>(Strategy impl)"]
end
A --> B
A --> C
A --> D
A --> E
A --> F
```

**Diagram sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [modular-design.md:77-90](file://.agents/modular-design.md#L77-L90)

## Core Components
- Application bootstrap and provider wiring:
  - Initializes platform-specific services and Riverpod overrides.
  - Ensures platform manager initialization on supported platforms.
  - Mounts the app with Material router, theme, and platform initializer wrapper.
- Routing:
  - Uses a router configuration for navigation.
- Theme:
  - Applies a dark theme at startup.
- Platform abstraction:
  - Strategy pattern selects a platform service implementation based on runtime platform.
  - Overrides Riverpod provider with the selected implementation.

Key implementation references:
- [main.dart:14-32](file://lib/main.dart#L14-L32) — Bootstrap and provider override
- [main.dart:34-46](file://lib/main.dart#L34-L46) — App shell with router and theme
- [pubspec.yaml:9-24](file://pubspec.yaml#L9-L24) — Dependencies including Riverpod, GoRouter, and platform packages

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [pubspec.yaml:9-24](file://pubspec.yaml#L9-L24)

## Architecture Overview
The system adopts a layered architecture:
- Presentation layer: UI widgets, view models, and Riverpod providers.
- Domain layer: Entities, value objects, and business logic contracts.
- Infrastructure layer: Platform integrations, persistence, and external services.

```mermaid
graph TB
subgraph "Presentation"
P1["Widgets"]
P2["ViewModels (Riverpod)"]
P3["Navigation (GoRouter)"]
end
subgraph "Domain"
D1["Entities"]
D2["Value Objects"]
D3["Contracts (Interfaces)"]
end
subgraph "Infrastructure"
I1["Platform Services (Strategy)"]
I2["Persistence (SharedPreferences)"]
I3["System Integration (Tray, Taskbar)"]
end
P1 --> P2
P2 --> D1
P2 --> D2
P2 --> D3
D3 --> I1
P3 --> P2
I2 --> P2
I3 --> I1
```

**Diagram sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [pubspec.yaml:9-24](file://pubspec.yaml#L9-L24)

## Detailed Component Analysis

### MVVM with Riverpod State Management
- View models are implemented as Riverpod providers, enabling immutable state updates and reactive UI.
- Observables are achieved via Riverpod’s reactive streams and state listeners.
- Navigation is handled by the router configuration, decoupled from view models.

```mermaid
sequenceDiagram
participant UI as "Widget"
participant VM as "ViewModel (Riverpod)"
participant S as "State"
participant R as "Router"
UI->>VM : "User action"
VM->>S : "Emit immutable state update"
S-->>UI : "Rebuild with new state"
UI->>R : "Navigate on state change"
R-->>UI : "Route updated"
```

[No sources needed since this diagram shows conceptual workflow, not actual code structure]

**Section sources**
- [pubspec.yaml:13-15](file://pubspec.yaml#L13-L15)

### Strategy Pattern for Platform Abstraction
- A platform service interface is defined in the core layer.
- Concrete implementations exist for Windows and a no-op fallback.
- The Strategy is selected at runtime and injected via Riverpod provider override.

```mermaid
classDiagram
class PlatformService {
<<interface>>
+initialize()
}
class WindowsPlatformService {
+initialize()
}
class NoopPlatformService {
+initialize()
}
PlatformService <|.. WindowsPlatformService
PlatformService <|.. NoopPlatformService
```

**Diagram sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)

**Section sources**
- [main.dart:17-19](file://lib/main.dart#L17-L19)

### Observer Pattern for Reactive Updates
- Riverpod providers expose state updates reactively to widgets.
- Observers subscribe to provider streams to trigger UI rebuilds.
- Functional programming concepts support immutable updates and pure transformations.

```mermaid
flowchart TD
Start(["State Change Trigger"]) --> Compute["Compute New Immutable State"]
Compute --> Emit["Emit to Observers"]
Emit --> Rebuild["Widgets Rebuild with New State"]
Rebuild --> End(["UI Updated"])
```

[No sources needed since this diagram shows conceptual workflow, not actual code structure]

**Section sources**
- [pubspec.yaml:17](file://pubspec.yaml#L17)

### Cross-Cutting Concerns
- State management: Riverpod providers encapsulate state and side effects, ensuring predictable updates.
- Navigation: Router configuration centralizes navigation logic, keeping views stateless.
- Platform integration: Strategy pattern isolates platform-specific behavior behind a unified interface.

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [pubspec.yaml:13-23](file://pubspec.yaml#L13-L23)

## Dependency Analysis
The dependency graph emphasizes clean separation and inversion of control:

```mermaid
graph LR
A["lib/main.dart"] --> B["routing/app_router.dart"]
A --> C["core/platform/platform_initializer.dart"]
A --> D["core/platform/platform_providers.dart"]
A --> E["core/platform/windows_platform_service.dart"]
A --> F["core/platform/noop_platform_service.dart"]
A --> G["core/theme/app_theme.dart"]
A --> H["flutter_riverpod"]
A --> I["go_router"]
A --> J["window_manager"]
```

**Diagram sources**
- [main.dart:12-12](file://lib/main.dart#L12-L12)
- [main.dart:17-19](file://lib/main.dart#L17-L19)
- [pubspec.yaml:9-24](file://pubspec.yaml#L9-L24)

**Section sources**
- [main.dart:12-12](file://lib/main.dart#L12-L12)
- [main.dart:17-19](file://lib/main.dart#L17-L19)
- [pubspec.yaml:9-24](file://pubspec.yaml#L9-L24)

## Performance Considerations
- Prefer immutable state updates to enable efficient rebuilds and minimize unnecessary widget refreshes.
- Use Riverpod selectors and family providers judiciously to avoid excessive recomputation.
- Keep platform-specific logic isolated to reduce overhead and improve testability.
- Leverage functional programming concepts to compose pure transformations and side-effect boundaries.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Provider not initialized:
  - Verify platform service selection and provider override in the bootstrap.
  - Confirm window manager initialization for supported platforms.
- Navigation issues:
  - Ensure router configuration is passed to the app and routes are defined.
- Theme inconsistencies:
  - Confirm theme application at the app level and verify platform-specific styling.

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)
- [main.dart:34-46](file://lib/main.dart#L34-L46)

## Conclusion
The Ultradian Timer system employs a layered architecture with clear separation between presentation, domain, and infrastructure. The MVVM pattern with Riverpod enables reactive, immutable state management, while the Strategy pattern cleanly abstracts platform differences. The Observer pattern underpins UI updates through Riverpod’s reactive providers. The modular design agent enforces dependency direction and package boundaries, supporting maintainability and scalability. The technology stack balances productivity, cross-platform capabilities, and platform integration.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices
- Technology stack rationale:
  - Flutter for cross-platform UI and performance.
  - Riverpod for scalable, testable state management.
  - GoRouter for declarative navigation.
  - Functional programming libraries to support immutability and purity.
  - Platform packages for native integrations (Windows tray/taskbar/window management).

**Section sources**
- [pubspec.yaml:9-24](file://pubspec.yaml#L9-L24)
- [README.md:1-18](file://README.md#L1-L18)