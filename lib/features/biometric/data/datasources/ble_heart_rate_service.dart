import 'dart:async';
import 'dart:math' show sqrt;
import 'dart:typed_data';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/biometric_data_source_type.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

/// BLE Heart Rate Service for reading real-time HR and HRV data.
///
/// Implements the standard GATT Heart Rate Service (0x180D) specification:
/// - Heart Rate Measurement characteristic (0x2A37)
/// - Body Sensor Location characteristic (0x2A38) [optional]
/// - Heart Rate Control Point characteristic (0x2A39) [optional]
///
/// The Heart Rate Measurement characteristic provides:
/// - Heart Rate (BPM)
/// - RR-Intervals (for HRV calculation)
/// - Energy Expended [optional]
/// - Sensor Contact Status
class BLEHeartRateService {
  /// Standard GATT Heart Rate Service UUID (0x180D)
  static final heartRateServiceUuid = Guid(
    '0000180d-0000-1000-8000-00805f9b34fb',
  );

  /// Heart Rate Measurement characteristic UUID (0x2A37)
  static final heartRateMeasurementUuid = Guid(
    '00002a37-0000-1000-8000-00805f9b34fb',
  );

  /// Body Sensor Location characteristic UUID (0x2A38)
  static final bodySensorLocationUuid = Guid(
    '00002a38-0000-1000-8000-00805f9b34fb',
  );

  /// Heart Rate Control Point characteristic UUID (0x2A39)
  static final heartRateControlPointUuid = Guid(
    '00002a39-0000-1000-8000-00805f9b34fb',
  );

  final BluetoothDevice _device;
  BluetoothCharacteristic? _hrMeasurementChar;
  StreamSubscription<List<int>>? _hrSubscription;
  final _hrStreamController = StreamController<HrvReading>.broadcast();

  /// Buffer for RR-intervals to calculate HRV metrics
  final List<double> _rrIntervalBuffer = [];
  static const int _bufferSize = 30; // 30 RR-intervals for HRV calculation

  BLEHeartRateService(this._device);

  /// Stream of HRV readings from the connected device
  Stream<HrvReading> get hrvStream => _hrStreamController.stream;

  /// Check if currently connected and streaming
  bool get isStreaming =>
      _hrSubscription != null && !_hrStreamController.isClosed;

  /// Connect to device and start streaming HR/HRV data
  ///
  /// Throws [Exception] if connection fails or Heart Rate service not found
  Future<void> connect() async {
    // Connect to device with auto-connect disabled for faster connection
    await _device.connect(license: License.nonprofit, autoConnect: false);

    // Discover services
    final services = await _device.discoverServices();

    // Find Heart Rate service
    final hrService = services.firstWhere(
      (s) => s.uuid == heartRateServiceUuid,
      orElse: () => throw Exception('Heart Rate service not found on device'),
    );

    // Find Heart Rate Measurement characteristic
    _hrMeasurementChar = hrService.characteristics.firstWhere(
      (c) => c.uuid == heartRateMeasurementUuid,
      orElse: () =>
          throw Exception('Heart Rate Measurement characteristic not found'),
    );

    // Enable notifications
    await _hrMeasurementChar!.setNotifyValue(true);

    // Subscribe to notifications
    _hrSubscription = _hrMeasurementChar!.onValueReceived.listen(
      _handleHeartRateData,
      onError: (error) {
        _hrStreamController.addError(error);
      },
    );
  }

  /// Disconnect from device and stop streaming
  Future<void> disconnect() async {
    await _hrSubscription?.cancel();
    _hrSubscription = null;

    if (_hrMeasurementChar != null) {
      try {
        await _hrMeasurementChar!.setNotifyValue(false);
      } catch (e) {
        // Ignore errors during cleanup
      }
    }

    await _device.disconnect();
  }

