# Timer UI Components

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_display.dart](file://lib/features/timer/presentation/widgets/timer_display.dart)
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [phase_indicator.dart](file://lib/features/timer/presentation/widgets/phase_indicator.dart)
- [session_counter.dart](file://lib/features/timer/presentation/widgets/session_counter.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [app_theme.dart](file://lib/core/theme/app_theme.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [time_format.dart](file://lib/core/utils/time_format.dart)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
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
10. [Appendices](#appendices)

## Introduction
This document describes the timer UI components and user interaction patterns in the application. It focuses on four primary widgets:
- TimerDisplay: a circular progress ring with MM:SS countdown and visual feedback
- TimerControls: context-sensitive control buttons with keyboard shortcuts
- PhaseIndicator: current timer phase label with color-coded visual cues
- SessionCounter: completed work sessions counter

It explains component composition, props, event handling, and integration with the underlying state management system built on Riverpod and a pure reducer. It also covers customization, styling, responsive behavior, and accessibility.

## Project Structure
The timer feature is organized under features/timer with presentation widgets, application state (Riverpod), and domain logic (state, events, reducer). The main app initializes platform services and theme, then mounts the router and pages.

```mermaid
graph TB
subgraph "App Initialization"
MAIN["lib/main.dart"]
THEME["lib/core/theme/app_theme.dart"]
ROUTER["lib/routing/app_router.dart"]
end
subgraph "Timer Feature"
PAGE["lib/features/timer/presentation/pages/timer_page.dart"]
DISPLAY["lib/features/timer/presentation/widgets/timer_display.dart"]
CONTROLS["lib/features/timer/presentation/widgets/timer_controls.dart"]
PHASE["lib/features/timer/presentation/widgets/phase_indicator.dart"]
SESSION["lib/features/timer/presentation/widgets/session_counter.dart"]
NOTIFIER["lib/features/timer/application/timer_notifier.dart"]
REDUCER["lib/features/timer/domain/logic/timer_reducer.dart"]
STATE["lib/features/timer/domain/entities/timer_state.dart"]
STATUS["lib/features/timer/domain/enums/timer_status.dart"]
DEFAULTS["lib/core/constants/timer_defaults.dart"]
end
MAIN --> THEME
MAIN --> ROUTER
PAGE --> DISPLAY
PAGE --> CONTROLS
PAGE --> PHASE
PAGE --> SESSION
PAGE --> NOTIFIER
NOTIFIER --> REDUCER
REDUCER --> STATE
STATE --> STATUS
PAGE --> DEFAULTS
```

**Diagram sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:12-32](file://lib/features/timer/domain/entities/timer_state.dart#L12-L32)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

## Core Components
- TimerDisplay: renders a circular progress ring with centered MM:SS countdown. It reacts to pause/resume with a pulsing opacity effect and adapts ring color based on phase.
- TimerControls: presents context-sensitive buttons (Start/Pause/Resume/Skip/Reset) and integrates keyboard shortcuts for space, escape, and enter.
- PhaseIndicator: displays the current phase label (FOCUS/BREAK/READY/CURRENT) with animated transitions and phase-specific colors.
- SessionCounter: shows the number of completed sessions with a neutral label style.

These components are composed in TimerPage, which subscribes to the timer notifier and settings provider, and wires user actions to state transitions.

**Section sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)
- [session_counter.dart:9-19](file://lib/features/timer/presentation/widgets/session_counter.dart#L9-L19)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

## Architecture Overview
The timer UI follows a unidirectional data flow:
- TimerPage (ConsumerWidget) reads TimerState from TimerNotifier and settings
- User interactions trigger TimerNotifier methods
- TimerNotifier delegates pure state transitions to timerReducer
- TimerState updates propagate to widgets via Riverpod

```mermaid
sequenceDiagram
participant U as "User"
participant P as "TimerPage"
participant N as "TimerNotifier"
participant R as "timerReducer"
participant S as "TimerState"
U->>P : "Click controls or press keys"
P->>N : "Call action (start/pause/resume/skip/reset)"
N->>R : "_dispatch(event)"
R-->>N : "New TimerState"
N-->>P : "State update (via Provider)"
P->>P : "Rebuild widgets with new props"
P-->>U : "UI reflects new state"
```

**Diagram sources**
- [timer_page.dart:43-132](file://lib/features/timer/presentation/pages/timer_page.dart#L43-L132)
- [timer_notifier.dart:53-57](file://lib/features/timer/application/timer_notifier.dart#L53-L57)
- [timer_reducer.dart:9-17](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L17)

## Detailed Component Analysis

### TimerDisplay
- Purpose: Circular progress ring with centered MM:SS countdown and pause visual feedback
- Props:
  - remainingSeconds: int
  - totalSeconds: int
  - status: TimerStatus
- Behavior:
  - Calculates progress ratio and selects ring color per phase
  - Uses TweenAnimationBuilder for smooth progress interpolation
  - Wraps child with a pulsing opacity animation when paused
  - Renders two rings: background and progress, with a CustomPainter arc
  - Formats time with MM:SS using a shared formatter utility
- Visual feedback:
  - Ring color changes by phase (focus/break/paused)
  - Paused state pulses opacity for attention
- Responsive design:
  - Fixed 280x280 size; consider using constraints or layout builders for responsiveness
- Accessibility:
  - Text color matches ring color for contrast
  - No keyboard interaction; relies on parent controls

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
- [timer_display.dart:86-137](file://lib/features/timer/presentation/widgets/timer_display.dart#L86-L137)
- [timer_display.dart:139-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L139-L174)

**Section sources**
- [timer_display.dart:14-83](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L83)
- [timer_display.dart:86-137](file://lib/features/timer/presentation/widgets/timer_display.dart#L86-L137)
- [timer_display.dart:139-174](file://lib/features/timer/presentation/widgets/timer_display.dart#L139-L174)
- [time_format.dart](file://lib/core/utils/time_format.dart)

### TimerControls
- Purpose: Context-sensitive control buttons reflecting current TimerStatus
- Props:
  - status: TimerStatus
  - onStart, onPause, onResume, onSkip, onReset: VoidCallback
- Button layouts:
  - idle: Start
  - focusing: Skip → Pause → Reset
  - paused: Reset → Resume
  - breakTime: Skip → Pause (break color)
  - breakPaused: Reset → Resume (break color)
  - completed: Start Next → Reset
- Visual design:
  - Primary buttons use filled style; secondary use outlined IconButton
  - Secondary buttons include tooltips for accessibility
- Keyboard integration:
  - Space toggles start/pause/resume depending on status
  - Escape triggers reset
  - Enter starts when idle/completed, otherwise ignored
- Accessibility:
  - Tooltips on secondary buttons
  - Clear labeling and color coding

```mermaid
flowchart TD
Start(["User presses key"]) --> CheckStatus["Check TimerStatus"]
CheckStatus --> |Space & Idle/Completed| StartAction["onStart"]
CheckStatus --> |Space & Focusing| PauseAction["onPause"]
CheckStatus --> |Space & Paused/BreakPaused| ResumeAction["onResume"]
CheckStatus --> |Escape| ResetAction["onReset"]
CheckStatus --> |Enter & Idle/Completed| StartAction
CheckStatus --> |Enter & Other| Ignore["Ignore"]
```

**Diagram sources**
- [timer_page.dart:43-50](file://lib/features/timer/presentation/pages/timer_page.dart#L43-L50)
- [timer_page.dart:106-132](file://lib/features/timer/presentation/pages/timer_page.dart#L106-L132)

**Section sources**
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_page.dart:43-132](file://lib/features/timer/presentation/pages/timer_page.dart#L43-L132)

### PhaseIndicator
- Purpose: Displays current phase label with animated transitions and phase color
- Props:
  - status: TimerStatus
- Behavior:
  - Returns label-color pair based on status
  - Uses AnimatedSwitcher for smooth transitions
  - Uppercase label with letter spacing for emphasis
- Styling:
  - Uses headline typography and phase-specific colors

**Section sources**
- [phase_indicator.dart:10-41](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L10-L41)

### SessionCounter
- Purpose: Shows completed session count with contextual messaging
- Props:
  - completedSessions: int
- Behavior:
  - Displays "No sessions yet" when zero
  - Otherwise shows "Session N" with neutral color

**Section sources**
- [session_counter.dart:9-19](file://lib/features/timer/presentation/widgets/session_counter.dart#L9-L19)

### Composition in TimerPage
- Subscribes to TimerNotifier and SettingsNotifier
- Computes totalSeconds based on current status
- Passes derived props to child widgets
- Integrates keyboard shortcuts globally around the page
- Provides settings gear icon for navigation

**Section sources**
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

## Dependency Analysis
- Presentation depends on:
  - Theme constants (colors, typography)
  - TimerStatus enum for branching UI
  - TimerState for rendering props
- State management:
  - TimerNotifier orchestrates ticker and dispatches events
  - timerReducer defines deterministic state transitions
- Utilities:
  - time_format for MM:SS formatting
  - timer_defaults for initial durations

```mermaid
graph LR
THEME["Theme (colors, typography)"] --> DISPLAY["TimerDisplay"]
THEME --> PHASE["PhaseIndicator"]
THEME --> SESSION["SessionCounter"]
STATUS["TimerStatus"] --> DISPLAY
STATUS --> PHASE
STATUS --> CONTROLS["TimerControls"]
STATE["TimerState"] --> DISPLAY
STATE --> PAGE["TimerPage"]
STATE --> SESSION
PAGE --> NOTIFIER["TimerNotifier"]
NOTIFIER --> REDUCER["timerReducer"]
REDUCER --> STATE
```

**Diagram sources**
- [timer_display.dart:5-8](file://lib/features/timer/presentation/widgets/timer_display.dart#L5-L8)
- [phase_indicator.dart:3-5](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L3-L5)
- [session_counter.dart:3-4](file://lib/features/timer/presentation/widgets/session_counter.dart#L3-L4)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_state.dart:12-19](file://lib/features/timer/domain/entities/timer_state.dart#L12-L19)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

**Section sources**
- [timer_display.dart:5-8](file://lib/features/timer/presentation/widgets/timer_display.dart#L5-L8)
- [phase_indicator.dart:3-5](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L3-L5)
- [session_counter.dart:3-4](file://lib/features/timer/presentation/widgets/session_counter.dart#L3-L4)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [timer_state.dart:12-19](file://lib/features/timer/domain/entities/timer_state.dart#L12-L19)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)

## Performance Considerations
- TimerDisplay
  - CustomPainter redraws only when progress or color changes
  - Opacity animation uses AnimationController; ensure disposal to avoid leaks
  - Consider using LayoutBuilder or constraints for responsive sizing
- TimerControls
  - Stateless widgets minimize rebuild cost
  - Button widgets are lightweight; keep callback closures constant
- State updates
  - Pure reducer ensures predictable updates; avoid unnecessary rebuilds by passing stable callbacks
- Keyboard shortcuts
  - Shortcuts are handled at page level; ensure focus is managed to prevent conflicts

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Controls not responding
  - Verify TimerPage wires callbacks to TimerNotifier methods
  - Confirm TimerNotifier is in scope via ProviderScope
- Display not updating
  - Ensure TimerState updates are reflected in TimerPage props
  - Check that remainingSeconds and totalSeconds are computed correctly per status
- Paused state not pulsing
  - Confirm status is paused/breakPaused and _PauseWrapper is active
  - Verify AnimationController lifecycle (init, repeat, dispose)
- Keyboard shortcuts not working
  - Ensure CallbackShortcuts wraps the focused area
  - Check focus is set (autofocus) and keys match LogicalKeyboardKey constants
- Tests
  - Refer to unit tests for controls and display to validate behavior

**Section sources**
- [timer_page.dart:43-132](file://lib/features/timer/presentation/pages/timer_page.dart#L43-L132)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_display_test.dart](file://test/features/timer/presentation/widgets/timer_display_test.dart)

## Conclusion
The timer UI components are intentionally dumb and focused, delegating behavior to TimerPage and TimerNotifier. They provide clear visual feedback, context-sensitive controls, and accessible interactions. The architecture cleanly separates presentation, state, and logic, enabling easy customization and testing.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Prop Interfaces and Composition Patterns
- TimerDisplay
  - Props: remainingSeconds, totalSeconds, status
  - Composition: Centered in TimerPage; receives derived totalSeconds based on current phase
- TimerControls
  - Props: status, callbacks for all actions
  - Composition: Centered row in TimerPage; buttons adapt to status
- PhaseIndicator
  - Props: status
  - Composition: Above TimerDisplay in TimerPage
- SessionCounter
  - Props: completedSessions
  - Composition: Below TimerControls in TimerPage

**Section sources**
- [timer_display.dart:14-24](file://lib/features/timer/presentation/widgets/timer_display.dart#L14-L24)
- [timer_controls.dart:10-25](file://lib/features/timer/presentation/widgets/timer_controls.dart#L10-L25)
- [phase_indicator.dart:11-16](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L11-L16)
- [session_counter.dart:10-12](file://lib/features/timer/presentation/widgets/session_counter.dart#L10-L12)
- [timer_page.dart:67-84](file://lib/features/timer/presentation/pages/timer_page.dart#L67-L84)

### Styling and Theming Options
- Colors and Typography
  - Use AppColors and AppTypography for consistent theming
  - Override button colors per phase (e.g., break color for break actions)
- Customization Examples
  - Change ring thickness or size in TimerDisplay
  - Adjust animation duration or curve for smoother transitions
  - Modify label casing or spacing in PhaseIndicator
  - Localize labels and messages in SessionCounter

**Section sources**
- [timer_display.dart:5-8](file://lib/features/timer/presentation/widgets/timer_display.dart#L5-L8)
- [phase_indicator.dart:27-30](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L27-L30)
- [session_counter.dart:15-18](file://lib/features/timer/presentation/widgets/session_counter.dart#L15-L18)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)

### Responsive Behavior
- Current behavior
  - TimerDisplay uses fixed 280x280 size
  - TimerPage uses Center and SingleChildScrollView for scrolling on small screens
- Recommendations
  - Replace fixed size with constraints or LayoutBuilder
  - Use MediaQuery to adjust font sizes and paddings
  - Consider responsive breakpoints for column gaps and button sizes

**Section sources**
- [timer_display.dart:39-42](file://lib/features/timer/presentation/widgets/timer_display.dart#L39-L42)
- [timer_page.dart:57-62](file://lib/features/timer/presentation/pages/timer_page.dart#L57-L62)

### Accessibility Features
- Keyboard shortcuts
  - Space: toggle start/pause/resume
  - Escape: reset
  - Enter: start when idle/completed
- Buttons
  - Tooltips on secondary buttons
  - Clear labels and color coding
- Contrast and readability
  - Text color matches ring color in TimerDisplay
  - Neutral colors for labels in PhaseIndicator and SessionCounter

**Section sources**
- [timer_page.dart:43-50](file://lib/features/timer/presentation/pages/timer_page.dart#L43-L50)
- [timer_controls.dart:130-135](file://lib/features/timer/presentation/widgets/timer_controls.dart#L130-L135)
- [timer_display.dart:71-74](file://lib/features/timer/presentation/widgets/timer_display.dart#L71-L74)
- [phase_indicator.dart:24-32](file://lib/features/timer/presentation/widgets/phase_indicator.dart#L24-L32)
- [session_counter.dart:15-18](file://lib/features/timer/presentation/widgets/session_counter.dart#L15-L18)