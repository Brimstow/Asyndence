import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pulse/core/platform/ble_adapter.dart';
import 'package:pulse/core/platform/ble_init_result.dart';

/// Prepares the BLE subsystem before any scan operations.
///
/// Configures log levels, checks adapter support, and verifies the adapter
/// is turned on. Returns a [BleInitResult] describing the outcome.
class BlePlatformInitializer {
  /// Initialize the BLE subsystem.
  ///
  /// [adapter] defaults to [FlutterBluePlusBleAdapter] for production.
  /// Pass a mock in tests.
  static Future<BleInitResult> initialize([BleAdapter? adapter]) async {
    final ble = adapter ?? FlutterBluePlusBleAdapter();

    // Configure log level based on build mode.
    // Wrap in try/catch: flutter_blue_plus throws UnsupportedError on
    // platforms without a BLE implementation (e.g. Windows desktop).
    try {
      ble.setLogLevel(kDebugMode ? LogLevel.verbose : LogLevel.warning);
    } on UnsupportedError {
      debugPrint('BlePlatformInitializer: BLE plugin unsupported on this platform');
      return BleInitResult.unsupported;
    }

    // Check platform support
    bool supported;
    try {
      supported = await ble.isSupported;
    } on UnsupportedError {
      debugPrint('BlePlatformInitializer: BLE plugin unsupported on this platform');
      return BleInitResult.unsupported;
    }
    if (!supported) {
      debugPrint('BlePlatformInitializer: Bluetooth not supported');
      return BleInitResult.unsupported;
    }

    // Check adapter state (with timeout to avoid hanging on platforms
    // that never emit an adapter state)
    try {
      final state = await ble.adapterState
          .first
          .timeout(const Duration(seconds: 5));

      if (state != BluetoothAdapterState.on) {
        debugPrint('BlePlatformInitializer: Adapter state is $state');
        return BleInitResult.adapterOff;
      }
    } on TimeoutException {
      debugPrint('BlePlatformInitializer: Adapter state timeout');
      return BleInitResult.adapterOff;
    }

    debugPrint('BlePlatformInitializer: Bluetooth ready');
    return BleInitResult.ready;
  }
}

/// Provider for BLE initialization result.
///
/// Must be overridden in ProviderScope (main.dart).
final bleInitResultProvider = Provider<BleInitResult>(
  (ref) => throw UnimplementedError(
    'bleInitResultProvider must be overridden in ProviderScope',
  ),
);
