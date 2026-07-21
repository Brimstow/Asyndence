import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// Thin abstraction over FlutterBluePlus static methods.
///
/// Enables unit testing of [BlePlatformInitializer] without depending
/// on static method calls that require platform channels.
abstract class BleAdapter {
  /// Whether Bluetooth Low Energy is supported on this device.
  Future<bool> get isSupported;

  /// Stream of Bluetooth adapter state changes.
  Stream<BluetoothAdapterState> get adapterState;

  /// Set the library log level.
  ///
  /// Returns a `Future<void>` because the underlying
  /// `FlutterBluePlus.setLogLevel` is async — it awaits a platform
  /// channel call internally. Treating it as sync allows thrown
  /// `UnsupportedError`s on platforms without a BLE implementation
  /// (Windows, Linux, Web) to escape any synchronous try/catch as an
  /// unhandled async error. Always `await` this call inside a try block.
  Future<void> setLogLevel(LogLevel level);
}

/// Production implementation delegating to [FlutterBluePlus] statics.
class FlutterBluePlusBleAdapter implements BleAdapter {
  @override
  Future<bool> get isSupported => FlutterBluePlus.isSupported;

  @override
  Stream<BluetoothAdapterState> get adapterState =>
      FlutterBluePlus.adapterState;

  @override
  Future<void> setLogLevel(LogLevel level) =>
      FlutterBluePlus.setLogLevel(level);
}
