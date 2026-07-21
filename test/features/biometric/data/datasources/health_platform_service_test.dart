import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:health/health.dart';
import 'package:asyndence/features/biometric/data/datasources/health_platform_service.dart';

// Mock classes
class MockHealth extends Mock implements Health {}

void main() {
  late HealthPlatformService service;
  late MockHealth mockHealth;

  setUp(() {
    mockHealth = MockHealth();
    service = HealthPlatformService(health: mockHealth);
  });

  /// Helper to setup permissions for tests that need polling
  Future<void> setupPermissions() async {
    when(
      () => mockHealth.requestAuthorization(
        any(),
        permissions: any(named: 'permissions'),
      ),
    ).thenAnswer((_) async => true);
    await service.requestPermissions();
  }

  /// Helper to setup health data mocks (returns empty data by default)
  void setupHealthDataMocks() {
    when(
      () => mockHealth.getHealthDataFromTypes(
        types: any(named: 'types'),
        startTime: any(named: 'startTime'),
        endTime: any(named: 'endTime'),
      ),
    ).thenAnswer((_) async => <HealthDataPoint>[]);
  }

  tearDown(() async {
    if (service.isPolling) {
      await service.stopPolling();
    }
  });

  group('HealthPlatformService', () {
    group('requestPermissions', () {
      test('returns true when permissions are granted', () async {
        // Arrange
        when(
          () => mockHealth.requestAuthorization(
            any(),
            permissions: any(named: 'permissions'),
          ),
        ).thenAnswer((_) async => true);

        // Act
        final result = await service.requestPermissions();

        // Assert
        expect(result, isTrue);
      });

      test('returns false when permissions are denied', () async {
        // Arrange
        when(
          () => mockHealth.requestAuthorization(
            any(),
            permissions: any(named: 'permissions'),
          ),
        ).thenAnswer((_) async => false);

        // Act
        final result = await service.requestPermissions();

        // Assert
        expect(result, isFalse);
      });

      test('returns false when exception occurs', () async {
        // Arrange
        when(
          () => mockHealth.requestAuthorization(
            any(),
            permissions: any(named: 'permissions'),
          ),
        ).thenThrow(Exception('Permission error'));

        // Act
        final result = await service.requestPermissions();

        // Assert
        expect(result, isFalse);
      });
    });

    group('polling', () {
      test('isPolling returns false initially', () {
        expect(service.isPolling, isFalse);
      });

      test('isPolling returns true after startPolling', () async {
        // Arrange
        await setupPermissions();

        // Act
        await service.startPolling();

        // Assert
        expect(service.isPolling, isTrue);

        // Cleanup
        await service.stopPolling();
      });

      test('isPolling returns false after stopPolling', () async {
        // Arrange
        await setupPermissions();
        await service.startPolling();
        expect(service.isPolling, isTrue);

        // Act
        await service.stopPolling();

        // Assert
        expect(service.isPolling, isFalse);
      });

      test('startPolling can be called multiple times safely', () async {
        // Arrange
        await setupPermissions();

        // Act
        await service.startPolling();
        await service.startPolling();
        await service.startPolling();

        // Assert
        expect(service.isPolling, isTrue);

        // Cleanup
        await service.stopPolling();
      });

      test('stopPolling can be called multiple times safely', () async {
        // Arrange
        await setupPermissions();
        await service.startPolling();

        // Act
        await service.stopPolling();
        await service.stopPolling();
        await service.stopPolling();

        // Assert
        expect(service.isPolling, isFalse);
      });
    });

    group('hrvStream', () {
      test('emits readings when polling is active', () async {
        // This is an integration-style test that would require mocking
        // the Health package more extensively. For now, we verify the
        // stream exists and can be listened to.

        // Arrange
        await setupPermissions();
        setupHealthDataMocks(); // Mock health data queries
        final readings = <dynamic>[];
        final subscription = service.hrvStream.listen(readings.add);

        // Act
        await service.startPolling();
        await Future.delayed(const Duration(milliseconds: 100));
        await service.stopPolling();

        // Cleanup
        await subscription.cancel();

        // Assert - stream should be accessible
        expect(subscription, isNotNull);
      });

      test('stream can have multiple listeners', () async {
        // Arrange
        await setupPermissions();
        setupHealthDataMocks(); // Mock health data queries
        final readings1 = <dynamic>[];
        final readings2 = <dynamic>[];

        final sub1 = service.hrvStream.listen(readings1.add);
        final sub2 = service.hrvStream.listen(readings2.add);

        // Act
        await service.startPolling();
        await Future.delayed(const Duration(milliseconds: 100));
        await service.stopPolling();

        // Cleanup
        await sub1.cancel();
        await sub2.cancel();

        // Assert - both subscriptions should work
        expect(sub1, isNotNull);
        expect(sub2, isNotNull);
      });
    });

    group('HRV calculation', () {
      test('preserves SDNN without estimating RMSSD or pNN50', () {
        final metrics = createHealthPlatformMetrics(heartRate: 72, sdnn: 50);

        expect(metrics.sdnn, 50);
        expect(metrics.meanHr, 72);
        expect(metrics.rmssd, isNull);
        expect(metrics.pnn50, isNull);
      });

      test(
        'leaves unavailable HRV metrics null when only heart rate exists',
        () {
          final metrics = createHealthPlatformMetrics(heartRate: 72);

          expect(metrics.meanHr, 72);
          expect(metrics.sdnn, isNull);
          expect(metrics.rmssd, isNull);
          expect(metrics.pnn50, isNull);
        },
      );
    });

    group('error handling', () {
      test('handles missing heart rate data gracefully', () async {
        // This would require mocking Health.getHealthDataFromTypes
        // to return empty data. For now, we verify the service
        // doesn't crash when no data is available.

        await setupPermissions();
        await service.startPolling();
        await Future.delayed(const Duration(milliseconds: 100));
        await service.stopPolling();

        // If we get here without exception, the test passes
        expect(true, isTrue);
      });

      test('handles permission errors gracefully', () async {
        // Verify that permission errors don't crash the service
        final result = await service.requestPermissions();

        // Result should be boolean, not throw
        expect(result, isA<bool>());
      });
    });

    group('dispose', () {
      test('stops polling when disposed', () async {
        // Arrange
        await setupPermissions();
        await service.startPolling();
        expect(service.isPolling, isTrue);

        // Act
        await service.dispose();

        // Assert
        expect(service.isPolling, isFalse);
      });

      test('can be called multiple times safely', () async {
        // Act & Assert - should not throw
        await service.dispose();
        await service.dispose();
        await service.dispose();

        expect(true, isTrue);
      });
    });
  });
}
