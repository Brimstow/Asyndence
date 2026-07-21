import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/data/insforge/insforge_client.dart';
import 'package:asyndence/core/data/sync/batch_uploader.dart';
import 'package:asyndence/core/data/sync/conflict_resolver.dart';
import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/data/sync/sync_status.dart';
import 'package:asyndence/core/domain/failures/failure.dart';

/// Tables managed by the sync engine.
class SyncTable {
  static const timerSessions = 'timer_sessions';
  static const userSettings = 'user_settings';
  static const biometricSessions = 'biometric_sessions';
  static const hrvReadings = 'hrv_readings';

  static const all = [
    timerSessions,
    userSettings,
    biometricSessions,
    hrvReadings,
  ];
}

/// Callback for applying pulled records to local storage.
typedef PullApplier = Future<void> Function(
  String tableName,
  List<Map<String, dynamic>> records,
);

/// Orchestrates bidirectional sync between local storage and InsForge.
///
/// Push: Outbox -> BatchUploader -> InsForge
/// Pull: InsForge -> ConflictResolver -> Local storage
class SyncEngine {
  SyncEngine({
    required InsForgeClient client,
    required Outbox outbox,
    required SharedPreferences prefs,
    required PullApplier pullApplier,
    ConflictResolver? conflictResolver,
    int batchSize = 50,
  })  : _client = client,
        _outbox = outbox,
        _prefs = prefs,
        _pullApplier = pullApplier,
        _conflictResolver = conflictResolver ?? const ConflictResolver(),
        _batchUploader = BatchUploader(
          client: client,
          outbox: outbox,
          batchSize: batchSize,
        );

  final InsForgeClient _client;
  final Outbox _outbox;
  final SharedPreferences _prefs;
  final PullApplier _pullApplier;
  final ConflictResolver _conflictResolver;
  final BatchUploader _batchUploader;

  final _statusController = StreamController<SyncStatus>.broadcast();

  SyncStatus _currentStatus = const SyncStatus();
  bool _isSyncing = false;

  /// Stream of sync status updates.
  Stream<SyncStatus> get statusStream => _statusController.stream;

  /// Current sync status.
  SyncStatus get currentStatus => _currentStatus;

  /// The conflict resolver instance (exposed for settings sync).
  ConflictResolver get conflictResolver => _conflictResolver;

  /// Run a full sync cycle (push then pull).
  ///
  /// Returns the final status. Skips if already syncing.
  Future<SyncStatus> sync() async {
    if (_isSyncing) return _currentStatus;
    _isSyncing = true;

    _updateStatus(_currentStatus.copyWith(
      state: SyncState.syncing,
      totalPending: _outbox.pendingCount,
      uploaded: 0,
      downloaded: 0,
      failed: 0,
    ));

    try {
      // Phase 1: Push local changes to server
      final pushResult = await _push();

      // Phase 2: Pull remote changes
      final pullCount = await _pull();

      _updateStatus(_currentStatus.copyWith(
        state: SyncState.completed,
        uploaded: pushResult.uploaded,
        failed: pushResult.failed,
        downloaded: pullCount,
        lastSyncTime: DateTime.now(),
      ));
    } catch (e) {
      debugPrint('SyncEngine: error during sync: $e');
      _updateStatus(_currentStatus.copyWith(
        state: SyncState.error,
        errorMessage: e.toString(),
      ));
    } finally {
      _isSyncing = false;
    }

    return _currentStatus;
  }

  /// Push only (upload pending records without pulling).
  Future<BatchResult> push() async => _push();

  /// Pull only (download remote changes without pushing).
  Future<int> pull() async => _pull();

  Future<BatchResult> _push() async {
    final result = await _batchUploader.uploadAll(
      onProgress: (uploaded, total) {
        _updateStatus(_currentStatus.copyWith(
          uploaded: uploaded,
          totalPending: total,
          currentBatch: (uploaded / 50).ceil(),
        ));
      },
    );
    return result;
  }

  Future<int> _pull() async {
    int totalDownloaded = 0;

    for (final table in SyncTable.all) {
      final lastPull = _getLastPullTimestamp(table);
      final records = await _fetchRemoteRecords(table, lastPull);

      if (records.isNotEmpty) {
        await _pullApplier(table, records);
        totalDownloaded += records.length;

        // Update last pull timestamp to the newest serverUpdatedAt
        final newest = _findNewestTimestamp(records);
        if (newest != null) {
          await _setLastPullTimestamp(table, newest);
        }
      }
    }

    return totalDownloaded;
  }

  /// Fetch records from InsForge that are newer than lastPull.
  Future<List<Map<String, dynamic>>> _fetchRemoteRecords(
    String table,
    DateTime? lastPull,
  ) async {
    final queryParams = <String, String>{
      'order': 'server_updated_at.asc',
      'limit': '200',
    };

    if (lastPull != null) {
      queryParams['server_updated_at'] =
          'gt.${lastPull.toUtc().toIso8601String()}';
    }

    final Either<Failure, dynamic> result = await _client.get<dynamic>(
      '/api/database/records/$table',
      queryParams: queryParams,
    );

    return result.fold(
      (failure) {
        debugPrint('SyncEngine: pull failed for $table: $failure');
        return <Map<String, dynamic>>[];
      },
      (data) {
        if (data is List) {
          return data.cast<Map<String, dynamic>>();
        }
        return <Map<String, dynamic>>[];
      },
    );
  }

  DateTime? _findNewestTimestamp(List<Map<String, dynamic>> records) {
    DateTime? newest;
    for (final record in records) {
      final raw = record['server_updated_at'];
      if (raw is String) {
        final ts = DateTime.tryParse(raw);
        if (ts != null && (newest == null || ts.isAfter(newest))) {
          newest = ts;
        }
      }
    }
    return newest;
  }

  // ─── Last Pull Timestamp Persistence ─────────────────────────────

  static const _lastPullPrefix = 'sync_last_pull_';

  DateTime? _getLastPullTimestamp(String table) {
    final raw = _prefs.getString('$_lastPullPrefix$table');
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> _setLastPullTimestamp(String table, DateTime timestamp) async {
    await _prefs.setString(
      '$_lastPullPrefix$table',
      timestamp.toUtc().toIso8601String(),
    );
  }

  // ─── Status Management ───────────────────────────────────────────

  void _updateStatus(SyncStatus status) {
    _currentStatus = status;
    _statusController.add(status);
  }

  /// Dispose resources.
  void dispose() {
    _statusController.close();
  }
}
