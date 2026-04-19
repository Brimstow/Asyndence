# Timer Controls Widget

<cite>
**Referenced Files in This Document**
- [timer_controls.dart](file://lib/features/timer/presentation/widgets/timer_controls.dart)
- [timer_controls_test.dart](file://test/features/timer/presentation/widgets/timer_controls_test.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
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
This document provides comprehensive documentation for the TimerControls widget, a presentation-layer component responsible for rendering interactive timer operation controls. It covers button functionality (start/pause/resume/skip/reset), contextual button sets based on timer status, styling and layout decisions, event handling patterns, accessibility features, and integration points with the broader timer system. The widget is intentionally stateless and receives all behavior via constructor parameters, enabling reuse across contexts and predictable testing.

## Project Structure
The TimerControls widget resides in the timer presentation layer and integrates with the timer notifier for state-driven behavior. The surrounding architecture demonstrates a clean separation of concerns:
- Presentation: TimerControls renders UI and delegates actions to callbacks
- Application: TimerNotifier manages timer lifecycle and state transitions
- Domain: TimerStatus defines the discrete states driving button visibility and labels
- Theme: AppColors supplies visual accents for different modes

```mermaid
graph TB
subgraph "Presentation Layer"
TP["TimerPage<br/>lib/features/timer/presentation/pages/timer_page.dart"]
TC["TimerControls<br/>lib/features/timer/presentation/widgets/timer_controls.dart"]
end
subgraph "Application Layer"
TN["TimerNotifier<br/>lib/features/timer/application/timer_notifier.dart"]
end
subgraph "Domain Layer"
TS["TimerStatus<br/>lib/features/timer/domain/enums/timer_status.dart"]
end
subgraph "Theme Layer"
AC["AppColors<br/>lib/core/theme/app_colors.dart"]
end
TP --> TC
TP --> TN
TC --> TS
TC --> AC
TN --> TS
```

**Diagram sources**
- [timer_page.dart:18-89](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L89)
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)

**Section sources**
- [timer_page.dart:18-89](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L89)
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

## Core Components
- TimerControls: Stateless widget that renders context-sensitive buttons based on TimerStatus. It exposes callbacks for all timer operations and encapsulates button styling and layout.
- _PrimaryButton: A styled filled button used for primary actions (Start, Pause, Resume, Start Next).
- _SecondaryButton: An outlined IconButton used for secondary actions (Skip, Reset) with tooltips for accessibility.
- TimerStatus: Enum defining the six states that drive button availability and labels.
- TimerPage: Integrates TimerControls into the main timer UI, wiring up callbacks to the TimerNotifier.
- TimerNotifier: Provides the timer lifecycle operations (start, pause, resume, skip, reset) invoked by TimerControls callbacks.
- AppColors: Supplies theme-aware colors, including a dedicated color for break mode primary actions.

Key responsibilities:
- Button selection and ordering are determined by the current TimerStatus.
- Primary and secondary buttons share consistent sizing and spacing.
- Accessibility is supported via tooltips and semantic labels.
- Styling is centralized in the button components with optional overrides.

**Section sources**
- [timer_controls.dart:9-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L137)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_page.dart:73-80](file://lib/features/timer/presentation/pages/timer_page.dart#L73-L80)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)

## Architecture Overview
The TimerControls widget participates in a unidirectional data flow:
- TimerPage observes TimerNotifier and passes the current TimerStatus and callbacks to TimerControls.
- TimerControls renders the appropriate button set based on TimerStatus.
- Button presses trigger callbacks supplied by TimerPage, which delegate to TimerNotifier to mutate state.
- TimerNotifier updates state, causing TimerPage to rebuild with new TimerStatus and callbacks.

```mermaid
sequenceDiagram
participant U as "User"
participant TP as "TimerPage"
participant TC as "TimerControls"
participant PB as "_PrimaryButton"
participant SB as "_SecondaryButton"
participant TN as "TimerNotifier"
U->>TP : "Open Timer Page"
TP->>TC : "Render with status and callbacks"
U->>PB : "Tap primary button"
PB->>TC : "onPressed callback"
TC->>TP : "Invoke callback"
TP->>TN : "Call operation (start/pause/resume)"
TN-->>TP : "State updated"
TP->>TC : "Re-render with new status"
```

**Diagram sources**
- [timer_page.dart:22-89](file://lib/features/timer/presentation/pages/timer_page.dart#L22-L89)
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)

## Detailed Component Analysis

### TimerControls Widget
Responsibilities:
- Render a centered row of action buttons based on TimerStatus.
- Provide clear, context-sensitive labels and icons for timer operations.
- Maintain consistent spacing and alignment across button layouts.

Button sets by status:
- idle: Start button only
- focusing: Skip → Pause → Reset (secondary buttons) with primary Pause
- paused: Reset → Resume (secondary and primary)
- breakTime: Skip → Pause (primary with break color) → Reset
- breakPaused: Reset → Resume (break color)
- completed: Start Next → Reset

Styling and layout:
- Primary buttons use filled style with optional color override for break mode.
- Secondary buttons use outlined icon buttons with consistent icon size and spacing.
- Horizontal spacing uses fixed gaps between buttons for readability and touch target safety.

Accessibility:
- Secondary buttons include tooltips for screen reader support and discoverability.
- Labels are text-based for primary buttons, ensuring semantics are explicit.

Integration:
- TimerPage supplies callbacks bound to TimerNotifier operations.
- TimerControls does not manage state; it is a pure presentation component.

**Section sources**
- [timer_controls.dart:9-95](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L95)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [timer_page.dart:73-80](file://lib/features/timer/presentation/pages/timer_page.dart#L73-L80)

### Primary Button (_PrimaryButton)
Responsibilities:
- Render a filled button with a label.
- Support optional color override for special modes (e.g., break mode).
- Forward onPressed to parent widget.

Implementation highlights:
- Uses Material’s filled button style.
- Optional background color applied when provided.
- Simple text child for clear semantics.

Customization options:
- Override color for thematic consistency with timer phase.
- Extendable to accept additional Material button properties if needed.

**Section sources**
- [timer_controls.dart:97-116](file://lib/features/timer/presentation/widgets/timer_controls.dart#L97-L116)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)

### Secondary Button (_SecondaryButton)
Responsibilities:
- Render an outlined IconButton with an icon and tooltip.
- Provide consistent sizing and spacing across the control bar.

Implementation highlights:
- Uses outlined IconButton for secondary actions.
- Fixed icon size for visual consistency.
- Tooltip text improves accessibility and discoverability.

Customization options:
- Change icon per action.
- Adjust tooltip text for internationalization.
- Add badge or overlay indicators if needed.

**Section sources**
- [timer_controls.dart:118-136](file://lib/features/timer/presentation/widgets/timer_controls.dart#L118-L136)

### State-Based Rendering Logic
The widget uses a switch expression keyed by TimerStatus to select the appropriate button composition. This ensures:
- Predictable UI behavior aligned with timer state.
- Minimal branching logic in build().
- Easy test coverage for each state.

```mermaid
flowchart TD
Start(["Build TimerControls"]) --> GetStatus["Read TimerStatus"]
GetStatus --> Switch{"Switch on TimerStatus"}
Switch --> |idle| Idle["Render Start button"]
Switch --> |focusing| Focus["Render Skip + Pause + Reset"]
Switch --> |paused| Paused["Render Reset + Resume"]
Switch --> |breakTime| Break["Render Skip + Pause (break color) + Reset"]
Switch --> |breakPaused| BreakPaused["Render Reset + Resume (break color)"]
Switch --> |completed| Completed["Render Start Next + Reset"]
Idle --> End(["Done"])
Focus --> End
Paused --> End
Break --> End
BreakPaused --> End
Completed --> End
```

**Diagram sources**
- [timer_controls.dart:33-94](file://lib/features/timer/presentation/widgets/timer_controls.dart#L33-L94)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

### Event Handling Patterns
- Callback injection: TimerControls receives all callbacks via constructor parameters, enabling decoupled testing and reuse.
- Parent delegation: TimerPage binds callbacks to TimerNotifier methods, ensuring state mutations occur in a single place.
- Consistent signatures: All callbacks are VoidCallback, simplifying wiring and reducing boilerplate.

Integration example:
- TimerPage constructs TimerControls and passes notifier methods for each operation.
- TimerControls invokes callbacks directly, leaving state management external.

**Section sources**
- [timer_page.dart:73-80](file://lib/features/timer/presentation/pages/timer_page.dart#L73-L80)
- [timer_controls.dart:10-25](file://lib/features/timer/presentation/widgets/timer_controls.dart#L10-L25)

### Accessibility Features
- Tooltips: Secondary buttons include tooltip text for improved discoverability.
- Semantic labels: Primary buttons use text labels for screen readers.
- Touch targets: Buttons use standard Material sizes and spacing to meet minimum hit area guidelines.

Testing evidence:
- Tests verify presence of expected labels for each state.
- Tap tests confirm callbacks are invoked on button press.

**Section sources**
- [timer_controls_test.dart:14-133](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L14-L133)
- [timer_controls.dart:118-136](file://lib/features/timer/presentation/widgets/timer_controls.dart#L118-L136)

### Responsive Design Patterns
- Centered layout: Buttons are arranged in a centered row to remain visually balanced across widths.
- Fixed spacing: Constant gaps between buttons ensure consistent rhythm on small and large screens.
- Adaptive sizing: Button components rely on Material defaults; icons and text scale with platform themes.

Practical considerations:
- On very narrow screens, consider wrapping buttons in a column or using overflow behavior if the row becomes cramped.
- Maintain sufficient spacing to prevent accidental taps in compact layouts.

**Section sources**
- [timer_controls.dart:28-31](file://lib/features/timer/presentation/widgets/timer_controls.dart#L28-L31)

### Keyboard Shortcut Integration
While TimerControls itself does not implement keyboard shortcuts, the parent page (TimerPage) can integrate platform-specific shortcuts:
- Use platform services to register global or window-local shortcuts.
- Route shortcut events to the same callbacks invoked by buttons (e.g., pause/resume/skip/reset).
- Keep shortcut labels synchronized with button tooltips for consistency.

[No sources needed since this section provides general guidance]

### Customization Options
Appearance:
- Override primary button color for themed modes (e.g., break mode).
- Customize iconography for secondary actions if localization or branding requires it.
- Adjust spacing constants to match brand guidelines.

Animation and feedback:
- Add Material ink splash or highlight effects via button style customization.
- Consider subtle transitions when switching states to reduce perceived latency.

Touch/click interaction:
- Ensure adequate hit areas and spacing for mobile/touch devices.
- Optionally add haptic feedback or sound cues at the parent level.

[No sources needed since this section provides general guidance]

## Dependency Analysis
TimerControls depends on:
- TimerStatus for rendering logic
- AppColors for optional theming
- Parent-provided callbacks for behavior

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
+breakPrimary : Color
}
TimerControls --> TimerStatus : "switches on"
TimerControls --> _PrimaryButton : "composes"
TimerControls --> _SecondaryButton : "composes"
TimerControls --> AppColors : "optional color"
```

**Diagram sources**
- [timer_controls.dart:9-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L137)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)

**Section sources**
- [timer_controls.dart:9-137](file://lib/features/timer/presentation/widgets/timer_controls.dart#L9-L137)
- [timer_status.dart:1-21](file://lib/features/timer/domain/enums/timer_status.dart#L1-L21)

## Performance Considerations
- Stateless design: TimerControls is a StatelessWidget, minimizing rebuild costs.
- Efficient rendering: Switch-based composition avoids complex conditionals in build().
- Minimal allocations: Buttons are constructed once per state change; avoid unnecessary recomposition by passing stable callbacks from the parent.
- Theme integration: Using Material defaults leverages Flutter’s optimized rendering pipeline.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Buttons not appearing: Verify TimerStatus passed to TimerControls is correct and that the parent is passing the expected callbacks.
- Callbacks not firing: Confirm TimerPage wires TimerNotifier methods to the corresponding callbacks.
- Visual inconsistencies: Ensure AppColors are properly imported and that optional color overrides are applied consistently.
- Accessibility problems: Confirm tooltip text is present for secondary buttons and labels are descriptive for primary buttons.

Testing references:
- Presence assertions for labels in each state.
- Tap tests verifying callback invocation.

**Section sources**
- [timer_controls_test.dart:14-133](file://test/features/timer/presentation/widgets/timer_controls_test.dart#L14-L133)

## Conclusion
TimerControls is a focused, stateless widget that cleanly separates presentation from behavior. Its context-sensitive button rendering, consistent styling, and accessibility features make it a robust component in the timer UI. By delegating state management to TimerNotifier and relying on TimerStatus for rendering logic, it remains easy to test, maintain, and extend. Integrating keyboard shortcuts and theming is straightforward, and responsive adjustments can be made with minimal effort.