import 'dart:async';
import 'dart:math';
import 'package:pulse/features/biometric/domain/entities/hrv_reading.dart';
import 'package:pulse/features/biometric/domain/enums/biometric_data_source_type.dart';
import 'package:pulse/features/biometric/domain/value_objects/hrv_metrics.dart';

/// Mock biometric datasource for testing without hardware.
///
/// Generates realistic HRV data with configurable patterns:
/// - Normal variability
/// - Stress response (declining HRV)
/// - Recovery (improving HRV)
/// - Fatigue (low HRV)
class MockBiometricDatasource {
  final Random _random = Random();
  final StreamController<HrvReading> _readingController =
      StreamController<HrvReading>.broadcast();

  Timer? _timer;
  bool _isStreaming = false;
  MockDataPattern _currentPattern = MockDataPattern.normal;

  // Base values for realistic HRV
  static const double _baseRmssd = 45.0;
  static const double _baseSdnn = 55.0;
  static const double _basePnn50 = 25.0;
  static const double _baseMeanHr = 70.0;

  /// Stream of mock HRV readings.
  Stream<HrvReading> get readingStream => _readingController.stream;

  /// Whether mock data is currently streaming.
  bool get isStreaming => _isStreaming;

  /// Current data pattern being generated.
  MockDataPattern get currentPattern => _currentPattern;

  /// Start streaming mock HRV data.
  ///
  /// [interval] - Time between readings (default: 5 seconds)
  /// [pattern] - Data pattern to generate (default: normal)
  void startStreaming({
    Duration interval = const Duration(seconds: 5),
    MockDataPattern pattern = MockDataPattern.normal,
  }) {
    if (_isStreaming) {
      return;
    }

    _isStreaming = true;
    _currentPattern = pattern;

    _timer = Timer.periodic(interval, (_) {
      final reading = _generateReading();
      _readingController.add(reading);
    });
  }

  /// Stop streaming mock HRV data.
  void stopStreaming() {
    _timer?.cancel();
    _timer = null;
    _isStreaming = false;
  }

  /// Change the data pattern while streaming.
  void setPattern(MockDataPattern pattern) {
    _currentPattern = pattern;
  }

  /// Generate a single mock HRV reading.
  HrvReading _generateReading() {
    final now = DateTime.now();

    // Apply pattern-specific modifiers
    final (rmssdMod, sdnnMod, hrMod) = _getPatternModifiers();

    // Add realistic noise
    final rmssd = _baseRmssd * rmssdMod + _randomNoise(5.0);
    final sdnn = _baseSdnn * sdnnMod + _randomNoise(5.0);
    final pnn50 = _basePnn50 * rmssdMod + _randomNoise(3.0);
    final meanHr = _baseMeanHr * hrMod + _randomNoise(3.0);

    // Calculate frequency domain metrics (simplified)
    final lfPower = sdnn * 0.6 + _randomNoise(10.0);
    final hfPower = rmssd * 0.8 + _randomNoise(10.0);
    final lfHfRatio = lfPower / hfPower.clamp(1.0, double.infinity);

    return HrvReading(
      id: 'mock_${now.millisecondsSinceEpoch}',
      timestamp: now,
      metrics: HrvMetrics(
        rmssd: rmssd.clamp(10.0, 100.0),
        sdnn: sdnn.clamp(20.0, 120.0),
        pnn50: pnn50.clamp(0.0, 50.0),
        meanHr: meanHr.clamp(50.0, 120.0),
        lfPower: lfPower.clamp(0.0, 1000.0),
        hfPower: hfPower.clamp(0.0, 1000.0),
        lfHfRatio: lfHfRatio.clamp(0.5, 3.0),
        totalPower: (lfPower + hfPower).clamp(0.0, 2000.0),
        rrCount: 60 + _random.nextInt(40), // 60-100 RR intervals
        calculatedAt: now,
      ),
      deviceId: 'mock_device',
      dataSource: BiometricDataSourceType.mock,
      synced: false,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Get pattern-specific modifiers for HRV metrics.
  (double, double, double) _getPatternModifiers() {
    return switch (_currentPattern) {
      MockDataPattern.normal => (1.0, 1.0, 1.0),
      MockDataPattern.stress => (0.6, 0.7, 1.15), // Low HRV, high HR
      MockDataPattern.recovery => (1.3, 1.2, 0.9), // High HRV, low HR
      MockDataPattern.fatigue => (0.5, 0.6, 1.1), // Very low HRV
      MockDataPattern.improving => _getImprovingModifiers(),
      MockDataPattern.declining => _getDecliningModifiers(),
    };
  }

  /// Get modifiers for improving pattern (gradual increase).
  (double, double, double) _getImprovingModifiers() {
    final progress = (_timer?.tick ?? 0) / 20.0; // Improve over 20 readings
    final factor = 0.7 + (progress * 0.5).clamp(0.0, 0.5);
    return (factor, factor, 1.0 - (progress * 0.1).clamp(0.0, 0.1));
  }

  /// Get modifiers for declining pattern (gradual decrease).
  (double, double, double) _getDecliningModifiers() {
    final progress = (_timer?.tick ?? 0) / 20.0; // Decline over 20 readings
    final factor = 1.0 - (progress * 0.4).clamp(0.0, 0.4);
    return (factor, factor, 1.0 + (progress * 0.15).clamp(0.0, 0.15));
  }

  /// Generate random noise within range.
  double _randomNoise(double range) {
    return (_random.nextDouble() - 0.5) * 2 * range;
  }

  /// Dispose resources.
  void dispose() {
    stopStreaming();
    _readingController.close();
  }
}

/// Patterns for mock data generation.
enum MockDataPattern {
  /// Normal HRV variability.
  normal,

  /// Stress response - declining HRV, elevated HR.
  stress,

  /// Good recovery - elevated HRV, lower HR.
  recovery,

  /// Fatigue - very low HRV.
  fatigue,

  /// Gradually improving HRV over time.
  improving,

  /// Gradually declining HRV over time.
  declining;

  String get label => switch (this) {
    normal => 'Normal',
    stress => 'Stress',
    recovery => 'Recovery',
    fatigue => 'Fatigue',
    improving => 'Improving',
    declining => 'Declining',
  };

  String get description => switch (this) {
    normal => 'Normal HRV variability',
    stress => 'Stress response - low HRV, high HR',
    recovery => 'Good recovery - high HRV, low HR',
    fatigue => 'Fatigue - very low HRV',
    improving => 'Gradually improving HRV',
    declining => 'Gradually declining HRV',
  };
}
