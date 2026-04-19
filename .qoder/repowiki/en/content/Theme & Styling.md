# Theme & Styling

<cite>
**Referenced Files in This Document**
- [app_theme.dart](file://lib/core/theme/app_theme.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [app_typography.dart](file://lib/core/theme/app_typography.dart)
- [main.dart](file://lib/main.dart)
- [styles.xml](file://android/app/src/main/res/values/styles.xml)
- [styles-night.xml](file://android/app/src/main/res/values-night/styles.xml)
- [launch_background.xml](file://android/app/src/main/res/drawable/launch_background.xml)
- [launch_background_v21.xml](file://android/app/src/main/res/drawable-v21/launch_background.xml)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [app_router.dart](file://lib/routing/app_router.dart)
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
This document describes the theming and styling system of the application. It explains the design system approach, the AppTheme implementation, the semantic color system (AppColors), typography guidelines (AppTypography), and how themes are applied across platforms. It also covers customization options, dark/light mode support, platform-specific styling considerations, and accessibility-oriented design decisions. Examples of theme usage and consistency guidelines are included to help maintain a cohesive user experience across devices and contexts.

## Project Structure
The theming system is centralized under the core theme module and integrated at the application entry point. Platform-level styling is handled via Android XML resources, complemented by Windows-specific platform services that influence window and tray visuals.

```mermaid
graph TB
subgraph "Application"
MAIN["main.dart<br/>App bootstrap"]
ROUTER["app_router.dart<br/>Routing config"]
end
subgraph "Core Theme"
THEME["app_theme.dart<br/>Theme factory"]
COLORS["app_colors.dart<br/>Semantic palette"]
TYPO["app_typography.dart<br/>Typography scale"]
end
subgraph "Android Platform"
AND_STYLES["values/styles.xml<br/>Light theme"]
AND_NIGHT["values-night/styles.xml<br/>Dark theme"]
AND_LAUNCH["drawable*/launch_background.xml<br/>Launch background"]
end
subgraph "Windows Platform"
WIN_SERVICE["windows_platform_service.dart<br/>Taskbar/Tray integration"]
end
MAIN --> ROUTER
MAIN --> THEME
THEME --> COLORS
THEME --> TYPO
MAIN --> AND_STYLES
MAIN --> AND_NIGHT
MAIN --> AND_LAUNCH
MAIN --> WIN_SERVICE
```

**Diagram sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)
- [styles.xml:1-18](file://android/app/src/main/res/values/styles.xml#L1-L18)
- [styles-night.xml:1-18](file://android/app/src/main/res/values-night/styles.xml#L1-L18)
- [launch_background.xml:1-12](file://android/app/src/main/res/drawable/launch_background.xml#L1-L12)
- [launch_background_v21.xml:1-12](file://android/app/src/main/res/drawable-v21/launch_background.xml#L1-L12)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)
- [styles.xml:1-18](file://android/app/src/main/res/values/styles.xml#L1-L18)
- [styles-night.xml:1-18](file://android/app/src/main/res/values-night/styles.xml#L1-L18)
- [launch_background.xml:1-12](file://android/app/src/main/res/drawable/launch_background.xml#L1-L12)
- [launch_background_v21.xml:1-12](file://android/app/src/main/res/drawable-v21/launch_background.xml#L1-L12)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

## Core Components
- AppTheme: A theme factory that defines the dark theme and a light theme entrypoint. The dark theme is fully specified with explicit colorScheme, textTheme, and button/icon configurations. The light theme delegates to a seed-based ColorScheme derived from the focus primary color.
- AppColors: A semantic color palette organized by functional phase (focus/break), neutral backgrounds/surfaces, and semantic states (error). Colors are named by purpose to improve readability and reduce coupling to hues.
- AppTypography: A typography scale tailored for the timer’s prominence, including large display sizes for the timer display and smaller scales for headlines, body, labels, and captions.

Key characteristics:
- Dark-first design: The dark theme is fully configured and set as the default application theme.
- Light theme fallback: The light theme uses a seed-based ColorScheme, enabling automatic adaptation to system preferences when extended.
- Consistent text hierarchy: Typography constants are composed into themed text styles to ensure consistent sizing and spacing across components.
- Minimal platform coupling: Theming is primarily Flutter-centric, with Android resources handling launch and normal themes, and Windows services managing window/taskbar/notifications.

**Section sources**
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)

## Architecture Overview
The theming architecture integrates at the application bootstrap level. The main entry sets the theme on the top-level Material app, and the theme factory composes color and typography constants into a cohesive design system.

```mermaid
sequenceDiagram
participant Entry as "main.dart"
participant Router as "app_router.dart"
participant Theme as "app_theme.dart"
participant Colors as "app_colors.dart"
participant Typo as "app_typography.dart"
Entry->>Entry : "Initialize platform services"
Entry->>Router : "Configure routes"
Entry->>Theme : "Select theme (dark)"
Theme->>Colors : "Resolve semantic colors"
Theme->>Typo : "Resolve typography constants"
Entry-->>Entry : "MaterialApp.router with theme"
```

**Diagram sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)

## Detailed Component Analysis

### AppTheme: Theme Factory
AppTheme encapsulates two theme variants:
- Dark theme: Fully specified with explicit colorScheme, scaffold background, textTheme, iconButtonTheme, and filledButtonTheme. This ensures predictable rendering and strong contrast for extended focus sessions.
- Light theme: Uses a seed-based ColorScheme derived from the focus primary color, enabling future alignment with system appearance.

Design intent:
- Dark theme is primary and default, optimizing for low-light usage and sustained focus.
- Light theme is minimal and extensible, suitable for environments where dark mode is not desired.

Customization hooks:
- To adjust colors, modify AppColors and observe theme updates.
- To change typography, edit AppTypography constants and confirm textTheme composition.
- To add new button/icon variants, extend the respective theme data blocks.

**Section sources**
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)

### AppColors: Semantic Color System
AppColors organizes colors by functional purpose:
- Focus phase: Energetic and warm tones for active work periods.
- Break phase: Calming and cool tones for recovery.
- Neutral palette: Backgrounds, surfaces, and on-colors for readability and contrast.
- Semantic colors: Error and on-error for feedback and alerts.

Guidelines:
- Prefer semantic names over descriptive hues to decouple from trends.
- Use on-colors consistently to maintain readable text and icons against surfaces.
- Keep phase-specific colors distinct to support mental model clarity during timer transitions.

**Section sources**
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)

### AppTypography: Typography Scale
AppTypography defines a clear typographic hierarchy:
- Large display sizes for the timer to act as the visual anchor.
- Smaller scales for headings, body copy, labels, and captions to preserve readability and visual balance.

Usage pattern:
- Compose base styles with on-surface colors to ensure legibility across themes.
- Maintain consistent letter-spacing and line-height for rhythm and clarity.

**Section sources**
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)

### Theme Application in the App
The application sets the theme at startup:
- The main entry creates the app shell and applies AppTheme.dark() to MaterialApp.router.
- Routing is configured separately, ensuring theme availability across all screens.

Implications:
- All screens inherit the theme automatically.
- To switch to light mode, replace the selected theme variant in the main entry.

**Section sources**
- [main.dart:34-46](file://lib/main.dart#L34-L46)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)

### Android Platform Styling
Android resources define launch and normal themes:
- Light and dark variants align with OS dark mode settings.
- Launch background adapts to system background attributes for seamless transitions.

Platform notes:
- The light theme uses a white background; the dark theme uses a black background.
- Launch background resources ensure the splash screen matches the OS theme.

**Section sources**
- [styles.xml:1-18](file://android/app/src/main/res/values/styles.xml#L1-L18)
- [styles-night.xml:1-18](file://android/app/src/main/res/values-night/styles.xml#L1-L18)
- [launch_background.xml:1-12](file://android/app/src/main/res/drawable/launch_background.xml#L1-L12)
- [launch_background_v21.xml:1-12](file://android/app/src/main/res/drawable-v21/launch_background.xml#L1-L12)

### Windows Platform Styling
Windows services integrate with the native shell:
- Taskbar progress and mode are controlled programmatically.
- Dynamic icon updates and tray menu integration enhance the desktop presence.
- These services do not override Flutter theme but complement the overall native experience.

**Section sources**
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

## Dependency Analysis
The theme system exhibits low coupling and high cohesion:
- AppTheme depends on AppColors and AppTypography.
- The application entry depends on AppTheme and routing.
- Android resources depend on system attributes for launch and normal themes.
- Windows services are orthogonal to theme composition.

```mermaid
graph LR
MAIN["main.dart"] --> THEME["app_theme.dart"]
THEME --> COLORS["app_colors.dart"]
THEME --> TYPO["app_typography.dart"]
MAIN --> ROUTER["app_router.dart"]
MAIN --> AND1["styles.xml"]
MAIN --> AND2["styles-night.xml"]
MAIN --> WIN["windows_platform_service.dart"]
```

**Diagram sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [styles.xml:1-18](file://android/app/src/main/res/values/styles.xml#L1-L18)
- [styles-night.xml:1-18](file://android/app/src/main/res/values-night/styles.xml#L1-L18)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

**Section sources**
- [main.dart:14-46](file://lib/main.dart#L14-L46)
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)
- [app_router.dart:7-16](file://lib/routing/app_router.dart#L7-L16)
- [styles.xml:1-18](file://android/app/src/main/res/values/styles.xml#L1-L18)
- [styles-night.xml:1-18](file://android/app/src/main/res/values-night/styles.xml#L1-L18)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

## Performance Considerations
- Theme composition is constant-time and evaluated once per theme selection, minimizing runtime overhead.
- Using semantic colors and typography constants reduces repeated style recomputation.
- Avoid frequent theme switches; batch changes at the app boundary to prevent unnecessary rebuilds.

## Troubleshooting Guide
Common issues and resolutions:
- Theme not applying: Verify the theme is passed to the top-level Material app in the main entry.
- Inconsistent text colors: Ensure text styles are composed with on-colors from the semantic palette.
- Light/dark mismatch: Confirm the intended theme is selected in the main entry and that Android resources align with OS dark mode.
- Windows taskbar/toolbar anomalies: Check service initialization and error logs for platform exceptions.

**Section sources**
- [main.dart:34-46](file://lib/main.dart#L34-L46)
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [styles.xml:1-18](file://android/app/src/main/res/values/styles.xml#L1-L18)
- [styles-night.xml:1-18](file://android/app/src/main/res/values-night/styles.xml#L1-L18)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)

## Conclusion
The theming and styling system centers on a dark-first design with a robust semantic color palette and a clear typography scale. AppTheme composes these elements into a cohesive, customizable system, while Android and Windows layers provide platform-appropriate launch and native integrations. By adhering to semantic naming, consistent text composition, and careful theme selection, the system supports accessibility, maintainability, and cross-platform consistency.

## Appendices

### Theme Customization Options
- Adjust focus/break colors in AppColors to reflect brand or phase semantics.
- Modify typography constants to fine-tune readability and hierarchy.
- Extend theme data blocks (e.g., button, icon, input) to add new component styles.
- Switch to the light theme by selecting the appropriate factory method in the main entry.

**Section sources**
- [app_theme.dart:9-51](file://lib/core/theme/app_theme.dart#L9-L51)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)
- [app_typography.dart:6-44](file://lib/core/theme/app_typography.dart#L6-L44)
- [main.dart:34-46](file://lib/main.dart#L34-L46)

### Accessibility Considerations
- Prioritize sufficient contrast between foreground and background colors for readability.
- Use on-colors consistently to maintain legibility across themes.
- Keep letter-spacing and line-height balanced to avoid eye strain during extended use.
- Provide alternative text and ARIA labels where applicable in widgets.

[No sources needed since this section provides general guidance]

### Cross-Platform Styling Differences
- Android: Launch and normal themes adapt to OS dark mode via resource qualifiers.
- Windows: Native taskbar progress and tray integration enhance the desktop experience without overriding Flutter theme.

**Section sources**
- [styles.xml:1-18](file://android/app/src/main/res/values/styles.xml#L1-L18)
- [styles-night.xml:1-18](file://android/app/src/main/res/values-night/styles.xml#L1-L18)
- [windows_platform_service.dart:16-210](file://lib/core/platform/windows_platform_service.dart#L16-L210)