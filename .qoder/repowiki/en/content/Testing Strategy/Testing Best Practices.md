# Testing Best Practices

<cite>
**Referenced Files in This Document**
- [.agents/testing.md](file://.agents/testing.md)
- [pubspec.yaml](file://pubspec.yaml)
- [test/widget_test.dart](file://test/widget_test.dart)
- [test/features/timer/domain/entities/timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [test/features/timer/domain/logic/timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [test/features/timer/presentation/widgets/timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)
- [test/features/settings/domain/entities/user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [test/core/utils/time_format_test.dart](file://test/core/utils/time_format_test.dart)
- [test/core/platform/dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [test/core/platform/icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [test/core/domain/value_objects/duration_minutes_test.dart](file://test/core/domain/value_objects/duration_minutes_test.dart)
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
This document consolidates testing best practices for the Ultradian Timer project. It explains the testing philosophy, test organization, naming conventions, assertion patterns, and strategies for unit, widget, and integration tests. It also covers asynchronous operations, error handling, edge cases, test environment setup, mocking, isolation, continuous integration tiers, and debugging techniques. The guidance is grounded in the project’s existing test suite and agent-driven testing guidelines.

## Project Structure
The test suite is organized by feature and core domains, with dedicated folders for timer logic, settings, platform integrations, and utilities. The top-level placeholder indicates that all tests live under the test/ directory.

- Top-level placeholder confirming test location:
  - [test/widget_test.dart:1-3](file://test/widget_test.dart#L1-L3)

- Example folder structure and representative tests:
  - Timer domain entities and reducers:
    - [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
    - [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
  - Timer presentation widgets:
    - [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
  - Settings domain entities:
    - [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
  - Core utilities:
    - [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)
  - Platform integrations:
    - [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
    - [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
  - Value objects and failures:
    - [test/core/domain/value_objects/duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)

**Section sources**
- [test/widget_test.dart:1-3](file://test/widget_test.dart#L1-L3)
- [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
- [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [test/core/domain/value_objects/duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)

## Core Components
This section outlines the testing methodology and conventions used across the project, aligned with the agent guidelines.

- Testing philosophy and coverage targets:
  - Prioritize confidence over absolute coverage; aim for 80–90% on domain/application logic, with UI coverage as secondary.
  - Priority order: domain logic (100%), orchestration and error paths (90%+), integration points (key paths), widget/UI (critical flows only).

- Test types and rules:
  - Unit tests: isolated functions/classes, fast, no I/O/network/fs/platform channels; mock via interfaces; one assertion per test is ideal.
  - Widget tests: behavior-focused, not pixel-perfect; use Riverpod overrides or DI; avoid testing framework behavior.
  - Integration tests: end-to-end flows on real devices/emulators; run on staging/main triggers; use test backends/mocks.
  - Golden tests: snapshot UI for design system/custom visuals; set FLUTTER_TEST_FONT in CI; update deliberately.

- Test naming convention:
  - Pattern: "[unit under test] [scenario] [expected result]"
  - Examples:
    - Timer reducer transitions
    - Recovery selection under biometric conditions
    - Provider emission timing

- What NOT to test:
  - Flutter framework behavior, third-party internals, trivial getters/setters, generated code, AI response content.

- CI test tiers:
  - PR commits: unit + widget + lint + analyze (< 5 min)
  - Push to develop: unit + widget + integration (emulator) (< 15 min)
  - Push to staging: all + golden + device farm (< 30 min)
  - Push to main: all + security + performance (< 45 min)

**Section sources**
- [.agents/testing.md:1-195](file://.agents/testing.md#L1-L195)

## Architecture Overview
The testing architecture follows a layered approach:
- Domain logic tests validate pure functions and state machines.
- Presentation widget tests validate UI behavior and rendering.
- Platform integration tests validate OS-level features (icons, menus, FFI).
- Utilities and value objects tests validate formatting and validation logic.

```mermaid
graph TB
subgraph "Unit Tests"
UT_Timer["Timer Reducer Tests"]
UT_State["Timer State Tests"]
UT_Settings["User Settings Tests"]
UT_ValueObj["Duration Value Object Tests"]
UT_Utils["Time Format Tests"]
end
subgraph "Widget Tests"
WT_Display["Timer Display Widget Tests"]
end
subgraph "Platform Integration Tests"
PT_IconSpec["Icon Render Spec Tests"]
PT_DynamicIcon["Dynamic Icon Renderer Tests"]
end
UT_Timer --> UT_State
UT_Timer --> UT_ValueObj
UT_Settings --> UT_ValueObj
WT_Display --> UT_State
PT_IconSpec --> UT_State
PT_DynamicIcon --> PT_IconSpec
```

**Diagram sources**
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
- [test/core/domain/value_objects/duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)
- [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)
- [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)

## Detailed Component Analysis

### Timer State Machine Tests
These tests validate the deterministic state transitions of the timer, ensuring correctness across all states and events.

- Key behaviors validated:
  - Initial state creation and customization
  - Equality semantics and copyWith preservation
  - All state transitions for each event (start, pause, resume, tick, skip, reset)
  - Edge cases (transition at boundaries, accumulated sessions)

```mermaid
flowchart TD
Start(["Idle"]) --> StartEvt{"Start?"}
StartEvt --> |Yes| Focus["Focusing<br/>remaining = focus"]
StartEvt --> |No| IdleStay["Idle (no change)"]
Focus --> TickEvt{"Tick?"}
TickEvt --> |Yes| TickDec["remaining - 1"]
TickDec --> AtOne{"remaining == 1?"}
AtOne --> |Yes| Break["BreakTime<br/>remaining = break"]
AtOne --> |No| Focus
Focus --> PauseEvt{"Pause?"}
PauseEvt --> |Yes| Paused["Paused"]
Focus --> SkipEvt{"Skip?"}
SkipEvt --> |Yes| Break
Focus --> ResetEvt{"Reset?"}
ResetEvt --> |Yes| Idle["Idle"]
Paused --> ResumeEvt{"Resume?"}
ResumeEvt --> |Yes| Focus
ResumeEvt --> |No| Paused
Break --> TickEvt2{"Tick?"}
TickEvt2 --> |Yes| TickDec2["remaining - 1"]
TickDec2 --> AtEnd{"remaining == 1?"}
AtEnd --> |Yes| Completed["Completed<br/>sessions++"]
AtEnd --> |No| Break
Break --> SkipEvt2{"Skip?"}
SkipEvt2 --> |Yes| Idle
Completed --> StartEvt3{"Start?"}
StartEvt3 --> |Yes| Focus
```

**Diagram sources**
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)

**Section sources**
- [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)

### Timer Display Widget Tests
Widget tests validate rendering behavior and text output for various remaining times and statuses.

- Assertion pattern:
  - Render widget inside a themed scaffold
  - Pump and assert presence of formatted time strings

- Coverage:
  - Multiple time formats: MM:SS, edge cases like 00:00 and 00:01

**Section sources**
- [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)

### Settings Entity Tests
These tests validate defaults, equality, copyWith, and JSON serialization/deserialization.

- Assertion pattern:
  - Equality and inequality checks
  - copyWith preserves unchanged fields
  - JSON roundtrip preserves values and applies defaults

**Section sources**
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)

### Utility and Value Object Tests
- Time formatting tests validate conversion from seconds to MM:SS strings across ranges.
- Duration value object tests validate bounds and failure messages.

**Section sources**
- [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)
- [test/core/domain/value_objects/duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)

### Platform Integration Tests
- Icon render spec tests validate color, dimming, progress computation, and display text formatting derived from timer state.
- Dynamic icon renderer tests validate PNG generation, magic bytes, dimensions, and determinism across specs.

```mermaid
sequenceDiagram
participant Test as "Icon Render Spec Tests"
participant Spec as "buildIconSpec()"
participant State as "TimerState"
participant Colors as "AppColors"
Test->>State : "Construct state with status and timings"
Test->>Spec : "Call buildIconSpec(state)"
Spec->>Colors : "Resolve phase color"
Spec-->>Test : "IconRenderSpec {color, dimmed, progress, text}"
Test->>Test : "Assert color, dimmed flag, progress, displayText"
```

**Diagram sources**
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)

**Section sources**
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)

## Dependency Analysis
Testing dependencies and tools used in the project:

- Core testing stack:
  - flutter_test SDK
  - mocktail for mocking
  - Riverpod generator and annotations for DI overrides in tests

- Toolchain evidence:
  - [pubspec.yaml:25-34](file://pubspec.yaml#L25-L34)

```mermaid
graph LR
FlutterTest["flutter_test (SDK)"]
Mocktail["mocktail"]
RiverpodGen["riverpod_generator"]
Freezed["freezed"]
JsonSer["json_serializable"]
FlutterTest --> Tests["All Test Suites"]
Mocktail --> Tests
RiverpodGen --> Tests
Freezed --> Tests
JsonSer --> Tests
```

**Diagram sources**
- [pubspec.yaml:25-34](file://pubspec.yaml#L25-L34)

**Section sources**
- [pubspec.yaml:25-34](file://pubspec.yaml#L25-L34)

## Performance Considerations
- Keep unit tests fast (< 1 second total suite) by avoiding I/O, network, fs, and platform channels.
- Prefer deterministic tests for UI; avoid expensive golden comparisons unless necessary.
- Use targeted integration tests on emulator/device; batch them for staging/main to manage CI time budgets.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Asynchronous operations:
  - For streams and timers, use pump and pumpAndSettle to advance time and render updates.
  - Validate widget behavior after pump to ensure UI reflects state changes.

- Error handling and edge cases:
  - Validate boundary conditions (e.g., remaining == 0 or == 1) and state transitions.
  - For value objects, assert Left/Right outcomes and meaningful failure messages.

- Determinism and flakiness:
  - Use mocks and deterministic inputs; avoid relying on real-time or external systems.
  - For platform rendering, assert on byte-level characteristics (magic bytes, dimensions) to ensure reproducibility.

- Debugging techniques:
  - Add temporary prints or logs within tests to inspect intermediate states.
  - Use small, incremental assertions to localize failures quickly.

**Section sources**
- [.agents/testing.md:105-138](file://.agents/testing.md#L105-L138)
- [test/features/timer/domain/logic/timer_reducer_test.dart:266-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L266-L318)
- [test/core/platform/dynamic_icon_renderer_test.dart:43-108](file://test/core/platform/dynamic_icon_renderer_test.dart#L43-L108)

## Conclusion
The Ultradian Timer project employs a disciplined testing approach emphasizing domain logic coverage, behavior-focused widget tests, and pragmatic integration strategies. By adhering to the naming convention, assertion patterns, and CI tiers outlined here, contributors can maintain high-quality, readable, and reliable tests across the codebase.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Test Organization Patterns
- Organize tests by feature and core domain folders mirroring the source tree.
- Group related tests using describe/group blocks and keep setup/teardown scoped appropriately.

**Section sources**
- [.agents/testing.md:141-158](file://.agents/testing.md#L141-L158)

### Continuous Integration Testing Approaches
- Tiered CI runs:
  - PR: unit + widget + lint + analyze
  - develop: unit + widget + integration (emulator)
  - staging: all + golden + device farm
  - main: all + security + performance

**Section sources**
- [.agents/testing.md:187-195](file://.agents/testing.md#L187-L195)