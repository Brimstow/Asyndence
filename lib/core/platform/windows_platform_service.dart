import 'dart:developer' as dev;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';
import 'package:windows_taskbar/windows_taskbar.dart';

import 'package:asyndence/core/platform/platform_service.dart';
import 'package:asyndence/core/platform/windows_icon_ffi.dart' as ffi;

/// Windows implementation of [PlatformService].
///
/// Wraps [windowManager], [WindowsTaskbar], and [TrayManager] to provide
/// native window title, taskbar progress, and system tray integration.
class WindowsPlatformService with TrayListener implements PlatformService {
  final _trayManager = TrayManager.instance;
  bool _taskbarReady = false;

  /// Cached Flutter window handle (HWND). Resolved lazily.
  int _hwnd = 0;

  /// Handle to the currently active dynamic icon (for cleanup).
  int _currentDynamicIcon = 0;

  /// Temp file path used for the dynamic ICO file.
  String? _tempIcoPath;

  @override
  Future<void> initialize() async {
    await _trayManager.setIcon('assets/app_icon.ico');
    await _trayManager.setToolTip('Asyndence');
    _trayManager.addListener(this);

    // Probe whether the taskbar API is available. It can fail if the
    // window hasn't been registered with the Windows Shell yet.
    try {
      await WindowsTaskbar.setProgressMode(TaskbarProgressMode.noProgress);
      _taskbarReady = true;
    } on PlatformException {
      // Will retry on next updateTaskbarProgress call.
      _taskbarReady = false;
    }
  }

  @override
  void updateWindowTitle(String title) {
    windowManager.setTitle(title);
  }

  @override
  void updateTaskbarProgress({
    required double progress,
    required bool isPaused,
  }) {
    final completed = (progress * 100).round();
    _tryTaskbar(() async {
      await WindowsTaskbar.setProgressMode(
        isPaused ? TaskbarProgressMode.paused : TaskbarProgressMode.normal,
      );
      await WindowsTaskbar.setProgress(completed, 100);
    });
  }

  @override
  void clearTaskbarProgress() {
    _tryTaskbar(
      () => WindowsTaskbar.setProgressMode(TaskbarProgressMode.noProgress),
    );
  }

  @override
  void updateTrayTooltip(String tooltip) {
    _trayManager.setToolTip(tooltip);
  }

  @override
  void updateTrayMenu(List<PlatformMenuItem> items) {
    final menuItems = items.map(_toNativeItem).toList();
    _trayManager.setContextMenu(Menu(items: menuItems));
  }

  @override
  Future<void> updateDynamicIcon(Uint8List pngBytes) async {
    try {
      _ensureHwnd();
      if (_hwnd == 0) return;

      // Wrap PNG → ICO and write to a temp file
      final icoBytes = ffi.wrapPngInIco(pngBytes);
      final tempPath = await _ensureTempIcoPath();
      await File(tempPath).writeAsBytes(icoBytes, flush: true);

      // Load the ICO file and set it on the window
      final newIcon = ffi.setIconFromFile(_hwnd, tempPath);
      if (newIcon == 0) return;

      // Destroy the previous dynamic icon *after* setting the new one
      if (_currentDynamicIcon != 0) {
        ffi.destroyIcon(_currentDynamicIcon);
      }
      _currentDynamicIcon = newIcon;
    } catch (e) {
      dev.log('updateDynamicIcon error: $e', name: 'PlatformService');
    }
  }

  @override
  Future<void> clearDynamicIcon() async {
    try {
      _ensureHwnd();
      if (_hwnd == 0) return;

      // Restore original icon from the exe's embedded resource.
      // The exe path itself can be used as an icon source — Windows
      // will load the first icon resource from it.
      final exePath = Platform.resolvedExecutable;
      final newIcon = ffi.setIconFromFile(_hwnd, exePath);
      if (newIcon != 0) {
        if (_currentDynamicIcon != 0) {
          ffi.destroyIcon(_currentDynamicIcon);
        }
        _currentDynamicIcon = 0;
        // The exe icon handle is managed by the OS; don't destroy it.
        // We just need to clear our tracking reference.
      }
    } catch (e) {
      dev.log('clearDynamicIcon error: $e', name: 'PlatformService');
    }
  }

  @override
  Future<void> dispose() async {
    // Clean up dynamic icon resources
    if (_currentDynamicIcon != 0) {
      ffi.destroyIcon(_currentDynamicIcon);
      _currentDynamicIcon = 0;
    }
    // Delete temp ICO file
    if (_tempIcoPath != null) {
      try {
        await File(_tempIcoPath!).delete();
      } catch (e) {
        // Log but don't throw - temp file cleanup is non-critical
        debugPrint('Failed to delete temp icon file: $e');
      } finally {
        _tempIcoPath = null;
      }
    }

    _trayManager.removeListener(this);
    await _trayManager.destroy();
    _tryTaskbar(
      () => WindowsTaskbar.setProgressMode(TaskbarProgressMode.noProgress),
    );
  }

  // -- TrayListener overrides --

  @override
  void onTrayIconMouseDown() {
    windowManager.show();
    windowManager.focus();
  }

  @override
  void onTrayIconRightMouseDown() {
    _trayManager.popUpContextMenu();
  }

  // -- Helpers --

  MenuItem _toNativeItem(PlatformMenuItem item) => switch (item) {
    PlatformMenuAction(:final label, :final onTap) => MenuItem(
      key: label,
      label: label,
      onClick: (_) => onTap(),
    ),
    PlatformMenuSeparator() => MenuItem.separator(),
  };

  /// Runs a [WindowsTaskbar] call, catching [PlatformException] if the
  /// Shell integration isn't ready yet. Once the first call succeeds,
  /// subsequent calls skip the try/catch overhead.
  void _tryTaskbar(Future<void> Function() action) async {
    try {
      await action();
      _taskbarReady = true;
    } on PlatformException catch (e) {
      if (_taskbarReady) {
        dev.log('WindowsTaskbar error: $e', name: 'PlatformService');
      }
      _taskbarReady = false;
    }
  }

  /// Lazily resolves and caches the Flutter window HWND.
  void _ensureHwnd() {
    if (_hwnd == 0) {
      _hwnd = ffi.findFlutterWindow();
    }
  }

  /// Returns a stable temp file path for the dynamic ICO, creating the
  /// temp directory only once.
  Future<String> _ensureTempIcoPath() async {
    if (_tempIcoPath != null) return _tempIcoPath!;
    final tempDir = Directory.systemTemp;
    _tempIcoPath =
        '${tempDir.path}${Platform.pathSeparator}asyndence_dynamic_icon.ico';
    return _tempIcoPath!;
  }
}
