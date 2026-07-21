import 'dart:convert';

import 'package:asyndence/features/timer/domain/entities/timer_session.dart';

/// Export a list of timer sessions to CSV format.
///
/// Returns a string with a header row and one data row per session.
/// DateTimes are formatted as ISO 8601. Null endTime produces an empty field.
String exportToCsv(List<TimerSession> sessions) {
  final buffer = StringBuffer();
  buffer.writeln(
    'id,startTime,endTime,focusDurationSeconds,breakDurationSeconds,'
    'completedCycles,outcome,deviceId',
  );

  for (final s in sessions) {
    buffer.writeln(
      '${_csvEscape(s.id)},'
      '${s.startTime.toUtc().toIso8601String()},'
      '${s.endTime?.toUtc().toIso8601String() ?? ''},'
      '${s.focusDurationSeconds},'
      '${s.breakDurationSeconds},'
      '${s.completedCycles},'
      '${s.outcome.name},'
      '${_csvEscape(s.deviceId ?? '')}',
    );
  }

  return buffer.toString();
}

/// Export a list of timer sessions to formatted JSON.
///
/// Uses each session's Freezed-generated toJson() for field mapping.
String exportToJson(List<TimerSession> sessions) {
  final list = sessions.map((s) => s.toJson()).toList();
  const encoder = JsonEncoder.withIndent('  ');
  return encoder.convert(list);
}

/// Escape a CSV field value if it contains commas, quotes, or newlines.
String _csvEscape(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
