import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/data/sync/sync_providers.dart';
import 'package:asyndence/core/data/sync/sync_status.dart';
import 'package:asyndence/core/providers/auth_exports.dart';

/// Compact sync status indicator for the biometric dashboard.
///
/// Shows pending item count, last sync time, and current sync state.
/// Hidden when the user is not authenticated.
class BiometricSyncStatus extends ConsumerWidget {
  const BiometricSyncStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuth = ref.watch(isAuthenticatedProvider);
    if (!isAuth) return const SizedBox.shrink();

    final status = ref.watch(currentSyncStatusProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _SyncIcon(state: status.state),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stateLabel(status.state),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _statusDetail(status),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            if (status.totalPending > 0)
              Chip(
                visualDensity: VisualDensity.compact,
                label: Text(
                  '${status.totalPending} pending',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _stateLabel(SyncState state) => switch (state) {
        SyncState.idle => 'Sync Idle',
        SyncState.syncing => 'Syncing...',
        SyncState.completed => 'Sync Complete',
        SyncState.error => 'Sync Error',
      };

  static String _statusDetail(SyncStatus status) {
    if (status.hasError && status.errorMessage != null) {
      return status.errorMessage!;
    }
    if (status.lastSyncTime != null) {
      return 'Last synced: ${_formatTimeAgo(status.lastSyncTime!)}';
    }
    return 'Not synced yet';
  }

  static String _formatTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _SyncIcon extends StatelessWidget {
  const _SyncIcon({required this.state});
  final SyncState state;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (state) {
      SyncState.idle => (Icons.cloud_outlined, Colors.grey),
      SyncState.syncing => (Icons.cloud_sync_outlined, Colors.blue),
      SyncState.completed => (Icons.cloud_done_outlined, Colors.green),
      SyncState.error => (Icons.cloud_off_outlined, Colors.red),
    };

    return Icon(icon, color: color, size: 24);
  }
}
