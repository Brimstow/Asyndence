# Phase 1: macOS & Linux Platform Integration

## Context

PULSE currently has full Windows desktop integration (window title, taskbar progress, system tray, dynamic taskbar icon) behind a `PlatformService` interface. All other platforms fall back to `NoopPlatformService` — the timer works, but there's zero desktop integration. This phase adds `LinuxPlatformService` and `MacosPlatformService` so tray, window title, and (on macOS) dynamic dock icon features work cross-platform.

## Capability Matrix

| Method                  | Windows            | macOS                      | Linux            |
|-------------------------|--------------------|----------------------------|------------------|
| `updateWindowTitle`     | window_manager     | window_manager             | window_manager   |
| `updateTaskbarProgress` | WindowsTaskbar API | no-op                      | no-op            |
| `clearTaskbarProgress`  | WindowsTaskbar API | no-op                      | no-op            |
| `updateTrayTooltip`     | tray_manager       | tray_manager               | tray_manager     |
| `updateTrayMenu`        | tray_manager       | tray_manager               | tray_manager     |
| `updateDynamicIcon`     | FFI (Win32 ICO)    | MethodChannel (NSDockTile) | no-op            |
| `clearDynamicIcon`      | FFI (Win32 ICO)    | MethodChannel (NSDockTile) | no-op            |

## Files to Create/Modify

### Step 0: Tray icon asset for macOS/Linux

**Copy** `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_32.png` to `assets/app_icon.png`

**Modify** `pubspec.yaml` — add `- assets/app_icon.png` under `flutter.assets`

Reason: `tray_manager` needs a PNG for macOS/Linux trays. The existing `app_icon.ico` is Windows-only.

---

### Step 1: `lib/core/platform/linux_platform_service.dart` (NEW)

Implements `PlatformService`, mixes in `TrayListener`.

```
initialize()          → tray_manager.setIcon('assets/app_icon.png'), setToolTip, addListener
updateWindowTitle()   → windowManager.setTitle(title)
updateTaskbarProgress → empty (no-op)
clearTaskbarProgress  → empty (no-op)
updateTrayTooltip()   → tray_manager.setToolTip(tooltip)
updateTrayMenu()      → convert PlatformMenuItem list → tray_manager Menu, setContextMenu
updateDynamicIcon()   → empty (no-op) — no standard Linux dock icon API
clearDynamicIcon()    → empty (no-op)
dispose()             → removeListener, destroy tray
onTrayIconMouseDown   → windowManager.show() + focus()
onTrayIconRightMouseDown → popUpContextMenu()
```

Follows the exact structural pattern of `WindowsPlatformService` (same TrayListener mixin, same `_toNativeItem` helper). No shared abstraction — per project principles, duplication of incidental tray_manager wiring is preferred over a premature base class.

---

### Step 2: `lib/core/platform/macos_platform_service.dart` (NEW)

Implements `PlatformService`, mixes in `TrayListener`. Holds a `MethodChannel('com.pulse.platform/dock_icon')` for dock icon calls.

```
initialize()          → same tray setup as Linux (PNG icon)
updateWindowTitle()   → windowManager.setTitle(title)
updateTaskbarProgress → empty (no-op)
clearTaskbarProgress  → empty (no-op)
updateTrayTooltip()   → tray_manager.setToolTip(tooltip)
updateTrayMenu()      → same conversion as Linux/Windows
updateDynamicIcon()   → _channel.invokeMethod('updateDockIcon', pngBytes) in try/catch
clearDynamicIcon()    → _channel.invokeMethod('clearDockIcon') in try/catch
dispose()             → removeListener, destroy tray
TrayListener          → same as Linux
```

MethodChannel contract:
- Channel: `com.pulse.platform/dock_icon`
- `updateDockIcon` — argument: `Uint8List` (raw 32x32 PNG bytes)
- `clearDockIcon` — no argument

Errors caught and logged via `dev.log` (same pattern as WindowsPlatformService), never rethrown — the reactive sync provider calls these on every tick.

---

### Step 3: `macos/Runner/AppDelegate.swift` (MODIFY)

