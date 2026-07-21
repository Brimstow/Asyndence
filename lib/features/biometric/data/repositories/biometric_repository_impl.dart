import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'package:asyndence/core/utils/either.dart';
import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/biometric/data/datasources/ble_device_scanner.dart';
import 'package:asyndence/features/biometric/data/datasources/ble_heart_rate_service.dart';
import 'package:asyndence/features/biometric/data/datasources/health_platform_service.dart';
import 'package:asyndence/features/biometric/data/datasources/local_biometric_datasource.dart';
import 'package:asyndence/features/biometric/data/datasources/mock_biometric_datasource.dart';
import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';
import 'package:asyndence/features/biometric/domain/repositories/biometric_repository.dart';

/// Implementation of BiometricRepository with multi-source data support.
///
/// Data Source Priority (automatic switching):
/// 1. BLE Device (highest priority - real-time, most accurate)
/// 2. Health Platform (HealthKit/Health Connect - historical + real-time)
/// 3. Mock Device (lowest priority - development/testing only)
///
/// Phase 2B: Adds BLE and Health Platform integration with priority-based streaming.
class BiometricRepositoryImpl implements BiometricRepository {
  final LocalBiometricDatasource _localDatasource;
  final BLEDeviceScanner _bleScanner;
  final HealthPlatformService _healthService;
  final MockBiometricDatasource? _mockDatasource;
  final Outbox? _outbox;

  final StreamController<ConnectionStatus> _connectionStatusController =
      StreamController<ConnectionStatus>.broadcast();

  // BLE state
  BLEHeartRateService? _bleHeartRateService;
  StreamSubscription<BluetoothConnectionState>? _bleConnectionSubscription;
  ConnectionStatus _currentStatus = ConnectionStatus.disconnected;
  BiometricSession? _currentSession;

  BiometricRepositoryImpl({
    required LocalBiometricDatasource localDatasource,
    required BLEDeviceScanner bleScanner,
    required HealthPlatformService healthService,
    MockBiometricDatasource? mockDatasource,
    Outbox? outbox,
  })  : _localDatasource = localDatasource,
        _bleScanner = bleScanner,
        _healthService = healthService,
        _mockDatasource = mockDatasource,
        _outbox = outbox;

