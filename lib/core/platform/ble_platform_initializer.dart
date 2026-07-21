import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/platform/ble_adapter.dart';
import 'package:asyndence/core/platform/ble_init_result.dart';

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
    // Short-circuit on platforms `flutter_blue_plus` does not support.
    // Officially supported: Android, iOS, macOS. Windows, Linux, Fuchsia,
    // and Web throw `UnsupportedError` from the very first plugin call
    // (e.g. `FlutterBluePlusPlatform.instance`). Skipping init keeps the
    // app launchable on desktop without paying the cost of an unhandled
    // async error escaping the platform-channel pipeline.
    //
    // The guard only applies to the production path (no adapter passed).
    // Tests that inject a mock adapter exercise the full state machine
    // regardless of host platform, which is the entire point of the
    // [BleAdapter] indirection.
    if (adapter == null && !_platformSupportsFlutterBluePlus) {
      debugPrint(
          'BlePlatformInitializer: skipping init — platform unsupported by flutter_blue_plus');
      return BleInitResult.unsupported;
    }

    final ble = adapter ?? FlutterBluePlusBleAdapter();

    // Configure log level based on build mode.
    // `setLogLevel` is awaited inside try/catch so an `UnsupportedError`
    // raised from the underlying async platform-channel call cannot escape
    // as an unhandled error. The pre-flight platform guard above makes
    // this unreachable on known-bad platforms, but the catch remains as a
    // defensive net for future plugin regressions.
    try {
      await ble.setLogLevel(kDebugMode ? LogLevel.verbose : LogLevel.warning);
    } on UnsupportedError {
      debugPrint(
          'BlePlatformInitializer: BLE plugin unsupported on this platform');
      return BleInitResult.unsupported;
    }

    // Check platform support
    bool supported;
    try {
      supported = await ble.isSupported;
    } on UnsupportedError {
      debugPrint(
          'BlePlatformInitializer: BLE plugin unsupported on this platform');
      return BleInitResult.unsupported;
    }
    if (!supported) {
      debugPrint('BlePlatformInitializer: Bluetooth not supported');
      return BleInitResult.unsupported;
    }

    // Check adapter state (with timeout to avoid hanging on platforms
    // that never emit an adapter state)
    try {
      final state =
          await ble.adapterState.first.timeout(const Duration(seconds: 5));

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

  /// True iff the running platform has a `flutter_blue_plus` implementation.
  /// Mirrors the support matrix declared on pub.dev.
  static bool get _platformSupportsFlutterBluePlus {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return true;
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return false;
    }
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
