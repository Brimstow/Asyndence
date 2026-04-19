# Taskbar Integration Plan — PULSE

## Overview
Add full Windows taskbar integration: dynamic window title with countdown, taskbar progress bar, and system tray icon with context menu controls. Windows-first, with abstractions for future macOS/Linux support.

## Packages
| Package | Version | Purpose | Platform |
|---------|---------|---------|----------|
| `window_manager` | ^0.5.1 | `setTitle()` for dynamic window title | Win/Mac/Linux |
| `windows_taskbar` | ^1.1.2 | Taskbar progress bar, overlay icon | Windows only |
| `system_tray` | ^2.0.3 | Tray icon, tooltip, context menu | Win/Mac/Linux |

## Architecture

New `lib/core/platform/` directory — cross-cutting infrastructure, not a feature. Contains an abstract interface + Windows implementation + Riverpod reactive bridge.

```
lib/core/platform/
  platform_service.dart          # Abstract interface
  windows_platform_service.dart  # Windows impl (wraps 3 packages)
  noop_platform_service.dart     # No-op fallback for non-Windows / tests
  platform_providers.dart        # Riverpod providers + reactive listener
  platform_initializer.dart      # Widget to warm up providers in widget tree
  timer_title_formatter.dart     # Pure: TimerState → "PULSE — 25:00 Focus"
  tray_menu_builder.dart         # Pure: TimerState → context menu items
```

## Data Flow
```
Timer tick → TimerNotifier emits new TimerState
  → platformSyncProvider re-evaluates (Riverpod ref.watch)
    → service.updateWindowTitle("PULSE — 25:00 Focus")
    → service.updateTaskbarProgress(progress: 0.72, isPaused: false)
    → service.updateTrayTooltip("PULSE — 25:00 Focus")
    → service.updateTrayMenu(...) [only when status changes, not every tick]
```

## Implementation Steps

### Step 1: Extract shared time formatter (DRY)
- **Create** `lib/core/utils/time_format.dart` — `String formatMMSS(int totalSeconds)`
- **Modify** `lib/features/timer/presentation/widgets/timer_display.dart` — replace private `_formatTime` with import of `formatMMSS`
- **Create** `test/core/utils/time_format_test.dart`

### Step 2: Platform service interface
- **Create** `lib/core/platform/platform_service.dart` — abstract interface class + `PlatformMenuItem` sealed hierarchy
- **Create** `lib/core/platform/noop_platform_service.dart` — empty no-ops

### Step 3: Pure formatting functions
- **Create** `lib/core/platform/timer_title_formatter.dart`
  - idle/completed → `"PULSE"`
  - focusing → `"PULSE — 25:00 Focus"`
  - paused → `"PULSE — 25:00 Focus (Paused)"`
  - breakTime → `"PULSE — 15:30 Break"`
  - breakPaused → `"PULSE — 15:30 Break (Paused)"`
- **Create** `lib/core/platform/tray_menu_builder.dart` — context-sensitive menu items per status
- **Create** `test/core/platform/timer_title_formatter_test.dart`
- **Create** `test/core/platform/tray_menu_builder_test.dart`

### Step 4: Add dependencies + Windows implementation
- **Modify** `pubspec.yaml` — add 3 packages
- **Create** `lib/core/platform/windows_platform_service.dart`
  - `initialize()`: init window_manager, system_tray, register left-click handler
  - `updateWindowTitle()`: `windowManager.setTitle()`
  - `updateTaskbarProgress()`: `WindowsTaskbar.setProgressMode()` + `setProgress()`
  - `clearTaskbarProgress()`: `WindowsTaskbar.setProgressMode(noProgress)`
  - `updateTrayTooltip()`: `systemTray.setToolTip()`
  - `updateTrayMenu()`: convert items → `system_tray` Menu, `setContextMenu()`
  - `dispose()`: `systemTray.destroy()`, clear progress

### Step 5: Riverpod wiring
- **Create** `lib/core/platform/platform_providers.dart`
  - `platformServiceProvider` (keepAlive) — returns Windows or Noop based on `Platform.isWindows`
  - `platformSyncProvider` (keepAlive) — watches `timerNotifierProvider`, calls service methods
  - Optimization: only rebuild tray menu when `state.status` changes (not every tick)
- **Create** `lib/core/platform/platform_initializer.dart` — ConsumerWidget that warms up `platformSyncProvider`
- Run `build_runner` for codegen

### Step 6: Bootstrap integration
- **Modify** `lib/main.dart`:
  - Add `WidgetsFlutterBinding.ensureInitialized()`
  - Add `await windowManager.ensureInitialized()` (conditional on Windows)
  - Wrap `MaterialApp.router` in `PlatformInitializer`

### Step 7: Verify
- `flutter analyze` — 0 issues
- `flutter test` — all existing + new tests pass
- `flutter build windows` — builds clean
- Manual test: start timer, verify title updates, progress bar shows, tray icon works

## Files Changed Summary
| Action | File |
|--------|------|
| Create | `lib/core/utils/time_format.dart` |
| Create | `lib/core/platform/platform_service.dart` |
| Create | `lib/core/platform/noop_platform_service.dart` |
| Create | `lib/core/platform/timer_title_formatter.dart` |
| Create | `lib/core/platform/tray_menu_builder.dart` |
| Create | `lib/core/platform/windows_platform_service.dart` |
| Create | `lib/core/platform/platform_providers.dart` |
| Create | `lib/core/platform/platform_initializer.dart` |
| Create | `test/core/utils/time_format_test.dart` |
| Create | `test/core/platform/timer_title_formatter_test.dart` |
| Create | `test/core/platform/tray_menu_builder_test.dart` |
| Modify | `lib/features/timer/presentation/widgets/timer_display.dart` |
| Modify | `lib/main.dart` |
| Modify | `pubspec.yaml` |

## Key Edge Cases
- **Tray menu rebuild optimization**: Only when `status` changes, not every second tick
- **System tray cleanup**: `ref.onDispose` calls `service.dispose()` to remove ghost icons
- **Platform guards**: `Platform.isWindows` runtime check; `windows_taskbar` calls wrapped in try/catch
- **Tray icon path**: Use path relative to executable for both debug and release builds
- **Settings from tray**: `windowManager.show()` + `windowManager.focus()` before `appRouter.go('/settings')`
- **Tray Quit**: `windowManager.close()` for proper lifecycle teardown