  /// Parse Heart Rate Measurement characteristic data
  ///
  /// Format (GATT Specification):
  /// Byte 0: Flags
  ///   - Bit 0: Heart Rate Value Format (0 = UINT8, 1 = UINT16)
  ///   - Bit 1-2: Sensor Contact Status
  ///   - Bit 3: Energy Expended Status
  ///   - Bit 4: RR-Interval present
  /// Byte 1-2: Heart Rate Value (UINT8 or UINT16)
  /// Byte 3+: RR-Intervals (UINT16, resolution 1/1024 second)
  void _handleHeartRateData(List<int> data) {
    if (data.isEmpty) return;

    final bytes = Uint8List.fromList(data);
    int offset = 0;

    // Parse flags
    final flags = bytes[offset++];
    final hrFormat = (flags & 0x01) != 0; // 0 = UINT8, 1 = UINT16
    // Sensor contact status: 0-3 (0=not supported, 1=not detected, 2=detected, 3=detected)
    // final sensorContact = (flags & 0x06) >> 1;
    final energyExpendedPresent = (flags & 0x08) != 0;
    final rrIntervalsPresent = (flags & 0x10) != 0;

    // Parse heart rate (not used directly, calculated from RR-intervals instead)
    // final heartRate = hrFormat
    //     ? bytes[offset] | (bytes[offset + 1] << 8) // UINT16
    //     : bytes[offset]; // UINT8
    offset += hrFormat ? 2 : 1;

    // Skip energy expended if present
    if (energyExpendedPresent) {
      offset += 2; // UINT16
    }

    // Parse RR-intervals if present
    final rrIntervals = <double>[];
    if (rrIntervalsPresent) {
      while (offset + 1 < bytes.length) {
        final rrValue = bytes[offset] | (bytes[offset + 1] << 8);
        // Convert from 1/1024 second to milliseconds
        final rrMs = (rrValue / 1024.0) * 1000.0;
        rrIntervals.add(rrMs);
        offset += 2;
      }
    }

    // Add RR-intervals to buffer
    _rrIntervalBuffer.addAll(rrIntervals);
    if (_rrIntervalBuffer.length > _bufferSize) {
      _rrIntervalBuffer.removeRange(0, _rrIntervalBuffer.length - _bufferSize);
    }

    // Calculate HRV metrics if we have enough data
    if (_rrIntervalBuffer.length >= 10) {
      final hrvMetrics = _calculateHRVMetrics(_rrIntervalBuffer);

      final reading = HrvReading(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        metrics: hrvMetrics,
        deviceId: _device.remoteId.toString(),
        dataSource: BiometricDataSourceType.ble,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _hrStreamController.add(reading);
    }
  }

  /// Calculate HRV metrics from RR-intervals
  ///
  /// Calculates:
  /// - RMSSD: Root Mean Square of Successive Differences
  /// - SDNN: Standard Deviation of NN intervals
  /// - pNN50: Percentage of successive RR intervals that differ by more than 50ms
  HrvMetrics _calculateHRVMetrics(List<double> rrIntervals) {
    if (rrIntervals.length < 2) {
      return HrvMetrics(
        rmssd: 0,
        sdnn: 0,
        pnn50: 0,
        meanHr: 0,
        rrCount: rrIntervals.length,
        calculatedAt: DateTime.now(),
      );
    }

    // Calculate mean RR-interval
    final mean = rrIntervals.reduce((a, b) => a + b) / rrIntervals.length;

    // Calculate heart rate from mean RR-interval
    final heartRate = (60000 / mean).round();

    // Calculate successive differences
    final successiveDiffs = <double>[];
    for (int i = 1; i < rrIntervals.length; i++) {
      successiveDiffs.add((rrIntervals[i] - rrIntervals[i - 1]).abs());
    }

    // RMSSD: Root Mean Square of Successive Differences
    final squaredDiffs = successiveDiffs.map((d) => d * d);
    final rmssd = squaredDiffs.isEmpty
        ? 0.0
        : sqrt(squaredDiffs.reduce((a, b) => a + b) / squaredDiffs.length);

    // SDNN: Standard Deviation of NN intervals
    final squaredDeviations = rrIntervals.map(
      (rr) => (rr - mean) * (rr - mean),
    );
    final sdnn = sqrt(
      squaredDeviations.reduce((a, b) => a + b) / rrIntervals.length,
    );

    // pNN50: Percentage of successive differences > 50ms
    final nn50Count = successiveDiffs.where((d) => d > 50).length;
    final pnn50 = successiveDiffs.isEmpty
        ? 0.0
        : (nn50Count / successiveDiffs.length) * 100;

    return HrvMetrics(
      rmssd: rmssd,
      sdnn: sdnn,
      pnn50: pnn50,
      meanHr: heartRate.toDouble(),
      rrCount: rrIntervals.length,
      calculatedAt: DateTime.now(),
    );
  }

  /// Dispose resources
  Future<void> dispose() async {
    await disconnect();
    await _hrStreamController.close();
    _rrIntervalBuffer.clear();
  }
}
