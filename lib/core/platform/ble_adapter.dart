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
  void setLogLevel(LogLevel level);
}

/// Production implementation delegating to [FlutterBluePlus] statics.
class FlutterBluePlusBleAdapter implements BleAdapter {
  @override
  Future<bool> get isSupported => FlutterBluePlus.isSupported;

  @override
  Stream<BluetoothAdapterState> get adapterState =>
      FlutterBluePlus.adapterState;

  @override
  void setLogLevel(LogLevel level) => FlutterBluePlus.setLogLevel(level);
}
