import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/features/biometric/data/datasources/ble_device_scanner.dart';
import 'package:asyndence/features/biometric/data/datasources/health_platform_service.dart';
import 'package:asyndence/features/biometric/data/datasources/local_biometric_datasource.dart';
import 'package:asyndence/features/biometric/data/datasources/mock_biometric_datasource.dart';
import 'package:asyndence/features/biometric/data/repositories/biometric_repository_impl.dart';
import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

// Mock classes
class MockLocalBiometricDatasource extends Mock
    implements LocalBiometricDatasource {}

class MockOutbox extends Mock implements Outbox {}

class MockBLEDeviceScanner extends Mock implements BLEDeviceScanner {}

class MockHealthPlatformService extends Mock implements HealthPlatformService {}

class MockMockBiometricDatasource extends Mock
    implements MockBiometricDatasource {}

// Fake classes for mocktail
class FakeBiometricSession extends Fake implements BiometricSession {}

class FakeHrvReading extends Fake implements HrvReading {}

void main() {
  // Register fallback values for mocktail
  setUpAll(() {
    registerFallbackValue(FakeBiometricSession());
    registerFallbackValue(FakeHrvReading());
  });
  late BiometricRepositoryImpl repository;
  late MockLocalBiometricDatasource mockLocalDatasource;
  late MockBLEDeviceScanner mockBleScanner;
  late MockHealthPlatformService mockHealthService;
  late MockMockBiometricDatasource mockMockDatasource;

  setUp(() {
    mockLocalDatasource = MockLocalBiometricDatasource();
    mockBleScanner = MockBLEDeviceScanner();
    mockHealthService = MockHealthPlatformService();
    mockMockDatasource = MockMockBiometricDatasource();

    repository = BiometricRepositoryImpl(
      localDatasource: mockLocalDatasource,
      bleScanner: mockBleScanner,
      healthService: mockHealthService,
      mockDatasource: mockMockDatasource,
    );

    // Setup default mock behaviors
    when(() => mockLocalDatasource.initialize()).thenAnswer((_) async {});
    when(() => mockHealthService.isPolling).thenReturn(false);
    when(
      () => mockMockDatasource.readingStream,
    ).thenAnswer((_) => const Stream.empty());
  });

  group('BiometricRepositoryImpl', () {
    group('initialize', () {
      test('returns Right when initialization succeeds', () async {
        // Act
        final result = await repository.initialize();

        // Assert
        expect(result.isRight(), isTrue);
        verify(() => mockLocalDatasource.initialize()).called(1);
      });

      test(
        'returns Left with DatabaseFailure when initialization fails',
        () async {
          // Arrange
          when(
            () => mockLocalDatasource.initialize(),
          ).thenThrow(Exception('Init failed'));

          // Act
          final result = await repository.initialize();

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold(
            (failure) => expect(failure.userMessage, contains('Init failed')),
            (_) => fail('Should return failure'),
          );
        },
      );
    });

    group('connection management', () {
      test('currentStatus returns disconnected initially', () {
        expect(repository.currentStatus, ConnectionStatus.disconnected);
      });

      test('startScan returns Right on success', () async {
        // Arrange
        when(() => mockBleScanner.startScan()).thenAnswer((_) async {});

        // Act
        final result = await repository.startScan();

        // Assert
        expect(result.isRight(), isTrue);
        verify(() => mockBleScanner.startScan()).called(1);
      });

      test('startScan returns Left on failure', () async {
        // Arrange
        when(
          () => mockBleScanner.startScan(),
        ).thenThrow(Exception('Scan failed'));

        // Act
        final result = await repository.startScan();

        // Assert
        expect(result.isLeft(), isTrue);
      });

      test('stopScan returns Right on success', () async {
        // Arrange
        when(() => mockBleScanner.stopScan()).thenAnswer((_) async {});

        // Act
        final result = await repository.stopScan();

        // Assert
        expect(result.isRight(), isTrue);
        verify(() => mockBleScanner.stopScan()).called(1);
      });

      test('connect to mock device succeeds', () async {
        // Arrange
        when(() => mockMockDatasource.startStreaming()).thenReturn(null);

        // Act
        final result = await repository.connect('mock_device');

        // Assert
        expect(result.isRight(), isTrue);
        expect(repository.currentStatus, ConnectionStatus.connected);
        verify(() => mockMockDatasource.startStreaming()).called(1);
      });

      test('connect returns Left when BLE device is not found', () async {
        // Arrange
        when(() => mockBleScanner.connectedDevices).thenReturn([]);

        // Act
        final result = await repository.connect('missing-device');

        // Assert
        expect(result.isLeft(), isTrue);
        expect(repository.currentStatus, ConnectionStatus.disconnected);
        result.fold(
          (failure) => expect(
            failure.userMessage,
            contains('Device not found: missing-device'),
          ),
          (_) => fail('Should return failure'),
        );
      });

      test('connect to health platform requests permissions', () async {
        // Arrange
        when(
          () => mockHealthService.requestPermissions(),
        ).thenAnswer((_) async => true);
        when(() => mockHealthService.startPolling()).thenAnswer((_) async {});

        // Act
        final result = await repository.connect('health_platform');

        // Assert
        expect(result.isRight(), isTrue);
        expect(repository.currentStatus, ConnectionStatus.connected);
        verify(() => mockHealthService.requestPermissions()).called(1);
        verify(() => mockHealthService.startPolling()).called(1);
      });

      test(
        'connect to health platform fails when permissions denied',
        () async {
          // Arrange
          when(
            () => mockHealthService.requestPermissions(),
          ).thenAnswer((_) async => false);

          // Act
          final result = await repository.connect('health_platform');

          // Assert
          expect(result.isLeft(), isTrue);
          result.fold(
            (failure) =>
                expect(failure.userMessage, contains('permissions denied')),
            (_) => fail('Should return failure'),
          );
        },
      );

      test('disconnect stops all data sources', () async {
        // Arrange
        when(() => mockHealthService.isPolling).thenReturn(true);
        when(() => mockHealthService.stopPolling()).thenAnswer((_) async {});
        when(() => mockMockDatasource.stopStreaming()).thenReturn(null);

        // Act
        final result = await repository.disconnect();

        // Assert
        expect(result.isRight(), isTrue);
        expect(repository.currentStatus, ConnectionStatus.disconnected);
        verify(() => mockHealthService.stopPolling()).called(1);
        verify(() => mockMockDatasource.stopStreaming()).called(1);
      });
    });

    group('data streaming', () {
      test(
        'streamHrvReadings returns mock stream when mock is active',
        () async {
          // Arrange
          final mockReading = HrvReading(
            id: 'test-1',
            timestamp: DateTime.now(),
            metrics: HrvMetrics(
              rmssd: 50.0,
              sdnn: 60.0,
              pnn50: 25.0,
              meanHr: 70.0,
              rrCount: 30,
              calculatedAt: DateTime.now(),
            ),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          when(
            () => mockMockDatasource.readingStream,
          ).thenAnswer((_) => Stream.value(mockReading));

          // Act
          final stream = repository.streamHrvReadings();
          final readings = await stream.take(1).toList();

          // Assert
          expect(readings, hasLength(1));
          expect(readings.first.id, 'test-1');
        },
      );

      test('streamHrvReadings returns empty stream when no source active', () {
        // Act
        final stream = repository.streamHrvReadings();

        // Assert
        expect(stream, isA<Stream<HrvReading>>());
      });
    });

    group('session management', () {
      test('startSession creates and saves new session', () async {
        // Arrange
        when(
          () => mockLocalDatasource.saveSession(any()),
        ).thenAnswer((_) async {});

        // Act
        final result = await repository.startSession('timer-123');

        // Assert
        expect(result.isRight(), isTrue);
        result.fold((_) => fail('Should return session'), (session) {
          expect(session.timerSessionId, 'timer-123');
          expect(session.endTime, isNull);
        });
        verify(() => mockLocalDatasource.saveSession(any())).called(1);
      });

      test('stopSession updates and saves session', () async {
        // Arrange
        when(
          () => mockLocalDatasource.saveSession(any()),
        ).thenAnswer((_) async {});

        // Start a session first
        await repository.startSession('timer-123');

        // Act
        final result = await repository.stopSession();

        // Assert
        expect(result.isRight(), isTrue);
        result.fold((_) => fail('Should return session'), (session) {
          expect(session.endTime, isNotNull);
        });
        verify(() => mockLocalDatasource.saveSession(any())).called(2);
      });

      test('stopSession fails when no active session', () async {
        // Act
        final result = await repository.stopSession();

        // Assert
        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) =>
              expect(failure.userMessage, contains('No active session')),
          (_) => fail('Should return failure'),
        );
      });

      test('getCurrentSession returns current session', () async {
        // Arrange
        when(
          () => mockLocalDatasource.saveSession(any()),
        ).thenAnswer((_) async {});
        await repository.startSession('timer-123');

        // Act
        final result = await repository.getCurrentSession();

        // Assert
        expect(result.isRight(), isTrue);
        result.fold((_) => fail('Should return session'), (session) {
          expect(session, isNotNull);
          expect(session!.timerSessionId, 'timer-123');
        });
      });
    });

    group('local storage operations', () {
      test('saveReading saves to local datasource', () async {
        // Arrange
        final reading = HrvReading(
          id: 'test-1',
          timestamp: DateTime.now(),
          metrics: HrvMetrics(rmssd: 50.0, calculatedAt: DateTime.now()),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        when(
          () => mockLocalDatasource.saveReading(any()),
        ).thenAnswer((_) async {});

        // Act
        final result = await repository.saveReading(reading);

        // Assert
        expect(result.isRight(), isTrue);
        verify(() => mockLocalDatasource.saveReading(reading)).called(1);
      });

      test('getReadingsForSession retrieves from local datasource', () async {
        // Arrange
        final readings = [
          HrvReading(
            id: 'test-1',
            timestamp: DateTime.now(),
            metrics: HrvMetrics(calculatedAt: DateTime.now()),
            sessionId: 'session-1',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        ];

        when(
          () => mockLocalDatasource.getReadingsForSession('session-1'),
        ).thenAnswer((_) async => readings);

        // Act
        final result = await repository.getReadingsForSession('session-1');

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (_) => fail('Should return readings'),
          (data) => expect(data, hasLength(1)),
        );
      });

      test('deleteDataOlderThan calls local datasource', () async {
        // Arrange
        final cutoffDate = DateTime.now().subtract(const Duration(days: 30));
        when(
          () => mockLocalDatasource.cleanupDataOlderThan(cutoffDate),
        ).thenAnswer((_) async => 5);

        // Act
        final result = await repository.deleteDataOlderThan(cutoffDate);

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (_) => fail('Should return count'),
          (count) => expect(count, 5),
        );
      });

      test('getAllSessions returns all sessions from local datasource',
          () async {
        // Arrange
        final now = DateTime.now();
        final sessions = [
          BiometricSession(
            id: 'session-active',
            timerSessionId: 'timer-1',
            startTime: now.subtract(const Duration(minutes: 10)),
            createdAt: now,
            updatedAt: now,
          ),
          BiometricSession(
            id: 'session-completed',
            timerSessionId: 'timer-2',
            startTime: now.subtract(const Duration(minutes: 30)),
            endTime: now.subtract(const Duration(minutes: 5)),
            createdAt: now,
            updatedAt: now,
          ),
        ];
        when(
          () => mockLocalDatasource.getAllSessions(),
        ).thenAnswer((_) async => sessions);

        // Act
        final result = await repository.getAllSessions();

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (_) => fail('Should return sessions'),
          (data) => expect(data, hasLength(2)),
        );
      });
    });

    group('syncPendingData without outbox', () {
      test('returns Left when outbox is not configured', () async {
        final result = await repository.syncPendingData();

        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) => expect(failure.userMessage, contains('no outbox')),
          (_) => fail('Should return failure'),
        );
      });
    });
  });

  group('BiometricRepositoryImpl with Outbox', () {
    late BiometricRepositoryImpl repoWithOutbox;
    late MockLocalBiometricDatasource mockLocal;
    late MockBLEDeviceScanner mockBle;
    late MockHealthPlatformService mockHealth;
    late MockMockBiometricDatasource mockMock;
    late MockOutbox mockOutbox;

    setUp(() {
      mockLocal = MockLocalBiometricDatasource();
      mockBle = MockBLEDeviceScanner();
      mockHealth = MockHealthPlatformService();
      mockMock = MockMockBiometricDatasource();
      mockOutbox = MockOutbox();

      repoWithOutbox = BiometricRepositoryImpl(
        localDatasource: mockLocal,
        bleScanner: mockBle,
        healthService: mockHealth,
        mockDatasource: mockMock,
        outbox: mockOutbox,
      );

      when(() => mockLocal.initialize()).thenAnswer((_) async {});
      when(() => mockHealth.isPolling).thenReturn(false);
      when(() => mockMock.readingStream)
          .thenAnswer((_) => const Stream.empty());
    });

    test('syncPendingData queues unsynced sessions and readings', () async {
      final now = DateTime.now();
      final sessions = [
        BiometricSession(
          id: 'bs-1',
          timerSessionId: 'ts-1',
          startTime: now,
          createdAt: now,
          updatedAt: now,
        ),
      ];
      final readings = [
        HrvReading(
          id: 'hr-1',
          metrics: HrvMetrics(rmssd: 42.0, calculatedAt: now),
          timestamp: now,
          createdAt: now,
          updatedAt: now,
        ),
        HrvReading(
          id: 'hr-2',
          metrics: HrvMetrics(rmssd: 45.0, calculatedAt: now),
          timestamp: now,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      when(() => mockLocal.getUnsyncedSessions())
          .thenAnswer((_) async => sessions);
      when(() => mockLocal.getUnsyncedReadings())
          .thenAnswer((_) async => readings);
      when(() => mockOutbox.add(
            tableName: any(named: 'tableName'),
            recordId: any(named: 'recordId'),
            payload: any(named: 'payload'),
          )).thenAnswer((_) async {});

      final result = await repoWithOutbox.syncPendingData();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Should return count'),
        (count) => expect(count, 3), // 1 session + 2 readings
      );

      verify(() => mockOutbox.add(
            tableName: 'biometric_sessions',
            recordId: 'bs-1',
            payload: any(named: 'payload'),
          )).called(1);
      verify(() => mockOutbox.add(
            tableName: 'hrv_readings',
            recordId: any(named: 'recordId'),
            payload: any(named: 'payload'),
          )).called(2);
    });

    test('syncPendingData returns Right(0) when nothing to sync', () async {
      when(() => mockLocal.getUnsyncedSessions()).thenAnswer((_) async => []);
      when(() => mockLocal.getUnsyncedReadings()).thenAnswer((_) async => []);

      final result = await repoWithOutbox.syncPendingData();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Should return count'),
        (count) => expect(count, 0),
      );
      verifyNever(() => mockOutbox.add(
            tableName: any(named: 'tableName'),
            recordId: any(named: 'recordId'),
            payload: any(named: 'payload'),
          ));
    });

    test('syncPendingData returns Left when datasource throws', () async {
      when(() => mockLocal.getUnsyncedSessions())
          .thenThrow(Exception('Hive error'));

      final result = await repoWithOutbox.syncPendingData();

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) =>
            expect(failure.userMessage, contains('Failed to queue sync')),
        (_) => fail('Should return failure'),
      );
    });
  });
}
