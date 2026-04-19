# Testing Guidelines

<cite>
**Referenced Files in This Document**
- [AGENTS.md](file://AGENTS.md)
- [.agents/testing.md](file://.agents/testing.md)
- [test/widget_test.dart](file://test/widget_test.dart)
- [test/core/domain/value_objects/duration_minutes_test.dart](file://test/core/domain/value_objects/duration_minutes_test.dart)
- [test/features/timer/domain/entities/timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [test/features/timer/domain/logic/timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
- [test/features/timer/presentation/widgets/timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [test/features/timer/presentation/widgets/timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)
- [test/features/settings/domain/entities/user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [test/core/platform/dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [test/core/platform/icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [test/core/platform/timer_title_formatter_test.dart](file://test/core/platform/timer_title_formatter_test.dart)
- [test/core/platform/tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)
- [test/core/platform/windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
- [test/core/utils/time_format_test.dart](file://test/core/utils/time_format_test.dart)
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
This document provides comprehensive testing guidelines for the Ultradian Timer project. It explains the testing pyramid implementation, unit, widget, and integration testing approaches, and documents how the project tests timer state machines, platform integrations, and settings persistence. It also covers Riverpod testing patterns, widget testing patterns, and cross-platform considerations. The guidance is grounded in the repository’s existing tests and official testing philosophy.

## Project Structure
The test suite is organized by feature and core domains, with dedicated subfolders for timer, settings, and platform utilities. The top-level test runner file indicates that all tests live under test/features and test/core.

```mermaid
graph TB
subgraph "Root"
WT["test/widget_test.dart"]
end
subgraph "Core"
subgraph "Domain"
DOV["value_objects/duration_minutes_test.dart"]
end
subgraph "Platform"
DIR["dynamic_icon_renderer_test.dart"]
IRS["icon_render_spec_test.dart"]
TTF["timer_title_formatter_test.dart"]
TMB["tray_menu_builder_test.dart"]
WIF["windows_icon_ffi_test.dart"]
end
subgraph "Utils"
TF["time_format_test.dart"]
end
end
subgraph "Features"
subgraph "Timer"
subgraph "Domain"
TSE["entities/timer_state_test.dart"]
TRD["logic/timer_reducer_test.dart"]
end
subgraph "Presentation"
TC["widgets/timer_controls_test.dart"]
TD["widgets/timer_display_test.dart"]
end
end
subgraph "Settings"
subgraph "Domain"
US["entities/user_settings_test.dart"]
end
end
end
WT --> |"All tests live here"| Core
WT --> Features
```

**Diagram sources**
- [test/widget_test.dart:1-3](file://test/widget_test.dart#L1-L3)
- [test/core/domain/value_objects/duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)
- [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [test/features/timer/presentation/widgets/timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)
- [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [test/core/platform/timer_title_formatter_test.dart:1-65](file://test/core/platform/timer_title_formatter_test.dart#L1-L65)
- [test/core/platform/tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- [test/core/platform/windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)
- [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)

**Section sources**
- [test/widget_test.dart:1-3](file://test/widget_test.dart#L1-L3)

## Core Components
This section summarizes the testing approach for major components and how they are validated in tests.

- Timer state machine and reducer
  - Validates state transitions across all statuses and events, including tick progression, pause/resume, skip, reset, and full session cycles.
  - Demonstrates pure function testing: given a state and event, assert the resulting state.

- Timer widgets
  - Widget tests verify conditional rendering and button interactions for different timer statuses.
  - Ensures correct text rendering for time displays and button label visibility.

- Settings persistence and equality
  - Tests default values, copyWith semantics, equality, and JSON serialization/deserialization with defaults.

- Platform integrations
  - Tests platform-specific icon rendering, title formatting, tray menu construction, and Windows ICO wrapping logic.
  - Includes PNG validation and structural checks for generated icons.

- Utility functions
  - Tests time formatting helpers to ensure consistent MM:SS output across boundary conditions.

**Section sources**
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [test/features/timer/presentation/widgets/timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)
- [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [test/core/platform/timer_title_formatter_test.dart:1-65](file://test/core/platform/timer_title_formatter_test.dart#L1-L65)
- [test/core/platform/tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- [test/core/platform/windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)
- [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)

## Architecture Overview
The testing architecture follows a layered pyramid:
- Unit tests validate pure functions and domain logic (e.g., timer reducer, value object validation, platform icon spec builder).
- Widget tests validate UI behavior and interactions for timer controls and displays.
- Integration tests (conceptual) would validate cross-feature flows and platform integrations on real devices.

```mermaid
graph TB
UT["Unit Tests<br/>Pure functions, reducers, validators"]
WT["Widget Tests<br/>UI behavior and interactions"]
IT["Integration Tests<br/>Cross-feature flows and platform channels"]
UT --> |"Fast, deterministic"| WT
WT --> |"Behavior-focused"| IT
```

[No sources needed since this diagram shows conceptual workflow, not actual code structure]

## Detailed Component Analysis

### Timer State Machine Testing
The timer reducer is a pure function mapping (State, Event) → State. Tests cover:
- Idle transitions and invariants
- Focusing ticks, pause/resume, skip, reset
- Break phases and completion
- Paused states and transitions
- Completed state and restart/reset
- Full session cycle and session accumulation

```mermaid
flowchart TD
Start(["Initial State"]) --> Idle["Idle"]
Idle --> Focus["Focusing"]
Focus --> TickFocus["Tick"]
TickFocus --> Focus
Focus --> Pause["Pause"] --> Paused["Paused"]
Paused --> Resume["Resume"] --> Focus
Focus --> SkipFocus["Skip to Break"] --> Break["BreakTime"]
Break --> TickBreak["Tick"]
TickBreak --> Break
Break --> SkipBreak["Skip Break"] --> Idle
Break --> PauseB["Pause"] --> BreakPaused["BreakPaused"]
BreakPaused --> ResumeB["Resume"] --> Break
Break --> ResetB["Reset"] --> Idle
Focus --> ResetF["Reset"] --> Idle
Paused --> ResetP["Reset"] --> Idle
Idle --> StartEvt["Start"] --> Focus
Idle --> ResetI["Reset"] --> Idle
Completed["Completed"] --> StartC["Start"] --> Focus
Completed --> ResetC["Reset"] --> Idle
```

**Diagram sources**
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)

**Section sources**
- [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)

### Widget Testing Patterns
Widget tests validate:
- Conditional rendering based on timer status (e.g., Start/Pause/Resume/Start Next buttons)
- Interaction correctness (button taps invoke callbacks)
- Text rendering for time displays

```mermaid
sequenceDiagram
participant T as "WidgetTester"
participant UI as "TimerControls"
participant CB as "Callbacks"
T->>UI : "pumpWidget()"
T->>UI : "tap('Start')"
UI->>CB : "onStart()"
CB-->>T : "called == true"
```

**Diagram sources**
- [test/features/timer/presentation/widgets/timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)

**Section sources**
- [test/features/timer/presentation/widgets/timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)
- [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)

### Platform Integrations Testing
Platform-specific tests validate:
- Icon rendering produces valid PNG bytes and correct dimensions
- Icon render spec builder produces correct color, dimming, progress, and text
- Title formatter composes correct window titles across statuses and pauses
- Tray menu builder constructs correct action lists and separators
- Windows ICO wrapping preserves PNG payload and sets correct headers

```mermaid
flowchart TD
Spec["IconRenderSpec"] --> Render["renderIconPng()"]
Render --> Valid["Valid PNG bytes"]
Valid --> IHDR["IHDR chunk 32x32"]
Spec --> Title["formatWindowTitle()"]
Title --> WinTitle["Correct title string"]
Spec --> Tray["buildTrayMenu()"]
Tray --> Actions["Action list + separators"]
PNG["PNG bytes"] --> ICO["wrapPngInIco()"]
ICO --> Header["ICO header + data offset"]
```

**Diagram sources**
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [test/core/platform/timer_title_formatter_test.dart:1-65](file://test/core/platform/timer_title_formatter_test.dart#L1-L65)
- [test/core/platform/tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- [test/core/platform/windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)

**Section sources**
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [test/core/platform/timer_title_formatter_test.dart:1-65](file://test/core/platform/timer_title_formatter_test.dart#L1-L65)
- [test/core/platform/tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- [test/core/platform/windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)

### Settings Persistence Testing
Tests validate:
- Default values align with timer defaults
- Equality and copyWith semantics
- JSON serialization/deserialization with default fallbacks

**Section sources**
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)

### Value Object Validation Testing
DurationMinutes.create is tested for:
- Valid bounds and failure messages
- Failure type and user-facing messages

**Section sources**
- [test/core/domain/value_objects/duration_minutes_test.dart:1-52](file://test/core/domain/value_objects/duration_minutes_test.dart#L1-L52)

### Utility Function Testing
Time formatting tests cover:
- Boundary cases (0, 60, 5400, 14400)
- Proper padding and colon formatting

**Section sources**
- [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)

## Dependency Analysis
The testing suite demonstrates clear separation of concerns:
- Core domain logic (reducers, validators) is isolated and pure.
- Presentation widgets depend on status enums and callbacks; tests isolate behavior without external effects.
- Platform utilities encapsulate OS-specific logic and are validated independently.

```mermaid
graph LR
TRD["timer_reducer_test.dart"] --> TSE["timer_state_test.dart"]
TC["timer_controls_test.dart"] --> TSE
TD["timer_display_test.dart"] --> TSE
US["user_settings_test.dart"] --> |JSON| US
IRS["icon_render_spec_test.dart"] --> DIR["dynamic_icon_renderer_test.dart"]
TTF["timer_title_formatter_test.dart"] --> TSE
TMB["tray_menu_builder_test.dart"] --> TSE
WIF["windows_icon_ffi_test.dart"] --> DIR
TF["time_format_test.dart"] --> TD
```

**Diagram sources**
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)
- [test/features/timer/domain/entities/timer_state_test.dart:1-68](file://test/features/timer/domain/entities/timer_state_test.dart#L1-L68)
- [test/features/timer/presentation/widgets/timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)
- [test/features/timer/presentation/widgets/timer_display_test.dart:1-67](file://test/features/timer/presentation/widgets/timer_display_test.dart#L1-L67)
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)
- [test/core/platform/icon_render_spec_test.dart:1-187](file://test/core/platform/icon_render_spec_test.dart#L1-L187)
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [test/core/platform/timer_title_formatter_test.dart:1-65](file://test/core/platform/timer_title_formatter_test.dart#L1-L65)
- [test/core/platform/tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- [test/core/platform/windows_icon_ffi_test.dart:1-66](file://test/core/platform/windows_icon_ffi_test.dart#L1-L66)
- [test/core/utils/time_format_test.dart:1-40](file://test/core/utils/time_format_test.dart#L1-L40)

## Performance Considerations
- Keep unit tests fast and deterministic; avoid I/O and platform channels.
- Widget tests should focus on behavior, not layout specifics.
- Integration tests should be limited in scope and run on emulators/devices, not in the unit test runner.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Widget tests failing due to missing theme or scaffold wrapper: ensure the widget is wrapped in a MaterialApp with a theme and scaffold body.
- Platform tests expecting specific PNG/IHDR structures: confirm the generated bytes meet the expected signatures and chunk layout.
- Tray menu tests failing due to ordering: verify action labels and separator counts match expectations for each status.
- Settings JSON roundtrip failures: ensure defaults are respected when keys are missing.

**Section sources**
- [test/features/timer/presentation/widgets/timer_controls_test.dart:1-136](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L1-L136)
- [test/core/platform/dynamic_icon_renderer_test.dart:1-110](file://test/core/platform/dynamic_icon_renderer_test.dart#L1-L110)
- [test/core/platform/tray_menu_builder_test.dart:1-93](file://test/core/platform/tray_menu_builder_test.dart#L1-L93)
- [test/features/settings/domain/entities/user_settings_test.dart:1-65](file://test/features/settings/domain/entities/user_settings_test.dart#L1-L65)

## Conclusion
The Ultradian Timer project employs a pragmatic testing pyramid: robust unit tests for pure logic and domain models, focused widget tests for UI behavior, and platform-specific validations for OS integrations. The testing guidelines emphasize confidence over coverage, deterministic unit tests, and behavior-driven widget tests. Following these patterns ensures maintainability, reliability, and cross-platform compatibility.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Testing Pyramid Implementation
- Priority 1: Domain logic (timer state machine, validation) — must be 100% covered
- Priority 2: Application use cases — 90%+
- Priority 3: Integration points (platform channels) — key paths tested
- Priority 4: Widget/UI — critical user flows only

**Section sources**
- [.agents/testing.md:9-14](file://.agents/testing.md#L9-L14)

### Riverpod Testing Utilities and Overrides
- Use Riverpod overrides to inject mocks for providers in widget tests.
- Replace real dependencies with fake providers or mock implementations to isolate UI behavior.

**Section sources**
- [.agents/testing.md:57-58](file://.agents/testing.md#L57-L58)

### Test Naming Conventions
- Use descriptive names that state the unit under test, scenario, and expected result.
- Example patterns:
  - "[unit under test] [scenario] [expected result]"

**Section sources**
- [.agents/testing.md:162-173](file://.agents/testing.md#L162-L173)

### What NOT to Test
- Flutter framework behavior (e.g., built-in widgets)
- Third-party package internals
- Trivial getters/setters
- Generated code
- Non-deterministic AI outputs

**Section sources**
- [.agents/testing.md:177-183](file://.agents/testing.md#L177-L183)

### CI Test Tiers
- PR commits: Unit + Widget + Lint + Analyze
- Push to develop: Unit + Widget + Integration (emulator)
- Push to staging: All + Golden + Device farm
- Push to main: All + Security scan + Performance

**Section sources**
- [.agents/testing.md:187-195](file://.agents/testing.md#L187-L195)