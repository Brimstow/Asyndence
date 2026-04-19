/// Connection state of biometric device.
///
/// State machine for device connection lifecycle.
enum ConnectionStatus {
  /// No device connected, not attempting to connect.
  disconnected,

  /// Actively scanning for available devices.
  scanning,

  /// Attempting to establish connection with a device.
  connecting,

  /// Connected but not yet streaming data.
  connected,

  /// Connected and actively receiving biometric data.
  streaming,

  /// Connection error occurred.
  error;

  /// Human-readable label for UI display.
  String get label => switch (this) {
    disconnected => 'Disconnected',
    scanning => 'Scanning...',
    connecting => 'Connecting...',
    connected => 'Connected',
    streaming => 'Streaming',
    error => 'Error',
  };

  /// Whether the device is in a connected state.
  bool get isConnected => this == connected || this == streaming;

  /// Whether the device is actively streaming data.
  bool get isStreaming => this == streaming;

  /// Whether the device is in a transitional state.
  bool get isTransitioning => this == scanning || this == connecting;
}