Add `applicationDidFinishLaunching` override to register the MethodChannel:

```swift
override func applicationDidFinishLaunching(_ notification: Notification) {
  let controller = mainFlutterWindow!.contentViewController as! FlutterViewController
  let channel = FlutterMethodChannel(
    name: "com.pulse.platform/dock_icon",
    binaryMessenger: controller.engine.binaryMessenger
  )
  channel.setMethodCallHandler(handleDockIconCall)
}

private func handleDockIconCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
  switch call.method {
  case "updateDockIcon":
    // TODO: Implement NSDockTile icon update
    // 1. Extract FlutterStandardTypedData from call.arguments
    // 2. Create NSImage(data:) from typed data
    // 3. Assign to NSApp.dockTile.contentView via NSImageView
    // 4. Call NSApp.dockTile.display()
    result(nil)
  case "clearDockIcon":
    // TODO: Implement NSDockTile icon restore
    // 1. Set NSApp.dockTile.contentView = nil
    // 2. Call NSApp.dockTile.display()
    result(nil)
  default:
    result(FlutterMethodNotImplemented)
  }
}
```

This is a **stub** — the TODO comments document exactly what the Swift implementation needs. The Dart side is fully wired; filling in the TODOs makes dock icons work with zero Dart changes.

---

### Step 4: `lib/main.dart` (MODIFY)

Two changes:

**1. Platform routing** — replace the ternary with:
```dart
final PlatformService service;
if (Platform.isWindows) {
  service = WindowsPlatformService();
} else if (Platform.isMacOS) {
  service = MacosPlatformService();
} else if (Platform.isLinux) {
  service = LinuxPlatformService();
} else {
  service = NoopPlatformService();
}
```

**2. window_manager init** — expand guard:
```dart
if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
  await windowManager.ensureInitialized();
}
```

Add imports for `MacosPlatformService` and `LinuxPlatformService`.

No other changes — `ProviderScope`, `PulseApp`, `PlatformInitializer` all remain identical.

---

### Step 5: Tests

**`test/core/platform/macos_platform_service_test.dart`** (NEW)

Uses `TestDefaultBinaryMessengerBinding` to intercept MethodChannel calls:
- `updateDynamicIcon` invokes method `'updateDockIcon'` with the exact `Uint8List` argument
- `clearDynamicIcon` invokes method `'clearDockIcon'` with null argument
- `updateDynamicIcon` handles `PlatformException` gracefully (no rethrow)
- `updateTaskbarProgress` and `clearTaskbarProgress` complete without error (no-op verification)

**`test/core/platform/linux_platform_service_test.dart`** (NEW)

Minimal no-op verification tests:
- `updateTaskbarProgress` completes without error
- `clearTaskbarProgress` completes without error
- `updateDynamicIcon` completes without error
- `clearDynamicIcon` completes without error

Tray/window delegation is not tested (requires running window environment) — matches the existing convention where `WindowsPlatformService` has no delegation tests.

---

## Files NOT Modified

These remain untouched — the interface + reactive bridge are already platform-agnostic:
- `lib/core/platform/platform_service.dart`
- `lib/core/platform/noop_platform_service.dart`
- `lib/core/platform/windows_platform_service.dart`
- `lib/core/platform/platform_providers.dart`
- `lib/core/platform/platform_initializer.dart`
- All pure functions (icon_render_spec, dynamic_icon_renderer, timer_title_formatter, tray_menu_builder)

## Verification

1. **Run all existing tests** — `B:/flutter/bin/flutter.bat test` — confirm 123 existing tests still pass (no regressions)
2. **Run new tests** — confirm macOS MethodChannel contract tests and Linux no-op tests pass
3. **Run analyzer** — `B:/flutter/bin/flutter.bat analyze` — zero warnings/errors
4. **Build Windows** — `B:/flutter/bin/flutter.bat build windows` — confirm the new imports and main.dart changes don't break the Windows build
5. **Manual smoke test on Windows** — run the app, confirm timer, tray, taskbar, dynamic icon all still work (the new code paths are only reached on macOS/Linux)
