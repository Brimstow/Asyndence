# D6: Desktop BLE & Live HRV (Bio Tier)

## Context

Phases D1-D5 are complete (470 tests passing). The biometric infrastructure is built: BLE scanner, heart rate service, HRV chart, mock datasource, encrypted Hive storage. The sync engine (D5) has Outbox, BatchUploader, ConflictResolver, SyncEngine all implemented but **not yet initialized in main.dart**. The biometric debug page exists but is locked behind `kDebugMode`.

D6 bridges these existing pieces into a production-ready desktop BLE experience: initialize BLE on Windows, promote the debug page to a real dashboard, and wire biometric data into the sync pipeline.

---

## Step 1: BLE Platform Initializer (D6.1)

### 1a. New: `lib/core/platform/ble_init_result.dart`

Simple enum for initialization outcome:
```
enum BleInitResult { ready, unsupported, adapterOff }
  - Each value has a `String get message` for UI display
```

### 1b. New: `lib/core/platform/ble_adapter.dart`

Thin abstract interface wrapping `FlutterBluePlus` statics (enables testability since FBP uses static methods):
```
abstract class BleAdapter {
  Future<bool> get isSupported;
  Stream<BluetoothAdapterState> get adapterState;
  void setLogLevel(LogLevel level);
}

class FlutterBluePlusBleAdapter implements BleAdapter { ... }
```

### 1c. New: `lib/core/platform/ble_platform_initializer.dart`

Takes a `BleAdapter`, returns `BleInitResult`:
1. Set log level (warning in release, verbose in debug)
2. Check `isSupported` -> return `unsupported` if false
3. Await first `adapterState` emission -> return `adapterOff` if off
4. Return `ready`

Provider: `bleInitResultProvider` with UnimplementedError override pattern (overridden in main.dart).

### 1d. Modify: `lib/main.dart`

After platform service init, before `runApp`:
- Call `BlePlatformInitializer.initialize(FlutterBluePlusBleAdapter())`
- Add `bleInitResultProvider.overrideWithValue(result)` to ProviderScope

---

## Step 2: Outbox & Sync Engine Wiring (D6.3)

### 2a. New: `lib/core/data/sync/pull_applier.dart`

A `PullApplierFactory` function that creates the `PullApplier` callback for `SyncEngine`:
```
PullApplier createPullApplier({
  required LocalTimerSessionDatasource timerDatasource,
  required LocalBiometricDatasource biometricDatasource,
  required ConflictResolver conflictResolver,
}) => (String tableName, List<Map<String, dynamic>> records) async { ... }
```
Dispatches by table name:
- `timer_sessions` -> deserialize, save to timer datasource
- `biometric_sessions` -> deserialize, save to biometric datasource
- `hrv_readings` -> deserialize, save to biometric datasource
- `user_settings` -> LWW via conflict resolver (deferred to D7/D8 when settings sync is fully wired)

### 2b. Modify: `lib/main.dart` - Initialize sync infrastructure

After existing Hive init:
1. Replace manual `TimerSessionModelAdapter` registration with `Hive.registerAdapters()` from `hive_registrar.g.dart` (registers all 4 adapters: HrvReadingModel, BiometricSessionModel, TimerSessionModel, SyncRecord)
2. Initialize `LocalBiometricDatasource` (promote from lazy provider to eager init, like timer session datasource)
3. Open `Box<SyncRecord>('outbox')` for the Outbox
4. Create `Outbox(box: syncRecordBox)`
5. Create `SyncEngine(client: insForgeClient, outbox: outbox, prefs: prefs, pullApplier: pullApplier)`

Add to ProviderScope overrides:
- `outboxProvider.overrideWithValue(outbox)`
- `syncEngineProvider.overrideWithValue(syncEngine)`
- `localBiometricDatasourceProvider.overrideWithValue(AsyncValue.data(biometricDatasource))`

### 2c. Modify: `lib/features/biometric/application/biometric_providers.dart`

