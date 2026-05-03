import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:pulse/core/platform/ble_adapter.dart';
import 'package:pulse/core/platform/ble_init_result.dart';
import 'package:pulse/core/platform/ble_platform_initializer.dart';

class MockBleAdapter extends Mock implements BleAdapter {}

void main() {
  late MockBleAdapter mockAdapter;

  setUpAll(() {
    registerFallbackValue(LogLevel.none);
  });

  setUp(() {
    mockAdapter = MockBleAdapter();
  });

  group('BlePlatformInitializer', () {
    test('returns ready when Bluetooth is supported and adapter is on',
        () async {
      when(() => mockAdapter.isSupported)
          .thenAnswer((_) async => true);
      when(() => mockAdapter.adapterState)
          .thenAnswer((_) => Stream.value(BluetoothAdapterState.on));
      when(() => mockAdapter.setLogLevel(any())).thenReturn(null);

      final result = await BlePlatformInitializer.initialize(mockAdapter);

      expect(result, BleInitResult.ready);
      expect(result.canScan, isTrue);
      verify(() => mockAdapter.setLogLevel(any())).called(1);
    });

    test('returns unsupported when Bluetooth is not supported', () async {
      when(() => mockAdapter.isSupported)
          .thenAnswer((_) async => false);
      when(() => mockAdapter.setLogLevel(any())).thenReturn(null);

      final result = await BlePlatformInitializer.initialize(mockAdapter);

      expect(result, BleInitResult.unsupported);
      expect(result.canScan, isFalse);
      expect(result.message, contains('not supported'));
    });

    test('returns adapterOff when adapter is off', () async {
      when(() => mockAdapter.isSupported)
          .thenAnswer((_) async => true);
      when(() => mockAdapter.adapterState)
          .thenAnswer((_) => Stream.value(BluetoothAdapterState.off));
      when(() => mockAdapter.setLogLevel(any())).thenReturn(null);

      final result = await BlePlatformInitializer.initialize(mockAdapter);

      expect(result, BleInitResult.adapterOff);
      expect(result.canScan, isFalse);
      expect(result.message, contains('turned off'));
    });

    test('returns adapterOff on adapter state timeout', () async {
      when(() => mockAdapter.isSupported)
          .thenAnswer((_) async => true);
      // Stream that never emits and never closes (triggers timeout)
      final controller = StreamController<BluetoothAdapterState>();
      when(() => mockAdapter.adapterState)
          .thenAnswer((_) => controller.stream);
      when(() => mockAdapter.setLogLevel(any())).thenReturn(null);

      final result = await BlePlatformInitializer.initialize(mockAdapter);

      expect(result, BleInitResult.adapterOff);
      await controller.close();
    });

    test('handles turningOn state as not ready', () async {
      when(() => mockAdapter.isSupported)
          .thenAnswer((_) async => true);
      when(() => mockAdapter.adapterState)
          .thenAnswer((_) => Stream.value(BluetoothAdapterState.turningOn));
      when(() => mockAdapter.setLogLevel(any())).thenReturn(null);

      final result = await BlePlatformInitializer.initialize(mockAdapter);

      expect(result, BleInitResult.adapterOff);
    });
  });

  group('BleInitResult', () {
    test('message returns descriptive text for each value', () {
      expect(BleInitResult.ready.message, isNotEmpty);
      expect(BleInitResult.unsupported.message, isNotEmpty);
      expect(BleInitResult.adapterOff.message, isNotEmpty);
    });

    test('canScan is true only for ready', () {
      expect(BleInitResult.ready.canScan, isTrue);
      expect(BleInitResult.unsupported.canScan, isFalse);
      expect(BleInitResult.adapterOff.canScan, isFalse);
    });
  });
}
