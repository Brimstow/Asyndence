# Dynamic Taskbar/Dock Icon — Implementation Plan

## Goal

Replace the static Flutter app icon in the taskbar (Windows) and dock (macOS) with a dynamically rendered icon showing a countdown timer and progress ring, updating every second.

## Visual Design (32x32 icon)

```
    ╭──────────╮
   / ▓▓▓▓▓▓▓▓▓ \     ← 3px progress arc (phase color)
  │  ░░░░░░░░░░  │       Focus: #FF6B35, Break: #4ECDC4
  │  ░░ 25 ░░░░  │    ← Minutes remaining, white, bold
  │  ░░░░░░░░░░  │       Background: #121212
   \ ▓▓▓▓▓▓▓▓▓ /     ← Arc sweeps clockwise from 12 o'clock
    ╰──────────╯        proportional to time elapsed
```

- **≥ 60s remaining**: show minutes only ("25", "90", "1")
- **< 60s remaining**: show ":SS" (":45", ":09")
- **Idle/completed**: restore original static icon
- **Paused**: same layout, arc at 50% opacity (dimmed)

## Architecture

```
Timer tick → TimerState
  ↓
buildIconSpec(state) → IconRenderSpec? (pure function)
  ↓
renderIconPng(spec) → Uint8List (dart:ui Canvas, 32x32)
  ↓
PlatformService.updateDynamicIcon(bytes)
  ↓
┌─ Windows: PNG → ICO file → LoadImageW → SendMessage(WM_SETICON)
├─ macOS:   PNG bytes → MethodChannel → NSDockTile.contentView
└─ Linux:   Graceful fallback (tray tooltip already shows countdown)
```

## Implementation Steps

### Step 1: Icon render spec (pure function + tests)

**Create** `lib/core/platform/icon_render_spec.dart`

Pure data class + builder function (mirrors existing `timer_title_formatter.dart` pattern):

```dart
class IconRenderSpec {
  final double progress;     // 0.0–1.0, fraction elapsed
  final int phaseColor;      // ARGB value
  final String displayText;  // "25" or ":45"
  final bool isDimmed;       // true when paused
}

IconRenderSpec? buildIconSpec(TimerState state)
// Returns null for idle/completed (meaning "restore static icon")
```

**Create** `test/core/platform/icon_render_spec_test.dart` — 12+ test cases covering all statuses, edge cases, display text formatting.

### Step 2: Dynamic icon renderer (dart:ui)

**Create** `lib/core/platform/dynamic_icon_renderer.dart`

```dart
Future<Uint8List> renderIconPng(IconRenderSpec spec, {int size = 32})
```

