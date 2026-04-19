import 'dart:typed_data';

/// Abstract contract for platform-specific window/taskbar/tray operations.
///
/// Windows implementation wraps window_manager + windows_taskbar + system_tray.
/// Non-Windows platforms and tests use [NoopPlatformService].
abstract interface class PlatformService {
  Future<void> initialize();

  void updateWindowTitle(String title);

  void updateTaskbarProgress({
    required double progress,
    required bool isPaused,
  });

  void clearTaskbarProgress();

  void updateTrayTooltip(String tooltip);

  void updateTrayMenu(List<PlatformMenuItem> items);

  /// Sets the application icon to a dynamically rendered PNG.
  ///
  /// [pngBytes] must be a valid 32x32 PNG image. Platform implementations
  /// convert this to the native icon format (ICO on Windows, NSImage on macOS).
  Future<void> updateDynamicIcon(Uint8List pngBytes);

  /// Restores the original static application icon.
  Future<void> clearDynamicIcon();

  Future<void> dispose();
}

/// Menu item for the system tray context menu.
sealed class PlatformMenuItem {
  const PlatformMenuItem();
}

/// A clickable labeled action in the tray menu.
class PlatformMenuAction extends PlatformMenuItem {
  const PlatformMenuAction({required this.label, required this.onTap});

  final String label;
  final void Function() onTap;
}

/// A visual separator line in the tray menu.
class PlatformMenuSeparator extends PlatformMenuItem {
  const PlatformMenuSeparator();
}
