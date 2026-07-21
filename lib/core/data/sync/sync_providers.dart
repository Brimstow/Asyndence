import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/data/sync/outbox.dart';
import 'package:asyndence/core/data/sync/sync_engine.dart';
import 'package:asyndence/core/data/sync/sync_status.dart';
import 'package:asyndence/core/providers/auth_exports.dart';
import 'package:asyndence/core/providers/connectivity_provider.dart';

/// The outbox instance — must be overridden in ProviderScope (main.dart).
final outboxProvider = Provider<Outbox>(
  (ref) => throw UnimplementedError(
    'outboxProvider must be overridden in ProviderScope',
  ),
);

/// The sync engine instance — must be overridden in ProviderScope (main.dart).
final syncEngineProvider = Provider<SyncEngine>(
  (ref) => throw UnimplementedError(
    'syncEngineProvider must be overridden in ProviderScope',
  ),
);

/// Reactive sync status stream.
final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final engine = ref.watch(syncEngineProvider);
  return engine.statusStream;
});

/// Current sync status (latest value).
final currentSyncStatusProvider = Provider<SyncStatus>((ref) {
  final asyncStatus = ref.watch(syncStatusProvider);
  return asyncStatus.valueOrNull ?? const SyncStatus();
});

/// Manages periodic sync and connectivity-triggered sync.
///
/// Starts a 5-minute periodic sync timer and listens for connectivity changes.
/// Only syncs when authenticated.
final syncManagerProvider = Provider<SyncManager>((ref) {
  final manager = SyncManager(ref: ref);
  ref.onDispose(manager.dispose);
  return manager;
});

/// Trigger a manual sync.
final triggerSyncProvider = FutureProvider<SyncStatus>((ref) async {
  final engine = ref.watch(syncEngineProvider);
  final isAuth = ref.watch(isAuthenticatedProvider);
  if (!isAuth) return const SyncStatus();
  return engine.sync();
});

class SyncManager {
  SyncManager({required this.ref});

  final Ref ref;
  Timer? _periodicTimer;
  ProviderSubscription<AsyncValue<bool>>? _connectivitySub;
  bool _started = false;

  /// Start the sync manager (called once after auth + engine init).
  void start() {
    if (_started) return;
    _started = true;

    // Initial sync on start
    _triggerSync();

    // Periodic sync every 5 minutes
    _periodicTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => _triggerSync(),
    );

    // Sync when connectivity transitions to online. Uses the shared
    // `connectivityStreamProvider` so voice + sync observe the same
    // "is online" signal (DRY — one source of truth, see
    // `docs/specs/voice-offline-strategy.md` § 4.2).
    _connectivitySub = ref.listen<AsyncValue<bool>>(
      connectivityStreamProvider,
      (previous, next) {
        final wasOnline = previous?.valueOrNull ?? false;
        final isOnline = next.valueOrNull ?? false;
        if (!wasOnline && isOnline) {
          _triggerSync();
        }
      },
    );
  }

  /// Trigger a sync cycle if authenticated.
  void _triggerSync() {
    try {
      final isAuth = ref.read(isAuthenticatedProvider);
      if (!isAuth) return;

      final engine = ref.read(syncEngineProvider);
      Future(() async {
        try {
          await engine.sync();
        } catch (e) {
          debugPrint('SyncManager: periodic sync failed: $e');
        }
      });
    } catch (e) {
      debugPrint('SyncManager: _triggerSync error: $e');
    }
  }

  /// Trigger sync after a session is completed.
  void onSessionComplete() => _triggerSync();

  void dispose() {
    _periodicTimer?.cancel();
    _connectivitySub?.close();
    _started = false;
  }
}
