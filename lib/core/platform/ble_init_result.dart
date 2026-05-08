/// Result of BLE subsystem initialization.
///
/// Indicates whether Bluetooth is available and ready for scanning.
enum BleInitResult {
  /// Bluetooth adapter is available and turned on.
  ready,

  /// Bluetooth is not supported on this device/platform.
  unsupported,

  /// Bluetooth adapter exists but is turned off.
  adapterOff;

  /// Human-readable message for UI display.
  String get message => switch (this) {
        ready => 'Bluetooth ready',
        unsupported => 'Bluetooth not supported on this device',
        adapterOff => 'Bluetooth is turned off',
      };

  /// Whether BLE scanning can proceed.
  bool get canScan => this == ready;
}
