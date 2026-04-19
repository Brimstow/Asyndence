# Duration Picker Widget

<cite>
**Referenced Files in This Document**
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [duration_minutes.dart](file://lib/core/domain/value_objects/duration_minutes.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [settings_tile.dart](file://lib/features/settings/presentation/widgets/settings_tile.dart)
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
8. [Accessibility Features](#accessibility-features)
9. [Integration Examples](#integration-examples)
10. [Customization Options](#customization-options)
11. [Best Practices for Time Input UX](#best-practices-for-time-input-ux)
12. [Troubleshooting Guide](#troubleshooting-guide)
13. [Conclusion](#conclusion)

## Introduction

The DurationPicker widget is a specialized slider-based component designed for selecting focus and break durations in the settings configuration. This component provides an intuitive touch-friendly interface for time input while maintaining strict validation boundaries and consistent theming across the application.

The widget serves as a dumb presentation component that receives its value and callbacks through constructor parameters, making it reusable and testable. It integrates seamlessly with the broader settings ecosystem and follows established patterns for form validation and error handling.

## Project Structure

The DurationPicker component is part of a well-organized feature-based architecture within the settings module:

```mermaid
graph TB
subgraph "Settings Feature"
SP[settings_page.dart]
DP[duration_picker.dart]
ST[settings_tile.dart]
end
subgraph "Application Layer"
SN[settings_notifier.dart]
end
subgraph "Domain Layer"
US[user_settings.dart]
DM[duration_minutes.dart]
end
subgraph "Core Infrastructure"
TD[timer_defaults.dart]
AC[app_colors.dart]
AT[app_typography.dart]
end
SP --> DP
SP --> SN
SN --> US
US --> DM
DP --> TD
DP --> AC
DP --> AT
```

**Diagram sources**
- [settings_page.dart:1-69](file://lib/features/settings/presentation/pages/settings_page.dart#L1-L69)
- [duration_picker.dart:1-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L54)
- [settings_notifier.dart:1-55](file://lib/features/settings/application/settings_notifier.dart#L1-L55)

**Section sources**
- [settings_page.dart:1-69](file://lib/features/settings/presentation/pages/settings_page.dart#L1-L69)
- [duration_picker.dart:1-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L54)

## Core Components

### DurationPicker Widget

The DurationPicker is a stateless widget that implements a slider-based interface for duration selection. It consists of three primary elements:

1. **Label Display**: Shows the setting name with semantic typography
2. **Value Display**: Shows the current duration in minutes with emphasis styling
3. **Slider Control**: Provides touch-friendly duration adjustment with precise increments

### Integration Architecture

The component participates in a unidirectional data flow pattern:

```mermaid
sequenceDiagram
participant User as User Interaction
participant DP as DurationPicker
participant SP as SettingsPage
participant SN as SettingsNotifier
participant US as UserSettings
participant Repo as SettingsRepository
User->>DP : Slide gesture
DP->>SP : onChanged(value)
SP->>SN : updateFocusMinutes(value)/updateBreakMinutes(value)
SN->>US : copyWith(focus/breakMinutes : value)
SN->>Repo : save(settings)
Repo-->>SN : AsyncData(settings)
SN-->>SP : Updated state
SP-->>DP : New value prop
```

**Diagram sources**
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

**Section sources**
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)

## Architecture Overview

The DurationPicker operates within a layered architecture that separates concerns effectively:

```mermaid
graph TB
subgraph "Presentation Layer"
DP[DurationPicker]
SP[SettingsPage]
ST[SettingsTile]
end
subgraph "Application Layer"
SN[SettingsNotifier]
end
subgraph "Domain Layer"
US[UserSettings]
DM[DurationMinutes]
end
subgraph "Infrastructure Layer"
SR[SettingsRepository]
TD[TimerDefaults]
AC[AppColors]
AT[AppTypography]
end
DP --> SP
SP --> SN
SN --> US
US --> DM
DP --> TD
DP --> AC
DP --> AT
SN --> SR
```

**Diagram sources**
- [duration_picker.dart:1-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L54)
- [settings_notifier.dart:26-55](file://lib/features/settings/application/settings_notifier.dart#L26-L55)
- [user_settings.dart:11-21](file://lib/features/settings/domain/entities/user_settings.dart#L11-L21)

## Detailed Component Analysis

### DurationPicker Implementation

The widget implements a clean, minimal design focused on usability:

#### Core Properties and Behavior

| Property | Type | Description | Example |
|----------|------|-------------|---------|
| `label` | String | Display name for the setting | "Focus Duration" |
| `value` | int | Current duration in minutes | 90 |
| `onChanged` | ValueChanged<int> | Callback for duration changes | `(v) => ref.read(notifier).updateFocusMinutes(v)` |

#### Slider Configuration

The slider is configured with precision and accessibility in mind:

- **Range**: 1-240 minutes (inclusive)
- **Step Size**: Individual minute increments
- **Visual Feedback**: Real-time value display updates
- **Touch Target**: Sufficiently large for mobile interaction

#### Validation Integration

The component validates against global constraints defined in `TimerDefaults`:

```mermaid
flowchart TD
Start([User Interaction]) --> SliderChange["Slider Value Changed"]
SliderChange --> GetNewValue["Get rounded value"]
GetNewValue --> CallCallback["Call onChanged callback"]
CallCallback --> UpdateUI["Update local display"]
UpdateUI --> End([Ready for Next Interaction])
GetNewValue --> ValidateRange{"Within 1-240 range?"}
ValidateRange --> |No| Reject["Ignore invalid value"]
ValidateRange --> |Yes| Continue["Proceed with update"]
```

**Diagram sources**
- [duration_picker.dart:43-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L50)
- [timer_defaults.dart:8-9](file://lib/core/constants/timer_defaults.dart#L8-L9)

**Section sources**
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### SettingsNotifier Integration

The DurationPicker integrates with the application state management through SettingsNotifier:

#### Update Methods

| Method | Purpose | Parameters | Persistence |
|--------|---------|------------|-------------|
| `updateFocusMinutes` | Update focus duration | `int minutes` | Async save |
| `updateBreakMinutes` | Update break duration | `int minutes` | Async save |

#### State Management Pattern

```mermaid
stateDiagram-v2
[*] --> Loading
Loading --> Loaded : Initial load success
Loading --> Error : Load failure
Loaded --> Updating : User changes duration
Updating --> Loaded : Save success
Updating --> Error : Save failure
Error --> Loaded : Retry successful
```

**Diagram sources**
- [settings_notifier.dart:26-55](file://lib/features/settings/application/settings_notifier.dart#L26-L55)

**Section sources**
- [settings_notifier.dart:26-55](file://lib/features/settings/application/settings_notifier.dart#L26-L55)
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)

### Domain Validation with DurationMinutes

While the DurationPicker itself uses global bounds, the underlying domain model provides comprehensive validation:

#### Validation Rules

| Rule | Minimum Value | Maximum Value | Error Message |
|------|---------------|---------------|---------------|
| Lower Bound | 1 minute | N/A | "Must be at least 1 minute" |
| Upper Bound | N/A | 240 minutes | "Must be at most 240 minutes" |

#### Validation Failure Handling

The system uses a functional error handling pattern with `Either<Failure, T>`:

```mermaid
classDiagram
class DurationMinutes {
-int value
+static int minValue
+static int maxValue
+create(minutes) Either~Failure, DurationMinutes~
+inSeconds int
}
class Failure {
<<abstract>>
+userMessage String
}
class ValidationFailure {
+String field
+String reason
+userMessage String
}
DurationMinutes --> Failure : "returns Left on validation"
ValidationFailure --|> Failure : "extends"
```

**Diagram sources**
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [failure.dart:5-36](file://lib/core/domain/failures/failure.dart#L5-L36)

**Section sources**
- [duration_minutes.dart:11-47](file://lib/core/domain/value_objects/duration_minutes.dart#L11-L47)
- [failure.dart:24-36](file://lib/core/domain/failures/failure.dart#L24-L36)

## Dependency Analysis

The DurationPicker has a focused set of dependencies that support its core functionality:

```mermaid
graph LR
DP[DurationPicker] --> TD[TimerDefaults]
DP --> AC[AppColors]
DP --> AT[AppTypography]
DP --> MD[Material Design]
SP[SettingsPage] --> DP
SP --> SN[SettingsNotifier]
SN --> US[UserSettings]
US --> TD
AC --> MaterialColors
AT --> MaterialTypography
```

**Diagram sources**
- [duration_picker.dart:3-5](file://lib/features/settings/presentation/widgets/duration_picker.dart#L3-L5)
- [settings_page.dart:7-8](file://lib/features/settings/presentation/pages/settings_page.dart#L7-L8)

### External Dependencies

| Dependency | Version | Purpose | Usage |
|------------|---------|---------|--------|
| flutter/material | ^3.0.0 | UI framework | Slider, Text widgets |
| fpdart | ^0.5.0 | Functional programming | Either type for validation |
| riverpod | ^2.0.0 | State management | SettingsNotifier |
| freezed | ^2.0.0 | Immutable data | UserSettings serialization |

**Section sources**
- [duration_picker.dart:1-6](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L6)
- [settings_notifier.dart:1-7](file://lib/features/settings/application/settings_notifier.dart#L1-L7)

## Performance Considerations

### Rendering Optimizations

The DurationPicker is implemented as a `StatelessWidget`, which provides several performance benefits:

- **No rebuild triggers**: Changes come through props, avoiding unnecessary rebuilds
- **Minimal widget tree**: Only essential widgets for functionality
- **Efficient slider updates**: Rounded values prevent excessive recomputation

### Memory Management

- **Immutable props**: Values passed as immutable integers
- **No retained state**: All state managed by parent components
- **Lightweight callbacks**: Simple ValueChanged signatures minimize overhead

### Accessibility Performance

- **Direct callbacks**: Immediate response to user interactions
- **Consistent updates**: Predictable UI refresh cycles
- **Theme-aware rendering**: Efficient color and typography application

## Accessibility Features

### Touch Target Optimization

The slider component provides adequate touch targets for mobile interaction:

- **Slider thumb**: Large enough for finger interaction
- **Value display**: Clear visual feedback during interaction
- **Focus indication**: Standard Material Design focus states

### Visual Accessibility

- **Color contrast**: High contrast between text and backgrounds
- **Typography hierarchy**: Clear distinction between labels and values
- **Responsive sizing**: Adapts to different screen sizes

### Screen Reader Support

- **Descriptive labels**: Clear labeling through the `label` property
- **Semantic structure**: Proper widget hierarchy for assistive technologies
- **Dynamic updates**: Value changes announced through text updates

## Integration Examples

### Basic Integration Pattern

The DurationPicker follows a consistent integration pattern across focus and break durations:

```mermaid
sequenceDiagram
participant Page as SettingsPage
participant FocusPicker as DurationPicker (Focus)
participant BreakPicker as DurationPicker (Break)
participant Notifier as SettingsNotifier
Page->>FocusPicker : Pass focusMinutes value
Page->>BreakPicker : Pass breakMinutes value
FocusPicker->>Page : onChanged(newFocusValue)
Page->>Notifier : updateFocusMinutes(value)
BreakPicker->>Page : onChanged(newBreakValue)
Page->>Notifier : updateBreakMinutes(value)
```

**Diagram sources**
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)

### Settings Organization

The component integrates with the broader settings structure:

| Component | Purpose | Integration Point |
|-----------|---------|-------------------|
| SettingsPage | Container page | Hosts DurationPicker instances |
| SettingsNotifier | State management | Persists duration changes |
| UserSettings | Data model | Stores serialized settings |
| SettingsTile | Layout wrapper | Alternative presentation pattern |

**Section sources**
- [settings_page.dart:11-68](file://lib/features/settings/presentation/pages/settings_page.dart#L11-L68)
- [settings_tile.dart:9-29](file://lib/features/settings/presentation/widgets/settings_tile.dart#L9-L29)

## Customization Options

### Theming Integration

The DurationPicker leverages the application's theming system:

#### Color Customization

| Theme Element | Default Value | Customization |
|---------------|---------------|---------------|
| Label text | `AppColors.onSurface` | Override in theme |
| Value text | `AppColors.onBackground` | Adjust for contrast |
| Slider track | `AppColors.surfaceVariant` | Theme-aware |
| Slider thumb | `AppColors.focusPrimary` | Phase-specific colors |

#### Typography Customization

| Text Element | Default Style | Customization Options |
|--------------|---------------|----------------------|
| Label | `AppTypography.label` | Font size, weight, letter spacing |
| Value | `AppTypography.body` | Bold variant for emphasis |
| Section headers | `AppTypography.caption` | Category styling |

### Layout Flexibility

The component supports different layout contexts:

- **SettingsTile integration**: Alternative wrapper for consistent spacing
- **Direct usage**: Standalone slider with custom margins
- **Responsive adaptation**: Automatic sizing for different screen widths

**Section sources**
- [duration_picker.dart:29-39](file://lib/features/settings/presentation/widgets/duration_picker.dart#L29-L39)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)

## Best Practices for Time Input UX

### Mobile Interaction Patterns

#### Touch-Friendly Design

- **Large touch targets**: Slider thumb sized appropriately for finger interaction
- **Clear visual feedback**: Immediate value updates during sliding
- **Precise control**: Minute-level increments for fine-tuning

#### Gesture Recognition

- **Smooth scrolling**: Natural slider behavior for continuous adjustment
- **Quick selection**: Tap-to-select for common duration values
- **Haptic feedback**: Subtle confirmation for significant changes

### Internationalization Considerations

#### Time Format Adaptation

- **Metric system**: Minutes-based interface suitable for metric regions
- **Imperial adaptation**: Could extend to hours/minutes format for imperial regions
- **Locale-specific units**: Flexible unit display based on user locale

#### Cultural Preferences

- **Duration ranges**: Adjust minimum/maximum values based on cultural norms
- **Common durations**: Pre-populate with culturally appropriate values
- **Increment patterns**: Consider quarter-hour or half-hour increments for certain markets

### Error Prevention and Recovery

#### Input Validation

- **Real-time bounds checking**: Prevents invalid selections
- **Visual indicators**: Clear feedback for boundary conditions
- **Undo capability**: Allow easy correction of accidental selections

#### User Guidance

- **Help text**: Optional explanatory text for duration impact
- **Examples**: Show practical examples of duration effects
- **Progressive disclosure**: Hide advanced options until needed

## Troubleshooting Guide

### Common Issues and Solutions

#### Value Not Persisting

**Symptoms**: Duration changes revert after navigation
**Causes**: 
- Not calling the update methods on SettingsNotifier
- Asynchronous save operations failing
- State not properly managed in consumer widgets

**Solutions**:
- Ensure `updateFocusMinutes`/`updateBreakMinutes` are called
- Check for proper error handling in save operations
- Verify state management with Riverpod providers

#### Slider Not Responding

**Symptoms**: Slider remains static despite user interaction
**Causes**:
- Incorrect value prop binding
- Parent widget not updating state
- Callback not properly wired

**Solutions**:
- Verify value prop reflects current settings
- Ensure parent widget watches SettingsNotifier correctly
- Check callback implementation for proper state updates

#### Validation Errors

**Symptoms**: Unexpected validation failures or error messages
**Causes**:
- Using DurationMinutes.create in presentation layer
- Mismatch between UI bounds and domain validation
- Incorrect error handling implementation

**Solutions**:
- Use TimerDefaults bounds in UI layer
- Leverage existing validation in domain layer
- Implement proper Failure handling with userMessage

### Debugging Strategies

#### State Inspection

- Monitor SettingsNotifier state changes
- Verify UserSettings serialization
- Check SharedPreferences persistence

#### Performance Monitoring

- Track rebuild frequency of DurationPicker
- Monitor slider interaction performance
- Profile memory usage during extended use

**Section sources**
- [settings_notifier.dart:49-53](file://lib/features/settings/application/settings_notifier.dart#L49-L53)
- [duration_minutes.dart:19-33](file://lib/core/domain/value_objects/duration_minutes.dart#L19-L33)

## Conclusion

The DurationPicker widget exemplifies good Flutter architecture through its focused functionality, clear separation of concerns, and robust integration patterns. By implementing a dumb presentation component with strong validation boundaries, the system achieves maintainability, testability, and user-friendly interaction patterns.

The component successfully balances simplicity with functionality, providing an intuitive interface for duration selection while maintaining consistency with the broader application design system. Its integration with Riverpod state management and the functional error handling pattern ensures reliable operation across different usage scenarios.

Key strengths include:
- Clean, minimal implementation focused on core functionality
- Strong validation boundaries preventing invalid states
- Seamless integration with application state management
- Comprehensive theming and accessibility support
- Extensible architecture supporting future enhancements

The DurationPicker serves as an excellent foundation for time input interfaces, with clear patterns for customization, internationalization, and integration with larger application features.