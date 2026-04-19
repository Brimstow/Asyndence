# Timer Display Widget

<cite>
**Referenced Files in This Document**
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)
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
The TimerDisplay widget renders a circular progress ring with a centered MM:SS countdown. It integrates smooth progress interpolation via TweenAnimationBuilder, pause-state opacity pulsing, and a responsive 280x280 layout. The component derives its color scheme from semantic phase colors (focus/break) and applies typography designed for large, high-contrast readability. This document explains the implementation, styling system integration, and usage patterns.

## Project Structure
The TimerDisplay widget resides in the presentation layer and depends on domain enums, theme definitions, and shared utilities. It is composed into the main timer page and tested independently.

```mermaid
graph TB
subgraph "Presentation Layer"
TD["TimerDisplay<br/>(timer_display.dart)"]
end
subgraph "Domain Layer"
TS["TimerStatus<br/>(timer_status.dart)"]
end
subgraph "Theme Layer"
AC["AppColors<br/>(app_colors.dart)"]
AT["AppTypography<br/>(app_typography.dart)"]
end
subgraph "Utilities"
TF["formatMMSS<br/>(time_format.dart)"]
end
subgraph "Integration"
TP["TimerPage<br/>(timer_page.dart)"]
TT["TimerDisplay Tests<br/>(timer_display_test.dart)"]
end
TD --> TS
TD --> AC
TD --> AT
TD --> TF
TP --> TD
TT --> TD
```

