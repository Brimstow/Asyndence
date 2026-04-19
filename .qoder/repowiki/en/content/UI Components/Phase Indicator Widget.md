# Phase Indicator Widget

<cite>
**Referenced Files in This Document**
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [project-state-and-phases.md](file://.agents/project-state-and-phases.md)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Accessibility Considerations](#accessibility-considerations)
9. [Usage Examples](#usage-examples)
10. [Troubleshooting Guide](#troubleshooting-guide)
11. [Conclusion](#conclusion)

## Introduction
The PhaseIndicator widget is a focused, presentational component that communicates the current timer phase (Focus, Break, Ready, Complete) to users through color-coded labels and typography. It integrates with the TimerStatus enumeration to reflect the application's state and uses a consistent color scheme and typography scale to maintain visual coherence across the interface. The widget participates in smooth transitions when the phase changes, enhancing the user experience without requiring internal state management.

## Project Structure
The PhaseIndicator resides within the timer feature's presentation layer and depends on shared theme resources and the TimerStatus enumeration. It is composed into the main TimerPage alongside other timer widgets such as TimerDisplay and TimerControls.

```mermaid
graph TB
subgraph "Presentation Layer"
PI["PhaseIndicator<br/>(phase_indicator.dart)"]
TP["TimerPage<br/>(timer_page.dart)"]
TD["TimerDisplay<br/>(timer_display.dart)"]
end
subgraph "Domain Layer"
TS["TimerStatus<br/>(timer_status.dart)"]
end
subgraph "Theme Layer"
AC["AppColors<br/>(app_colors.dart)"]
AT["AppTypography<br/>(app_typography.dart)"]
end
TP --> PI
PI --> TS
PI --> AC
PI --> AT
TD --> AC
TD --> AT
```

**Diagram sources**
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)

**Section sources**
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

## Core Components
- PhaseIndicator: A stateless widget that renders the current phase label with appropriate color and typography. It uses AnimatedSwitcher for smooth transitions between labels and switches on TimerStatus to determine label text and color.
- TimerStatus: An enumeration defining the possible states of the timer, including idle, focusing, paused, breakTime, breakPaused, and completed.
- AppColors: A semantic color palette providing distinct colors for focus and break phases, along with neutral and error colors.
- AppTypography: A typography scale that defines font sizes, weights, letter spacing, and line heights used consistently across the application.

Key responsibilities:
- PhaseIndicator: Renders the phase label, applies color and typography, and manages transitions.
- TimerStatus: Provides the discrete state values used by the widget to select label and color.
- AppColors/AppTypography: Supply design tokens ensuring visual consistency.

**Section sources**
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)

## Architecture Overview
The PhaseIndicator is intentionally dumb, receiving the current TimerStatus via constructor and computing the label and color internally. It does not manage state or depend on external providers, promoting reusability and testability. TimerPage orchestrates the overall layout and supplies the current status from the timer notifier provider.

```mermaid
sequenceDiagram
participant Page as "TimerPage"
participant Provider as "timerNotifierProvider"
participant State as "TimerState"
participant Indicator as "PhaseIndicator"
Page->>Provider : "watch()"
Provider-->>Page : "TimerState"
Page->>State : "Read status"
Page->>Indicator : "Pass status"
Indicator->>Indicator : "Compute label and color"
Indicator-->>Page : "Render label with color"
```

**Diagram sources**
- [timer_page.dart:22-65](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L65)
- [phase_indicator.dart:18-40](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L18-L40)

**Section sources**
- [timer_page.dart:22-65](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L65)
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)

## Detailed Component Analysis

### PhaseIndicator Implementation
The widget is a StatelessWidget that:
- Receives TimerStatus via constructor
- Computes label and color using a switch expression over TimerStatus
- Renders the label in uppercase with headline typography and custom letter spacing
- Wraps the Text in AnimatedSwitcher for smooth transitions

```mermaid
classDiagram
class PhaseIndicator {
+TimerStatus status
+build(context) Widget
-_labelAndColor ()(String, Color)
}
class TimerStatus {
<<enum>>
+idle
+focusing
+paused
+breakTime
+breakPaused
+completed
}
class AppColors {
<<class>>
+focusPrimary Color
+breakPrimary Color
+onSurfaceDim Color
}
class AppTypography {
<<class>>
+headline TextStyle
}
PhaseIndicator --> TimerStatus : "switches on"
PhaseIndicator --> AppColors : "uses"
PhaseIndicator --> AppTypography : "uses"
```

**Diagram sources**
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [app_colors.dart:8-21](file://lib/core/theme/app_colors.dart#L8-L21)
- [app_typography.dart:21-25](file://lib/core/theme/app_typography.dart#L21-L25)

**Section sources**
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)

### Color Scheme and Typography
- Focus phase: Uses focusPrimary color for energetic, warm identification.
- Break phase: Uses breakPrimary color for calm, cool identification.
- Idle/Completed: Uses onSurfaceDim for neutral, low-emphasis presentation.
- Typography: headline style with increased letter spacing for emphasis and readability.

These choices align with the broader application theme and ensure consistent visual semantics across widgets like TimerDisplay.

**Section sources**
- [phase_indicator.dart:35-40](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L35-L40)
- [app_colors.dart:8-21](file://lib/core/theme/app_colors.dart#L8-L21)
- [app_typography.dart:21-25](file://lib/core/theme/app_typography.dart#L21-L25)

### Animation Transitions
AnimatedSwitcher provides a 300-millisecond transition when the label changes, keyed by the label text. This ensures smooth visual continuity when moving between Focus, Break, Ready, and Complete states.

```mermaid
flowchart TD
Start(["Build PhaseIndicator"]) --> Compute["Compute label and color"]
Compute --> Switcher["AnimatedSwitcher with 300ms duration"]
Switcher --> Render["Render Text with headline style"]
Render --> End(["Transition Complete"])
```

**Diagram sources**
- [phase_indicator.dart:22-32](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L22-L32)

**Section sources**
- [phase_indicator.dart:22-32](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L22-L32)

### Integration with TimerDisplay
While PhaseIndicator focuses on phase identity, TimerDisplay emphasizes time progression with its own color and animation patterns. Together, they provide complementary visual feedback: PhaseIndicator communicates intent and phase, while TimerDisplay communicates timing and progress.

**Section sources**
- [timer_display.dart:14-82](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L82)

## Dependency Analysis
The PhaseIndicator has minimal dependencies:
- Direct dependencies: TimerStatus, AppColors, AppTypography
- Indirect dependency: AnimatedSwitcher from Flutter framework
- No internal state or provider dependencies, keeping the widget dumb and reusable

```mermaid
graph LR
PI["PhaseIndicator"] --> TS["TimerStatus"]
PI --> AC["AppColors"]
PI --> AT["AppTypography"]
PI --> AS["AnimatedSwitcher"]
```

**Diagram sources**
- [phase_indicator.dart:1-5](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L5)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart:1-26](file://lib/core/theme/app_colors.dart#L1-L26)
- [app_typography.dart:1-44](file://lib/core/theme/app_typography.dart#L1-L44)

**Section sources**
- [phase_indicator.dart:1-5](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L1-L5)

## Performance Considerations
- Stateless widget: No internal state reduces rebuild overhead.
- Minimal recomputation: Label and color derived from TimerStatus switch, constant-time operation.
- Transition duration: 300ms strikes a balance between responsiveness and smoothness.
- Typography and color usage: Static theme constants avoid runtime calculations.

[No sources needed since this section provides general guidance]

## Accessibility Considerations
- Color contrast: Focus and break colors are selected for high contrast against dark backgrounds.
- Motion sensitivity: AnimatedSwitcher duration is moderate; users who are motion-sensitive can still perceive transitions without discomfort.
- Color-blind considerations: The design relies on distinct colors rather than color alone. To further support color-blind users, consider adding subtle icons or patterns alongside the color coding. The project's broader design philosophy emphasizes semantic color usage, but explicit icons or hatching patterns could improve discrimination.

[No sources needed since this section provides general guidance]

## Usage Examples
- Basic integration: Pass the current TimerStatus from TimerPage to PhaseIndicator.
- Consistent theming: Use headline typography and the computed color for phase-specific labels.
- State-driven updates: Rely on TimerPage to watch the timer notifier and pass the latest status to the widget.

Integration example path:
- TimerPage reads TimerState and passes status to PhaseIndicator.
- PhaseIndicator computes label and color based on TimerStatus.
- The widget renders with AnimatedSwitcher for smooth transitions.

**Section sources**
- [timer_page.dart:22-65](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L65)
- [phase_indicator.dart:18-40](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L18-L40)

## Troubleshooting Guide
- Label not updating: Verify that TimerPage is watching the timer notifier provider and passing the latest status to PhaseIndicator.
- Incorrect color: Confirm that TimerStatus values match the expected states and that AppColors focusPrimary/breakPrimary/onSurfaceDim are correctly defined.
- Transition not triggering: Ensure AnimatedSwitcher is provided with a stable key (ValueKey based on label) and that the label text changes when the phase changes.
- Typography mismatch: Check that headline style is applied consistently and that letter spacing is set appropriately.

**Section sources**
- [timer_page.dart:22-65](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L65)
- [phase_indicator.dart:22-32](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L22-L32)

## Conclusion
The PhaseIndicator widget delivers a concise, accessible, and visually consistent representation of the current timer phase. Its dumb design, combined with a clear color scheme and typography, enables seamless integration into the broader timer interface. By aligning with TimerStatus and the shared theme system, it maintains phase display consistency across the application while supporting smooth transitions and future enhancements such as additional visual cues for improved accessibility.