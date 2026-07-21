import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/biometric/data/models/biometric_session_model.dart';
import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';

void main() {
  group('BiometricSessionModel', () {
    final start = DateTime(2026, 5, 1, 9, 0);
    final end = DateTime(2026, 5, 1, 9, 25);
    final created = DateTime(2026, 5, 1, 8, 59);
    final updated = DateTime(2026, 5, 1, 9, 26);
    final calc = DateTime(2026, 5, 1, 9, 24);

    HrvMetrics metrics(
            {double? rmssd, double? sdnn, double? pnn50, double? hr}) =>
        HrvMetrics(
          rmssd: rmssd,
          sdnn: sdnn,
          pnn50: pnn50,
          meanHr: hr,
          calculatedAt: calc,
        );

    BiometricSession buildSession({
      HrvMetrics? avg,
      HrvMetrics? baseline,
      HrvMetrics? finalM,
      IntensityLevel? intensity,
      String? deviceId,
      bool synced = false,
      DateTime? serverUpdatedAt,
      DateTime? syncedAt,
    }) =>
        BiometricSession(
          id: 'session-1',
          timerSessionId: 'timer-1',
          startTime: start,
          endTime: end,
          readingCount: 12,
          averageMetrics: avg,
          baselineMetrics: baseline,
          finalMetrics: finalM,
          intensityLevel: intensity,
          deviceId: deviceId,
          synced: synced,
          createdAt: created,
          updatedAt: updated,
          serverUpdatedAt: serverUpdatedAt,
          syncedAt: syncedAt,
        );

    test('fromDomain copies scalar fields and metric components', () {
      final session = buildSession(
        avg: metrics(rmssd: 42.0, sdnn: 55.0, pnn50: 12.5, hr: 64.0),
        baseline: metrics(rmssd: 40.0, sdnn: 50.0),
        finalM: metrics(rmssd: 45.0, sdnn: 58.0),
        intensity: IntensityLevel.rising,
        deviceId: 'device-A',
        synced: true,
        serverUpdatedAt: updated,
        syncedAt: updated,
      );

      final model = BiometricSessionModel.fromDomain(session);

      expect(model.id, 'session-1');
      expect(model.timerSessionId, 'timer-1');
      expect(model.startTime, start);
      expect(model.endTime, end);
      expect(model.readingCount, 12);
      expect(model.deviceId, 'device-A');
      expect(model.synced, true);
      expect(model.createdAt, created);
      expect(model.updatedAt, updated);
      expect(model.serverUpdatedAt, updated);
      expect(model.syncedAt, updated);

      expect(model.avgRmssd, 42.0);
      expect(model.avgSdnn, 55.0);
      expect(model.avgPnn50, 12.5);
      expect(model.avgMeanHr, 64.0);
      expect(model.avgCalculatedAt, calc);

      expect(model.baselineRmssd, 40.0);
      expect(model.baselineSdnn, 50.0);
      expect(model.baselineCalculatedAt, calc);

      expect(model.finalRmssd, 45.0);
      expect(model.finalSdnn, 58.0);
      expect(model.finalCalculatedAt, calc);

      expect(model.intensityLevel, 'rising');
    });

    test('fromDomain leaves metric fields null when metrics absent', () {
      final session = buildSession();
      final model = BiometricSessionModel.fromDomain(session);

      expect(model.avgRmssd, isNull);
      expect(model.avgSdnn, isNull);
      expect(model.avgPnn50, isNull);
      expect(model.avgMeanHr, isNull);
      expect(model.avgCalculatedAt, isNull);
      expect(model.baselineRmssd, isNull);
      expect(model.baselineSdnn, isNull);
      expect(model.baselineCalculatedAt, isNull);
      expect(model.finalRmssd, isNull);
      expect(model.finalSdnn, isNull);
      expect(model.finalCalculatedAt, isNull);
      expect(model.intensityLevel, isNull);
    });

    test('round-trip preserves session and metrics', () {
      final session = buildSession(
        avg: metrics(rmssd: 42.0, sdnn: 55.0, pnn50: 12.5, hr: 64.0),
        baseline: metrics(rmssd: 40.0, sdnn: 50.0),
        finalM: metrics(rmssd: 45.0, sdnn: 58.0),
        intensity: IntensityLevel.stable,
        deviceId: 'device-X',
        synced: true,
      );

      final restored = BiometricSessionModel.fromDomain(session).toDomain();

      expect(restored.id, session.id);
      expect(restored.timerSessionId, session.timerSessionId);
      expect(restored.startTime, session.startTime);
      expect(restored.endTime, session.endTime);
      expect(restored.readingCount, session.readingCount);
      expect(restored.deviceId, session.deviceId);
      expect(restored.synced, session.synced);
      expect(restored.intensityLevel, IntensityLevel.stable);

      expect(restored.averageMetrics?.rmssd, 42.0);
      expect(restored.averageMetrics?.sdnn, 55.0);
      expect(restored.averageMetrics?.pnn50, 12.5);
      expect(restored.averageMetrics?.meanHr, 64.0);
      expect(restored.averageMetrics?.calculatedAt, calc);

      expect(restored.baselineMetrics?.rmssd, 40.0);
      expect(restored.baselineMetrics?.sdnn, 50.0);
      expect(restored.baselineMetrics?.calculatedAt, calc);

      expect(restored.finalMetrics?.rmssd, 45.0);
      expect(restored.finalMetrics?.sdnn, 58.0);
      expect(restored.finalMetrics?.calculatedAt, calc);
    });

    test('toDomain returns null metrics when calculatedAt fields are null', () {
      final model = BiometricSessionModel(
        id: 'session-2',
        timerSessionId: 'timer-2',
        startTime: start,
        endTime: null,
        readingCount: 0,
        synced: false,
        createdAt: created,
        updatedAt: updated,
      );

      final domain = model.toDomain();

      expect(domain.averageMetrics, isNull);
      expect(domain.baselineMetrics, isNull);
      expect(domain.finalMetrics, isNull);
      expect(domain.intensityLevel, isNull);
      expect(domain.endTime, isNull);
      expect(domain.readingCount, 0);
    });

    test('toDomain falls back to stable for unknown intensity strings', () {
      final model = BiometricSessionModel(
        id: 's-3',
        timerSessionId: 't-3',
        startTime: start,
        readingCount: 1,
        synced: false,
        createdAt: created,
        updatedAt: updated,
        intensityLevel: 'not-a-real-level',
      );

      expect(model.toDomain().intensityLevel, IntensityLevel.stable);
    });

    test('toDomain maps every IntensityLevel name back to its enum', () {
      for (final level in IntensityLevel.values) {
        final model = BiometricSessionModel(
          id: 'i-${level.name}',
          timerSessionId: 't',
          startTime: start,
          readingCount: 0,
          synced: false,
          createdAt: created,
          updatedAt: updated,
          intensityLevel: level.name,
        );
        expect(model.toDomain().intensityLevel, level);
      }
    });

    test('toString includes id, timer id, and reading count', () {
      final session = buildSession();
      final model = BiometricSessionModel.fromDomain(session);

      final s = model.toString();
      expect(s, contains('session-1'));
      expect(s, contains('timer-1'));
      expect(s, contains('12'));
    });
  });
}
