import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';
import 'package:asyndence/features/biometric/domain/value_objects/hrv_metrics.dart';
import 'package:asyndence/features/biometric/presentation/widgets/biometric_session_card.dart';

void main() {
  BiometricSession makeSession({
    String id = 'bs_1',
    int readingCount = 10,
    IntensityLevel? intensityLevel,
    HrvMetrics? baselineMetrics,
    HrvMetrics? finalMetrics,
  }) =>
      BiometricSession(
        id: id,
        timerSessionId: 'ts_1',
        startTime: DateTime(2026, 5, 1, 10, 0),
        endTime: DateTime(2026, 5, 1, 10, 25),
        readingCount: readingCount,
        intensityLevel: intensityLevel,
        baselineMetrics: baselineMetrics,
        finalMetrics: finalMetrics,
        createdAt: DateTime(2026, 5, 1, 10, 0),
        updatedAt: DateTime(2026, 5, 1, 10, 25),
      );

  group('BiometricSessionCard', () {
    testWidgets('displays formatted date', (tester) async {
      final session = makeSession();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BiometricSessionCard(session: session)),
        ),
      );

      expect(find.text('May 1, 10:00'), findsOneWidget);
    });

    testWidgets('displays duration', (tester) async {
      final session = makeSession();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BiometricSessionCard(session: session)),
        ),
      );

      expect(find.text('25m'), findsOneWidget);
    });

    testWidgets('displays reading count', (tester) async {
      final session = makeSession(readingCount: 42);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BiometricSessionCard(session: session)),
        ),
      );

      expect(find.text('42 readings'), findsOneWidget);
    });

    testWidgets('displays HRV change percentage when available',
        (tester) async {
      final session = makeSession(
        baselineMetrics: HrvMetrics(
          rmssd: 40.0,
          calculatedAt: DateTime(2026, 5, 1, 10, 0),
        ),
        finalMetrics: HrvMetrics(
          rmssd: 48.0,
          calculatedAt: DateTime(2026, 5, 1, 10, 25),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BiometricSessionCard(session: session)),
        ),
      );

      // 48-40/40 * 100 = 20%
      expect(find.text('+20.0%'), findsOneWidget);
    });

    testWidgets('displays intensity badge when available', (tester) async {
      final session = makeSession(intensityLevel: IntensityLevel.rising);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BiometricSessionCard(session: session)),
        ),
      );

      expect(find.text('Rising'), findsOneWidget);
    });
  });
}
