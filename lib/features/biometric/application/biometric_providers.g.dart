// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biometric_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$encryptionKeyManagerHash() =>
    r'df13198c42d5a3ba1c56c32bf91f52490f1bed48';

/// Provider for Encryption Key Manager
///
/// Copied from [encryptionKeyManager].
@ProviderFor(encryptionKeyManager)
final encryptionKeyManagerProvider = Provider<EncryptionKeyManager>.internal(
  encryptionKeyManager,
  name: r'encryptionKeyManagerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$encryptionKeyManagerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef EncryptionKeyManagerRef = ProviderRef<EncryptionKeyManager>;
String _$bleDeviceScannerHash() => r'cac8e00bdd8677411ef226a26ea2954dac5d4251';

/// Provider for BLE device scanner
///
/// Copied from [bleDeviceScanner].
@ProviderFor(bleDeviceScanner)
final bleDeviceScannerProvider = Provider<BLEDeviceScanner>.internal(
  bleDeviceScanner,
  name: r'bleDeviceScannerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bleDeviceScannerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BleDeviceScannerRef = ProviderRef<BLEDeviceScanner>;
String _$healthPlatformServiceHash() =>
    r'80d962e37ee4dc5dc65439991f34ea5ccf3c3c10';

/// Provider for Health Platform Service
///
/// Copied from [healthPlatformService].
@ProviderFor(healthPlatformService)
final healthPlatformServiceProvider = Provider<HealthPlatformService>.internal(
  healthPlatformService,
  name: r'healthPlatformServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$healthPlatformServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HealthPlatformServiceRef = ProviderRef<HealthPlatformService>;
String _$localBiometricDatasourceHash() =>
    r'8141b6d82e8fbd92e45d5c0cc5e34b72f2623d5c';

/// Provider for Local Biometric Datasource
///
/// Copied from [localBiometricDatasource].
@ProviderFor(localBiometricDatasource)
final localBiometricDatasourceProvider =
    FutureProvider<LocalBiometricDatasource>.internal(
  localBiometricDatasource,
  name: r'localBiometricDatasourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$localBiometricDatasourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LocalBiometricDatasourceRef
    = FutureProviderRef<LocalBiometricDatasource>;
String _$mockBiometricDatasourceHash() =>
    r'48f42c60ef444573372336df1d7f4104ef997152';

/// Provider for Mock Biometric Datasource (for testing/development)
///
/// Copied from [mockBiometricDatasource].
@ProviderFor(mockBiometricDatasource)
final mockBiometricDatasourceProvider =
    Provider<MockBiometricDatasource>.internal(
  mockBiometricDatasource,
  name: r'mockBiometricDatasourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$mockBiometricDatasourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef MockBiometricDatasourceRef = ProviderRef<MockBiometricDatasource>;
String _$biometricRepositoryHash() =>
    r'40e27f43ff4c3d97efc7e0a3bf3cc196a10f5073';

/// Provider for Biometric Repository
///
/// This is the main entry point for biometric data operations.
/// It coordinates between BLE devices, Health Platform, and local storage.
///
/// Copied from [biometricRepository].
@ProviderFor(biometricRepository)
final biometricRepositoryProvider =
    FutureProvider<BiometricRepository>.internal(
  biometricRepository,
  name: r'biometricRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$biometricRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BiometricRepositoryRef = FutureProviderRef<BiometricRepository>;
String _$bleScanResultsHash() => r'88a591f2a267dcf33ffcaaadc61791fad427c8ec';

/// Provider for BLE scan results
///
/// Emits a list of discovered BLE devices during scanning.
///
/// Copied from [bleScanResults].
@ProviderFor(bleScanResults)
final bleScanResultsProvider =
    AutoDisposeStreamProvider<List<ScanResult>>.internal(
  bleScanResults,
  name: r'bleScanResultsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bleScanResultsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BleScanResultsRef = AutoDisposeStreamProviderRef<List<ScanResult>>;
String _$bleIsScanningHash() => r'5142d5563b24148c9f878acd86f5e0a80789343b';

/// Provider for BLE scanning state
///
/// Tracks whether a BLE scan is currently active.
///
/// Copied from [bleIsScanning].
@ProviderFor(bleIsScanning)
final bleIsScanningProvider = AutoDisposeStreamProvider<bool>.internal(
  bleIsScanning,
  name: r'bleIsScanningProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bleIsScanningHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BleIsScanningRef = AutoDisposeStreamProviderRef<bool>;
String _$liveHrvReadingsHash() => r'4c8ac5179cb1390a7737ba11c31e66f9ef36b76b';

/// Provider for live HRV readings stream
///
/// Emits real-time HRV readings from the connected data source.
/// Returns an empty stream if no repository is available yet.
///
/// Copied from [liveHrvReadings].
@ProviderFor(liveHrvReadings)
final liveHrvReadingsProvider = AutoDisposeStreamProvider<HrvReading>.internal(
  liveHrvReadings,
  name: r'liveHrvReadingsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$liveHrvReadingsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef LiveHrvReadingsRef = AutoDisposeStreamProviderRef<HrvReading>;
String _$biometricConnectionStatusHash() =>
    r'2b6346dff6d634061e2a5a6d94b37f74bbcff7d0';

/// Provider for connection status
///
/// Tracks the current connection status of the biometric data source.
///
/// Copied from [BiometricConnectionStatus].
@ProviderFor(BiometricConnectionStatus)
final biometricConnectionStatusProvider = AutoDisposeNotifierProvider<
    BiometricConnectionStatus, ConnectionStatus>.internal(
  BiometricConnectionStatus.new,
  name: r'biometricConnectionStatusProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$biometricConnectionStatusHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BiometricConnectionStatus = AutoDisposeNotifier<ConnectionStatus>;
String _$selectedDataSourceHash() =>
    r'1cdfdb47ed94b35bac6dc50854a9e9d26fe0dc16';

/// Provider for selected data source type
///
/// Allows UI to track and switch between different data sources:
/// - 'ble': Bluetooth Low Energy devices
/// - 'health': Health Platform (HealthKit/Health Connect)
/// - 'mock': Mock device for testing
///
/// Copied from [SelectedDataSource].
@ProviderFor(SelectedDataSource)
final selectedDataSourceProvider =
    AutoDisposeNotifierProvider<SelectedDataSource, String>.internal(
  SelectedDataSource.new,
  name: r'selectedDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$selectedDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SelectedDataSource = AutoDisposeNotifier<String>;
String _$connectedDeviceNameHash() =>
    r'74715f5ad146c5018557db27cd6922cb0b1f40a7';

/// Provider for currently connected device name
///
/// Tracks the name of the currently connected BLE device or data source.
///
/// Copied from [ConnectedDeviceName].
@ProviderFor(ConnectedDeviceName)
final connectedDeviceNameProvider =
    AutoDisposeNotifierProvider<ConnectedDeviceName, String?>.internal(
  ConnectedDeviceName.new,
  name: r'connectedDeviceNameProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$connectedDeviceNameHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ConnectedDeviceName = AutoDisposeNotifier<String?>;
String _$bleScanControllerHash() => r'4a810ea5032c62104a7366e60e45310b624d38ea';

/// Provider for BLE scanning actions
///
/// Exposes methods to start and stop BLE device scanning.
///
/// Copied from [BleScanController].
@ProviderFor(BleScanController)
final bleScanControllerProvider =
    AutoDisposeNotifierProvider<BleScanController, void>.internal(
  BleScanController.new,
  name: r'bleScanControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$bleScanControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BleScanController = AutoDisposeNotifier<void>;
String _$biometricConnectionControllerHash() =>
    r'11dc1543b277d604ae9f082b8aaf37cc7b2e1292';

/// Provider for device connection actions
///
/// Handles connecting to and disconnecting from biometric data sources.
///
/// Copied from [BiometricConnectionController].
@ProviderFor(BiometricConnectionController)
final biometricConnectionControllerProvider =
    AutoDisposeNotifierProvider<BiometricConnectionController, void>.internal(
  BiometricConnectionController.new,
  name: r'biometricConnectionControllerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$biometricConnectionControllerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BiometricConnectionController = AutoDisposeNotifier<void>;
String _$hrvReadingBufferHash() => r'58f482e33d0eae9c0b4db1f1a1a7ad97403509e5';

/// Accumulates live HRV readings up to [maxSize] entries.
///
/// Used by the biometric dashboard to feed the HRV chart and
/// intensity classifier with a rolling window of readings.
///
/// Copied from [HrvReadingBuffer].
@ProviderFor(HrvReadingBuffer)
final hrvReadingBufferProvider =
    AutoDisposeNotifierProvider<HrvReadingBuffer, List<HrvReading>>.internal(
  HrvReadingBuffer.new,
  name: r'hrvReadingBufferProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$hrvReadingBufferHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$HrvReadingBuffer = AutoDisposeNotifier<List<HrvReading>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
