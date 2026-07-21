import 'dart:async';

import 'package:health/health.dart';

import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/biometric_data_source_type.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

/// Health Platform Service for reading heart rate and HRV data from HealthKit/Health Connect.
///
/// Provides access to:
/// - Heart Rate data (BPM)
/// - Heart Rate Variability (RMSSD) when available
/// - Historical data queries
///
/// Platform Support:
/// - iOS: HealthKit
/// - Android: Health Connect
class HealthPlatformService {
  final Health _health;
  final _hrStreamController = StreamController<HrvReading>.broadcast();
  Timer? _pollingTimer;
  DateTime? _lastReadTimestamp;
  bool _isAuthorized = false;

  /// Polling interval for health data (default: 5 seconds)
  final Duration pollingInterval;

  HealthPlatformService({
    Health? health,
    this.pollingInterval = const Duration(seconds: 5),
  }) : _health = health ?? Health();

  /// Stream of HRV readings from health platform
  Stream<HrvReading> get hrvStream => _hrStreamController.stream;

  /// Check if health data access is authorized
  bool get isAuthorized => _isAuthorized;

  /// Check if currently polling for data
  bool get isPolling => _pollingTimer != null && _pollingTimer!.isActive;

  /// Request permissions for health data access
  ///
  /// iOS: Requests HealthKit permissions (system handles if already granted)
  /// Android: Requests Health Connect permissions
  ///
  /// Returns true if permissions granted, false otherwise
  Future<bool> requestPermissions() async {
    try {
      // Define the health data types we need
      final types = [
        HealthDataType.HEART_RATE,
        HealthDataType
            .HEART_RATE_VARIABILITY_SDNN, // Available on some platforms
      ];

      // Request authorization
      // iOS: System handles if already granted (privacy-first design)
      // Android: Shows permission dialog if not granted
      _isAuthorized = await _health.requestAuthorization(
        types,
        permissions: [HealthDataAccess.READ, HealthDataAccess.READ],
      );

      return _isAuthorized;
    } catch (e) {
      _hrStreamController.addError(
        Exception('Failed to request health permissions: $e'),
      );
      return false;
    }
  }

  /// Check if Health Connect is installed (Android only)
  ///
  /// Returns true if installed or on iOS, false if not installed on Android
  Future<bool> isHealthConnectInstalled() async {
    try {
      // This will return true on iOS (HealthKit is built-in)
      // On Android, checks if Health Connect app is installed
      return Health().isDataTypeAvailable(HealthDataType.HEART_RATE);
    } catch (e) {
      return false;
    }
  }

  /// Start polling for health data
  ///
  /// Polls at the specified [pollingInterval] for new heart rate data
  /// Converts platform data to HRVReading entities and emits to stream
  Future<void> startPolling() async {
    if (!_isAuthorized) {
      throw Exception(
        'Health data access not authorized. Call requestPermissions() first.',
      );
    }

    if (isPolling) {
      return; // Already polling
    }

    // Initialize last read timestamp to now
    _lastReadTimestamp = DateTime.now().subtract(const Duration(minutes: 5));

    // Start polling timer
    _pollingTimer = Timer.periodic(pollingInterval, (_) async {
      await _pollHealthData();
    });

    // Immediately poll for initial data
    await _pollHealthData();
  }

