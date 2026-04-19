# Testing Strategy

<cite>
**Referenced Files in This Document**
- [widget_test.dart](file://test/widget_test.dart)
- [duration_minutes_test.dart](file://test/core/domain/value_objects/duration_minutes_test.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [timer_title_formatter_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
- [time_format_test.dart](file://test/core/utils/time_format_test.dart)
- [testing.md](file://.agents/testing.md)
- [main.dart](file://lib/main.dart)
- [pubspec.yaml](file://pubspec.yaml)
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
This document describes the testing strategy for the Ultradian Timer application. It focuses on unit testing for domain logic, widget testing patterns, and platform-specific testing considerations. It explains the test structure organized by features, mock strategies for platform services, and testing of state management components. It also covers examples of testing timer state transitions, settings persistence, and UI interactions, along with best practices, coverage targets, continuous integration tiers, performance testing, integration testing, and debugging techniques.

## Project Structure
The test suite is organized by feature and domain areas:
- Core domain and platform tests under test/core/
- Feature-specific tests under test/features/
- A placeholder file test/widget_test.dart indicates that all tests live under test/features/ and test/core/

```mermaid
graph TB
subgraph "Test Root"
TRoot["test/"]
end
subgraph "Core Tests (test/core/)"
CoreDomain["domain/"]
CorePlatform["platform/"]
CoreUtils["utils/"]
end
subgraph "Feature Tests (test/features/)"
FTimer["timer/"]
FSettings["settings/"]
end
TRoot --> CoreDomain
TRoot --> CorePlatform
TRoot --> CoreUtils
TRoot --> FTimer
TRoot --> FSettings
```

**Diagram sources**
- [widget_test.dart:1-3](file://test/widget_test.dart#L1-L3)

**Section sources**
- [widget_test.dart:1-3](file://test/widget_test.dart#L1-L3)

## Core Components
This section outlines the primary testing components and their roles:
- Domain logic tests validate pure functions and immutable entities (e.g., timer state machine, value objects).
- Widget tests validate UI behavior and interactions for timer controls and displays.
- Platform-specific tests validate cross-platform integrations (icons, tray menu, window title formatting, Windows FFI).

Key examples:
- Timer state machine transitions and equality semantics.
- Timer reducer behavior across all states and events.
- Settings entity JSON serialization and equality.
- Widget behaviors for controls and display rendering.
- Platform icon rendering, tray menu construction, and Windows ICO wrapping.

**Section sources**
- [timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- [timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
- [timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)
- [timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
- [dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [timer_title_formatter_test.dart:1-65](file://test/core/platform/timer_title_formatter_test.dart#L1-L65)
- [windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)

## Architecture Overview
The testing architecture emphasizes:
- Feature-based organization for maintainability.
- Pure unit tests for domain logic and platform utilities.
- Widget tests for UI behavior with minimal rendering concerns.
- Platform service abstractions enabling easy mocking.

```mermaid
graph TB
subgraph "Application Runtime"
AppMain["lib/main.dart<br/>Platform service selection"]
end
subgraph "Test Layer"
UTDomain["Unit Tests<br/>Domain logic, value objects, reducers"]
UTPlatform["Unit Tests<br/>Platform utilities, FFIs"]
UTWidgets["Widget Tests<br/>Timer controls, displays"]
end
AppMain --> UTDomain
AppMain --> UTPlatform
AppMain --> UTWidgets
```

**Diagram sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)

**Section sources**
- [main.dart:14-32](file://lib/main.dart#L14-L32)

## Detailed Component Analysis

### Timer State Machine Testing
The timer reducer is a pure function mapping (State, Event) → State. Tests cover:
- Idle transitions and invariants.
- Focus and break phases with tick decrement behavior and boundary conditions.
- Pause/resume semantics across states.
- Skip and reset behaviors.
- Full session cycle progression and session counting.

```mermaid
sequenceDiagram
participant Test as "Reducer Test"
participant State as "TimerState"
participant Reducer as "timerReducer"
Test->>State : "Create initial state"
Test->>Reducer : "Apply TimerEvent.start"
Reducer-->>Test : "State.status == focusing"
Test->>Reducer : "Repeated TimerEvent.tick until end"
Reducer-->>Test : "State.status == breakTime"
Test->>Reducer : "TimerEvent.skip"
Reducer-->>Test : "State.status == idle, completedSessions incremented"
```

**Diagram sources**
- [timer_reducer_test.dart:16-47](file://test/features/timer/domain/logic/timer_reducer_test.dart#L16-L47)
- [timer_reducer_test.dart:159-171](file://test/features/timer/domain/logic/timer_reducer_test.dart#L159-L171)
- [timer_reducer_test.dart:178-183](file://test/features/timer/domain/logic/timer_reducer_test.dart#L178-L183)

**Section sources**
- [timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)

### Timer Controls Widget Testing
Widget tests validate:
- Visibility of action buttons per timer status.
- Correct invocation of callbacks when buttons are tapped.

```mermaid
sequenceDiagram
participant Tester as "WidgetTester"
participant Controls as "TimerControls"
participant Callback as "onStart/onPause/onResume"
Tester->>Controls : "Render with status=focusing"
Controls-->>Tester : "Displays Pause button"
Tester->>Controls : "Tap Pause"
Controls->>Callback : "onPause()"
Callback-->>Tester : "Assertion confirms callback executed"
```

**Diagram sources**
- [timer_controls_test.dart:81-97](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L81-L97)
- [timer_controls_test.dart:99-115](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L99-L115)

**Section sources**
- [timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)

### Timer Display Widget Testing
Widget tests validate:
- Correct rendering of MM:SS strings for various remaining seconds.
- Edge cases like zero seconds and single-digit seconds.

```mermaid
flowchart TD
Start(["Render TimerDisplay"]) --> CheckZero{"remainingSeconds == 0?"}
CheckZero --> |Yes| ExpectZero["Expect '00:00'"]
CheckZero --> |No| CheckBelowMin{"< 60 seconds?"}
CheckBelowMin --> |Yes| ExpectSecs[["Expect ':SS' with padding"]]
CheckBelowMin --> |No| ExpectMins["Expect 'MM:SS'"]
ExpectZero --> End(["Done"])
ExpectSecs --> End
ExpectMins --> End
```

**Diagram sources**
- [timer_display_test.dart:14-51](file://test/features/timer/presentation/widgets/timer_display_test.dart#L14-L51)

**Section sources**
- [timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)

### Settings Persistence Testing
Settings are modeled as an immutable entity with JSON serialization. Tests cover:
- Default values align with timer defaults.
- Equality semantics.
- copyWith behavior.
- JSON serialization/deserialization roundtrip with defaults.

```mermaid
flowchart TD
CreateDefault["Create UserSettings()"] --> Defaults["Verify defaults"]
Defaults --> Custom["Create UserSettings(custom)"]
Custom --> Equality["Equality vs default"]
Equality --> CopyWith["copyWith preserves others"]
CopyWith --> Json["toJson/fromJson roundtrip"]
Json --> DefaultsAgain["fromJson with empty map uses defaults"]
```

**Diagram sources**
- [user_settings_test.dart:9-39](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L39)
- [user_settings_test.dart:49-63](file://test/features/settings/domain/entities/user_settings_test.dart#L49-L63)

**Section sources**
- [user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)

### Platform-Specific Testing
Platform utilities are tested for correctness and determinism:
- Dynamic icon renderer produces valid PNG bytes and specific dimensions.
- Icon render spec builder computes color, dimming, progress, and display text consistently.
- Window title formatter composes strings based on status and remaining time.
- Tray menu builder constructs platform menu items per status.
- Windows ICO wrapper validates structural correctness of the ICO container.

```mermaid
graph LR
Spec["IconRenderSpec"] --> Renderer["renderIconPng"]
Renderer --> PNG["Valid PNG bytes"]
Spec --> Title["formatWindowTitle"]
Title --> WinTitle["Window title string"]
Spec --> Tray["buildTrayMenu"]
Tray --> MenuItems["Platform menu items"]
PNG --> ICO["wrapPngInIco"]
ICO --> ICOBytes["ICO bytes"]
```

**Diagram sources**
- [icon_render_spec_test.dart:22-134](file://test/core/platform/icon_render_spec_test.dart#L22-L134)
- [timer_title_formatter_test.dart:17-56](file://test/core/platform/timer_title_formatter_test.dart#L17-L56)
- [tray_menu_builder_test.dart:10-91](file://test/core/platform/tray_menu_builder_test.dart#L10-L91)
- [dynamic_icon_renderer_test.dart:42-108](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L108)
- [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64)

**Section sources**
- [icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [timer_title_formatter_test.dart:1-65](file://test/core/platform/timer_title_formatter_test.dart#L1-L65)
- [tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- [dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)

### Value Objects and Utilities Testing
Value object validation and utility functions:
- DurationMinutes.create validates bounds and failure messages.
- Time formatting utility produces consistent MM:SS strings.

**Section sources**
- [duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)
- [time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)

## Dependency Analysis
Testing relies on:
- Flutter’s testing framework for unit and widget tests.
- Riverpod for dependency injection and provider overrides in tests.
- Platform service abstractions enabling platform-specific implementations and mocks.

```mermaid
graph TB
FlutterTest["flutter_test"] --> UTDomain["Unit Tests"]
FlutterTest --> UTWidgets["Widget Tests"]
Riverpod["flutter_riverpod"] --> UTWidgets
Riverpod --> UTDomain
PlatformAbstraction["Platform service abstractions"] --> UTPlatform["Platform Tests"]
PlatformAbstraction --> UTWidgets
```

**Diagram sources**
- [pubspec.yaml:25-33](file://pubspec.yaml#L25-L33)

**Section sources**
- [pubspec.yaml:25-33](file://pubspec.yaml#L25-L33)

## Performance Considerations
- Keep unit tests fast (< 1 second total) by avoiding I/O, network, and platform channels.
- Prefer deterministic computations and pure functions for state machines and utilities.
- Use targeted widget tests focusing on behavior rather than visual permutations.
- Offload heavy platform interactions to integration tests or CI tiers.

## Troubleshooting Guide
Common issues and resolutions:
- Widget tests failing due to missing theme or scaffolding: wrap widgets in MaterialApp with a theme as shown in existing tests.
- Platform tests relying on external binaries: stub or fake platform calls; validate structural outputs (e.g., PNG/ICO bytes).
- State machine tests flaky due to timing: simulate discrete events deterministically and assert immediate state transitions.
- Settings deserialization failures: ensure JSON keys match expectations and defaults are applied when keys are missing.

**Section sources**
- [timer_controls_test.dart:8-11](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L8-L11)
- [user_settings_test.dart:49-63](file://test/features/settings/domain/entities/user_settings_test.dart#L49-L63)

## Conclusion
The testing strategy prioritizes confidence in critical paths: domain logic and state machines receive the highest coverage, while widget and platform tests validate essential behaviors. The feature-based organization, combined with clear mock strategies and deterministic validations, ensures maintainable and reliable tests across platforms.

## Appendices

### Testing Best Practices
- Target 80–90% coverage on domain and application logic; UI coverage is secondary.
- Favor behavior-driven tests over visual regression for widgets.
- Keep assertions focused and meaningful; avoid trivial checks.
- Use Riverpod overrides to inject mocks for platform services in widget tests.

**Section sources**
- [.agents/testing.md:5-14](file://.agents/testing.md#L5-L14)
- [.agents/testing.md:162-174](file://.agents/testing.md#L162-L174)

### Continuous Integration Testing
CI tiers and recommended test sets:
- PR commits: Unit + Widget + Lint + Analyze (< 5 minutes).
- Push to develop: Unit + Widget + Integration (emulator) (< 15 minutes).
- Push to staging: All + Golden + Device farm (< 30 minutes).
- Push to main: All + Security scan + Performance (< 45 minutes).

**Section sources**
- [.agents/testing.md:187-195](file://.agents/testing.md#L187-L195)

### Example Test Scenarios Index
- Timer state transitions: [timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- Settings persistence: [user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
- UI interactions (controls): [timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)
- UI interactions (display): [timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
- Platform icon rendering: [dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- Tray menu construction: [tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- Windows ICO wrapping: [windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)