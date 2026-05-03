import 'package:hive_ce/hive.dart';

part 'sync_record.g.dart';

/// Status of an individual sync record in the outbox.
enum SyncRecordStatus {
  pending,
  uploaded,
  failed,
}

/// A queued record waiting to be synced to the server.
///
/// Stored in a Hive box (the "outbox"). Each record represents a single
/// domain entity that needs to be uploaded to InsForge.
@HiveType(typeId: 3)
class SyncRecord extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String tableName;

  @HiveField(2)
  final String recordId;

  @HiveField(3)
  final String payload;

  @HiveField(4)
  String status;

  @HiveField(5)
  int retryCount;

  @HiveField(6)
  DateTime? lastAttempt;

  @HiveField(7)
  final DateTime createdAt;

  SyncRecord({
    required this.id,
    required this.tableName,
    required this.recordId,
    required this.payload,
    this.status = 'pending',
    this.retryCount = 0,
    this.lastAttempt,
    required this.createdAt,
  });

  SyncRecordStatus get statusEnum => switch (status) {
        'uploaded' => SyncRecordStatus.uploaded,
        'failed' => SyncRecordStatus.failed,
        _ => SyncRecordStatus.pending,
      };

  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';
  bool get isUploaded => status == 'uploaded';

  /// Whether this record should be retried (max 3 retries).
  bool get shouldRetry => retryCount < 3;

  /// Backoff duration: 1s, 2s, 4s based on retry count.
  Duration get backoffDuration =>
      Duration(seconds: 1 << retryCount.clamp(0, 2));

  @override
  String toString() =>
      'SyncRecord($tableName/$recordId, status: $status, retries: $retryCount)';
}
