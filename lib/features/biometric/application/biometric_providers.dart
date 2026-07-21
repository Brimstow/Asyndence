import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/data/sync/sync_providers.dart';
import 'package:asyndence/features/biometric/application/error_notifier.dart';
import 'package:asyndence/features/biometric/data/datasources/ble_device_scanner.dart';
import 'package:asyndence/features/biometric/data/datasources/health_platform_service.dart';
import 'package:asyndence/features/biometric/data/datasources/local_biometric_datasource.dart';
import 'package:asyndence/features/biometric/data/datasources/mock_biometric_datasource.dart';
import 'package:asyndence/features/biometric/data/encryption/encryption_key_manager.dart';
import 'package:asyndence/features/biometric/data/repositories/biometric_repository_impl.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';
import 'package:asyndence/features/biometric/domain/repositories/biometric_repository.dart';

part 'biometric_providers.g.dart';

// ============================================================================
// Data Source Providers
// ============================================================================

/// Provider for Encryption Key Manager
@Riverpod(keepAlive: true)
EncryptionKeyManager encryptionKeyManager(EncryptionKeyManagerRef ref) =>
    EncryptionKeyManager();

/// Provider for BLE device scanner
@Riverpod(keepAlive: true)
BLEDeviceScanner bleDeviceScanner(BleDeviceScannerRef ref) =>
    BLEDeviceScanner();

/// Provider for Health Platform Service
@Riverpod(keepAlive: true)
HealthPlatformService healthPlatformService(HealthPlatformServiceRef ref) =>
    HealthPlatformService();

/// Provider for Local Biometric Datasource
@Riverpod(keepAlive: true)
Future<LocalBiometricDatasource> localBiometricDatasource(
  LocalBiometricDatasourceRef ref,
) async {
  final keyManager = ref.watch(encryptionKeyManagerProvider);
  final datasource = LocalBiometricDatasource(keyManager: keyManager);
  await datasource.initialize();
  return datasource;
}

/// Provider for Mock Biometric Datasource (for testing/development)
@Riverpod(keepAlive: true)
MockBiometricDatasource mockBiometricDatasource(
  MockBiometricDatasourceRef ref,
) =>
    MockBiometricDatasource();

// ============================================================================
// Repository Provider
// ============================================================================

/// Provider for Biometric Repository
///
/// This is the main entry point for biometric data operations.
/// It coordinates between BLE devices, Health Platform, and local storage.
@Riverpod(keepAlive: true)
Future<BiometricRepository> biometricRepository(
  BiometricRepositoryRef ref,
) async {
  final scanner = ref.watch(bleDeviceScannerProvider);
  final healthService = ref.watch(healthPlatformServiceProvider);
  final localDatasource = await ref.watch(
    localBiometricDatasourceProvider.future,
  );
  final mockDatasource = ref.watch(mockBiometricDatasourceProvider);
  final outbox = ref.watch(outboxProvider);

  return BiometricRepositoryImpl(
    bleScanner: scanner,
    healthService: healthService,
    localDatasource: localDatasource,
    mockDatasource: mockDatasource,
    outbox: outbox,
  );
}

// ============================================================================
// State Providers
// ============================================================================

/// Provider for BLE scan results
///
/// Emits a list of discovered BLE devices during scanning.
@riverpod
Stream<List<ScanResult>> bleScanResults(BleScanResultsRef ref) async* {
  final scanner = ref.watch(bleDeviceScannerProvider);
  yield* scanner.scanResults;
}

/// Provider for BLE scanning state
///
/// Tracks whether a BLE scan is currently active.
@riverpod
Stream<bool> bleIsScanning(BleIsScanningRef ref) async* {
  final scanner = ref.watch(bleDeviceScannerProvider);
  yield* scanner.isScanning;
}

/// Provider for connection status
///
/// Tracks the current connection status of the biometric data source.
@riverpod
class BiometricConnectionStatus extends _$BiometricConnectionStatus {
  @override
  ConnectionStatus build() => ConnectionStatus.disconnected;

  void update(ConnectionStatus status) {
    state = status;
  }
}

/// Provider for live HRV readings stream
///
/// Emits real-time HRV readings from the connected data source.
/// Returns an empty stream if no repository is available yet.
@riverpod
Stream<HrvReading> liveHrvReadings(LiveHrvReadingsRef ref) async* {
  final repository = await ref.watch(biometricRepositoryProvider.future);
  yield* repository.streamHrvReadings();
}

