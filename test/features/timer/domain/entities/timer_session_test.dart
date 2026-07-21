import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';

void main() {
  final now = DateTime.utc(2026, 5, 2, 12, 0, 0);

  TimerSession makeSession({
    SessionOutcome outcome = SessionOutcome.completed,
    DateTime? endTime,
    bool synced = false,
  }) =>
      TimerSession(
        id: 'test-id-001',
        startTime: now,
        endTime: endTime ?? now.add(const Duration(minutes: 90)),
        focusDurationSeconds: 90 * 60,
        breakDurationSeconds: 20 * 60,
        completedCycles: 1,
        outcome: outcome,
        deviceId: 'desktop-win-01',
        synced: synced,
        createdAt: now,
        updatedAt: now,
      );

  group('TimerSession', () {
    test('stores all fields correctly', () {
      final session = makeSession();
      expect(session.id, 'test-id-001');
      expect(session.startTime, now);
      expect(session.focusDurationSeconds, 90 * 60);
      expect(session.breakDurationSeconds, 20 * 60);
      expect(session.completedCycles, 1);
      expect(session.outcome, SessionOutcome.completed);
      expect(session.deviceId, 'desktop-win-01');
    });

    test('isActive returns true for in-progress sessions', () {
      final active = makeSession(outcome: SessionOutcome.inProgress);
      expect(active.isActive, isTrue);
    });

    test('isActive returns false for completed sessions', () {
      final completed = makeSession(outcome: SessionOutcome.completed);
      expect(completed.isActive, isFalse);
    });

    test('isActive returns false for abandoned sessions', () {
      final abandoned = makeSession(outcome: SessionOutcome.abandoned);
      expect(abandoned.isActive, isFalse);
    });

    test('duration calculates from start to end', () {
      final session = makeSession(
        endTime: now.add(const Duration(minutes: 110)),
      );
      expect(session.duration, const Duration(minutes: 110));
    });

    test('needsSync returns true when not synced', () {
      final session = makeSession(synced: false);
      expect(session.needsSync, isTrue);
    });

    test('needsSync returns false when synced', () {
      final session = makeSession(synced: true);
      expect(session.needsSync, isFalse);
    });

    test('equality works for identical sessions', () {
      final a = makeSession();
      final b = makeSession();
      expect(a, b);
    });

    test('inequality works for different IDs', () {
      final a = makeSession();
      final b = a.copyWith(id: 'different-id');
      expect(a, isNot(b));
    });

    test('copyWith preserves unchanged fields', () {
      final session = makeSession();
      final copied = session.copyWith(completedCycles: 3);
      expect(copied.completedCycles, 3);
      expect(copied.id, session.id);
      expect(copied.startTime, session.startTime);
      expect(copied.outcome, session.outcome);
    });
  });

  group('JSON serialization', () {
    test('toJson produces expected keys', () {
      final session = makeSession();
      final json = session.toJson();
      expect(json['id'], 'test-id-001');
      expect(json['focusDurationSeconds'], 90 * 60);
      expect(json['breakDurationSeconds'], 20 * 60);
      expect(json['completedCycles'], 1);
      expect(json['outcome'], 'completed');
      expect(json['synced'], false);
    });

    test('fromJson roundtrip preserves values', () {
      final original = makeSession();
      final jsonStr = jsonEncode(original.toJson());
      final decoded = TimerSession.fromJson(
        jsonDecode(jsonStr) as Map<String, dynamic>,
      );
      expect(decoded, original);
    });

    test('synced flag roundtrips correctly', () {
      final original = makeSession(synced: true);
      final jsonStr = jsonEncode(original.toJson());
      final decoded = TimerSession.fromJson(
        jsonDecode(jsonStr) as Map<String, dynamic>,
      );
      expect(decoded.synced, isTrue);
    });
  });
}
