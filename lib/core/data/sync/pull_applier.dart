import 'package:flutter/foundation.dart';

import 'package:asyndence/core/data/sync/sync_engine.dart';
import 'package:asyndence/features/biometric/data/datasources/local_biometric_datasource.dart';
import 'package:asyndence/features/biometric/domain/entities/biometric_session.dart';
import 'package:asyndence/features/biometric/domain/entities/hrv_reading.dart';
import 'package:asyndence/features/timer/data/datasources/local_timer_session_datasource.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';

/// Creates a [PullApplier] callback that routes pulled records from the
/// server to the appropriate local datasource.
///
/// Dispatches by table name:
/// - `timer_sessions` -> [LocalTimerSessionDatasource]
/// - `biometric_sessions` -> [LocalBiometricDatasource]
/// - `hrv_readings` -> [LocalBiometricDatasource]
/// - `user_settings` -> logged only (full settings sync deferred to D7/D8)
PullApplier createPullApplier({
  required LocalTimerSessionDatasource timerDatasource,
  required LocalBiometricDatasource biometricDatasource,
}) =>
    (String tableName, List<Map<String, dynamic>> records) async {
      switch (tableName) {
        case SyncTable.timerSessions:
          await _applyTimerSessions(timerDatasource, records);
        case SyncTable.biometricSessions:
          await _applyBiometricSessions(biometricDatasource, records);
        case SyncTable.hrvReadings:
          await _applyHrvReadings(biometricDatasource, records);
        case SyncTable.userSettings:
          // Settings sync deferred to D7/D8 when full settings repository
          // is wired with conflict resolution.
          debugPrint('PullApplier: user_settings pull received '
              '(${records.length} records) — not yet applied');
        default:
          debugPrint('PullApplier: unknown table "$tableName" — skipping');
      }
    };

Future<void> _applyTimerSessions(
  LocalTimerSessionDatasource datasource,
  List<Map<String, dynamic>> records,
) async {
  for (final json in records) {
    try {
      final session = TimerSession.fromJson(json);
      await datasource.saveSession(session);
    } catch (e) {
      debugPrint('PullApplier: failed to apply timer_session: $e');
    }
  }
}

Future<void> _applyBiometricSessions(
  LocalBiometricDatasource datasource,
  List<Map<String, dynamic>> records,
) async {
  for (final json in records) {
    try {
      final session = BiometricSession.fromJson(json);
      await datasource.saveSession(session);
    } catch (e) {
      debugPrint('PullApplier: failed to apply biometric_session: $e');
    }
  }
}

Future<void> _applyHrvReadings(
  LocalBiometricDatasource datasource,
  List<Map<String, dynamic>> records,
) async {
  for (final json in records) {
    try {
      final reading = HrvReading.fromJson(json);
      await datasource.saveReading(reading);
    } catch (e) {
      debugPrint('PullApplier: failed to apply hrv_reading: $e');
    }
  }
}