**Diagram sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-12](file://lib/core/theme/app_typography.dart#L6-L12)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)
- [timer_page.dart:67-71](file://lib/features/timer/presentation/pages/timer_page.dart#L67-L71)
- [timer_display_test.dart:14-25](file://test/features/timer/presentation/widgets/timer_display_test.dart#L14-L25)

**Section sources**
- [timer_display.dart:10-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L10-L83)
- [timer_page.dart:67-71](file://lib/features/timer/presentation/pages/timer_page.dart#L67-L71)

## Core Components
- TimerDisplay: Stateless widget that computes progress, selects phase colors, and renders the ring and time text.
- _PauseWrapper: Animated wrapper that pulses opacity during pause states.
- _RingPainter: Custom painter that draws a circular progress arc with configurable stroke width and color.
- TimerStatus: Enum defining focus/break phases and pause states.
- AppColors/AppTypography: Theme constants for colors and typography.
- formatMMSS: Utility to format seconds into MM:SS strings.

**Section sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-12](file://lib/core/theme/app_typography.dart#L6-L12)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

## Architecture Overview
The TimerDisplay composes three layers:
- Data and state: Receives remainingSeconds, totalSeconds, and status from the timer notifier.
- Animation and layout: Uses TweenAnimationBuilder for smooth progress interpolation and a fixed 280x280 size.
- Rendering: Draws a background ring and a foreground progress ring using CustomPaint, overlays the formatted time text, and conditionally wraps the child with a pause opacity animation.

```mermaid
sequenceDiagram
participant Page as "TimerPage"
participant Display as "TimerDisplay"
participant Tween as "TweenAnimationBuilder"
participant Wrapper as "_PauseWrapper"
participant Canvas as "_RingPainter"
Page->>Display : "remainingSeconds, totalSeconds, status"
Display->>Display : "compute progress"
Display->>Tween : "tween(end=progress)"
Tween->>Display : "animatedProgress"
Display->>Canvas : "draw background ring (progress=1.0)"
Display->>Canvas : "draw progress ring (progress=animatedProgress)"
Display->>Wrapper : "wrap child if paused"
Wrapper-->>Display : "pulsing opacity or solid"
Display-->>Page : "Stack with rings + time text"
```

**Diagram sources**
- [timer_page.dart:67-71](file://lib/features/timer/presentation/pages/timer_page.dart#L67-L71)
- [timer_display.dart:27-76](file://lib/features/timer/presentation/widgets/timer_display.dart#L27-L76)
- [timer_display.dart:85-137](file://lib/features/timer/presentation/widgets/timer_display.dart#L85-L137)
- [timer_display.dart:139-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L139-L174)

## Detailed Component Analysis

### TimerDisplay Widget
- Props:
  - remainingSeconds: Current seconds to display.
  - totalSeconds: Total seconds for progress calculation.
  - status: TimerStatus to derive colors and pause behavior.
- Behavior:
  - Computes progress as remaining/total (or 1.0 when total is zero).
  - Selects ring color based on focus/break and pause states.
  - Renders two CustomPaint rings (background and progress) layered beneath a centered Text displaying MM:SS.
  - Wraps the time text with a pause animation when paused.

```mermaid
classDiagram
class TimerDisplay {
+int remainingSeconds
+int totalSeconds
+TimerStatus status
+build(context) Widget
-_ringColor Color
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
TimerDisplay --> _RingPainter : "draws rings"
```

**Diagram sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_display.dart:85-137](file://lib/features/timer/presentation/widgets/timer_display.dart#L85-L137)
- [timer_display.dart:139-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L139-L174)

**Section sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

### TweenAnimationBuilder and Smooth Progress Interpolation
- Purpose: Provides smooth transitions for the progress ring when remainingSeconds changes.
- Configuration: 300ms ease-in-out tween to animatedProgress, ensuring fluid updates without jarring jumps.

```mermaid
flowchart TD
Start(["Build TimerDisplay"]) --> Compute["Compute progress = remaining/total"]
Compute --> TweenStart["TweenAnimationBuilder start"]
TweenStart --> Animate["Animate progress over 300ms"]
Animate --> UpdateRing["Update _RingPainter(progress)"]
UpdateRing --> End(["Render frame"])
```

**Diagram sources**
- [timer_display.dart:33-37](file://lib/features/timer/presentation/widgets/timer_display.dart#L33-L37)
- [timer_display.dart:57-63](file://lib/features/timer/presentation/widgets/timer_display.dart#L57-L63)

**Section sources**
- [timer_display.dart:33-37](file://lib/features/timer/presentation/widgets/timer_display.dart#L33-L37)

### Pause Pulse Effects with _PauseWrapper
- Purpose: Visually communicate paused state by pulsing opacity.
- Implementation:
  - AnimationController with 1200ms duration and ease-in-out curve.
  - Opacity tweens from 1.0 to 0.4 when paused; repeats in reverse.
  - Starts/stops/reverses based on isPaused prop changes.

```mermaid
sequenceDiagram
participant Parent as "TimerDisplay"
participant Wrapper as "_PauseWrapper"
participant Controller as "AnimationController"
participant Opacity as "Opacity Tween"
Parent->>Wrapper : "isPaused=true"
Wrapper->>Controller : "repeat(reverse=true)"
Controller->>Opacity : "animate from 1.0 to 0.4"
Opacity-->>Wrapper : "pulsing values"
Wrapper-->>Parent : "FadeTransition(child)"
Parent->>Wrapper : "isPaused=false"
Wrapper->>Controller : "stop()"
Controller-->>Wrapper : "reset to 0"
```

**Diagram sources**
- [timer_display.dart:85-137](file://lib/features/timer/presentation/widgets/timer_display.dart#L85-L137)

**Section sources**
- [timer_display.dart:85-137](file://lib/features/timer/presentation/widgets/timer_display.dart#L85-L137)

### Custom Ring Drawing with _RingPainter
- Purpose: Draw a circular progress arc with rounded caps and configurable stroke width.
- Implementation:
  - Calculates center and radius based on canvas size and stroke width.
  - Paints a stroke arc starting from the top (-π/2) and sweeping 2π·progress radians.
  - Repaints only when progress or color changes.

```mermaid
flowchart TD
Start(["paint(canvas, size)"]) --> Center["Compute center and radius"]
Center --> Setup["Setup Paint (stroke, width, cap)"]
Setup --> Arc["Draw arc from -π/2 for 2π*progress"]
Arc --> End(["Done"])
```

**Diagram sources**
- [timer_display.dart:139-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L139-L174)

**Section sources**
- [timer_display.dart:139-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L139-L174)

### Styling System Integration
- Colors:
  - Focus phase: focusPrimary for rings and text.
  - Break phase: breakPrimary for rings and text.
  - Paused states: same phase color but opacity pulsing.
- Typography:
  - timerDisplay: large, thin font for high legibility at a glance.
- Background ring:
  - surfaceVariant provides subtle contrast against dark backgrounds.

**Section sources**
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-12](file://lib/core/theme/app_typography.dart#L6-L12)
- [timer_display.dart:48-63](file://lib/features/timer/presentation/widgets/timer_display.dart#L48-L63)

### Responsive Sizing and Layout
- Fixed 280x280 square layout ensures consistent visual weight and spacing.
- Stack centers the time text over the two rings for optimal readability.

**Section sources**
- [timer_display.dart:39-42](file://lib/features/timer/presentation/widgets/timer_display.dart#L39-L42)
- [timer_display.dart:65-67](file://lib/features/timer/presentation/widgets/timer_display.dart#L65-L67)

### Usage Examples
- Integration with timer state:
  - TimerPage reads remainingSeconds, totalSeconds, and status from the timer notifier and passes them to TimerDisplay.
  - totalSeconds is derived from focusDuration or breakDuration depending on the current status.
- Example props:
  - remainingSeconds: timerState.remainingSeconds
  - totalSeconds: computed from focus/break durations
  - status: timerState.status

**Section sources**
- [timer_page.dart:32-38](file://lib/features/timer/presentation/pages/timer_page.dart#L32-L38)
- [timer_page.dart:67-71](file://lib/features/timer/presentation/pages/timer_page.dart#L67-L71)

### Customization Options
- Colors:
  - Modify AppColors focusPrimary/breakPrimary to change phase colors.
  - Adjust surfaceVariant for the background ring contrast.
- Typography:
  - Override AppTypography.timerDisplay to change size, weight, or letter-spacing.
- Animation:
  - Adjust TweenAnimationBuilder duration or curve for different interpolation feel.
  - Tune _PauseWrapper controller duration and opacity range for pulse intensity.

**Section sources**
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-12](file://lib/core/theme/app_typography.dart#L6-L12)
- [timer_display.dart:33-37](file://lib/features/timer/presentation/widgets/timer_display.dart#L33-L37)
- [timer_display.dart:104-112](file://lib/features/timer/presentation/widgets/timer_display.dart#L104-L112)

## Dependency Analysis
- TimerDisplay depends on:
  - TimerStatus for color and pause logic.
  - AppColors for phase colors and surfaceVariant.
  - AppTypography for timerDisplay text style.
  - formatMMSS for time formatting.
- Internal dependencies:
  - _PauseWrapper depends on AnimationController and FadeTransition.
  - _RingPainter depends on Canvas and Paint.

```mermaid
graph LR
TD["TimerDisplay"] --> TS["TimerStatus"]
TD --> AC["AppColors"]
TD --> AT["AppTypography"]
TD --> TF["formatMMSS"]
TD --> PW["_PauseWrapper"]
TD --> RP["_RingPainter"]
PW --> FC["FadeTransition"]
RP --> CAN["Canvas/Paint"]
```

**Diagram sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-12](file://lib/core/theme/app_typography.dart#L6-L12)
- [time_format.dart:4-9](file://lib/core/utils/time_format.dart#L4-L9)

**Section sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)

## Performance Considerations
- CustomPaint repaint cost:
  - _RingPainter only repaints when progress or color changes, minimizing unnecessary work.
  - Keep strokeWidth small and avoid excessive canvas operations inside paint.
- Animation efficiency:
  - TweenAnimationBuilder uses a short 300ms curve; keep durations reasonable to avoid jank.
  - _PauseWrapper uses a single AnimationController with a simple opacity tween; ensure repeat cycles are stopped when not paused.
- Layout stability:
  - Fixed 280x280 size prevents layout thrashing.
  - Stack with centered alignment avoids expensive layout recalculations.
- Text rendering:
  - Large font sizes reduce per-character overhead; cache formatted strings if reused frequently.

**Section sources**
- [timer_display.dart:171-173](file://lib/features/timer/presentation/widgets/timer_display.dart#L171-L173)
- [timer_display.dart:104-112](file://lib/features/timer/presentation/widgets/timer_display.dart#L104-L112)
- [timer_display.dart:39-42](file://lib/features/timer/presentation/widgets/timer_display.dart#L39-L42)

## Troubleshooting Guide
- Incorrect time display:
  - Verify remainingSeconds and totalSeconds are passed correctly from TimerPage.
  - Confirm formatMMSS produces expected MM:SS output.
- Progress not updating:
  - Ensure TweenAnimationBuilder receives a new end value when remainingSeconds changes.
  - Check that progress is computed as remaining/total and clamped appropriately.
- Pause pulse not working:
  - Confirm isPaused flag is derived from TimerStatus.paused or TimerStatus.breakPaused.
  - Verify _PauseWrapper starts/stops the controller on prop changes.
- Colors appear wrong:
  - Validate TimerStatus mapping to focusPrimary/breakPrimary.
  - Ensure AppColors constants match theme expectations.
- Ring not visible:
  - Check strokeWidth and surfaceVariant contrast against background.
  - Confirm CustomPaint is sized and aligned properly within Stack.

**Section sources**
- [timer_page.dart:67-71](file://lib/features/timer/presentation/pages/timer_page.dart#L67-L71)
- [timer_display.dart:27-28](file://lib/features/timer/presentation/widgets/timer_display.dart#L27-L28)
- [timer_display.dart:30-31](file://lib/features/timer/presentation/widgets/timer_display.dart#L30-L31)
- [timer_display.dart:104-112](file://lib/features/timer/presentation/widgets/timer_display.dart#L104-L112)
- [timer_display.dart:78-82](file://lib/features/timer/presentation/widgets/timer_display.dart#L78-L82)
- [timer_display.dart:48-63](file://lib/features/timer/presentation/widgets/timer_display.dart#L48-L63)

## Conclusion
TimerDisplay delivers a polished, accessible countdown visualization through a combination of smooth progress interpolation, phase-aware coloring, and subtle pause feedback. Its integration with theme constants and utilities ensures consistent styling and maintainability. By following the usage patterns and performance guidelines outlined here, developers can confidently customize and optimize the component for diverse product needs.