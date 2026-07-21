import 'dart:typed_data';

import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:asyndence/core/platform/platform_service.dart';

/// Linux implementation of [PlatformService].
///
/// Provides system tray integration and window title updates via
/// [tray_manager] and [window_manager]. Taskbar progress and dynamic
/// dock icons are no-ops — Linux has no universal API for these.
class LinuxPlatformService with TrayListener implements PlatformService {
  final _trayManager = TrayManager.instance;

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
    // No-op: Linux has no universal taskbar progress API.
  }

  @override
  void clearTaskbarProgress() {
    // No-op: Linux has no universal taskbar progress API.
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
    // No-op: Linux desktop environments have no standard API for
    // dynamically changing the dock/launcher icon at runtime.
  }

  @override
  Future<void> clearDynamicIcon() async {
    // No-op: see updateDynamicIcon.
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
