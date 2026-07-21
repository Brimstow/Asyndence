import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:asyndence/core/data/sync/pull_applier.dart';
import 'package:asyndence/features/biometric/data/datasources/local_biometric_datasource.dart';
import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/timer/data/datasources/local_timer_session_datasource.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

class MockLocalTimerSessionDatasource extends Mock
    implements LocalTimerSessionDatasource {}

class MockLocalBiometricDatasource extends Mock
    implements LocalBiometricDatasource {}

void main() {
  late MockLocalTimerSessionDatasource mockTimerDatasource;
  late MockLocalBiometricDatasource mockBiometricDatasource;

  setUpAll(() {
    registerFallbackValue(TimerSession(
      id: 'fallback',
      startTime: DateTime(2026),
      focusDurationSeconds: 0,
      breakDurationSeconds: 0,
      completedCycles: 0,
      outcome: SessionOutcome.abandoned,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ));
    registerFallbackValue(BiometricSession(
      id: 'fallback',
      timerSessionId: 'fallback',
      startTime: DateTime(2026),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ));
    registerFallbackValue(HrvReading(
      id: 'fallback',
      metrics: HrvMetrics(calculatedAt: DateTime(2026)),
      timestamp: DateTime(2026),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ));
  });

  setUp(() {
    mockTimerDatasource = MockLocalTimerSessionDatasource();
    mockBiometricDatasource = MockLocalBiometricDatasource();
  });

  // Create the pull applier under test
  late Function(String, List<Map<String, dynamic>>) applier;

  setUp(() {
    applier = createPullApplier(
      timerDatasource: mockTimerDatasource,
      biometricDatasource: mockBiometricDatasource,
    );
  });

  group('createPullApplier', () {
    test('applies timer_sessions records to timer datasource', () async {
      when(() => mockTimerDatasource.saveSession(any()))
          .thenAnswer((_) async {});

      final records = [
        {
          'id': 'ts_1',
          'startTime': '2026-05-01T10:00:00.000',
          'focusDurationSeconds': 1500,
          'breakDurationSeconds': 300,
          'completedCycles': 3,
          'outcome': 'completed',
          'synced': true,
          'createdAt': '2026-05-01T10:00:00.000',
          'updatedAt': '2026-05-01T10:25:00.000',
        },
      ];

      await applier('timer_sessions', records);

      verify(() => mockTimerDatasource.saveSession(any())).called(1);
    });

    test('applies biometric_sessions records to biometric datasource',
        () async {
      when(() => mockBiometricDatasource.saveSession(any()))
          .thenAnswer((_) async {});

      final records = [
        {
          'id': 'bs_1',
          'timerSessionId': 'ts_1',
          'startTime': '2026-05-01T10:00:00.000',
          'readingCount': 5,
          'synced': true,
          'createdAt': '2026-05-01T10:00:00.000',
          'updatedAt': '2026-05-01T10:25:00.000',
        },
      ];

      await applier('biometric_sessions', records);

      verify(() => mockBiometricDatasource.saveSession(any())).called(1);
    });

    test('applies hrv_readings records to biometric datasource', () async {
      when(() => mockBiometricDatasource.saveReading(any()))
          .thenAnswer((_) async {});

      final records = [
        {
          'id': 'hr_1',
          'timestamp': '2026-05-01T10:00:00.000',
          'metrics': {
            'rmssd': 42.5,
            'sdnn': 50.0,
            'calculatedAt': '2026-05-01T10:00:00.000',
          },
          'synced': true,
          'createdAt': '2026-05-01T10:00:00.000',
          'updatedAt': '2026-05-01T10:00:00.000',
        },
      ];

      await applier('hrv_readings', records);

      verify(() => mockBiometricDatasource.saveReading(any())).called(1);
    });

    test('skips unknown table names without error', () async {
      // Should not throw
      await applier('unknown_table', [
        {'id': 'x'}
      ]);

      verifyNever(() => mockTimerDatasource.saveSession(any()));
      verifyNever(() => mockBiometricDatasource.saveSession(any()));
      verifyNever(() => mockBiometricDatasource.saveReading(any()));
    });

    test('continues processing after individual record failure', () async {
      var callCount = 0;
      when(() => mockTimerDatasource.saveSession(any())).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) throw Exception('First record fails');
      });

      final records = [
        {
          'id': 'ts_1',
          'startTime': '2026-05-01T10:00:00.000',
          'focusDurationSeconds': 1500,
          'breakDurationSeconds': 300,
          'completedCycles': 3,
          'outcome': 'completed',
          'synced': true,
          'createdAt': '2026-05-01T10:00:00.000',
          'updatedAt': '2026-05-01T10:25:00.000',
        },
        {
          'id': 'ts_2',
          'startTime': '2026-05-01T11:00:00.000',
          'focusDurationSeconds': 1500,
          'breakDurationSeconds': 300,
          'completedCycles': 2,
          'outcome': 'abandoned',
          'synced': true,
          'createdAt': '2026-05-01T11:00:00.000',
          'updatedAt': '2026-05-01T11:25:00.000',
        },
      ];

      // Should not throw despite first record failure
      await applier('timer_sessions', records);

      // Both records attempted
      verify(() => mockTimerDatasource.saveSession(any())).called(2);
    });
  });
}
