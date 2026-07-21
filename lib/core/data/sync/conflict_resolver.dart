import 'package:asyndence/features/settings/domain/entities/user_settings.dart';

/// Conflict resolution strategies for bidirectional sync.
///
/// - Settings: Last-Write-Wins (LWW) using serverUpdatedAt
/// - Sessions/Readings: Append-only (no conflict possible with UUID PKs)
class ConflictResolver {
  const ConflictResolver();

  /// Resolve settings conflict using Last-Write-Wins.
  ///
  /// Compares serverUpdatedAt timestamps. If remote is newer, remote wins.
  /// If local is newer (or remote has no timestamp), local wins.
  UserSettings resolveSettings({
    required UserSettings local,
    required UserSettings remote,
  }) {
    final localTime = local.serverUpdatedAt;
    final remoteTime = remote.serverUpdatedAt;

    // If remote has no server timestamp, local wins
    if (remoteTime == null) return local;
    // If local has no server timestamp, remote wins
    if (localTime == null) return remote;
    // LWW: newer serverUpdatedAt wins
    if (remoteTime.isAfter(localTime)) return remote;
    return local;
  }

  /// For append-only tables (timer_sessions, biometric_sessions, hrv_readings),
  /// there are no conflicts — records are uniquely identified by UUID.
  ///
  /// On upsert: if record exists on server, it's updated with latest data.
  /// The server trigger sets serverUpdatedAt = now(), so the client always
  /// receives the canonical timestamp on next pull.
  ///
  /// Returns true if the remote record is newer and should update local.
  bool shouldUpdateLocal({
    required DateTime? localServerUpdatedAt,
    required DateTime? remoteServerUpdatedAt,
  }) {
    if (remoteServerUpdatedAt == null) return false;
    if (localServerUpdatedAt == null) return true;
    return remoteServerUpdatedAt.isAfter(localServerUpdatedAt);
  }
}