  /// Initialize the repository and local storage.
  Future<Either<Failure, void>> initialize() async {
    try {
      await _localDatasource.initialize();
      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to initialize biometric repository: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  // ============================================================================
  // Device Connection (Phase 2A: Mock only, Phase 2B: Real devices)
  // ============================================================================

  @override
  Stream<ConnectionStatus> get connectionStatus =>
      _connectionStatusController.stream;

  @override
  ConnectionStatus get currentStatus => _currentStatus;

  @override
  Future<Either<Failure, void>> startScan() async {
    try {
      await _bleScanner.startScan();
      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DeviceFailure(
          message: 'Failed to start BLE scan: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> stopScan() async {
    try {
      await _bleScanner.stopScan();
      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DeviceFailure(
          message: 'Failed to stop BLE scan: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> connect(String deviceId) async {
    try {
      // Handle mock device
      if (deviceId == 'mock_device') {
        if (_mockDatasource == null) {
          return const Left(
            DeviceFailure(message: 'Mock datasource not available'),
          );
        }
        await _disconnectCurrentSource();
        _mockDatasource.startStreaming();
        _currentStatus = ConnectionStatus.connected;
        _connectionStatusController.add(_currentStatus);
        return const Right(null);
      }

      // Handle health platform
      if (deviceId == 'health_platform') {
        await _disconnectCurrentSource();

        // Request permissions
        final hasPermission = await _healthService.requestPermissions();
        if (!hasPermission) {
          return const Left(
            DeviceFailure(message: 'Health data permissions denied'),
          );
        }

        // Start polling
        await _healthService.startPolling();
        _currentStatus = ConnectionStatus.connected;
        _connectionStatusController.add(_currentStatus);
        return const Right(null);
      }

      // Handle BLE device
      await _disconnectCurrentSource();
      _currentStatus = ConnectionStatus.connecting;
      _connectionStatusController.add(_currentStatus);

      // Find device by ID
      final devices = _bleScanner.connectedDevices;
      BluetoothDevice? device;
      for (final candidate in devices) {
        if (candidate.remoteId.toString() == deviceId) {
          device = candidate;
          break;
        }
      }

      if (device == null) {
        _currentStatus = ConnectionStatus.disconnected;
        _connectionStatusController.add(_currentStatus);
        return Left(DeviceFailure(message: 'Device not found: $deviceId'));
      }

      // Create and connect heart rate service
      _bleHeartRateService = BLEHeartRateService(device);
      await _bleHeartRateService!.connect();

      // Monitor connection state
      _bleConnectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _handleBleDisconnection();
        }
      });

      _currentStatus = ConnectionStatus.connected;
      _connectionStatusController.add(_currentStatus);
      return const Right(null);
    } catch (e, stackTrace) {
      _currentStatus = ConnectionStatus.disconnected;
      _connectionStatusController.add(_currentStatus);
      return Left(
        DeviceFailure(
          message: 'Failed to connect device: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> disconnect() async {
    try {
      await _disconnectCurrentSource();
      _currentStatus = ConnectionStatus.disconnected;
      _connectionStatusController.add(_currentStatus);
      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DeviceFailure(
          message: 'Failed to disconnect device: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  /// Disconnect current active data source
  Future<void> _disconnectCurrentSource() async {
    // Disconnect BLE
    if (_bleHeartRateService != null) {
      await _bleHeartRateService!.disconnect();
      _bleHeartRateService = null;
    }
    await _bleConnectionSubscription?.cancel();
    _bleConnectionSubscription = null;

    // Stop health platform polling
    if (_healthService.isPolling) {
      await _healthService.stopPolling();
    }

    // Stop mock streaming
    _mockDatasource?.stopStreaming();
  }

  /// Handle BLE disconnection event
  void _handleBleDisconnection() {
    _bleHeartRateService = null;
    _currentStatus = ConnectionStatus.disconnected;
    _connectionStatusController.add(_currentStatus);
  }

  // ============================================================================
  // Data Streaming
  // ============================================================================

  @override
  Stream<HrvReading> streamHrvReadings() {
    // Priority-based stream switching
    // Priority: BLE > Health Platform > Mock

    // BLE has highest priority
    if (_bleHeartRateService != null && _bleHeartRateService!.isStreaming) {
      return _bleHeartRateService!.hrvStream;
    }

    // Health platform second priority
    if (_healthService.isPolling) {
      return _healthService.hrvStream;
    }

    // Mock device lowest priority
    if (_mockDatasource != null) {
      return _mockDatasource.readingStream;
    }

    // No active source
    return const Stream<HrvReading>.empty();
  }

  @override
  Future<Either<Failure, BiometricSession>> startSession(
    String timerSessionId,
  ) async {
    try {
      final now = DateTime.now();
      final session = BiometricSession(
        id: 'bio_${now.millisecondsSinceEpoch}',
        timerSessionId: timerSessionId,
        startTime: now,
        readingCount: 0,
        synced: false,
        createdAt: now,
        updatedAt: now,
      );

      await _localDatasource.saveSession(session);
      _currentSession = session;
      return Right(session);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to start session: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, BiometricSession>> stopSession() async {
    try {
      if (_currentSession == null) {
        return const Left(
          DatabaseFailure(message: 'No active session to stop'),
        );
      }

      final now = DateTime.now();
      final stoppedSession = BiometricSession(
        id: _currentSession!.id,
        timerSessionId: _currentSession!.timerSessionId,
        startTime: _currentSession!.startTime,
        endTime: now,
        readingCount: _currentSession!.readingCount,
        averageMetrics: _currentSession!.averageMetrics,
        baselineMetrics: _currentSession!.baselineMetrics,
        finalMetrics: _currentSession!.finalMetrics,
        intensityLevel: _currentSession!.intensityLevel,
        deviceId: _currentSession!.deviceId,
        synced: false,
        createdAt: _currentSession!.createdAt,
        updatedAt: now,
      );

      await _localDatasource.saveSession(stoppedSession);
      _currentSession = null;
      return Right(stoppedSession);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to stop session: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, BiometricSession?>> getCurrentSession() async =>
      Right(_currentSession);

  // ============================================================================
  // Local Storage
  // ============================================================================

  @override
  Future<Either<Failure, void>> saveReading(HrvReading reading) async {
    try {
      await _localDatasource.saveReading(reading);

      // Update current session reading count
      if (_currentSession != null && reading.sessionId == _currentSession!.id) {
        _currentSession = BiometricSession(
          id: _currentSession!.id,
          timerSessionId: _currentSession!.timerSessionId,
          startTime: _currentSession!.startTime,
          endTime: _currentSession!.endTime,
          readingCount: _currentSession!.readingCount + 1,
          averageMetrics: _currentSession!.averageMetrics,
          baselineMetrics: _currentSession!.baselineMetrics,
          finalMetrics: _currentSession!.finalMetrics,
          intensityLevel: _currentSession!.intensityLevel,
          deviceId: _currentSession!.deviceId,
          synced: false,
          createdAt: _currentSession!.createdAt,
          updatedAt: DateTime.now(),
        );
        await _localDatasource.saveSession(_currentSession!);
      }

      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to save reading: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<HrvReading>>> getReadingsForSession(
    String sessionId,
  ) async {
    try {
      final readings = await _localDatasource.getReadingsForSession(sessionId);
      return Right(readings);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get readings for session: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<HrvReading>>> getReadingsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final readings = await _localDatasource.getReadingsInRange(
        start: start,
        end: end,
      );
      return Right(readings);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get readings in range: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<BiometricSession>>> getAllSessions() async {
    try {
      final sessions = await _localDatasource.getAllSessions();
      return Right(sessions);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get all sessions: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, BiometricSession?>> getSessionById(String id) async {
    try {
      final session = await _localDatasource.getSession(id);
      return Right(session);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get session: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> deleteDataOlderThan(DateTime cutoffDate) async {
    try {
      // USER-CONTROLLED deletion - only called when user explicitly requests it
      final deletedCount = await _localDatasource.cleanupDataOlderThan(
        cutoffDate,
      );
      return Right(deletedCount);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete old data: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteAllData() async {
    try {
      await _localDatasource.clearAll();
      _currentSession = null;
      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete all data: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  // ============================================================================
  // Sync Operations (Phase 2B: Server sync)
  // ============================================================================

  @override
  Future<Either<Failure, List<HrvReading>>> getPendingSyncReadings() async {
    try {
      final readings = await _localDatasource.getUnsyncedReadings();
      return Right(readings);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get pending sync readings: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, List<BiometricSession>>>
      getPendingSyncSessions() async {
    try {
      final sessions = await _localDatasource.getUnsyncedSessions();
      return Right(sessions);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get pending sync sessions: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> markReadingsAsSynced(
    List<String> readingIds,
  ) async {
    try {
      await _localDatasource.markReadingsAsSynced(readingIds);
      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to mark readings as synced: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> markSessionsAsSynced(
    List<String> sessionIds,
  ) async {
    try {
      await _localDatasource.markSessionsAsSynced(sessionIds);
      return const Right(null);
    } catch (e, stackTrace) {
      return Left(
        DatabaseFailure(
          message: 'Failed to mark sessions as synced: $e',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, int>> syncPendingData() async {
    final outbox = _outbox;
    if (outbox == null) {
      return const Left(
        DatabaseFailure(message: 'Sync not configured (no outbox)'),
      );
    }
    try {
      // Get all unsynced sessions and readings
      final sessions = await _localDatasource.getUnsyncedSessions();
      final readings = await _localDatasource.getUnsyncedReadings();
      int queued = 0;

      for (final session in sessions) {
        await outbox.add(
          tableName: 'biometric_sessions',
          recordId: session.id,
          payload: session.toJson(),
        );
        queued++;
      }

      for (final reading in readings) {
        await outbox.add(
          tableName: 'hrv_readings',
          recordId: reading.id,
          payload: reading.toJson(),
        );
        queued++;
      }

      return Right(queued);
    } catch (e, st) {
      debugPrint('BiometricRepo: syncPendingData failed: $e');
      return Left(
        DatabaseFailure(message: 'Failed to queue sync: $e', stackTrace: st),
      );
    }
  }

  // ============================================================================
  // Cleanup
  // ============================================================================

  /// Close repository and release resources.
  Future<void> close() async {
    // Disconnect all sources
    await _disconnectCurrentSource();

    // Dispose services
    _mockDatasource?.dispose();
    await _bleScanner.dispose();
    await _healthService.dispose();
    await _localDatasource.close();
    await _connectionStatusController.close();
  }
}
