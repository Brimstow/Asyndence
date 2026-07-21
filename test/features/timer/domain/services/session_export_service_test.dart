import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/domain/services/session_export_service.dart';

void main() {
  final now = DateTime.utc(2025, 5, 1, 10, 30);

  TimerSession makeSession({
    String id = 's1',
    SessionOutcome outcome = SessionOutcome.completed,
    int cycles = 3,
    DateTime? endTime,
    String? deviceId,
  }) =>
      TimerSession(
        id: id,
        startTime: now,
        endTime: endTime ?? now.add(const Duration(minutes: 90)),
        focusDurationSeconds: 5400,
        breakDurationSeconds: 1200,
        completedCycles: cycles,
        outcome: outcome,
        deviceId: deviceId,
        createdAt: now,
        updatedAt: now,
      );

  group('exportToCsv', () {
    test('produces header row with correct columns', () {
      final csv = exportToCsv([]);
      final header = csv.split('\n').first;
      expect(
        header,
        'id,startTime,endTime,focusDurationSeconds,breakDurationSeconds,'
        'completedCycles,outcome,deviceId',
      );
    });

    test('produces one data row per session', () {
      final sessions = [makeSession(id: 'a'), makeSession(id: 'b')];
      final csv = exportToCsv(sessions);
      // header + 2 data rows + trailing newline
      final lines = csv.split('\n');
      // last line is empty because of trailing newline
      final nonEmpty = lines.where((l) => l.isNotEmpty).toList();
      expect(nonEmpty.length, 3);
    });

    test('formats dates as ISO 8601', () {
      final csv = exportToCsv([makeSession()]);
      expect(csv, contains('2025-05-01T10:30:00.000Z'));
    });

    test('empty endTime produces empty field', () {
      final s = TimerSession(
        id: 'no-end',
        startTime: now,
        focusDurationSeconds: 5400,
        breakDurationSeconds: 1200,
        completedCycles: 0,
        outcome: SessionOutcome.inProgress,
        createdAt: now,
        updatedAt: now,
      );
      final csv = exportToCsv([s]);
      // The endTime field should be empty between two commas
      final dataLine = csv.split('\n')[1];
      final fields = dataLine.split(',');
      // endTime is index 2
      expect(fields[2], isEmpty);
    });

    test('escapes fields containing commas', () {
      final s = makeSession(deviceId: 'dev,ice');
      final csv = exportToCsv([s]);
      expect(csv, contains('"dev,ice"'));
    });

    test('escapes fields containing quotes', () {
      final s = makeSession(deviceId: 'dev"ice');
      final csv = exportToCsv([s]);
      expect(csv, contains('"dev""ice"'));
    });
  });

  group('exportToJson', () {
    test('produces valid JSON array', () {
      final sessions = [makeSession(), makeSession(id: 's2')];
      final jsonStr = exportToJson(sessions);
      final parsed = jsonDecode(jsonStr);
      expect(parsed, isList);
      expect((parsed as List).length, 2);
    });

    test('empty list produces empty JSON array', () {
      final jsonStr = exportToJson([]);
      final parsed = jsonDecode(jsonStr);
      expect(parsed, isEmpty);
    });

    test('JSON is pretty-printed with 2-space indent', () {
      final jsonStr = exportToJson([makeSession()]);
      // Pretty-printed JSON will have lines starting with spaces
      expect(jsonStr, contains('  "id"'));
    });

    test('each entry contains expected keys', () {
      final jsonStr = exportToJson([makeSession()]);
      final parsed = jsonDecode(jsonStr) as List;
      final entry = parsed.first as Map<String, dynamic>;

      expect(entry, containsPair('id', 's1'));
      expect(entry, contains('startTime'));
      expect(entry, contains('outcome'));
      expect(entry, contains('completedCycles'));
    });
  });
}
