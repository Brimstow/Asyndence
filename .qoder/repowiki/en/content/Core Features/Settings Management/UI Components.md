# UI Components

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [settings_page.dart](file://lib/features/settings/presentation/pages/settings_page.dart)
- [duration_picker.dart](file://lib/features/settings/presentation/widgets/duration_picker.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [settings_notifier.g.dart](file://lib/features/settings/application/settings_notifier.g.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [timer_defaults.dart](file://lib/core/constants/timer_defaults.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [settings_tile.dart](file://lib/features/settings/presentation/widgets/settings_tile.dart)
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
This document describes the settings UI components of the application, focusing on the SettingsPage layout, widget composition, and state integration patterns. It explains the DurationPicker widget implementation, user interaction patterns, and form validation feedback. It also covers the integration between UI components and SettingsNotifier, reactive updates, and state synchronization. Additional topics include settings page navigation, form layout, accessibility considerations, usage examples, customization options, responsive design patterns, and user experience considerations.

## Project Structure
The settings feature is organized into presentation, application, domain, and data layers:
- Presentation: Pages and widgets for rendering and capturing user input.
- Application: Riverpod providers and notifiers managing asynchronous state and persistence.
- Domain: Entities and repository interfaces representing persisted settings.
- Data: Repository implementations backed by SharedPreferences.

```mermaid
graph TB
subgraph "Presentation"
SP["SettingsPage<br/>(settings_page.dart)"]
DP["DurationPicker<br/>(duration_picker.dart)"]
ST["SettingsTile<br/>(settings_tile.dart)"]
end
subgraph "Application"
SN["SettingsNotifier<br/>(settings_notifier.dart)"]
SNG["Generated Notifier Code<br/>(settings_notifier.g.dart)"]
end
subgraph "Domain"
US["UserSettings<br/>(user_settings.dart)"]
SR["SettingsRepository<br/>(settings_repository.dart)"]
end
subgraph "Data"
SPR["SharedPrefsSettingsRepository<br/>(shared_prefs_settings_repository.dart)"]
end
subgraph "Core"
TD["TimerDefaults<br/>(timer_defaults.dart)"]
end
SP --> DP
SP --> SN
DP --> TD
SN --> SR
SR --> SPR
SPR --> TD
SNG -. internal .-> SN
```

**Diagram sources**
- [settings_page.dart:1-69](file://lib/features/settings/presentation/pages/settings_page.dart#L1-L69)
- [duration_picker.dart:1-54](file://lib/features/settings/presentation/widgets/duration_picker.dart#L1-L54)
- [settings_notifier.dart:1-55](file://lib/features/settings/application/settings_notifier.dart#L1-L55)
- [settings_notifier.g.dart](file://lib/features/settings/application/settings_notifier.g.dart)
- [user_settings.dart:1-21](file://lib/features/settings/domain/entities/user_settings.dart#L1-L21)
- [settings_repository.dart:1-10](file://lib/features/settings/domain/repositories/settings_repository.dart#L1-L10)
- [shared_prefs_settings_repository.dart:1-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L1-L42)
- [timer_defaults.dart:1-11](file://lib/core/constants/timer_defaults.dart#L1-L11)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [settings_page.dart:10-68](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L68)
- [settings_notifier.dart:10-54](file://lib/features/settings/application/settings_notifier.dart#L10-L54)

## Core Components
- SettingsPage: Renders the settings screen, displays loading and error states, and hosts two DurationPicker widgets for focus and break durations.
- DurationPicker: A dumb slider-based widget that accepts label, current value, and onChanged callback; constrains values to TimerDefaults bounds.
- SettingsNotifier: Riverpod AsyncNotifier that loads UserSettings asynchronously and exposes updateFocusMinutes and updateBreakMinutes methods.
- UserSettings: Freezed entity representing persisted settings with defaults from TimerDefaults.
- SharedPrefsSettingsRepository: Implements SettingsRepository using SharedPreferences with JSON serialization.
- SettingsTile: A reusable labeled row widget for future settings entries.

Key responsibilities and interactions:
- SettingsPage observes SettingsNotifier via Riverpod and renders DurationPickers bound to focusMinutes and breakMinutes.
- DurationPicker delegates value changes to SettingsNotifier through callbacks.
- SettingsNotifier persists updates via SettingsRepository and updates its own state reactively.

**Section sources**
- [settings_page.dart:10-68](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L68)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [settings_notifier.dart:22-54](file://lib/features/settings/application/settings_notifier.dart#L22-L54)
- [user_settings.dart:8-20](file://lib/features/settings/domain/entities/user_settings.dart#L8-L20)
- [shared_prefs_settings_repository.dart:10-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L41)
- [settings_tile.dart:6-29](file://lib/features/settings/presentation/widgets/settings_tile.dart#L6-L29)

## Architecture Overview
The settings UI follows a unidirectional data flow:
- UI reads state from Riverpod providers.
- UI invokes notifier methods via callbacks.
- Notifier updates state and persists changes.
- Persistence updates trigger reactive rebuilds.

```mermaid
sequenceDiagram
participant U as "User"
participant SP as "SettingsPage"
participant DP as "DurationPicker"
participant SN as "SettingsNotifier"
participant SR as "SettingsRepository"
participant SPR as "SharedPrefsSettingsRepository"
U->>SP : "Open Settings"
SP->>SN : "Watch settingsNotifierProvider"
SN-->>SP : "AsyncData(UserSettings)"
SP->>DP : "Render with label/value/onChanged"
U->>DP : "Adjust slider"
DP->>SP : "onChanged(value)"
SP->>SN : "updateFocusMinutes/updateBreakMinutes"
SN->>SN : "Compute new UserSettings"
SN->>SR : "save(UserSettings)"
SR->>SPR : "Persist JSON"
SPR-->>SR : "Success/Failure"
SR-->>SN : "Result"
SN-->>SP : "Rebuild with updated state"
```

**Diagram sources**
- [settings_page.dart:15-67](file://lib/features/settings/presentation/pages/settings_page.dart#L15-L67)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)

## Detailed Component Analysis

### SettingsPage
- Layout: Scaffold with AppBar and body Column.
- Navigation: Back button navigates to the home route.
- State integration: Uses ConsumerWidget to watch SettingsNotifier provider and render loading/error/data states.
- Form layout: Two DurationPicker instances stacked vertically with spacing and section header.

Accessibility and UX considerations:
- Clear section header for grouping related controls.
- Leading back button for intuitive navigation.
- Responsive padding for readability across devices.

Customization options:
- Adjust padding and typography via theme constants.
- Add more DurationPicker rows or SettingsTile entries as needed.

**Section sources**
- [settings_page.dart:10-68](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L68)

### DurationPicker
- Implementation: Stateless widget with label, value, and onChanged callback.
- Interaction: Slider constrained to TimerDefaults bounds; value rounded before invoking onChanged.
- Feedback: Displays current value next to the label; numeric unit appended for clarity.

Validation and constraints:
- Slider range derived from TimerDefaults min/max.
- Rounds incoming values to nearest integer to avoid fractional minutes.

Accessibility and UX considerations:
- Large touch targets for slider.
- Numeric display of current value.
- Consistent typography and color from theme.

**Section sources**
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### SettingsNotifier
- State model: AsyncNotifier wrapping UserSettings with keepAlive for persistence across routes.
- Initialization: Loads initial settings asynchronously from SettingsRepository; falls back to defaults on failure.
- Mutations: updateFocusMinutes and updateBreakMinutes compute new UserSettings and persist via _persist.
- Persistence: Updates state to AsyncData immediately, then saves to repository; errors are handled by the repository.

Reactive updates:
- Consumers rebuild automatically when state transitions occur.

**Section sources**
- [settings_notifier.dart:22-54](file://lib/features/settings/application/settings_notifier.dart#L22-L54)
- [user_settings.dart:8-20](file://lib/features/settings/domain/entities/user_settings.dart#L8-L20)

### UserSettings Entity
- Defaults: Uses TimerDefaults for focus and break minutes via @Default annotations.
- Serialization: Freezed-generated toJson/fromJson enable JSON persistence.

**Section sources**
- [user_settings.dart:8-20](file://lib/features/settings/domain/entities/user_settings.dart#L8-L20)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### SettingsRepository and SharedPrefsSettingsRepository
- Contract: Defines load/save returning Either<Failure, T>.
- Implementation: Reads/writes a JSON string under a single key; wraps exceptions into Failure.

Error handling:
- Load handles missing key by returning defaults.
- Save/load wrap exceptions into StorageFailure.

**Section sources**
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:10-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L41)

### SettingsTile
- Purpose: Reusable labeled row with a trailing widget for consistent settings list appearance.
- Usage: Suitable for future toggles, switches, or additional controls.

**Section sources**
- [settings_tile.dart:6-29](file://lib/features/settings/presentation/widgets/settings_tile.dart#L6-L29)

## Dependency Analysis
```mermaid
classDiagram
class SettingsPage
class DurationPicker
class SettingsNotifier
class UserSettings
class SettingsRepository
class SharedPrefsSettingsRepository
class TimerDefaults
SettingsPage --> DurationPicker : "renders"
SettingsPage --> SettingsNotifier : "consumes"
DurationPicker --> TimerDefaults : "bounds"
SettingsNotifier --> SettingsRepository : "uses"
SettingsRepository <|.. SharedPrefsSettingsRepository : "implements"
UserSettings --> TimerDefaults : "defaults"
```

**Diagram sources**
- [settings_page.dart:10-68](file://lib/features/settings/presentation/pages/settings_page.dart#L10-L68)
- [duration_picker.dart:7-53](file://lib/features/settings/presentation/widgets/duration_picker.dart#L7-L53)
- [settings_notifier.dart:22-54](file://lib/features/settings/application/settings_notifier.dart#L22-L54)
- [user_settings.dart:8-20](file://lib/features/settings/domain/entities/user_settings.dart#L8-L20)
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:10-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L41)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

**Section sources**
- [settings_notifier.dart:10-20](file://lib/features/settings/application/settings_notifier.dart#L10-L20)
- [shared_prefs_settings_repository.dart:10-41](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L41)

## Performance Considerations
- KeepAlive providers: settingsNotifierProvider and dependencies are kept alive to avoid reloading on route changes.
- Minimal rebuild scope: DurationPicker is a lightweight widget; updates are localized.
- Persistence batching: Each change triggers a single save operation; consider debouncing for rapid slider adjustments if needed.
- Asynchronous initialization: Initial load occurs once and is cached; UI remains responsive during load.

## Troubleshooting Guide
Common issues and resolutions:
- Settings fail to load: The notifier falls back to defaults on failure; verify SharedPreferences availability and JSON parsing.
- Settings fail to save: Repository wraps exceptions into Failure; check device permissions and storage health.
- Slider does not reflect latest value: Ensure the UI re-renders after state updates; confirm ConsumerWidget watches the correct provider.
- Validation feedback: DurationPicker enforces TimerDefaults bounds; if custom bounds are needed, adjust TimerDefaults and ensure UI constraints align.

**Section sources**
- [settings_notifier.dart:28-35](file://lib/features/settings/application/settings_notifier.dart#L28-L35)
- [shared_prefs_settings_repository.dart:19-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L40)
- [duration_picker.dart:43-49](file://lib/features/settings/presentation/widgets/duration_picker.dart#L43-L49)

## Conclusion
The settings UI components implement a clean separation of concerns with Riverpod-driven state management, immutable entities, and a straightforward persistence layer. The SettingsPage composes DurationPicker widgets to capture user preferences, while SettingsNotifier orchestrates asynchronous loading and saving. The design emphasizes accessibility, responsiveness, and maintainability, with clear extension points for additional settings.

## Appendices

### Component Usage Examples
- Rendering a DurationPicker:
  - Provide label, current value, and onChanged callback.
  - Bind value to focusMinutes or breakMinutes from SettingsNotifier state.
- Updating settings:
  - Call updateFocusMinutes or updateBreakMinutes from the notifier.
  - UI rebuilds automatically with the new state.

**Section sources**
- [settings_page.dart:47-61](file://lib/features/settings/presentation/pages/settings_page.dart#L47-L61)
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)

### Customization Options
- Typography and colors: Adjust AppTypography and AppColors to match brand guidelines.
- Bounds: Modify TimerDefaults to change minimum/maximum values; ensure UI constraints remain consistent.
- Layout: Add more DurationPicker rows or integrate SettingsTile for future controls.

**Section sources**
- [duration_picker.dart:26-50](file://lib/features/settings/presentation/widgets/duration_picker.dart#L26-L50)
- [timer_defaults.dart:5-10](file://lib/core/constants/timer_defaults.dart#L5-L10)

### Accessibility Considerations
- Ensure sufficient color contrast for labels and values.
- Provide clear labels and numeric units for sliders.
- Maintain focus order and keyboard operability for sliders.
- Offer larger hit targets for mobile interaction.

### Responsive Design Patterns
- Use flexible paddings and adaptive typography.
- Stack controls vertically with consistent spacing.
- Consider horizontal layouts for wider screens if adding more settings.