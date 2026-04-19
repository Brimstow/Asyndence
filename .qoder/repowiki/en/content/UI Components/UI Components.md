# UI Components

<cite>
**Referenced Files in This Document**
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Accessibility and Cross-Platform Considerations](#accessibility-and-cross-platform-considerations)
9. [Troubleshooting Guide](#troubleshooting-guide)
10. [Conclusion](#conclusion)
11. [Appendices](#appendices)

## Introduction
This document describes four UI components central to the timer application: TimerDisplay, TimerControls, PhaseIndicator, and DurationPicker. It explains component responsibilities, props, events, styling, customization, responsive patterns, accessibility, and integration with the broader application architecture. The goal is to help developers and designers compose reliable, accessible, and visually consistent UIs across platforms.

## Project Structure
The UI components live under feature-specific presentation folders and rely on shared theme and constants modules. Tests validate behavior and interactions.

```mermaid
graph TB
subgraph "Features"
subgraph "Timer"
TD["TimerDisplay<br/>countdown visualization"]
TC["TimerControls<br/>interactive buttons"]
PI["PhaseIndicator<br/>status label"]
SC["SessionCounter<br/>session count"]
end
subgraph "Settings"
DP["DurationPicker<br/>duration slider"]
ST["SettingsTile<br/>settings row"]
end
end
subgraph "Core"
AC["AppColors<br/>semantic palette"]
AT["AppTypography<br/>typographic scale"]
TDW["TimerDefaults<br/>bounds & defaults"]
end
TD --> AC
TD --> AT
TC --> AC
PI --> AC
PI --> AT
DP --> AC
DP --> AT
DP --> TDW
```

**Diagram sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_controls.dart:6-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L6-L95)
- [phase_indicator.dart:7-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L7-L41)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [app_colors.dart:3-26](file://lib/core/theme/app_colors.dart#L3-L26)
- [app_typography.dart:3-44](file://lib/core/theme/app_typography.dart#L3-L44)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

**Section sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_controls.dart:6-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L6-L95)
- [phase_indicator.dart:7-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L7-L41)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [app_colors.dart:3-26](file://lib/core/theme/app_colors.dart#L3-L26)
- [app_typography.dart:3-44](file://lib/core/theme/app_typography.dart#L3-L44)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

## Core Components
This section documents each component’s purpose, props, events, styling, and customization options.

- TimerDisplay
  - Purpose: Circular progress visualization with centered MM:SS countdown.
  - Props:
    - remainingSeconds: int — seconds left in the current interval.
    - totalSeconds: int — total seconds for the current interval.
    - status: TimerStatus — determines ring color and pause behavior.
  - Events: None (no internal state changes).
  - Styling and customization:
    - Uses AppColors for ring and text color.
    - Uses AppTypography.timerDisplay for large, high-contrast text.
    - Responsive sizing via fixed 280x280 box; customize by wrapping parent container.
  - Behavior highlights:
    - Smooth progress interpolation using TweenAnimationBuilder.
    - Pulse opacity effect when paused via _PauseWrapper.
    - CustomPaint ring renderer (_RingPainter) draws partial arcs.

- TimerControls
  - Purpose: Context-sensitive control buttons reflecting the current TimerStatus.
  - Props:
    - status: TimerStatus — controls which buttons render.
    - onStart, onPause, onResume, onSkip, onReset: VoidCallback — invoked on button press.
  - Events: Callbacks triggered on button taps.
  - Styling and customization:
    - _PrimaryButton uses filled button with optional color override.
    - _SecondaryButton uses outlined IconButton with tooltip.
    - Colors derived from AppColors; typography from AppTypography.
  - Composition pattern:
    - Builds a Row of buttons depending on status using a switch expression.

- PhaseIndicator
  - Purpose: Displays the current phase label (FOCUS/BREAK/READY/C_COMPLETE) with color.
  - Props:
    - status: TimerStatus — determines label and color.
  - Events: None.
  - Styling and customization:
    - Uses AppTypography.headline and AppColors for phase-specific colors.
    - AnimatedSwitcher transitions between labels with a short duration.

- DurationPicker
  - Purpose: Slider-based duration input constrained to TimerDefaults bounds.
  - Props:
    - label: String — descriptive label for the setting.
    - value: int — current minutes.
    - onChanged: ValueChanged<int> — receives rounded new value.
  - Events: onChanged callback with integer minutes.
  - Styling and customization:
    - Displays label and current value with AppTypography and AppColors.
    - Slider constrained to TimerDefaults min/max with discrete steps.

**Section sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_controls.dart:6-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L6-L95)
- [phase_indicator.dart:7-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L7-L41)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:3-26](file://lib/core/theme/app_colors.dart#L3-L26)
- [app_typography.dart:3-44](file://lib/core/theme/app_typography.dart#L3-L44)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

## Architecture Overview
These components are intentionally “dumb” widgets that receive data and callbacks via constructor arguments. They depend on shared theme and constants modules and integrate with higher-level screens through event callbacks.

```mermaid
graph TB
TS["TimerStatus<br/>enum"] --> TD["TimerDisplay"]
TS --> TC["TimerControls"]
TS --> PI["PhaseIndicator"]
AC["AppColors"] --> TD
AC --> TC
AC --> PI
AC --> DP["DurationPicker"]
AT["AppTypography"] --> TD
AT --> PI
AT --> DP
TDW["TimerDefaults"] --> DP
subgraph "Presentation Widgets"
TD
TC
PI
DP
end
subgraph "Theme & Constants"
AC
AT
TDW
end
```

**Diagram sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_controls.dart:6-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L6-L95)
- [phase_indicator.dart:7-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L7-L41)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:3-26](file://lib/core/theme/app_colors.dart#L3-L26)
- [app_typography.dart:3-44](file://lib/core/theme/app_typography.dart#L3-L44)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

## Detailed Component Analysis

### TimerDisplay
- Responsibilities:
  - Render a circular progress ring based on remaining vs total seconds.
  - Display a large, readable MM:SS countdown in the center.
  - Pulse opacity when paused to communicate state.
- Props and behavior:
  - Progress computed from remainingSeconds/totalSeconds; fallback to 1.0 when totalSeconds is zero.
  - Ring color determined by status (focus/break/idle).
  - Uses TweenAnimationBuilder for smooth progress updates.
  - _PauseWrapper animates opacity when paused and stops when resumed.
  - _RingPainter draws a CustomPaint arc with rounded stroke caps.
- Styling and customization:
  - Text style and color from AppTypography.timerDisplay and AppColors.
  - Fixed outer dimension (280x280); wrap in a responsive container to adapt to screen sizes.
- Accessibility:
  - Large text and high contrast improve readability.
  - Consider adding semantic labels via Semantics if integrating into larger forms.

```mermaid
classDiagram
class TimerDisplay {
+int remainingSeconds
+int totalSeconds
+TimerStatus status
+build(context) Widget
-Color _ringColor
}
class _PauseWrapper {
+bool isPaused
+Widget child
+build(context) Widget
}
class _RingPainter {
+double progress
+Color color
+double strokeWidth
+paint(canvas, size) void
+shouldRepaint(old) bool
}
TimerDisplay --> _PauseWrapper : "wraps child"
TimerDisplay --> _RingPainter : "draws progress"
```

**Diagram sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_display.dart:86-137](file://lib/features/timer/presentation/widgets/timer_display.dart#L86-L137)
- [timer_display.dart:139-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L139-L174)

**Section sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_display_test.dart:14-64](file://test/features/timer/presentation/widgets/timer_display_test.dart#L14-L64)

### TimerControls
- Responsibilities:
  - Provide action buttons appropriate to the current TimerStatus.
  - Delegate actions to parent via callbacks.
- Props and behavior:
  - status drives which buttons appear and what they do.
  - _PrimaryButton renders a filled button; _SecondaryButton renders an outlined IconButton with tooltip.
  - Button colors can be overridden for break mode.
- Styling and customization:
  - Uses AppColors and AppTypography for consistent look and feel.
  - Layout centers buttons horizontally with spacing.
- Integration:
  - Parent composes these controls and wires callbacks from a TimerController or similar state holder.

```mermaid
classDiagram
class TimerControls {
+TimerStatus status
+VoidCallback onStart
+VoidCallback onPause
+VoidCallback onResume
+VoidCallback onSkip
+VoidCallback onReset
+build(context) Widget
-Widget[] _buildButtons()
}
class _PrimaryButton {
+String label
+VoidCallback onPressed
+Color color
+build(context) Widget
}
class _SecondaryButton {
+IconData icon
+VoidCallback onPressed
+String tooltip
+build(context) Widget
}
TimerControls --> _PrimaryButton : "uses"
TimerControls --> _SecondaryButton : "uses"
```

**Diagram sources**
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_controls.dart:97-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L97-L137)

**Section sources**
- [timer_controls.dart:6-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L6-L95)
- [timer_controls_test.dart:14-79](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L14-L79)

### PhaseIndicator
- Responsibilities:
  - Display the current phase label with phase-appropriate color.
  - Animate transitions between labels.
- Props and behavior:
  - status determines label and color mapping.
  - AnimatedSwitcher provides smooth transitions.
- Styling and customization:
  - Uses AppTypography.headline and AppColors for letter spacing and color.

```mermaid
classDiagram
class PhaseIndicator {
+TimerStatus status
+build(context) Widget
-(String, Color) _labelAndColor
}
```

**Diagram sources**
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)

**Section sources**
- [phase_indicator.dart:7-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L7-L41)

### DurationPicker
- Responsibilities:
  - Provide a slider-based input for duration minutes.
  - Enforce bounds from TimerDefaults.
- Props and behavior:
  - value is the current selection; onChanged receives rounded integer.
  - Slider min/max/divisions derived from TimerDefaults.
- Styling and customization:
  - Label and value display styled with AppTypography and AppColors.
- Integration:
  - Parent updates persisted settings or runtime configuration via onChanged.

```mermaid
classDiagram
class DurationPicker {
+String label
+int value
+ValueChanged~int~ onChanged
+build(context) Widget
}
```

**Diagram sources**
- [duration_picker.dart:10-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L10-L53)

**Section sources**
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

## Dependency Analysis
- Internal dependencies:
  - All components depend on TimerStatus for behavior branching.
  - TimerDisplay depends on AppColors and AppTypography for visuals; uses CustomPainter for rendering.
  - TimerControls depends on AppColors for button colors; uses Material’s FilledButton and IconButton.
  - PhaseIndicator depends on AppColors and AppTypography; uses AnimatedSwitcher.
  - DurationPicker depends on TimerDefaults for bounds and on AppColors/AppTypography for styling.
- External dependencies:
  - Flutter Material components and animations.
- Cohesion and coupling:
  - Components are cohesive around a single responsibility and loosely coupled via props and callbacks.
  - Shared theme and constants reduce duplication and ensure consistency.

```mermaid
graph LR
TS["TimerStatus"] --> TD["TimerDisplay"]
TS --> TC["TimerControls"]
TS --> PI["PhaseIndicator"]
AC["AppColors"] --> TD
AC --> TC
AC --> PI
AC --> DP["DurationPicker"]
AT["AppTypography"] --> TD
AT --> PI
AT --> DP
TDW["TimerDefaults"] --> DP
```

**Diagram sources**
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_controls.dart:6-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L6-L95)
- [phase_indicator.dart:7-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L7-L41)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [app_colors.dart:3-26](file://lib/core/theme/app_colors.dart#L3-L26)
- [app_typography.dart:3-44](file://lib/core/theme/app_typography.dart#L3-L44)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

**Section sources**
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:3-26](file://lib/core/theme/app_colors.dart#L3-L26)
- [app_typography.dart:3-44](file://lib/core/theme/app_typography.dart#L3-L44)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

## Performance Considerations
- TimerDisplay
  - Uses TweenAnimationBuilder for efficient progress interpolation.
  - CustomPaint ring repaints only when progress or color changes.
  - Consider caching frequently accessed theme values if used extensively.
- TimerControls
  - Stateless widgets avoid unnecessary rebuilds; keep parents stable to minimize recomposition.
- PhaseIndicator
  - AnimatedSwitcher with short duration keeps transitions snappy.
- DurationPicker
  - Slider with discrete divisions reduces unnecessary intermediate values.

[No sources needed since this section provides general guidance]

## Accessibility and Cross-Platform Considerations
- Accessibility
  - PhaseIndicator uses tooltips on secondary buttons; consider adding semantic labels and ARIA attributes where applicable.
  - Ensure sufficient color contrast between ring/text and backgrounds; AppColors provides semantic palettes.
  - Provide keyboard navigation support for buttons; use Material’s built-in focus management.
- Cross-platform
  - Components use Material widgets and platform-agnostic APIs; they render consistently across Android, iOS, web, macOS, Windows, and Linux.
  - For web/desktop, ensure focus outlines and hover states are visible; rely on Material defaults or theme overrides.
- Responsive design
  - TimerDisplay uses a fixed 280x280 box; wrap in a Container with flexible sizing or use LayoutBuilder to adapt to screen width.
  - Buttons and labels use Material typography scales; maintain readability on small screens by adjusting parent constraints.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- TimerDisplay does not update
  - Verify remainingSeconds and totalSeconds change; progress is computed from remaining/total.
  - Ensure status transitions trigger rebuilds in parent.
- TimerControls show wrong buttons
  - Confirm status matches TimerStatus values and that the correct callback is wired to each button.
- PhaseIndicator does not animate
  - Ensure the label changes so AnimatedSwitcher has different keys; verify the AnimatedSwitcher duration is acceptable.
- DurationPicker ignores changes
  - onChanged receives rounded integers; ensure parent persists and applies the new value.

**Section sources**
- [timer_display_test.dart:14-64](file://test/features/timer/presentation/widgets/timer_display_test.dart#L14-L64)
- [timer_controls_test.dart:14-79](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L14-L79)

## Conclusion
These UI components form a cohesive, theme-driven set that communicates timer state clearly and supports intuitive interactions. Their dumb design simplifies testing and reuse, while shared theme and constants ensure visual consistency. By following the customization and integration guidelines, teams can extend and adapt these components across platforms reliably.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Component Composition Patterns
- Parent composes TimerDisplay, PhaseIndicator, TimerControls, and DurationPicker.
- Parent holds TimerStatus and delegates actions to callbacks.
- Example flow: TimerDisplay reads remainingSeconds/totalSeconds/status; TimerControls renders contextual buttons; DurationPicker updates minutes within TimerDefaults bounds.

```mermaid
sequenceDiagram
participant Parent as "Parent Screen"
participant TD as "TimerDisplay"
participant TC as "TimerControls"
participant DP as "DurationPicker"
Parent->>TD : "remainingSeconds, totalSeconds, status"
TD-->>Parent : "visual countdown + progress"
Parent->>TC : "status"
TC-->>Parent : "buttons rendered"
Parent->>DP : "label, value, onChanged"
DP-->>Parent : "rounded value"
```

[No sources needed since this diagram shows conceptual workflow, not actual code structure]

### API Summary
- TimerDisplay
  - Props: remainingSeconds:int, totalSeconds:int, status:TimerStatus
  - Events: none
  - Styling: AppTypography.timerDisplay, AppColors (focus/break/idle)
- TimerControls
  - Props: status:TimerStatus, onStart/onPause/onResume/onSkip/onReset:VoidCallback
  - Events: callbacks invoked on button press
  - Styling: AppColors, AppTypography
- PhaseIndicator
  - Props: status:TimerStatus
  - Events: none
  - Styling: AppTypography.headline, AppColors
- DurationPicker
  - Props: label:String, value:int, onChanged:ValueChanged<int>
  - Events: onChanged(value:int)
  - Styling: AppTypography.label/body, AppColors
  - Bounds: TimerDefaults.min/max

**Section sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_controls.dart:6-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L6-L95)
- [phase_indicator.dart:7-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L7-L41)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)
- [app_colors.dart:3-26](file://lib/core/theme/app_colors.dart#L3-L26)
- [app_typography.dart:3-44](file://lib/core/theme/app_typography.dart#L3-L44)