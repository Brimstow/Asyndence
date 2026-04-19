# Dynamic Icon System

<cite>
**Referenced Files in This Document**
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [windows_platform_service.dart](file://lib/core/platform/windows_platform_service.dart)
- [platform_providers.dart](file://lib/core/platform/platform_providers.dart)
- [platform_service.dart](file://lib/core/platform/platform_service.dart)
- [noop_platform_service.dart](file://lib/core/platform/noop_platform_service.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
- [icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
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
This document explains the dynamic icon rendering system used by Ultradian Timer to provide animated progress feedback in the Windows taskbar and system tray. The system converts the current timer state into a 32x32 PNG, wraps it into a Windows ICO file, and updates the application icon via native Windows APIs. It also covers the underlying rendering pipeline, FFI bindings, memory management, and platform-specific considerations.

## Project Structure
The dynamic icon system spans several Dart files organized by responsibility:
- Icon specification and rendering: IconRenderSpec and renderIconPng
- Windows-specific icon conversion and native calls: wrapPngInIco and FFI bindings
- Platform abstraction and Windows implementation: PlatformService and WindowsPlatformService
- Reactive synchronization: platform_providers
- Shared theme colors: AppColors
- Tests validating behavior and format correctness

```mermaid
graph TB
subgraph "Platform Abstraction"
PS["PlatformService<br/>interface"]
WPS["WindowsPlatformService"]
NOP["NoopPlatformService"]
end
subgraph "Icon Pipeline"
IR["IconRenderSpec<br/>buildIconSpec"]
RND["renderIconPng"]
FFI["wrapPngInIco<br/>Win32 FFI"]
end
subgraph "Reactive Sync"
PP["platform_providers<br/>_syncDynamicIcon"]
end
subgraph "Theme"
AC["AppColors"]
end
PP --> IR
IR --> RND
RND --> WPS
WPS --> FFI
PS --> WPS
PS --> NOP
IR --> AC
```

**Diagram sources**
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)
- [app_colors.dart:8-13](file://lib/core/theme/app_colors.dart#L8-L13)

**Section sources**
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)
- [icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [windows_platform_service.dart:1-168](file://lib/core/platform/windows_platform_service.dart#L1-L168)
- [platform_service.dart:1-51](file://lib/core/platform/platform_service.dart#L1-L51)
- [noop_platform_service.dart:1-36](file://lib/core/platform/noop_platform_service.dart#L1-L36)
- [app_colors.dart:1-27](file://lib/core/theme/app_colors.dart#L1-L27)

## Core Components
- IconRenderSpec: Immutable data describing what to render (progress fraction, phase color, display text, dimmed flag). Built from TimerState.
- renderIconPng: Uses dart:ui to draw a 32x32 PNG with a dark circular background, a track ring, a progress arc, and centered countdown text.
- wrapPngInIco: Converts a PNG into a Windows ICO by prepending a 6-byte header and a 16-byte directory entry.
- WindowsPlatformService: Orchestrates icon updates on Windows, writing ICO to a temporary file and applying it via Win32 APIs.
- PlatformService: Abstract interface for platform-specific integrations; NoopPlatformService provides stubs for non-Windows environments.
- AppColors: Provides semantic colors for focus/break phases used in icon rendering.

Key constraints and formats:
- Fixed icon size: 32x32 pixels
- Output format: PNG for rendering, ICO for Windows icon consumption
- Dimmed arcs: 40% opacity when paused or idle

**Section sources**
- [icon_render_spec.dart:9-40](file://lib/core/platform/icon_render_spec.dart#L9-L40)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [platform_service.dart:23-30](file://lib/core/platform/platform_service.dart#L23-L30)
- [app_colors.dart:8-13](file://lib/core/theme/app_colors.dart#L8-L13)

## Architecture Overview
The icon rendering pipeline transforms timer state into a visual indicator in the Windows taskbar and system tray. The process is reactive and optimized to avoid unnecessary work.

```mermaid
sequenceDiagram
participant Timer as "TimerState"
participant Spec as "buildIconSpec"
participant Renderer as "renderIconPng"
participant Service as "WindowsPlatformService"
participant FFI as "wrapPngInIco + Win32 FFI"
participant Win as "Windows Shell"
Timer->>Spec : "Build IconRenderSpec"
Spec-->>Timer : "IconRenderSpec?"
Timer->>Renderer : "Render PNG (32x32)"
Renderer-->>Service : "PNG bytes"
Service->>FFI : "Wrap PNG → ICO"
FFI-->>Service : "ICO bytes"
Service->>Win : "Write ICO to temp file"
Service->>Win : "LoadImageW + WM_SETICON"
Win-->>Service : "Icon applied"
```

**Diagram sources**
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)

## Detailed Component Analysis

### Icon Rendering Pipeline
The pipeline converts a TimerState into a visual progress icon:
- Build IconRenderSpec from TimerState (phase color, dimmed flag, progress fraction, display text)
- Render a 32x32 PNG using dart:ui with:
  - Dark circular background
  - Track ring
  - Progress arc from 12 o'clock
  - Centered countdown text sized based on content length
- Encode to PNG and pass to platform service

```mermaid
flowchart TD
Start(["TimerState"]) --> Build["buildIconSpec"]
Build --> CheckSpec{"Spec is null?"}
CheckSpec --> |Yes| Clear["Clear dynamic icon"]
CheckSpec --> |No| Render["renderIconPng (32x32 PNG)"]
Render --> Service["WindowsPlatformService.updateDynamicIcon"]
Service --> End(["Icon updated"])
Clear --> End
```

**Diagram sources**
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)

**Section sources**
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

### IconRenderSpec and Timer State Mapping
IconRenderSpec encapsulates rendering parameters derived from TimerState:
- Color: focusPrimary for focus-related states, breakPrimary for break-related states
- Dimmed: true for idle and paused states
- Progress: fraction elapsed computed from remaining time and total duration
- Display text: minutes when ≥60s, else ":SS" format

```mermaid
classDiagram
class IconRenderSpec {
+double progress
+int phaseColor
+String displayText
+bool isDimmed
}
class TimerState {
+TimerStatus status
+int remainingSeconds
+int focusDurationSeconds
+int breakDurationSeconds
}
class AppColors {
+Color focusPrimary
+Color breakPrimary
}
TimerState --> IconRenderSpec : "buildIconSpec"
IconRenderSpec --> AppColors : "uses colors"
```

**Diagram sources**
- [icon_render_spec.dart:9-40](file://lib/core/platform/icon_render_spec.dart#L9-L40)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [app_colors.dart:8-13](file://lib/core/theme/app_colors.dart#L8-L13)

**Section sources**
- [icon_render_spec.dart:9-40](file://lib/core/platform/icon_render_spec.dart#L9-L40)
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [app_colors.dart:8-13](file://lib/core/theme/app_colors.dart#L8-L13)

### PNG Rendering Details
renderIconPng draws:
- Circular dark background (#121212)
- Track ring (#2A2A2A, 3px stroke)
- Progress arc from 12 o'clock using the phase color
- Centered countdown text sized to fit (13pt for ≤2 chars, 11pt otherwise)
- Encodes to PNG and returns Uint8List

Quality checks:
- Validates PNG signature and 32x32 dimensions in tests
- Ensures different specs produce different PNG bytes

**Section sources**
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [dynamic_icon_renderer_test.dart:42-108](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L108)

### Windows ICO Conversion and FFI
wrapPngInIco constructs a minimal ICO container:
- 6-byte header: reserved=0, type=1, count=1
- 16-byte directory entry: width/height (256 stored as 0), color planes, 32-bit depth, data size, data offset
- Appends PNG payload verbatim

WindowsPlatformService:
- Ensures HWND resolution and writes ICO to a temp file
- Applies icon via LoadImageW and WM_SETICON for both big and small icon slots
- Manages GDI handles: destroys previous icon after setting a new one
- Clears dynamic icon by restoring the executable’s embedded icon

Memory and lifecycle:
- Temporary ICO file deleted during dispose
- Current dynamic icon handle destroyed on cleanup

**Section sources**
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64)
- [windows_platform_service.dart:84-152](file://lib/core/platform/windows_platform_service.dart#L84-L152)

### Reactive Synchronization and Deduplication
platform_providers maintains lastIconSpec to skip redundant renders. On each timer tick:
- Update window title and tray tooltip
- Update taskbar progress
- Conditionally update dynamic icon only if spec changed

This reduces CPU/GPU work and avoids flicker.

**Section sources**
- [platform_providers.dart:34-62](file://lib/core/platform/platform_providers.dart#L34-L62)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

### Platform Abstraction and Cross-Platform Behavior
PlatformService defines the contract for dynamic icon updates. WindowsPlatformService implements it; NoopPlatformService provides stubs for non-Windows platforms.

**Section sources**
- [platform_service.dart:7-33](file://lib/core/platform/platform_service.dart#L7-L33)
- [windows_platform_service.dart:16-168](file://lib/core/platform/windows_platform_service.dart#L16-L168)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)

## Dependency Analysis
The system exhibits clean separation of concerns:
- IconRenderSpec depends on TimerState and AppColors
- renderIconPng depends on IconRenderSpec and dart:ui
- WindowsPlatformService depends on wrapPngInIco and Win32 FFI
- platform_providers orchestrates the reactive flow and deduplicates work

```mermaid
graph LR
TS["TimerState"] --> IR["IconRenderSpec"]
AC["AppColors"] --> IR
IR --> RND["renderIconPng"]
RND --> WPS["WindowsPlatformService"]
WPS --> FFI["wrapPngInIco + Win32 FFI"]
PP["platform_providers"] --> IR
PP --> RND
PP --> WPS
```

**Diagram sources**
- [icon_render_spec.dart:47-91](file://lib/core/platform/icon_render_spec.dart#L47-L91)
- [dynamic_icon_renderer.dart:20-94](file://lib/core/platform/dynamic_icon_renderer.dart#L20-L94)
- [windows_platform_service.dart:84-130](file://lib/core/platform/windows_platform_service.dart#L84-L130)
- [windows_icon_ffi.dart:135-168](file://lib/core/platform/windows_icon_ffi.dart#L135-L168)
- [platform_providers.dart:113-131](file://lib/core/platform/platform_providers.dart#L113-L131)

**Section sources**
- [icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [windows_platform_service.dart:1-168](file://lib/core/platform/windows_platform_service.dart#L1-L168)
- [platform_providers.dart:1-132](file://lib/core/platform/platform_providers.dart#L1-L132)

## Performance Considerations
- Deduplication: platform_providers tracks lastIconSpec to avoid re-rendering identical specs (e.g., paused states)
- Efficient rendering: renderIconPng uses a fixed 32x32 canvas and concise drawing operations
- Minimal allocations: wrapPngInIco copies PNG payload directly after the ICO header
- Resource cleanup: WindowsPlatformService destroys old GDI icons and deletes temp files on dispose
- Avoid unnecessary redraws: skip dynamic icon updates when spec is unchanged

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Icon not updating
  - Verify platform_providers is active and lastIconSpec changes appropriately
  - Confirm buildIconSpec returns a non-null spec for active states
- Incorrect icon size or format
  - Ensure renderIconPng outputs 32x32 PNG bytes
  - Validate ICO wrapper includes correct width/height and data offset
- Windows icon not applied
  - Check HWND resolution and temp file write permissions
  - Confirm LoadImageW returns a valid handle and WM_SETICON messages succeed
- Memory leaks or resource warnings
  - Ensure previous dynamic icon is destroyed after setting a new one
  - Verify temp ICO file deletion on dispose

Validation references:
- PNG signature and 32x32 dimensions verified in tests
- ICO header, directory entry, and payload correctness validated in tests
- IconRenderSpec equality and progress computation validated in tests

**Section sources**
- [dynamic_icon_renderer_test.dart:42-108](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L108)
- [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64)
- [icon_render_spec_test.dart:22-134](file://test/core/platform/icon_render_spec_test.dart#L22-L134)
- [windows_platform_service.dart:84-152](file://lib/core/platform/windows_platform_service.dart#L84-L152)

## Conclusion
The dynamic icon system delivers immediate, visual progress feedback by transforming timer state into a 32x32 PNG and applying it as a Windows taskbar icon. The design emphasizes correctness (32x32 PNG, proper ICO wrapping), performance (deduplication, efficient rendering), and safety (GDI handle and temp file management). The abstraction via PlatformService enables cross-platform compatibility while preserving rich Windows-specific capabilities.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Practical Workflows
- Generating a dynamic icon:
  - Build IconRenderSpec from TimerState
  - Render PNG via renderIconPng
  - Wrap PNG to ICO via wrapPngInIco
  - Write ICO to temp file and apply via WindowsPlatformService
- Restoring the static icon:
  - Call clearDynamicIcon to revert to the executable’s embedded icon

[No sources needed since this section provides general guidance]

### Platform-Specific Notes
- Windows: Uses Win32 APIs to set icons on both taskbar and title bar; requires ICO format
- Non-Windows: NoopPlatformService prevents runtime errors; dynamic icons are not applied

**Section sources**
- [platform_service.dart:23-30](file://lib/core/platform/platform_service.dart#L23-L30)
- [noop_platform_service.dart:6-36](file://lib/core/platform/noop_platform_service.dart#L6-L36)