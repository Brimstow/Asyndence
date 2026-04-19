# Session Counter Widget

<cite>
**Referenced Files in This Document**
- [session_counter.dart](file://lib/features/timer/presentation/widgets/session_counter.dart)
- [timer_page.dart](file://lib/features/timer/presentation/pages/timer_page.dart)
- [timer_notifier.dart](file://lib/features/timer/application/timer_notifier.dart)
- [timer_state.dart](file://lib/features/timer/domain/entities/timer_state.dart)
- [timer_reducer.dart](file://lib/features/timer/domain/logic/timer_reducer.dart)
- [timer_event.dart](file://lib/features/timer/domain/enums/timer_event.dart)
- [timer_status.dart](file://lib/features/timer/domain/enums/timer_status.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [timer_repository.dart](file://lib/features/timer/domain/repositories/timer_repository.dart)
- [timer_repository_impl.dart](file://lib/features/timer/data/timer_repository_impl.dart)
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
The SessionCounter widget is a focused, presentational component responsible for displaying the number of completed timer cycles. It renders a concise textual indicator showing either a default message when no sessions have been completed or a formatted label indicating the current session count. The widget is intentionally stateless and receives its data from parent widgets via constructor parameters, ensuring predictable rendering and easy testing.

## Project Structure
The SessionCounter widget resides within the timer feature's presentation layer and integrates with the broader timer system through Riverpod providers and the timer state machine.

```mermaid
graph TB
subgraph "Presentation Layer"
TimerPage["TimerPage<br/>Parent widget"]
SessionCounter["SessionCounter<br/>Stateless widget"]
end
subgraph "Application Layer"
TimerNotifier["TimerNotifier<br/>Riverpod Notifier"]
end
subgraph "Domain Layer"
TimerState["TimerState<br/>Immutable state"]
TimerReducer["timerReducer<br/>Pure state machine"]
TimerEvent["TimerEvent<br/>State events"]
TimerStatus["TimerStatus<br/>Phase enumeration"]
end
subgraph "Theme Layer"
AppColors["AppColors<br/>Semantic colors"]
AppTypography["AppTypography<br/>Typography scale"]
end
subgraph "Persistence Layer"
TimerRepo["TimerRepository<br/>Interface"]
TimerRepoImpl["InMemoryTimerRepository<br/>MVP stub"]
end
TimerPage --> SessionCounter
TimerPage --> TimerNotifier
TimerNotifier --> TimerState
TimerNotifier --> TimerReducer
TimerReducer --> TimerState
TimerState --> SessionCounter
SessionCounter --> AppColors
SessionCounter --> AppTypography
TimerRepoImpl --> TimerRepo
```

**Diagram sources**
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [session_counter.dart:9-19](file://lib/features/timer/presentation/widgets/session_counter.dart#L9-L19)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_event.dart:4-22](file://lib/features/timer/domain/enums/timer_event.dart#L4-L22)
- [timer_status.dart:2-20](file://lib/features/timer/domain/enums/timer_status.dart#L2-L20)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)
- [timer_repository.dart:7-9](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L9)
- [timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)

**Section sources**
- [session_counter.dart:1-20](file://lib/features/timer/presentation/widgets/session_counter.dart#L1-L20)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)

## Core Components
- SessionCounter: Stateless widget that renders the completed session count using theme-aware typography and color.
- TimerPage: Parent widget that subscribes to the timer provider and passes the current completedSessions value to SessionCounter.
- TimerNotifier: Riverpod notifier that manages the timer lifecycle and dispatches events to the reducer.
- TimerState: Immutable state container holding the current session count and other timer properties.
- timerReducer: Pure function implementing the finite state machine that updates TimerState based on TimerEvent.
- Theme integration: Uses AppColors and AppTypography for consistent visual presentation.

**Section sources**
- [session_counter.dart:9-19](file://lib/features/timer/presentation/widgets/session_counter.dart#L9-L19)
- [timer_page.dart:23-24](file://lib/features/timer/presentation/pages/timer_page.dart#L23-L24)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)

## Architecture Overview
The SessionCounter participates in a unidirectional data flow:
1. TimerPage subscribes to the timer notifier provider and reads the current TimerState.
2. TimerState exposes completedSessions, which TimerPage passes to SessionCounter.
3. SessionCounter renders the value using theme-appropriate styling.

```mermaid
sequenceDiagram
participant UI as "TimerPage"
participant Provider as "timerNotifierProvider"
participant Notifier as "TimerNotifier"
participant Reducer as "timerReducer"
participant State as "TimerState"
participant Counter as "SessionCounter"
UI->>Provider : watch()
Provider-->>UI : TimerState
UI->>Counter : completedSessions
Counter->>Counter : render text with theme
Note over UI,Counter : Data flows downward via props
```

**Diagram sources**
- [timer_page.dart:23-24](file://lib/features/timer/presentation/pages/timer_page.dart#L23-L24)
- [timer_notifier.dart:21-29](file://lib/features/timer/application/timer_notifier.dart#L21-L29)
- [timer_state.dart:11-19](file://lib/features/timer/domain/entities/timer_state.dart#L11-L19)
- [session_counter.dart:9-19](file://lib/features/timer/presentation/widgets/session_counter.dart#L9-L19)

## Detailed Component Analysis

### SessionCounter Widget
The SessionCounter widget is a StatelessWidget that:
- Accepts completedSessions as a required constructor parameter.
- Renders a Text widget with either a default message when count is zero or a formatted label when greater than zero.
- Applies theme colors and typography for consistent visual presentation.

```mermaid
classDiagram
class SessionCounter {
+int completedSessions
+build(context) Widget
}
class AppColors {
+Color onSurfaceDim
}
class AppTypography {
+TextStyle label
}
SessionCounter --> AppColors : "uses"
SessionCounter --> AppTypography : "uses"
```

**Diagram sources**
- [session_counter.dart:9-19](file://lib/features/timer/presentation/widgets/session_counter.dart#L9-L19)
- [app_colors.dart:21](file://lib/core/theme/app_colors.dart#L21)
- [app_typography.dart:33-37](file://lib/core/theme/app_typography.dart#L33-L37)

**Section sources**
- [session_counter.dart:9-19](file://lib/features/timer/presentation/widgets/session_counter.dart#L9-L19)
- [app_colors.dart:21](file://lib/core/theme/app_colors.dart#L21)
- [app_typography.dart:33-37](file://lib/core/theme/app_typography.dart#L33-L37)

### Data Binding with Timer State
TimerPage subscribes to the timer notifier provider and passes the current completedSessions value to SessionCounter. This establishes a reactive data flow where UI updates automatically when the underlying state changes.

```mermaid
sequenceDiagram
participant Page as "TimerPage"
participant Provider as "timerNotifierProvider"
participant State as "TimerState"
participant Counter as "SessionCounter"
Page->>Provider : watch()
Provider-->>Page : TimerState
Page->>Counter : completedSessions
Counter-->>Page : rendered text widget
```

**Diagram sources**
- [timer_page.dart:23-24](file://lib/features/timer/presentation/pages/timer_page.dart#L23-L24)
- [timer_page.dart:82-84](file://lib/features/timer/presentation/pages/timer_page.dart#L82-L84)
- [timer_state.dart:18](file://lib/features/timer/domain/entities/timer_state.dart#L18)

**Section sources**
- [timer_page.dart:23-24](file://lib/features/timer/presentation/pages/timer_page.dart#L23-L24)
- [timer_page.dart:82-84](file://lib/features/timer/presentation/pages/timer_page.dart#L82-L84)
- [timer_state.dart:18](file://lib/features/timer/domain/entities/timer_state.dart#L18)

### Counter Increment Logic and Timer Completion Events
The completedSessions field is incremented during specific state transitions in the timerReducer:
- Transition from breakPaused to idle increments completedSessions.
- Transition from breakTime to completed increments completedSessions.
- Resetting the timer returns completedSessions to zero.

```mermaid
flowchart TD
Start(["BreakTime/BreakPaused Tick"]) --> CheckZero{"remainingSeconds <= 1?"}
CheckZero --> |Yes| NextPhase["Transition to next phase"]
CheckZero --> |No| Decrement["Decrement remainingSeconds"]
NextPhase --> IncSessions["Increment completedSessions"]
IncSessions --> UpdateState["Update TimerState"]
Decrement --> UpdateState
UpdateState --> End(["State Updated"])
```

**Diagram sources**
- [timer_reducer.dart:55-73](file://lib/features/timer/domain/logic/timer_reducer.dart#L55-L73)
- [timer_reducer.dart:75-85](file://lib/features/timer/domain/logic/timer_reducer.dart#L75-L85)

**Section sources**
- [timer_reducer.dart:55-73](file://lib/features/timer/domain/logic/timer_reducer.dart#L55-L73)
- [timer_reducer.dart:75-85](file://lib/features/timer/domain/logic/timer_reducer.dart#L75-L85)

### Persistent Storage Integration
The timer repository interface defines methods for saving and loading session counts. The current implementation is an in-memory stub suitable for MVP. While the SessionCounter itself does not directly interact with persistence, the completedSessions value originates from TimerState, which is managed by the timer reducer and notifier.

```mermaid
classDiagram
class TimerRepository {
<<interface>>
+saveSessionCount(count) Future~Either~
+loadSessionCount() Future~Either~
}
class InMemoryTimerRepository {
-int _sessionCount
+saveSessionCount(count) Future~Either~
+loadSessionCount() Future~Either~
}
TimerRepository <|-- InMemoryTimerRepository
```

**Diagram sources**
- [timer_repository.dart:7-9](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L9)
- [timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)

**Section sources**
- [timer_repository.dart:7-9](file://lib/features/timer/domain/repositories/timer_repository.dart#L7-L9)
- [timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)

### Visual Representation Options and Formatting Patterns
The SessionCounter applies theme-aware styling:
- Typography: Uses AppTypography.label for consistent sizing and weight.
- Color: Uses AppColors.onSurfaceDim for subdued, readable text.
- Conditional formatting: Displays a default message when completedSessions is zero; otherwise, formats a session count label.

**Section sources**
- [session_counter.dart:15-18](file://lib/features/timer/presentation/widgets/session_counter.dart#L15-L18)
- [app_typography.dart:33-37](file://lib/core/theme/app_typography.dart#L33-L37)
- [app_colors.dart:21](file://lib/core/theme/app_colors.dart#L21)

### Accessibility Features for Numeric Displays
While the current implementation focuses on text rendering, accessibility considerations can be extended:
- Contrast ratios: Ensure sufficient contrast between text and background using semantic colors.
- Dynamic text scaling: Leverage Flutter's text scaling support by using theme-provided text styles.
- Content descriptions: For enhanced accessibility, consider adding semantic labels to the text content.

**Section sources**
- [app_colors.dart:16-21](file://lib/core/theme/app_colors.dart#L16-L21)
- [app_typography.dart:33-37](file://lib/core/theme/app_typography.dart#L33-L37)

## Dependency Analysis
The SessionCounter has minimal dependencies, promoting simplicity and testability:
- Depends on theme classes for styling.
- Receives data via constructor parameters, avoiding provider dependencies.

```mermaid
graph LR
SessionCounter["SessionCounter"] --> AppColors["AppColors"]
SessionCounter --> AppTypography["AppTypography"]
SessionCounter --> TimerPage["TimerPage"]
TimerPage --> TimerNotifier["TimerNotifier"]
TimerNotifier --> TimerReducer["timerReducer"]
TimerReducer --> TimerState["TimerState"]
```

**Diagram sources**
- [session_counter.dart:3-4](file://lib/features/timer/presentation/widgets/session_counter.dart#L3-L4)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

**Section sources**
- [session_counter.dart:3-4](file://lib/features/timer/presentation/widgets/session_counter.dart#L3-L4)
- [timer_page.dart:18-104](file://lib/features/timer/presentation/pages/timer_page.dart#L18-L104)
- [timer_notifier.dart:21-87](file://lib/features/timer/application/timer_notifier.dart#L21-L87)
- [timer_reducer.dart:9-103](file://lib/features/timer/domain/logic/timer_reducer.dart#L9-L103)
- [timer_state.dart:11-32](file://lib/features/timer/domain/entities/timer_state.dart#L11-L32)

## Performance Considerations
- Stateless rendering: SessionCounter is a StatelessWidget, enabling efficient rebuilds and reduced memory overhead.
- Minimal recomposition: Since it receives data via constructor parameters, it avoids unnecessary provider subscriptions.
- Theme integration: Using theme-provided styles ensures consistent performance across devices.

## Troubleshooting Guide
Common issues and resolutions:
- Incorrect session count display: Verify that TimerState.completedSessions is being passed correctly from TimerPage to SessionCounter.
- Styling inconsistencies: Ensure AppColors.onSurfaceDim and AppTypography.label are properly defined and applied.
- Persistence expectations: Understand that the current in-memory repository does not persist session counts; completedSessions resets on application restart.

**Section sources**
- [timer_page.dart:82-84](file://lib/features/timer/presentation/pages/timer_page.dart#L82-L84)
- [timer_state.dart:18](file://lib/features/timer/domain/entities/timer_state.dart#L18)
- [timer_repository_impl.dart:6-17](file://lib/features/timer/data/timer_repository_impl.dart#L6-L17)

## Conclusion
The SessionCounter widget provides a focused, theme-consistent display of completed timer sessions. Its integration with the timer state machine ensures accurate updates as sessions complete, while its stateless design promotes maintainability and testability. Future enhancements could include persistence integration and expanded formatting options for different display contexts.