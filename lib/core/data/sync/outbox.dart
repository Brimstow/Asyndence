import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:pulse/core/data/sync/sync_record.dart';

/// Persistent queue for records pending upload to the server.
///
/// Uses a Hive box to survive app restarts. Records are processed FIFO
/// and only removed after successful upload confirmation.
class Outbox {
  Outbox({required Box<SyncRecord> box}) : _box = box;

  final Box<SyncRecord> _box;
  static const _uuid = Uuid();

  /// Enqueue a record for sync.
  Future<void> add({
    required String tableName,
    required String recordId,
    required Map<String, dynamic> payload,
  }) async {
    final record = SyncRecord(
      id: _uuid.v4(),
      tableName: tableName,
      recordId: recordId,
      payload: jsonEncode(payload),
      createdAt: DateTime.now(),
    );
    await _box.put(record.id, record);
  }

  /// Get all pending records (not yet uploaded), ordered by creation time.
  List<SyncRecord> getPending() {
    final records = _box.values
        .where((r) => r.isPending)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return records;
  }

  /// Get failed records that are eligible for retry.
  List<SyncRecord> getRetryable() {
    final now = DateTime.now();
    return _box.values
        .where((r) => r.isFailed && r.shouldRetry)
        .where((r) {
          if (r.lastAttempt == null) return true;
          return now.difference(r.lastAttempt!) >= r.backoffDuration;
        })
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Mark a record as successfully uploaded.
  Future<void> markUploaded(String id) async {
    final record = _box.get(id);
    if (record != null) {
      record.status = 'uploaded';
      await record.save();
    }
  }

  /// Mark a record as failed, increment retry count.
  Future<void> markFailed(String id) async {
    final record = _box.get(id);
    if (record != null) {
      record.status = 'failed';
      record.retryCount++;
      record.lastAttempt = DateTime.now();
      await record.save();
    }
  }

  /// Reset a failed record to pending (for retry).
  Future<void> resetToPending(String id) async {
    final record = _box.get(id);
    if (record != null) {
      record.status = 'pending';
      await record.save();
    }
  }

  /// Remove uploaded records from the outbox (cleanup).
  Future<void> purgeUploaded() async {
    final uploaded = _box.values.where((r) => r.isUploaded).toList();
    for (final record in uploaded) {
      await _box.delete(record.id);
    }
  }

  /// Total count of records not yet uploaded.
  int get pendingCount =>
      _box.values.where((r) => !r.isUploaded).length;

  /// Total count of all records in the outbox.
  int get totalCount => _box.length;

  /// Clear all records (for testing or account logout).
  Future<void> clear() async {
    await _box.clear();
  }
}
