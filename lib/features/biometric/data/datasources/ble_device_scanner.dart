import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// BLE device scanner for discovering heart rate monitors and biometric devices.
///
/// Filters devices by standard GATT service UUIDs:
/// - 0x180D: Heart Rate Service
/// - 0x180A: Device Information Service
///
/// Usage:
/// ```dart
/// final scanner = BLEDeviceScanner();
/// await scanner.startScan();
/// scanner.scanResults.listen((devices) {
///   for (final device in devices) {
///     print('Found: ${device.device.platformName}');
///   }
/// });
/// ```
class BLEDeviceScanner {
  /// Standard GATT Heart Rate Service UUID (0x180D)
  static final heartRateServiceUuid = Guid(
    '0000180d-0000-1000-8000-00805f9b34fb',
  );

  /// Standard GATT Device Information Service UUID (0x180A)
  static final deviceInfoServiceUuid = Guid(
    '0000180a-0000-1000-8000-00805f9b34fb',
  );

  /// Stream of scan results filtered by heart rate service
  Stream<List<ScanResult>> get scanResults {
    return FlutterBluePlus.scanResults.map((results) {
      return results.where((result) {
        // Filter by service UUIDs in advertisement data
        final serviceUuids = result.advertisementData.serviceUuids;
        return serviceUuids.contains(heartRateServiceUuid) ||
            serviceUuids.contains(deviceInfoServiceUuid);
      }).toList();
    });
  }

  /// Stream of all scan results (unfiltered)
  Stream<List<ScanResult>> get allScanResults => FlutterBluePlus.scanResults;

  /// Check if Bluetooth is currently scanning
  Stream<bool> get isScanning => FlutterBluePlus.isScanning;

  /// Get current Bluetooth adapter state
  Stream<BluetoothAdapterState> get adapterState =>
      FlutterBluePlus.adapterState;

  /// Check if Bluetooth is supported on this device
  Future<bool> get isSupported => FlutterBluePlus.isSupported;

  /// Start scanning for BLE devices
  ///
  /// [timeout] - Maximum scan duration (default: 10 seconds)
  /// [withServices] - Optional list of service UUIDs to filter by
  /// [removeIfGone] - Remove devices from results if not seen for this duration
  ///
  /// Throws [FlutterBluePlusException] if Bluetooth is not available or enabled
  Future<void> startScan({
    Duration timeout = const Duration(seconds: 10),
    List<Guid>? withServices,
    Duration? removeIfGone,
  }) async {
    // Default to heart rate service if no services specified
    final services = withServices ?? [heartRateServiceUuid];

    await FlutterBluePlus.startScan(
      withServices: services,
      timeout: timeout,
      removeIfGone: removeIfGone ?? const Duration(seconds: 15),
    );
  }

  /// Stop the current scan
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  /// Turn on Bluetooth adapter (Android & Linux only)
  ///
  /// On iOS/macOS, this will throw an exception as the OS doesn't allow
  /// programmatic Bluetooth control.
  Future<void> turnOn() async {
    try {
      await FlutterBluePlus.turnOn();
    } catch (e) {
      // iOS/macOS don't support programmatic Bluetooth control
      rethrow;
    }
  }

  /// Get list of currently connected devices
  List<BluetoothDevice> get connectedDevices {
    return FlutterBluePlus.connectedDevices;
  }

  /// Get system devices (bonded/paired devices on Android, connected devices on iOS)
  Future<List<BluetoothDevice>> get systemDevices async {
    return await FlutterBluePlus.systemDevices([heartRateServiceUuid]);
  }

  /// Dispose resources
  ///
  /// Call this when the scanner is no longer needed to stop any active scans
  Future<void> dispose() async {
    await stopScan();
  }
}