In `biometricRepositoryProvider` (line 72): pass outbox to BiometricRepositoryImpl:
```dart
// Before:
return BiometricRepositoryImpl(
  bleScanner: scanner,
  healthService: healthService,
  localDatasource: localDatasource,
  mockDatasource: mockDatasource,
);
// After: add outbox
final outbox = ref.watch(outboxProvider);
return BiometricRepositoryImpl(
  bleScanner: scanner,
  healthService: healthService,
  localDatasource: localDatasource,
  mockDatasource: mockDatasource,
  outbox: outbox,
);
```

This single change activates the entire sync path -- `syncPendingData()` (already implemented at line 548 of biometric_repository_impl.dart) will now have a real outbox to queue to.

---

## Step 3: Biometric Dashboard (D6.2)

### 3a. New widgets in `lib/features/biometric/presentation/widgets/`:

**`intensity_zone_card.dart`** - StatelessWidget
- Takes `IntensityLevel` as parameter
- Shows colored card with icon, label, description
- Uses existing `IntensityLevel.colorValue`, `.label`, `.description`

**`biometric_session_card.dart`** - StatelessWidget  
- Takes `BiometricSession` as parameter
- Shows: start time, duration, reading count, HRV change %, intensity badge
- Follows pattern of existing `SessionCard` in timer feature

**`biometric_session_list.dart`** - ConsumerWidget
- Watches `biometricRepositoryProvider` -> `getAllSessions()`
- Shows last 10 sessions as BiometricSessionCards
- Empty state message when no sessions

**`biometric_sync_status.dart`** - ConsumerWidget
- Watches `currentSyncStatusProvider` and `isAuthenticatedProvider`
- Shows: pending count, last sync time, sync state indicator
- Hidden when not authenticated

### 3b. New provider in `lib/features/biometric/application/biometric_providers.dart`:

`HrvReadingBuffer` - @riverpod class that:
- Watches `liveHrvReadingsProvider`
- Accumulates up to 60 `HrvReading` entries (matching HrvChart maxDataPoints)
- Exposes `List<HrvReading>` as state for the chart and intensity classification

### 3c. Rename + refactor: `biometric_debug_page.dart` -> `biometric_dashboard_page.dart`

New layout sections:
1. **Connection Header** - BLE adapter state (from `bleInitResultProvider`), connection status, connected device name, quick scan/disconnect button
2. **Data Source Selector** - Existing widget (unchanged)
3. **Live HRV Section** - HrvChart using accumulated readings from HrvReadingBuffer + LiveHrvDisplay
4. **Intensity Zone** - IntensityZoneCard derived from buffered readings
5. **Session History** - BiometricSessionList (last 10 sessions)
6. **Sync Status** - BiometricSyncStatus (only when authenticated)

### 3d. Modify: `lib/routing/app_router.dart`

Remove `if (kDebugMode)` guard (line 53). The route already has `TierGate(feature: FeatureFlag.bleWearable)` which gates to Bio tier. Update import and class reference from `BiometricDebugPage` to `BiometricDashboardPage`.

### 3e. Modify: `lib/features/settings/presentation/pages/settings_page.dart`

Add **DATA & SYNC** section between BREATHING & AUDIO and ACCOUNT:
- Shows sync status from `currentSyncStatusProvider`: pending count, last sync time, state
- "Sync Now" button calling `ref.read(triggerSyncProvider)`
- Only visible when authenticated

---

## Step 4: Tests (D6.4)

### New test files:

| File | Tests | Focus |
|------|-------|-------|
| `test/core/platform/ble_platform_initializer_test.dart` | ~5 | ready/unsupported/adapterOff, log levels |
| `test/core/data/sync/pull_applier_test.dart` | ~5 | Dispatch by table name, unknown table handling |
| `test/features/biometric/presentation/pages/biometric_dashboard_page_test.dart` | ~8 | All sections render, auth-gated sync, empty states |
| `test/features/biometric/presentation/widgets/intensity_zone_card_test.dart` | ~4 | Label/color/description per IntensityLevel |
| `test/features/biometric/presentation/widgets/biometric_session_card_test.dart` | ~5 | Date, duration, reading count, HRV change, intensity badge |
| `test/features/biometric/presentation/widgets/biometric_sync_status_test.dart` | ~4 | Pending count, last sync, syncing indicator, hidden when unauthed |

