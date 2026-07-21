import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/data/sync/sync_providers.dart';
import 'package:asyndence/core/data/sync/sync_status.dart';
import 'package:asyndence/core/providers/auth_exports.dart';
import 'package:asyndence/features/biometric/presentation/widgets/biometric_sync_status.dart';

void main() {
  Widget buildWidget({
    required bool isAuthenticated,
    SyncStatus status = const SyncStatus(),
  }) =>
      ProviderScope(
        overrides: [
          isAuthenticatedProvider.overrideWithValue(isAuthenticated),
          currentSyncStatusProvider.overrideWithValue(status),
        ],
        child: const MaterialApp(
          home: Scaffold(body: BiometricSyncStatus()),
        ),
      );

  group('BiometricSyncStatus', () {
    testWidgets('hidden when not authenticated', (tester) async {
      await tester.pumpWidget(buildWidget(isAuthenticated: false));

      expect(find.byType(Card), findsNothing);
    });

    testWidgets('shows idle state when authenticated', (tester) async {
      await tester.pumpWidget(buildWidget(isAuthenticated: true));

      expect(find.text('Sync Idle'), findsOneWidget);
      expect(find.text('Not synced yet'), findsOneWidget);
    });

    testWidgets('shows pending count when items pending', (tester) async {
      await tester.pumpWidget(buildWidget(
        isAuthenticated: true,
        status: const SyncStatus(totalPending: 15),
      ));

      expect(find.text('15 pending'), findsOneWidget);
    });

    testWidgets('shows syncing state', (tester) async {
      await tester.pumpWidget(buildWidget(
        isAuthenticated: true,
        status: const SyncStatus(state: SyncState.syncing),
      ));

      expect(find.text('Syncing...'), findsOneWidget);
    });

    testWidgets('shows last sync time when available', (tester) async {
      final now = DateTime.now();
      final fiveMinAgo = now.subtract(const Duration(minutes: 5));
      await tester.pumpWidget(buildWidget(
        isAuthenticated: true,
        status: SyncStatus(
          state: SyncState.completed,
          lastSyncTime: fiveMinAgo,
        ),
      ));

      expect(find.text('Sync Complete'), findsOneWidget);
      expect(find.textContaining('5m ago'), findsOneWidget);
    });
  });
}
