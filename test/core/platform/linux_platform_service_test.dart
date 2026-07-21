import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/linux_platform_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LinuxPlatformService service;

  setUp(() {
    service = LinuxPlatformService();
  });

  group('no-op methods', () {
    test('updateTaskbarProgress completes without error', () {
      expect(
        () => service.updateTaskbarProgress(progress: 0.5, isPaused: false),
        returnsNormally,
      );
    });

    test('clearTaskbarProgress completes without error', () {
      expect(() => service.clearTaskbarProgress(), returnsNormally);
    });

    test('updateDynamicIcon completes without error', () async {
      await expectLater(
        service.updateDynamicIcon(Uint8List.fromList([1, 2, 3])),
        completes,
      );
    });

    test('clearDynamicIcon completes without error', () async {
      await expectLater(service.clearDynamicIcon(), completes);
    });
  });
}
