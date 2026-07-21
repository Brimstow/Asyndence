import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/data/models/timer_session_model.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

void main() {
  final now = DateTime(2025, 5, 1, 10, 30);

  TimerSession makeSession({
    SessionOutcome outcome = SessionOutcome.completed,
    String? deviceId,
  }) =>
      TimerSession(
        id: 'test-id',
        startTime: now,
        endTime: now.add(const Duration(minutes: 90)),
        focusDurationSeconds: 5400,
        breakDurationSeconds: 1200,
        completedCycles: 3,
        outcome: outcome,
        deviceId: deviceId,
        synced: false,
        createdAt: now,
        updatedAt: now,
      );

  group('TimerSessionModel', () {
    group('fromDomain', () {
      test('converts all fields correctly', () {
        final session = makeSession(deviceId: 'device-1');
        final model = TimerSessionModel.fromDomain(session);

        expect(model.id, 'test-id');
        expect(model.startTime, now);
        expect(model.endTime, now.add(const Duration(minutes: 90)));
        expect(model.focusDurationSeconds, 5400);
        expect(model.breakDurationSeconds, 1200);
        expect(model.completedCycles, 3);
        expect(model.outcome, 'completed');
        expect(model.deviceId, 'device-1');
        expect(model.synced, false);
        expect(model.createdAt, now);
        expect(model.updatedAt, now);
      });

      test('stores outcome as string name', () {
        for (final o in SessionOutcome.values) {
          final model = TimerSessionModel.fromDomain(makeSession(outcome: o));
          expect(model.outcome, o.name);
        }
      });

      test('preserves null endTime and deviceId', () {
        final session = TimerSession(
          id: 'no-end',
          startTime: now,
          focusDurationSeconds: 5400,
          breakDurationSeconds: 1200,
          completedCycles: 0,
          outcome: SessionOutcome.inProgress,
          createdAt: now,
          updatedAt: now,
        );
        final model = TimerSessionModel.fromDomain(session);

        expect(model.endTime, isNull);
        expect(model.deviceId, isNull);
      });
    });

    group('toDomain', () {
      test('roundtrip preserves all fields', () {
        final original = makeSession(deviceId: 'dev-42');
        final roundtripped = TimerSessionModel.fromDomain(original).toDomain();

        expect(roundtripped.id, original.id);
        expect(roundtripped.startTime, original.startTime);
        expect(roundtripped.endTime, original.endTime);
        expect(
            roundtripped.focusDurationSeconds, original.focusDurationSeconds);
        expect(
            roundtripped.breakDurationSeconds, original.breakDurationSeconds);
        expect(roundtripped.completedCycles, original.completedCycles);
        expect(roundtripped.outcome, original.outcome);
        expect(roundtripped.deviceId, original.deviceId);
        expect(roundtripped.synced, original.synced);
        expect(roundtripped.createdAt, original.createdAt);
        expect(roundtripped.updatedAt, original.updatedAt);
      });

      test('unknown outcome string falls back to abandoned', () {
        final model = TimerSessionModel(
          id: 'bad-outcome',
          startTime: now,
          focusDurationSeconds: 5400,
          breakDurationSeconds: 1200,
          completedCycles: 0,
          outcome: 'totallyInvalid',
          synced: false,
          createdAt: now,
          updatedAt: now,
        );
        final session = model.toDomain();

        expect(session.outcome, SessionOutcome.abandoned);
      });
    });

    test('toString includes id, outcome, and cycles', () {
      final model = TimerSessionModel.fromDomain(makeSession());
      final str = model.toString();

      expect(str, contains('test-id'));
      expect(str, contains('completed'));
      expect(str, contains('3'));
    });
  });
}
