import 'dart:typed_data';

import 'package:asyndence/core/platform/platform_service.dart';

/// No-op implementation for non-Windows platforms and tests.
class NoopPlatformService implements PlatformService {
  @override
  Future<void> initialize() async {}

  @override
  void updateWindowTitle(String title) {}

  @override
  void updateTaskbarProgress({
    required double progress,
    required bool isPaused,
  }) {}

  @override
  void clearTaskbarProgress() {}

  @override
  void updateTrayTooltip(String tooltip) {}

  @override
  void updateTrayMenu(List<PlatformMenuItem> items) {}

  @override
  Future<void> updateDynamicIcon(Uint8List pngBytes) async {}

  @override
  Future<void> clearDynamicIcon() async {}

  @override
  Future<void> dispose() async {}
}
