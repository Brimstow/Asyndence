import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/data/insforge/insforge_client.dart';
import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/data/sync/sync_record.dart';
import 'package:asyndence/core/domain/failures/failure.dart';

/// Result of a batch upload cycle.
class BatchResult {
  const BatchResult({
    required this.uploaded,
    required this.failed,
    required this.total,
  });

  final int uploaded;
  final int failed;
  final int total;

  bool get allSucceeded => failed == 0 && uploaded == total;
  bool get hasFailures => failed > 0;
}

/// Uploads pending outbox records to InsForge in batches.
///
/// - Batch size: 50 records
/// - Sequential: waits for each batch to complete before starting next
/// - Failed records: increment retryCount, exponential backoff (1s, 2s, 4s)
/// - Max 3 retries per sync cycle, then marked as failed
class BatchUploader {
  BatchUploader({
    required InsForgeClient client,
    required Outbox outbox,
    this.batchSize = 50,
  })  : _client = client,
        _outbox = outbox;

  final InsForgeClient _client;
  final Outbox _outbox;
  final int batchSize;

  /// Upload all pending records in batches.
  ///
  /// Returns the cumulative result. Calls [onProgress] after each batch.
  Future<BatchResult> uploadAll({
    void Function(int uploaded, int total)? onProgress,
  }) async {
    // Gather pending + retryable
    final pending = _outbox.getPending();
    final retryable = _outbox.getRetryable();
    final allRecords = [...pending, ...retryable];

    if (allRecords.isEmpty) {
      return const BatchResult(uploaded: 0, failed: 0, total: 0);
    }

    int totalUploaded = 0;
    int totalFailed = 0;
    final total = allRecords.length;

    // Process in batches
    for (int i = 0; i < allRecords.length; i += batchSize) {
      final end = (i + batchSize).clamp(0, allRecords.length);
      final batch = allRecords.sublist(i, end);

      final (uploaded, failed) = await _uploadBatch(batch);
      totalUploaded += uploaded;
      totalFailed += failed;

      onProgress?.call(totalUploaded, total);

      // If entire batch failed (network down), stop early
      if (uploaded == 0 && failed == batch.length) {
        break;
      }
    }

    // Purge uploaded records
    await _outbox.purgeUploaded();

    return BatchResult(
      uploaded: totalUploaded,
      failed: totalFailed,
      total: total,
    );
  }

  /// Upload a single batch of records sequentially.
  Future<(int uploaded, int failed)> _uploadBatch(
    List<SyncRecord> batch,
  ) async {
    int uploaded = 0;
    int failed = 0;

    for (final record in batch) {
      final payload = jsonDecode(record.payload) as Map<String, dynamic>;
      final Either<Failure, dynamic> result =
          await _client.upsert(record.tableName, payload);

      result.fold(
        (failure) {
          failed++;
          _outbox.markFailed(record.id);
          debugPrint(
            'Sync: failed to upload ${record.tableName}/${record.recordId}: $failure',
          );
        },
        (_) {
          uploaded++;
          _outbox.markUploaded(record.id);
        },
      );
    }

    return (uploaded, failed);
  }
}
