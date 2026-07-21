import 'dart:developer' as dev;

import 'package:flutter/services.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:asyndence/core/platform/platform_service.dart';

/// macOS implementation of [PlatformService].
///
/// Provides system tray and window title via [tray_manager] and
/// [window_manager]. Dynamic dock icon updates use a [MethodChannel]
/// to communicate with Swift native code (NSDockTile API).
///
/// Taskbar progress is a no-op — macOS dock progress could be added
/// later via NSDockTile but is out of scope for Phase 1.
class MacosPlatformService with TrayListener implements PlatformService {
  final _trayManager = TrayManager.instance;
  final _channel = const MethodChannel('com.asyndence.platform/dock_icon');

  @override
  Future<void> initialize() async {
    await _trayManager.setIcon('assets/app_icon.png');
    await _trayManager.setToolTip('Asyndence');
    _trayManager.addListener(this);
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
    // No-op: macOS dock progress deferred to a future phase.
  }

  @override
  void clearTaskbarProgress() {
    // No-op: macOS dock progress deferred to a future phase.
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
      await _channel.invokeMethod<void>('updateDockIcon', pngBytes);
    } catch (e) {
      dev.log('updateDynamicIcon error: $e', name: 'PlatformService');
    }
  }

  @override
  Future<void> clearDynamicIcon() async {
    try {
      await _channel.invokeMethod<void>('clearDockIcon');
    } catch (e) {
      dev.log('clearDynamicIcon error: $e', name: 'PlatformService');
    }
  }

  @override
  Future<void> dispose() async {
    _trayManager.removeListener(this);
    await _trayManager.destroy();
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
}