  /// Stop polling for health data
  Future<void> stopPolling() async {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  /// Poll health platform for new data
  Future<void> _pollHealthData() async {
    try {
      final now = DateTime.now();
      final startTime =
          _lastReadTimestamp ?? now.subtract(const Duration(minutes: 5));

      // Fetch heart rate data
      final heartRateData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE],
        startTime: startTime,
        endTime: now,
      );

      // Fetch HRV data if available
      final hrvData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE_VARIABILITY_SDNN],
        startTime: startTime,
        endTime: now,
      );

      // Update last read timestamp
      _lastReadTimestamp = now;

      // Process and emit readings
      if (heartRateData.isNotEmpty) {
        _processHealthData(heartRateData, hrvData);
      }
    } catch (e) {
      _hrStreamController.addError(
        Exception('Failed to fetch health data: $e'),
      );
    }
  }

  /// Process health data and convert to HRVReading entities
  void _processHealthData(
    List<HealthDataPoint> heartRateData,
    List<HealthDataPoint> hrvData,
  ) {
    // Group HRV data by timestamp for quick lookup
    final hrvMap = <DateTime, double>{};
    for (final point in hrvData) {
      if (point.value is NumericHealthValue) {
        final value = (point.value as NumericHealthValue).numericValue;
        hrvMap[point.dateFrom] = value.toDouble();
      }
    }

    // Process each heart rate data point
    for (final point in heartRateData) {
      if (point.value is NumericHealthValue) {
        final heartRate = (point.value as NumericHealthValue).numericValue
            .toInt();

        // Look for corresponding HRV data (within 1 minute window)
        double? sdnn;
        for (final entry in hrvMap.entries) {
          if ((entry.key.difference(point.dateFrom).abs().inSeconds) < 60) {
            sdnn = entry.value;
            break;
          }
        }

        final hrvMetrics = createHealthPlatformMetrics(
          heartRate: heartRate,
          sdnn: sdnn,
        );

        final reading = HrvReading(
          id: '${point.dateFrom.millisecondsSinceEpoch}',
          timestamp: point.dateFrom,
          metrics: hrvMetrics,
          deviceId: 'health_platform',
          dataSource: BiometricDataSourceType.health,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        _hrStreamController.add(reading);
      }
    }
  }

  /// Query historical heart rate data
  ///
  /// Returns list of HRVReading entities for the specified time range
  Future<List<HrvReading>> getHistoricalData({
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    if (!_isAuthorized) {
      throw Exception(
        'Health data access not authorized. Call requestPermissions() first.',
      );
    }

    try {
      // Fetch heart rate data
      final heartRateData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE],
        startTime: startTime,
        endTime: endTime,
      );

      // Fetch HRV data if available
      final hrvData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.HEART_RATE_VARIABILITY_SDNN],
        startTime: startTime,
        endTime: endTime,
      );

      // Convert to HRVReading entities
      final readings = <HrvReading>[];

      // Group HRV data by timestamp
      final hrvMap = <DateTime, double>{};
      for (final point in hrvData) {
        if (point.value is NumericHealthValue) {
          final value = (point.value as NumericHealthValue).numericValue;
          hrvMap[point.dateFrom] = value.toDouble();
        }
      }

      // Process heart rate data
      for (final point in heartRateData) {
        if (point.value is NumericHealthValue) {
          final heartRate = (point.value as NumericHealthValue).numericValue
              .toInt();

          // Look for corresponding HRV data
          double? sdnn;
          for (final entry in hrvMap.entries) {
            if ((entry.key.difference(point.dateFrom).abs().inSeconds) < 60) {
              sdnn = entry.value;
              break;
            }
          }

          final hrvMetrics = createHealthPlatformMetrics(
            heartRate: heartRate,
            sdnn: sdnn,
          );

          readings.add(
            HrvReading(
              id: '${point.dateFrom.millisecondsSinceEpoch}',
              timestamp: point.dateFrom,
              metrics: hrvMetrics,
              deviceId: 'health_platform',
              dataSource: BiometricDataSourceType.health,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
        }
      }

      return readings;
    } catch (e) {
      throw Exception('Failed to fetch historical health data: $e');
    }
  }

  /// Dispose resources
  Future<void> dispose() async {
    await stopPolling();
    await _hrStreamController.close();
  }
}

/// Creates metrics from HealthKit/Health Connect values without inventing
/// unavailable HRV fields.
HrvMetrics createHealthPlatformMetrics({
  required int heartRate,
  double? sdnn,
}) => HrvMetrics(
  sdnn: sdnn,
  meanHr: heartRate.toDouble(),
  calculatedAt: DateTime.now(),
);
