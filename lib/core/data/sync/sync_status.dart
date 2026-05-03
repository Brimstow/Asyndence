/// Status of the sync engine.
enum SyncState {
  idle,
  syncing,
  error,
  completed,
}

/// Sync progress report.
class SyncStatus {
  const SyncStatus({
    this.state = SyncState.idle,
    this.totalPending = 0,
    this.uploaded = 0,
    this.downloaded = 0,
    this.failed = 0,
    this.currentBatch = 0,
    this.errorMessage,
    this.lastSyncTime,
  });

  final SyncState state;
  final int totalPending;
  final int uploaded;
  final int downloaded;
  final int failed;
  final int currentBatch;
  final String? errorMessage;
  final DateTime? lastSyncTime;

  SyncStatus copyWith({
    SyncState? state,
    int? totalPending,
    int? uploaded,
    int? downloaded,
    int? failed,
    int? currentBatch,
    String? errorMessage,
    DateTime? lastSyncTime,
  }) =>
      SyncStatus(
        state: state ?? this.state,
        totalPending: totalPending ?? this.totalPending,
        uploaded: uploaded ?? this.uploaded,
        downloaded: downloaded ?? this.downloaded,
        failed: failed ?? this.failed,
        currentBatch: currentBatch ?? this.currentBatch,
        errorMessage: errorMessage ?? this.errorMessage,
        lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      );

  bool get isIdle => state == SyncState.idle;
  bool get isSyncing => state == SyncState.syncing;
  bool get hasError => state == SyncState.error;

  @override
  String toString() =>
      'SyncStatus($state, pending: $totalPending, uploaded: $uploaded, failed: $failed)';
}
