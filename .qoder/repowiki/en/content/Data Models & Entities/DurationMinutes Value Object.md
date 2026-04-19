# DurationMinutes Value Object

<cite>
**Referenced Files in This Document**
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
- [duration_minutes_test.dart](file://test/core/domain/value_objects/duration_minutes_test.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [timer_state_test.dart](file://test/features/timer/domain/entities/timer_state_test.dart)
- [user_settings_test.dart](file://test/features/settings/domain/entities/user_settings_test.dart)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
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
This document provides comprehensive documentation for the DurationMinutes value object, which encapsulates time duration management in minutes with strict validation and immutability guarantees. It explains the value object pattern, immutability benefits for time-related data, validation logic for acceptable duration ranges, conversion methods between minutes and seconds, and usage across TimerState and UserSettings. It also documents how DurationMinutes integrates with TimerDefaults, the TimerState entity, and UserSettings to ensure consistent duration handling throughout the application.

## Project Structure
DurationMinutes resides in the core domain layer and is consumed by higher-level features such as the timer and settings domains. The following diagram shows the primary files involved in duration management and their relationships.

```mermaid
graph TB
DM["DurationMinutes<br/>lib/core/domain/value_objects/duration_minutes.dart"]
TD["TimerDefaults<br/>lib/core/constants/timer_defaults.dart"]
TS["TimerState<br/>lib/features/timer/domain/entities/timer_state.dart"]
US["UserSettings<br/>lib/features/settings/domain/entities/user_settings.dart"]
DP["DurationPicker<br/>lib/features/settings/presentation/widgets/duration_picker.dart"]
FT["Failure types<br/>lib/core/domain/failures/failure.dart"]
DM --> TD
TS --> DM
TS --> TD
US --> TD
DP --> TD
DM --> FT
```

**Diagram sources**
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [duration_picker.dart:1-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L54)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)

**Section sources**
- [duration_minutes.dart:1-48](file://lib/core/domain/value_objects/duration_minutes.dart#L1-L48)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [timer_state.dart:1-33](file://lib/features/timer/domain/entities/timer_state.dart#L1-L33)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [duration_picker.dart:1-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L54)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)

## Core Components
- DurationMinutes: A validated, immutable value object representing a duration in minutes. It enforces inclusive bounds via a factory method and exposes a conversion to seconds.
- TimerDefaults: Centralized constants for default durations and bounds used across the application.
- TimerState: An immutable state container that stores durations in seconds derived from minutes.
- UserSettings: Serializable settings that default to TimerDefaults and can be persisted.
- DurationPicker: A UI widget that constrains user input to TimerDefaults bounds.
- Failure: Sealed failure types used to represent validation errors.

Key characteristics:
- Immutability: DurationMinutes is constructed via a private constructor and exposes only getters.
- Validation: Factory method ensures values are within configured bounds and returns a failure type on invalid input.
- Conversion: Provides a getter to convert minutes to seconds.
- Equality: Implements equality and hashing based on the numeric value.

**Section sources**
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [timer_state.dart:12-31](file://lib/features/timer/domain/entities/timer_state.dart#L12-L31)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

## Architecture Overview
The DurationMinutes value object sits at the center of the duration lifecycle:
- Creation: Factory validates input against TimerDefaults bounds and returns a failure type on invalid input.
- Consumption: TimerState and UserSettings consume validated minutes and convert them to seconds for internal computations.
- Persistence: UserSettings serializes focus and break minutes; DurationPicker ensures user input stays within bounds.

```mermaid
sequenceDiagram
participant UI as "DurationPicker"
participant VO as "DurationMinutes"
participant TS as "TimerState"
participant US as "UserSettings"
UI->>VO : "create(minutes)"
alt "Valid range"
VO-->>UI : "Right(DurationMinutes)"
UI->>TS : "initialize with focusMinutes/breakMinutes"
UI->>US : "update focusMinutes/breakMinutes"
else "Invalid range"
VO-->>UI : "Left(ValidationFailure)"
UI-->>UI : "Show user-friendly error"
end
```

**Diagram sources**
- [duration_minutes.dart:21-33](file://lib/core/domain/value_objects/duration_minutes.dart#L21-L33)
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

## Detailed Component Analysis

### DurationMinutes Value Object
DurationMinutes is a small, focused value object that encapsulates:
- A single integer value representing minutes.
- Static constants for minimum and maximum allowable values.
- A factory method that validates inputs and returns an Either type containing either a failure or a DurationMinutes instance.
- A getter to convert minutes to seconds.
- Equality and hashing based on the underlying value.

```mermaid
classDiagram
class DurationMinutes {
+int value
+static int minValue
+static int maxValue
+inSeconds int
+create(minutes) Either~Failure, DurationMinutes~
+toString() String
+hashCode int
}
class Failure {
<<sealed>>
+userMessage String
}
class ValidationFailure {
+field String
+reason String
+userMessage String
}
DurationMinutes --> Failure : "returns Left on invalid input"
ValidationFailure --|> Failure
```

**Diagram sources**
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [failure.dart:5-36](file://lib/core/domain/failures/failure.dart#L5-L36)

Validation behavior:
- Values less than the minimum bound return a Left with a ValidationFailure.
- Values greater than the maximum bound return a Left with a ValidationFailure.
- Equalities and bounds are inclusive.

Immutability and equality:
- The value is immutable by construction.
- Equality and hashing are based on the numeric value, enabling safe use in collections and comparisons.

Conversion:
- inSeconds multiplies the stored minutes by 60 for downstream computations.

**Section sources**
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [duration_minutes_test.dart:7-50](file://test/core/domain/value_objects/duration_minutes_test.dart#L7-L50)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

### Relationship with TimerState
TimerState stores durations in seconds and initializes them from minutes. The initial factory converts focus and break minutes to seconds using multiplication by 60. Tests confirm that default durations translate to expected second values.

```mermaid
sequenceDiagram
participant Caller as "Caller"
participant TS as "TimerState"
participant TD as "TimerDefaults"
Caller->>TS : "initial(focusMinutes, breakMinutes)"
TS->>TD : "read defaults if not provided"
TS->>TS : "focusDurationSeconds = focusMinutes * 60"
TS->>TS : "breakDurationSeconds = breakMinutes * 60"
TS-->>Caller : "TimerState with durations in seconds"
```

**Diagram sources**
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [timer_defaults.dart:6-7](file://lib/core/constants/timer_defaults.dart#L6-L7)
- [timer_state_test.dart:8-22](file://test/features/timer/domain/entities/timer_state_test.dart#L8-L22)

**Section sources**
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [timer_state_test.dart:8-22](file://test/features/timer/domain/entities/timer_state_test.dart#L8-L22)

### Relationship with UserSettings
UserSettings defaults focus and break minutes to TimerDefaults and supports JSON serialization. The generated fromJson uses TimerDefaults as fallbacks when fields are missing. Tests verify default values and serialization roundtrips.

```mermaid
flowchart TD
Start(["UserSettings.fromJson(json)"]) --> ReadFocus["Read focusMinutes or use TimerDefaults.focusDurationMinutes"]
ReadFocus --> ReadBreak["Read breakMinutes or use TimerDefaults.breakDurationMinutes"]
ReadBreak --> Build["Build UserSettings instance"]
Build --> End(["Return UserSettings"])
```

**Diagram sources**
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [user_settings.g.dart:9-17](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L17)
- [timer_defaults.dart:6-7](file://lib/core/constants/timer_defaults.dart#L6-L7)
- [user_settings_test.dart:9-19](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L19)
- [user_settings_test.dart:41-62](file://test/features/settings/domain/entities/user_settings_test.dart#L41-L62)

**Section sources**
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [user_settings.g.dart:9-17](file://lib/features/settings/domain/entities/user_settings.g.dart#L9-L17)
- [user_settings_test.dart:9-19](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L19)
- [user_settings_test.dart:41-62](file://test/features/settings/domain/entities/user_settings_test.dart#L41-L62)

### UI Integration with DurationPicker
DurationPicker constrains user input to TimerDefaults bounds and emits rounded integer values. It complements the backend validation performed by DurationMinutes to ensure consistent, valid durations across the UI and domain layers.

```mermaid
sequenceDiagram
participant User as "User"
participant DP as "DurationPicker"
participant TS as "TimerState"
participant US as "UserSettings"
User->>DP : "Drag slider"
DP->>DP : "Constrain to [min..max]"
DP-->>User : "onChanged(value.round())"
User->>TS : "Initialize with new minutes"
User->>US : "Persist updated settings"
```

**Diagram sources**
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)
- [timer_defaults.dart:8-9](file://lib/core/constants/timer_defaults.dart#L8-L9)
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)

**Section sources**
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)
- [timer_defaults.dart:8-9](file://lib/core/constants/timer_defaults.dart#L8-L9)

### Validation Logic and Bounds Checking
DurationMinutes enforces inclusive bounds defined by TimerDefaults. The tests demonstrate:
- Minimum bound (1) is valid.
- Maximum bound (240) is valid.
- Zero and negative values return Left with ValidationFailure.
- Values above the maximum return Left with ValidationFailure.
- Failure messages include the field name for user-friendly display.

```mermaid
flowchart TD
Start(["create(minutes)"]) --> CheckMin{"minutes < minValue?"}
CheckMin --> |Yes| ReturnMin["Return Left(ValidationFailure)"]
CheckMin --> |No| CheckMax{"minutes > maxValue?"}
CheckMax --> |Yes| ReturnMax["Return Left(ValidationFailure)"]
CheckMax --> |No| ReturnOk["Return Right(DurationMinutes)"]
```

**Diagram sources**
- [duration_minutes.dart:21-33](file://lib/core/domain/value_objects/duration_minutes.dart#L21-L33)
- [timer_defaults.dart:8-9](file://lib/core/constants/timer_defaults.dart#L8-L9)
- [duration_minutes_test.dart:7-50](file://test/core/domain/value_objects/duration_minutes_test.dart#L7-L50)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

**Section sources**
- [duration_minutes.dart:21-33](file://lib/core/domain/value_objects/duration_minutes.dart#L21-L33)
- [duration_minutes_test.dart:7-50](file://test/core/domain/value_objects/duration_minutes_test.dart#L7-L50)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

### Conversion Methods: Minutes to Seconds
DurationMinutes provides a simple getter to convert minutes to seconds. TimerState uses this conversion during initialization to set internal second-based durations.

```mermaid
flowchart TD
Start(["DurationMinutes.inSeconds"]) --> Calc["seconds = minutes * 60"]
Calc --> End(["Return seconds"])
```

**Diagram sources**
- [duration_minutes.dart:35-35](file://lib/core/domain/value_objects/duration_minutes.dart#L35-L35)
- [timer_state.dart:27-29](file://lib/features/timer/domain/entities/timer_state.dart#L27-L29)

**Section sources**
- [duration_minutes.dart:35-35](file://lib/core/domain/value_objects/duration_minutes.dart#L35-L35)
- [timer_state.dart:27-29](file://lib/features/timer/domain/entities/timer_state.dart#L27-L29)

### Arithmetic Operations
DurationMinutes does not expose arithmetic operators. All arithmetic is performed at the consuming level:
- TimerState stores durations in seconds and updates them using integer arithmetic.
- Conversions from minutes to seconds occur at initialization and when settings change.

This design keeps DurationMinutes minimal and focused on validation and conversion, while allowing TimerState to manage time progression.

**Section sources**
- [timer_state.dart:12-31](file://lib/features/timer/domain/entities/timer_state.dart#L12-L31)
- [duration_minutes.dart:35-35](file://lib/core/domain/value_objects/duration_minutes.dart#L35-L35)

### Examples of Duration Creation, Validation, and Usage
- Creating a valid duration: Use the factory method with a value within bounds; it returns a successful result containing the DurationMinutes instance.
- Handling invalid durations: Passing zero, negative values, or values above the maximum returns a failure; the caller should present the userMessage to the user.
- Using in TimerState: Initialize TimerState with focus and break minutes; internally, seconds are computed from minutes.
- Using in UserSettings: Defaults are applied from TimerDefaults; JSON serialization preserves focus and break minutes.
- UI feedback: DurationPicker constrains input to bounds and rounds values, ensuring downstream validation remains robust.

**Section sources**
- [duration_minutes_test.dart:8-12](file://test/core/domain/value_objects/duration_minutes_test.dart#L8-L12)
- [duration_minutes_test.dart:24-30](file://test/core/domain/value_objects/duration_minutes_test.dart#L24-L30)
- [timer_state_test.dart:8-22](file://test/features/timer/domain/entities/timer_state_test.dart#L8-L22)
- [user_settings_test.dart:9-19](file://test/features/settings/domain/entities/user_settings_test.dart#L9-L19)
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)

## Dependency Analysis
DurationMinutes depends on:
- TimerDefaults for bounds and default values.
- Failure types for validation error representation.

Consumers depend on DurationMinutes indirectly:
- TimerState consumes validated minutes and converts to seconds.
- UserSettings defaults to TimerDefaults and persists minutes.
- DurationPicker constrains UI input to TimerDefaults bounds.

```mermaid
graph LR
TD["TimerDefaults"] --> DM["DurationMinutes"]
FT["Failure"] --> DM
DM --> TS["TimerState"]
TD --> TS
DM --> US["UserSettings"]
TD --> US
TD --> DP["DurationPicker"]
```

**Diagram sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [duration_minutes.dart:16-17](file://lib/core/domain/value_objects/duration_minutes.dart#L16-L17)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)

**Section sources**
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)
- [duration_minutes.dart:16-17](file://lib/core/domain/value_objects/duration_minutes.dart#L16-L17)
- [timer_state.dart:22-31](file://lib/features/timer/domain/entities/timer_state.dart#L22-L31)
- [user_settings.dart:12-19](file://lib/features/settings/domain/entities/user_settings.dart#L12-L19)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)

## Performance Considerations
- DurationMinutes is a lightweight value object with constant-time validation and conversion.
- Using seconds internally in TimerState avoids repeated conversions and simplifies arithmetic.
- Bounds checking is O(1) and occurs only during creation, minimizing runtime overhead.

## Troubleshooting Guide
Common issues and resolutions:
- ValidationFailure on invalid input: Ensure values are within the inclusive range defined by TimerDefaults. Present the userMessage to the user for actionable feedback.
- Serialization mismatches: Verify that JSON fields are integers and that missing fields fall back to TimerDefaults.
- UI drift: Confirm that DurationPicker constrains values to TimerDefaults bounds and that consumers convert minutes to seconds consistently.

**Section sources**
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)
- [duration_minutes_test.dart:24-30](file://test/core/domain/value_objects/duration_minutes_test.dart#L24-L30)
- [user_settings_test.dart:41-62](file://test/features/settings/domain/entities/user_settings_test.dart#L41-L62)
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)

## Conclusion
DurationMinutes provides a robust, validated, and immutable foundation for managing time durations in minutes. Its integration with TimerDefaults, TimerState, UserSettings, and DurationPicker ensures consistent, user-friendly behavior across the application. By centralizing validation and conversion, the system maintains clarity, reduces errors, and simplifies maintenance.