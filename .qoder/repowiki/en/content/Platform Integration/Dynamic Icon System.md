# Dynamic Icon System

<cite>
**Referenced Files in This Document**
- [dynamic_icon_renderer.dart](file://lib/core/platform/dynamic_icon_renderer.dart)
- [icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [windows_icon_ffi.dart](file://lib/core/platform/windows_icon_ffi.dart)
- [app_colors.dart](file://lib/core/theme/app_colors.dart)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [icon_render_spec_test.dart](file://test/core/platform/icon_render_spec_test.dart)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
- [Contents.json](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json)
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
This document explains the dynamic icon rendering system that generates animated application icons with progress indicators based on timer states. It covers how IconRenderSpec describes what to render, how PNG bytes are produced and adapted for different platforms, and how the rendering pipeline works across Windows (ICO), macOS (app icon set), and other platforms. It also documents color customization, timing calculations, and performance/memory considerations.

## Project Structure
The dynamic icon system spans three primary areas:
- Platform-independent rendering logic that produces a 32x32 PNG from a specification
- Specification builder that maps timer state to icon attributes
- Platform-specific adapters that convert the PNG into native icon formats

```mermaid
graph TB
subgraph "Platform-independent"
IR["IconRenderSpec<br/>buildIconSpec()"]
PNG["renderIconPng()<br/>32x32 PNG"]
end
subgraph "Windows"
WR["wrapPngInIco()<br/>ICO container"]
W32["setIconFromFile()<br/>Win32 HWND"]
end
subgraph "macOS"
MAC["AppIcon.appiconset<br/>Contents.json"]
end
IR --> PNG
PNG --> WR
WR --> W32
PNG --> MAC
```

**Diagram sources**
- [dynamic_icon_renderer.dart:19-94](file://lib/core/platform/dynamic_icon_renderer.dart#L19-L94)
- [icon_render_spec.dart:42-91](file://lib/core/platform/icon_render_spec.dart#L42-L91)
- [windows_icon_ffi.dart:124-168](file://lib/core/platform/windows_icon_ffi.dart#L124-L168)
- [Contents.json:1-68](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json#L1-L68)

**Section sources**
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [Contents.json:1-68](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json#L1-L68)

## Core Components
- IconRenderSpec: Immutable data describing the icon’s progress, color, text, and dimming state.
- buildIconSpec: Translates a TimerState into an IconRenderSpec, selecting phase color and calculating progress and display text.
- renderIconPng: Draws a 32x32 PNG with a dark circular background, track ring, progress arc, and centered countdown text.
- wrapPngInIco: Wraps PNG bytes into a Windows ICO container for native icon loading.
- setIconFromFile: Uses Win32 APIs to apply the icon to a running application window.

Key behaviors:
- Progress is normalized from remaining time against either focus or break duration depending on phase.
- Display text switches between minute-based and colon-seconds formats based on remaining seconds.
- Dimmed state reduces arc opacity for paused/idle states.
- Completed state returns null to restore the static icon.

**Section sources**
- [icon_render_spec.dart:9-40](file://lib/core/platform/icon_render_spec.dart#L9-L40)
- [icon_render_spec.dart:42-91](file://lib/core/platform/icon_render_spec.dart#L42-L91)
- [dynamic_icon_renderer.dart:19-94](file://lib/core/platform/dynamic_icon_renderer.dart#L19-L94)
- [windows_icon_ffi.dart:124-168](file://lib/core/platform/windows_icon_ffi.dart#L124-L168)

## Architecture Overview
The rendering pipeline converts a timer state into a dynamic icon across platforms:

```mermaid
sequenceDiagram
participant TS as "TimerState"
participant Builder as "buildIconSpec()"
participant Spec as "IconRenderSpec"
participant Renderer as "renderIconPng()"
participant PNG as "PNG bytes"
participant Platform as "Platform Adapter"
TS->>Builder : "status, remaining, durations"
Builder-->>Spec : "phaseColor, progress, displayText, isDimmed"
Spec->>Renderer : "IconRenderSpec"
Renderer-->>PNG : "32x32 PNG bytes"
PNG->>Platform : "Windows ICO or macOS app icon"
```

**Diagram sources**
- [icon_render_spec.dart:42-91](file://lib/core/platform/icon_render_spec.dart#L42-L91)
- [dynamic_icon_renderer.dart:19-94](file://lib/core/platform/dynamic_icon_renderer.dart#L19-L94)
- [windows_icon_ffi.dart:124-168](file://lib/core/platform/windows_icon_ffi.dart#L124-L168)
- [Contents.json:1-68](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json#L1-L68)

## Detailed Component Analysis

### IconRenderSpec and buildIconSpec
IconRenderSpec encapsulates:
- progress: fraction elapsed in [0.0, 1.0]
- phaseColor: ARGB integer for the progress arc
- displayText: formatted time string (minutes or “:SS”)
- isDimmed: whether to reduce arc opacity

buildIconSpec selects:
- Colors from semantic palettes for focus/break phases
- Duration denominator based on current phase
- Display text formatting rules
- Progress clamping to [0.0, 1.0]

```mermaid
classDiagram
class IconRenderSpec {
+double progress
+int phaseColor
+String displayText
+bool isDimmed
+operator ==(other)
+hashCode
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
class Builder {
+buildIconSpec(state) IconRenderSpec?
}
Builder --> IconRenderSpec : "creates"
Builder --> TimerState : "reads"
Builder --> AppColors : "uses"
```

**Diagram sources**
- [icon_render_spec.dart:9-40](file://lib/core/platform/icon_render_spec.dart#L9-L40)
- [icon_render_spec.dart:42-91](file://lib/core/platform/icon_render_spec.dart#L42-L91)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)

**Section sources**
- [icon_render_spec.dart:9-40](file://lib/core/platform/icon_render_spec.dart#L9-L40)
- [icon_render_spec.dart:42-91](file://lib/core/platform/icon_render_spec.dart#L42-L91)
- [app_colors.dart:6-26](file://lib/core/theme/app_colors.dart#L6-L26)

### Rendering Pipeline (renderIconPng)
The renderer draws:
- A dark circular background
- A track ring outline
- A progress arc from 12 o’clock
- Centered countdown text sized to fit

Timing and color:
- Progress angle computed from progress × 2π
- Arc opacity 40% when dimmed
- Text font size adjusts based on digit count

```mermaid
flowchart TD
Start(["Start renderIconPng"]) --> Init["Initialize canvas 32x32"]
Init --> Background["Draw dark circular background"]
Background --> Track["Draw track ring"]
Track --> HasProgress{"progress > 0?"}
HasProgress --> |Yes| Arc["Draw progress arc<br/>from 12 o'clock"]
HasProgress --> |No| SkipArc["Skip arc"]
Arc --> Text["Build centered text layout"]
SkipArc --> Text
Text --> Layout["Layout paragraph constraints"]
Layout --> DrawText["Draw text at vertical center"]
DrawText --> ToImage["Record and rasterize to Image"]
ToImage --> Encode["Encode to PNG bytes"]
Encode --> Dispose["Dispose image resources"]
Dispose --> Done(["Return Uint8List"])
```

**Diagram sources**
- [dynamic_icon_renderer.dart:19-94](file://lib/core/platform/dynamic_icon_renderer.dart#L19-L94)

**Section sources**
- [dynamic_icon_renderer.dart:19-94](file://lib/core/platform/dynamic_icon_renderer.dart#L19-L94)

### Platform-Specific Icon Formats

#### Windows (ICO)
- The PNG bytes are wrapped into a minimal ICO container with a 6-byte header and 16-byte directory entry.
- The resulting ICO is suitable for LoadImageW and WM_SETICON.
- The adapter locates the Flutter HWND and applies both big and small icon sizes.

```mermaid
sequenceDiagram
participant PNG as "PNG bytes"
participant WRAP as "wrapPngInIco()"
participant FILE as "ICO file"
participant WIN as "Win32 APIs"
participant APP as "Application Window"
PNG->>WRAP : "raw PNG"
WRAP-->>FILE : "ICO container"
FILE->>WIN : "LoadImageW(...LR_LOADFROMFILE)"
WIN-->>APP : "WM_SETICON (taskbar & title bar)"
```

**Diagram sources**
- [windows_icon_ffi.dart:124-168](file://lib/core/platform/windows_icon_ffi.dart#L124-L168)
- [windows_icon_ffi.dart:92-122](file://lib/core/platform/windows_icon_ffi.dart#L92-L122)

**Section sources**
- [windows_icon_ffi.dart:124-168](file://lib/core/platform/windows_icon_ffi.dart#L124-L168)
- [windows_icon_ffi_test.dart:15-41](file://test/core/platform/windows_icon_ffi_test.dart#L15-L41)

#### macOS (AppIcon.appiconset)
- The app icon asset catalog defines multiple sizes and scales.
- The dynamic icon can be integrated by replacing appropriate PNG assets or generating them into the asset set during build.

```mermaid
graph LR
PNG["32x32 PNG"] --> ASSETS["AppIcon.appiconset"]
ASSETS --> JSON["Contents.json"]
JSON --> SIZES["16x16, 32x32, 128x128, 256x256, 512x512"]
```

**Diagram sources**
- [Contents.json:1-68](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json#L1-L68)

**Section sources**
- [Contents.json:1-68](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json#L1-L68)

### Example Workflows

- Creating an IconRenderSpec from a timer state:
  - Use buildIconSpec with a TimerState to compute progress, color, and display text.
  - For completed state, expect null to restore the static icon.

- Rendering a PNG:
  - Call renderIconPng with the spec to obtain 32x32 PNG bytes.
  - Tests verify PNG signature and dimensions.

- Applying to Windows:
  - Wrap PNG into ICO via wrapPngInIco.
  - Save to disk and apply with setIconFromFile, then manage HICON lifecycle.

- macOS integration:
  - Place the rendered PNG into the appropriate asset catalog entry defined by Contents.json.

**Section sources**
- [icon_render_spec_test.dart:22-134](file://test/core/platform/icon_render_spec_test.dart#L22-L134)
- [dynamic_icon_renderer_test.dart:42-108](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L108)
- [windows_icon_ffi_test.dart:15-41](file://test/core/platform/windows_icon_ffi_test.dart#L15-L41)

## Dependency Analysis
- IconRenderSpec depends on AppColors for phase colors and TimerState for timing.
- renderIconPng depends on IconRenderSpec and Flutter’s dart:ui Canvas/Picture/Image encoding.
- Windows adapter depends on FFI bindings to user32.dll and wraps PNG into ICO.
- macOS relies on Xcode asset catalogs described by Contents.json.

```mermaid
graph TB
TS["TimerState"] --> BLD["buildIconSpec"]
BLD --> SPEC["IconRenderSpec"]
SPEC --> RND["renderIconPng"]
RND --> PNG["PNG bytes"]
PNG --> WIN["wrapPngInIco"]
WIN --> HICON["Win32 SetIcon"]
PNG --> MAC["AppIcon.appiconset"]
```

**Diagram sources**
- [icon_render_spec.dart:42-91](file://lib/core/platform/icon_render_spec.dart#L42-L91)
- [dynamic_icon_renderer.dart:19-94](file://lib/core/platform/dynamic_icon_renderer.dart#L19-L94)
- [windows_icon_ffi.dart:124-168](file://lib/core/platform/windows_icon_ffi.dart#L124-L168)
- [Contents.json:1-68](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json#L1-L68)

**Section sources**
- [icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [dynamic_icon_renderer.dart:1-95](file://lib/core/platform/dynamic_icon_renderer.dart#L1-L95)
- [windows_icon_ffi.dart:1-169](file://lib/core/platform/windows_icon_ffi.dart#L1-L169)
- [Contents.json:1-68](file://macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json#L1-L68)

## Performance Considerations
- Minimize redundant renders:
  - Compare previous IconRenderSpec with new spec; skip rendering if unchanged.
- Batch updates:
  - Coalesce timer ticks to avoid frequent icon updates.
- Memory hygiene:
  - Dispose of ui.Image after toByteData to prevent leaks.
  - On Windows, destroy HICON handles after replacing icons to free GDI resources.
- Image sizing:
  - Keep the canvas at 32x32 to reduce GPU and CPU work while preserving readability.
- Text layout:
  - Reuse ParagraphBuilder and layout constraints when possible to avoid repeated allocations.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and checks:
- Empty or invalid PNG:
  - Verify PNG signature and IHDR dimensions in tests.
- Incorrect progress or color:
  - Confirm TimerState durations and status mapping in buildIconSpec.
- Windows icon not updating:
  - Ensure the HWND is found and WM_SETICON messages are sent for both big and small icons.
  - Confirm ICO wrapper is structurally valid and data offset is correct.
- macOS icon not visible:
  - Validate asset catalog entries and scale factors in Contents.json.

**Section sources**
- [dynamic_icon_renderer_test.dart:42-108](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L108)
- [icon_render_spec_test.dart:22-134](file://test/core/platform/icon_render_spec_test.dart#L22-L134)
- [windows_icon_ffi_test.dart:15-41](file://test/core/platform/windows_icon_ffi_test.dart#L15-L41)

## Conclusion
The dynamic icon system cleanly separates specification building from rendering and platform adaptation. IconRenderSpec captures all visual intent derived from timer state, renderIconPng produces a consistent 32x32 PNG, and platform adapters convert it into native formats. By following the outlined patterns and performance tips, the system remains maintainable and efficient across Windows and macOS.