Uses `PictureRecorder` + `Canvas`:
1. Fill circle with `AppColors.background` (#121212)
2. Draw background track ring (#2A2A2A, 3px)
3. Draw progress arc (phase color, dimmed if paused)
4. Draw centered text (white, bold, ~14px)
5. `picture.toImage(32, 32)` → `toByteData(format: png)` → `Uint8List`

**Create** `test/core/platform/dynamic_icon_renderer_test.dart` — smoke test (valid PNG magic bytes, 32x32 dimensions).

### Step 3: Extend PlatformService interface

**Modify** `lib/core/platform/platform_service.dart` — add 2 methods:
- `void updateDynamicIcon(Uint8List pngBytes);`
- `void clearDynamicIcon();`

**Modify** `lib/core/platform/noop_platform_service.dart` — add empty stubs.

### Step 4: Windows FFI bindings

**Create** `lib/core/platform/windows_icon_ffi.dart`

Minimal `dart:ffi` declarations (no `win32` package dependency):

| Function | Purpose |
|---|---|
| `FindWindowW` | Locate HWND by class `FLUTTER_RUNNER_WIN32_WINDOW` |
| `SendMessageW` | Send `WM_SETICON` |
| `LoadImageW` | Load `.ico` from temp file → HICON |
| `DestroyIcon` | Free previous HICON (prevent GDI leak) |
| `GetClassLongPtrW` | Capture original HICON at startup for restoration |

ICO file builder helper (pure Dart): 22-byte header + raw PNG data → valid ICO with PNG compression (Vista+).

### Step 5: Windows platform service — implement dynamic icon

**Modify** `lib/core/platform/windows_platform_service.dart`

New private state:
- `_hwnd` — cached window handle (found via `FindWindowW` in `initialize()`)
- `_originalIconBig` / `_originalIconSmall` — captured at init for restoration
- `_currentDynamicIcon` — current HICON, destroyed before each replacement
- `_tempIconPath` — `${Directory.systemTemp.path}/pulse_dynamic_icon.ico`

`updateDynamicIcon(bytes)`:
1. Construct ICO from PNG bytes
2. Write to temp file
3. `LoadImageW` → new HICON
4. `SendMessageW(WM_SETICON)` for both ICON_SMALL and ICON_BIG
5. `DestroyIcon` old handle

`clearDynamicIcon()`:
1. Restore original icons via `SendMessageW`
2. Destroy current dynamic HICON

### Step 6: Wire into reactive sync provider

**Modify** `lib/core/platform/platform_providers.dart`

In the `ref.listen` callback, alongside existing title/tooltip/progress updates:
```dart
final spec = buildIconSpec(next);
if (spec != lastSpec) {
  if (spec == null) {
    service.clearDynamicIcon();
  } else {
    renderIconPng(spec).then(service.updateDynamicIcon);
  }
  lastSpec = spec;
}
```

Optimization: `lastSpec` comparison skips redundant renders when paused or idle.

### Step 7: macOS dock icon (MethodChannel)

**Create** `lib/core/platform/macos_platform_service.dart`
- Implements `PlatformService`
- `updateDynamicIcon`: sends PNG bytes via `MethodChannel('pulse/dynamic_icon')` → `setDockIcon`
- `clearDynamicIcon`: calls `clearDockIcon`
- Other methods: delegate to `window_manager` / `tray_manager` (same as Windows)

**Modify** `macos/Runner/AppDelegate.swift`
- Register `FlutterMethodChannel` on `pulse/dynamic_icon`
- `setDockIcon`: receive bytes → `NSImage(data:)` → `NSApp.dockTile.contentView` → `display()`
- `clearDockIcon`: set `contentView = nil` → `display()`

**Modify** `lib/main.dart` — add `Platform.isMacOS → MacosPlatformService()` branch.

### Step 8: Analyze + test + build

- `flutter analyze` — 0 issues
- `flutter test` — all existing + new tests pass
- `flutter build windows` — clean build
- Manual test: start timer, verify icon updates in taskbar every second

## Critical Files

| File | Action |
|---|---|
| `lib/core/platform/icon_render_spec.dart` | CREATE |
| `lib/core/platform/dynamic_icon_renderer.dart` | CREATE |
| `lib/core/platform/windows_icon_ffi.dart` | CREATE |
| `lib/core/platform/macos_platform_service.dart` | CREATE |
| `lib/core/platform/platform_service.dart` | MODIFY (add 2 methods) |
| `lib/core/platform/noop_platform_service.dart` | MODIFY (add 2 stubs) |
| `lib/core/platform/windows_platform_service.dart` | MODIFY (implement dynamic icon) |
| `lib/core/platform/platform_providers.dart` | MODIFY (wire icon sync) |
| `macos/Runner/AppDelegate.swift` | MODIFY (add MethodChannel) |
| `lib/main.dart` | MODIFY (add macOS branch) |
| `test/core/platform/icon_render_spec_test.dart` | CREATE |
| `test/core/platform/dynamic_icon_renderer_test.dart` | CREATE |

## Performance

| Step | Cost | Notes |
|---|---|---|
| `buildIconSpec()` | ~0 μs | Pure function |
| `renderIconPng()` | ~100 μs | 32x32 canvas |
| ICO construction | ~1 μs | 22-byte header |
| File write | ~50 μs | 1-2 KB to SSD |
| Win32 API calls | ~150 μs | LoadImage + SendMessage |
| **Total per tick** | **~300 μs** | Well within 1ms budget |

## Linux

Graceful fallback — no dynamic icon. Tray tooltip already shows "PULSE — 25:00 Focus" with live countdown. Future: investigate if `tray_manager.setIcon()` accepts absolute file paths.
