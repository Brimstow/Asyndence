/// Origin of a biometric reading.
enum BiometricDataSourceType {
  /// Source could not be determined, usually older persisted data.
  unknown,

  /// Generated development/test data.
  mock,

  /// Real-time Bluetooth Low Energy heart-rate device data.
  ble,

  /// HealthKit/Health Connect platform data.
  health;

  bool get isMock => this == mock;

  bool get isReal => this == ble || this == health;

  String get label => switch (this) {
    unknown => 'Unknown source',
    mock => 'Mock data',
    ble => 'BLE device',
    health => 'Health platform',
  };
}
