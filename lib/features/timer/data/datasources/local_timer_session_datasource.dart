import 'package:hive_ce/hive.dart';

import 'package:asyndence/features/timer/data/models/timer_session_model.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';

/// Local datasource for timer sessions using Hive storage.
///
/// Unlike biometric data, timer sessions are not encrypted — they contain
/// no sensitive health data. Hive.init() is called in main.dart.
class LocalTimerSessionDatasource {
  static const String _boxName = 'timer_sessions';

  Box<TimerSessionModel>? _box;

  /// Open the Hive box. Must be called before any other operations.
  /// Hive.init() and adapter registration happen in main.dart.
  Future<void> initialize() async {
    _box = await Hive.openBox<TimerSessionModel>(_boxName);
  }

  /// Close the box and release resources.
  Future<void> close() async {
    await _box?.close();
    _box = null;
  }

  /// Save (create or update) a timer session.
  Future<void> saveSession(TimerSession session) async {
    _ensureInitialized();
    final model = TimerSessionModel.fromDomain(session);
    await _box!.put(session.id, model);
  }

  /// Get a single session by id, or null if not found.
  Future<TimerSession?> getSession(String id) async {
    _ensureInitialized();
    final model = _box!.get(id);
    return model?.toDomain();
  }

  /// Get all sessions, sorted by startTime descending (newest first).
  Future<List<TimerSession>> getAllSessions() async {
    _ensureInitialized();
    final sessions = _box!.values.map((m) => m.toDomain()).toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return sessions;
  }

  /// Get sessions whose startTime falls within [start, end].
  Future<List<TimerSession>> getSessionsInRange({
    required DateTime start,
    required DateTime end,
  }) async {
    _ensureInitialized();
    final sessions = _box!.values
        .where(
          (model) =>
              !model.startTime.isBefore(start) && !model.startTime.isAfter(end),
        )
        .map((m) => m.toDomain())
        .toList()
      ..sort((a, b) => b.startTime.compareTo(a.startTime));
    return sessions;
  }

  /// Delete a single session by id.
  Future<void> deleteSession(String id) async {
    _ensureInitialized();
    await _box!.delete(id);
  }

  /// Delete all sessions.
  Future<void> clearAll() async {
    _ensureInitialized();
    await _box!.clear();
  }

  void _ensureInitialized() {
    if (_box == null) {
      throw StateError(
        'LocalTimerSessionDatasource not initialized. Call initialize() first.',
      );
    }
  }
}
