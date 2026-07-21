import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/macos_platform_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MacosPlatformService service;
  late List<MethodCall> log;

  setUp(() {
    service = MacosPlatformService();
    log = [];

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.asyndence.platform/dock_icon'),
          (call) async {
            log.add(call);
            return null;
          },
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.asyndence.platform/dock_icon'),
          null,
        );
  });

  group('updateDynamicIcon', () {
    test('invokes updateDockIcon with PNG bytes', () async {
      final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

      await service.updateDynamicIcon(pngBytes);

      expect(log, hasLength(1));
      expect(log.first.method, 'updateDockIcon');
      expect(log.first.arguments, pngBytes);
    });

    test('handles PlatformException gracefully', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('com.asyndence.platform/dock_icon'),
            (call) async {
              throw PlatformException(code: 'ERROR', message: 'test');
            },
          );

      // Should complete without throwing — error is logged, not rethrown.
      await expectLater(
        service.updateDynamicIcon(Uint8List.fromList([1, 2, 3])),
        completes,
      );
    });
  });

  group('clearDynamicIcon', () {
    test('invokes clearDockIcon with no arguments', () async {
      await service.clearDynamicIcon();

      expect(log, hasLength(1));
      expect(log.first.method, 'clearDockIcon');
      expect(log.first.arguments, isNull);
    });

    test('handles PlatformException gracefully', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('com.asyndence.platform/dock_icon'),
            (call) async {
              throw PlatformException(code: 'ERROR', message: 'test');
            },
          );

      await expectLater(service.clearDynamicIcon(), completes);
    });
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
  });
}