/// Provider for selected data source type
///
/// Allows UI to track and switch between different data sources:
/// - 'ble': Bluetooth Low Energy devices
/// - 'health': Health Platform (HealthKit/Health Connect)
/// - 'mock': Mock device for testing
@riverpod
class SelectedDataSource extends _$SelectedDataSource {
  @override
  String build() => 'mock'; // Default to mock for development

  void select(String source) {
    if (source == 'ble' || source == 'health' || source == 'mock') {
      state = source;
    }
  }
}

/// Provider for currently connected device name
///
/// Tracks the name of the currently connected BLE device or data source.
@riverpod
class ConnectedDeviceName extends _$ConnectedDeviceName {
  @override
  String? build() => null;

  void update(String? name) {
    state = name;
  }
}

// ============================================================================
// Action Providers
// ============================================================================

/// Provider for BLE scanning actions
///
/// Exposes methods to start and stop BLE device scanning.
@riverpod
class BleScanController extends _$BleScanController {
  @override
  void build() {}

  Future<void> startScan() async {
    final repository = await ref.read(biometricRepositoryProvider.future);
    final result = await repository.startScan();

    result.fold(
      (failure) {
        ref.read(biometricErrorNotifierProvider.notifier).reportError(failure);
        ref
            .read(biometricConnectionStatusProvider.notifier)
            .update(ConnectionStatus.disconnected);
      },
      (_) {
        ref
            .read(biometricConnectionStatusProvider.notifier)
            .update(ConnectionStatus.scanning);
      },
    );
  }

  Future<void> stopScan() async {
    final repository = await ref.read(biometricRepositoryProvider.future);
    final result = await repository.stopScan();

    result.fold(
      (failure) {
        ref.read(biometricErrorNotifierProvider.notifier).reportError(failure);
      },
      (_) {
        ref
            .read(biometricConnectionStatusProvider.notifier)
            .update(ConnectionStatus.disconnected);
      },
    );
  }
}

/// Provider for device connection actions
///
/// Handles connecting to and disconnecting from biometric data sources.
@riverpod
class BiometricConnectionController extends _$BiometricConnectionController {
  @override
  void build() {}

  /// Connect to a device by ID
  Future<void> connectDevice(String deviceId) async {
    final repository = await ref.read(biometricRepositoryProvider.future);

    ref
        .read(biometricConnectionStatusProvider.notifier)
        .update(ConnectionStatus.connecting);

    final result = await repository.connect(deviceId);

    result.fold(
      (failure) {
        ref.read(biometricErrorNotifierProvider.notifier).reportError(failure);
        ref
            .read(biometricConnectionStatusProvider.notifier)
            .update(ConnectionStatus.disconnected);
      },
      (_) {
        ref
            .read(biometricConnectionStatusProvider.notifier)
            .update(ConnectionStatus.connected);
        ref.read(connectedDeviceNameProvider.notifier).update(deviceId);
        ref.read(selectedDataSourceProvider.notifier).select('ble');
      },
    );
  }

  /// Disconnect from current data source
  Future<void> disconnect() async {
    final repository = await ref.read(biometricRepositoryProvider.future);

    final result = await repository.disconnect();

    result.fold(
      (failure) {
        ref.read(biometricErrorNotifierProvider.notifier).reportError(failure);
      },
      (_) {
        ref
            .read(biometricConnectionStatusProvider.notifier)
            .update(ConnectionStatus.disconnected);
        ref.read(connectedDeviceNameProvider.notifier).update(null);
      },
    );
  }
}

// ============================================================================
// HRV Reading Buffer
// ============================================================================

/// Accumulates live HRV readings up to [maxSize] entries.
///
/// Used by the biometric dashboard to feed the HRV chart and
/// intensity classifier with a rolling window of readings.
@riverpod
class HrvReadingBuffer extends _$HrvReadingBuffer {
  static const maxSize = 60;

  @override
  List<HrvReading> build() {
    ref.listen(liveHrvReadingsProvider, (_, next) {
      next.whenData((reading) {
        final current = List<HrvReading>.of(state);
        current.add(reading);
        if (current.length > maxSize) {
          current.removeAt(0);
        }
        state = current;
      });
    });
    return const [];
  }
}