### Modified test file:

`test/features/biometric/data/repositories/biometric_repository_impl_test.dart`
- Add group: `'syncPendingData with outbox'` (~4 tests)
- Verify unsynced sessions/readings are queued, count returned, Left when no outbox

**Estimated new tests**: ~35, bringing total to ~505.

---

## Implementation Sequence

```
Phase A (parallel):
  Step 1: BLE Platform Initializer (ble_init_result, ble_adapter, ble_platform_initializer)
  Step 2a: Pull Applier (pull_applier.dart)

Phase B (depends on A):
  Step 2b-c: main.dart wiring (Hive adapters, Outbox, SyncEngine, BLE init, provider overrides)
  Step 2c: biometric_providers.dart (pass outbox)

Phase C (depends on B):
  Step 3a: New dashboard widgets (intensity_zone_card, session_card, session_list, sync_status)
  Step 3b: HrvReadingBuffer provider
  Step 3c: BiometricDashboardPage (rename + refactor)
  Step 3d: app_router.dart (remove kDebugMode guard)
  Step 3e: settings_page.dart (sync section)

Phase D:
  Step 4: All tests
  Run: dart run build_runner build --delete-conflicting-outputs
  Run: flutter analyze
  Run: flutter test
  Run: flutter build windows
  Run: enforcement gates
```

---

## Files Summary

### New Files (10 source + 6 test)

| File | Purpose |
|------|---------|
| `lib/core/platform/ble_init_result.dart` | BLE initialization outcome enum |
| `lib/core/platform/ble_adapter.dart` | Thin abstraction over FlutterBluePlus statics |
| `lib/core/platform/ble_platform_initializer.dart` | BLE subsystem init + provider |
| `lib/core/data/sync/pull_applier.dart` | Routes pulled records to local datasources |
| `lib/features/biometric/presentation/widgets/intensity_zone_card.dart` | Intensity level card |
| `lib/features/biometric/presentation/widgets/biometric_session_card.dart` | Session card |
| `lib/features/biometric/presentation/widgets/biometric_session_list.dart` | Session history list |
| `lib/features/biometric/presentation/widgets/biometric_sync_status.dart` | Sync status indicator |
| `lib/features/biometric/presentation/pages/biometric_dashboard_page.dart` | Renamed from debug page |

### Modified Files (5 source + 1 test)

| File | Change |
|------|--------|
| `lib/main.dart` | Hive.registerAdapters(), BLE init, Outbox/SyncEngine init, biometric datasource init, new overrides |
| `lib/features/biometric/application/biometric_providers.dart` | Pass outbox to repo, add HrvReadingBuffer |
| `lib/routing/app_router.dart` | Remove `if (kDebugMode)` guard, update import/class name |
| `lib/features/settings/presentation/pages/settings_page.dart` | Add DATA & SYNC section |
| `test/features/biometric/data/repositories/biometric_repository_impl_test.dart` | Add outbox sync tests |

### Deleted Files (1)

| File | Reason |
|------|--------|
| `lib/features/biometric/presentation/pages/biometric_debug_page.dart` | Replaced by biometric_dashboard_page.dart |

---

## Verification

1. `flutter analyze` -- zero errors/warnings
2. `flutter test` -- all ~505 tests pass
3. `flutter build windows` -- compiles cleanly
4. Manual: Navigate to `/biometric` in release build -> dashboard visible for Bio tier
5. Manual: Dashboard shows BLE adapter status (ready/unsupported/off)
6. Manual: Mock data source connects, chart updates live, intensity zone updates
7. Manual: Settings page shows sync status when signed in
8. Manual: "Sync Now" triggers sync cycle
9. `powershell -ExecutionPolicy Bypass -File .agents/enforce.ps1` -- all 8 gates pass
10. No cross-feature imports (biometric doesn't import timer/auth directly)
