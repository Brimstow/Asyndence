/// Type of biometric device connected.
///
/// Determines which provider implementation to use.
enum DeviceType {
  /// Synheart-Wear proprietary device.
  synheart,

  /// Generic Bluetooth Low Energy heart rate monitor.
  /// Supports standard Heart Rate Service (0x180D).
  genericBle,

  /// Mock device for testing without hardware.
  mock;

  /// Human-readable label for UI display.
  String get label => switch (this) {
    synheart => 'Synheart-Wear',
    genericBle => 'BLE Heart Rate Monitor',
    mock => 'Mock Device (Testing)',
  };
}

