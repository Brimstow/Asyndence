# PULSE Desktop-First Modular Pivot

## Context

PULSE is an ultradian focus timer built with Flutter. The MVP timer, settings, and Windows/macOS/Linux platform integration are complete (133+ tests passing). Biometric feature (Phase 2A/B) is partially built: domain entities with sync fields, BLE scanner, Health Platform service, mock datasource, Hive encrypted storage, HRV chart.

**The pivot**: Instead of continuing the original phase progression (biometrics -> AI -> sync -> payments), restructure development to:

1. Ship a fully functional **desktop app first** (Windows -> Linux -> macOS)
2. Package features into **monetizable tiers** (Free / Pro / Bio)
3. Build a **DIY sync engine** over InsForge (no PowerSync dependency, saves $49/mo)
4. Enable **bidirectional sync** between desktop, mobile, and wearables
5. Clean up **mobile-only dependencies** that don't compile on desktop

The original features (guided breathing, AI recovery via InsForge, ElevenLabs TTS) are preserved -- only the build order and product packaging change.

---

## Phase D1: Foundation Pivot & Tier Gating

**Goal**: Clean deps, introduce entitlement system, create TimerSession entity, make Free tier releasable.

### D1.1 -- pubspec.yaml Cleanup

**Add**:
- `flutter_blue_plus_winrt` (Windows BLE endorsed plugin)
- `uuid` (sync-ready UUID generation)
- `http` (InsForge REST client)
- `connectivity_plus` (network state for sync)

**Guard at usage site** (keep in pubspec but wrap imports behind Platform checks):
- `health` -- only import in mobile-specific health datasource
- `flutter_background_service`, `background_fetch` -- Phase D8 only
- `permission_handler` -- mobile-only import paths

**No removal needed**: `flutter_blue_plus` auto-resolves to `flutter_blue_plus_winrt` on Windows (endorsed federation). Desktop-only packages (`window_manager`, `windows_taskbar`, `tray_manager`) already have noop behavior on other platforms.

**Verify**: `flutter build windows` compiles cleanly after changes.

### D1.2 -- Entitlement System

**New files**:
- `lib/core/domain/entitlement/product_tier.dart` -- Enum: `free`, `pro`, `bio` with `includes()` hierarchy
- `lib/core/domain/entitlement/feature_flag.dart` -- Enum mapping features to required tier
- `lib/core/domain/entitlement/entitlement_service.dart` -- Abstract interface
- `lib/core/data/entitlement/local_entitlement_service.dart` -- SharedPreferences-backed (defaults to `free`, debug toggle)
- `lib/core/providers/entitlement_providers.dart` -- Riverpod providers
- `lib/core/presentation/widgets/tier_gate.dart` -- Widget: renders child if entitled, else upgrade prompt

**Feature-to-tier mapping**:

| Feature | Tier |
|---------|------|
| Timer, settings, tray, keyboard shortcuts, session counter | Free |
| Session history, analytics, stats, streak, export | Pro |
| Guided breathing exercises (box, 4-7-8, coherent) | Pro |
| BLE wearable, live HRV, biometric history | Bio |
| AI recovery prescriptions (InsForge), adaptive timing | Bio |
| Voice-guided breathing (ElevenLabs TTS) | Bio |

**Route gating**: Modify `lib/routing/app_router.dart` -- add `redirect` guards checking entitlement.

### D1.3 -- TimerSession Entity

Currently `TimerState` is in-memory only and `InMemoryTimerRepository` loses data on restart. Need a persistable session record.

**New file**: `lib/features/timer/domain/entities/timer_session.dart`
- Freezed: `id` (UUID), `startTime`, `endTime`, `focusDurationSeconds`, `breakDurationSeconds`, `status` (completed/skipped/abandoned), `deviceId`, `synced`, `createdAt`, `updatedAt`, `serverUpdatedAt` (nullable)

**Modify**: `lib/features/settings/domain/entities/user_settings.dart`
- Add: `id` (UUID default), `updatedAt` (DateTime), `deviceId` (String), `serverUpdatedAt` (DateTime?)

### D1.4 -- Tests

- `product_tier_test.dart` -- hierarchy logic
- `feature_flag_test.dart` -- mapping correctness
- `local_entitlement_service_test.dart` -- SharedPrefs persistence
- `tier_gate_test.dart` -- widget renders child vs upgrade prompt
- `timer_session_test.dart` -- equality, serialization

**Verify**: All 133+ existing tests still pass. `flutter build windows` succeeds.

### Modified files
- `pubspec.yaml`
- `lib/routing/app_router.dart`
- `lib/features/settings/domain/entities/user_settings.dart`
- `lib/main.dart` (entitlement service init)

---

## Phase D2: Session Persistence & Analytics (Pro Tier)

**Goal**: Persist completed timer sessions to Hive, build analytics dashboard.

### D2.1 -- Session Storage

**New files**:
- `lib/features/timer/domain/repositories/session_repository.dart` -- Interface: `saveSession`, `getSessionsByDateRange`, `getAllSessions`, `getPendingSyncSessions`, `markSessionsAsSynced`
- `lib/features/timer/data/models/timer_session_model.dart` -- Hive model (typeId: 2), `fromDomain`/`toDomain`
- `lib/features/timer/data/datasources/local_session_datasource.dart` -- Hive encrypted box (reuse `EncryptionKeyManager`)
- `lib/features/timer/data/session_repository_impl.dart` -- Implements interface

**Modify**: `lib/features/timer/application/timer_notifier.dart`
- On focus->break and break->completed transitions: create `TimerSession`, call `saveSession`
- Inject `SessionRepository` via Riverpod

**Replace**: `lib/features/timer/data/timer_repository_impl.dart` (InMemoryTimerRepository -> Hive-backed)

### D2.2 -- Analytics Feature

**New directory**: `lib/features/analytics/`

```
analytics/
  domain/
    entities/daily_summary.dart         -- Freezed: date, sessionCount, totalFocusMinutes, streak
    logic/analytics_calculator.dart     -- Pure: List<TimerSession> -> DailySummary, weekly stats
  application/
    analytics_providers.dart            -- Riverpod providers watching session repository
  presentation/
    pages/analytics_page.dart
    widgets/session_history_list.dart
    widgets/weekly_chart.dart           -- fl_chart bar chart
    widgets/streak_indicator.dart
  data/
    session_exporter.dart               -- CSV/JSON export via dart:io File
```

**Gated**: All wrapped in `TierGate(required: ProductTier.pro)`.

### D2.3 -- Tests

- `session_repository_test.dart` -- Hive persistence, CRUD, date range queries
- `analytics_calculator_test.dart` -- Pure function tests (~20 cases: empty, single day, multi-day, streak edge cases)
- Widget tests for analytics components

**Verify**: Sessions survive app restart. Analytics reflect correct counts. Export valid CSV.

---

## Phase D3: Breathing & Recovery (Offline, No AI Yet)

**Goal**: Guided breathing exercises and default recovery protocol selection. Works entirely offline.

### D3.1 -- Breathing Feature (Pro Tier)

**New directory**: `lib/features/breathing/`

```
breathing/
  domain/
    entities/breathing_pattern.dart     -- Freezed: name, phases[], cycleDuration
    entities/breathing_phase.dart       -- Freezed: type (inhale/hold/exhale), durationSeconds
    logic/breathing_patterns.dart       -- Static: boxBreathing (4-4-4-4), fourSevenEight, coherent (5-5-5-5)
  application/
    breathing_notifier.dart             -- State machine: idle->inhale->hold->exhale->cycle
  presentation/
    pages/breathing_page.dart
    widgets/breathing_circle.dart       -- CustomPainter + AnimationController (60fps)
    widgets/breathing_phase_label.dart
```

### D3.2 -- Recovery Protocol Domain (Bio Tier Logic, Used by Pro with Defaults)

**New directory**: `lib/features/recovery/`

```
recovery/
  domain/
    entities/recovery_protocol.dart     -- Freezed: type (fullNsdr/shortBreathwork/microReset), duration, title, breathingPattern?
    entities/biometric_snapshot.dart    -- Freezed: hrvTrend, avgRmssd, sessionDuration
    logic/recovery_selector.dart       -- Pure: (BiometricSnapshot?, TimeOfDay, sessionCount) -> RecoveryProtocol
```

**Recovery selector behavior**:
- Without biometric data (Pro tier): uses TimeOfDay + sessionCount for sensible defaults
- With biometric data (Bio tier, Phase D7): uses HRV trend for AI-personalized selection

### D3.3 -- Break Screen Integration

**Modify**: Timer page break transition behavior
- `breakTime` status: optionally show recovery recommendation
- Pro: breathing exercise with default protocol
- Bio (later): AI-personalized protocol
- Free: break countdown only

### D3.4 -- Tests

- `breathing_notifier_test.dart` -- state machine transitions
- `recovery_selector_test.dart` -- exhaustive scenarios (all time-of-day x session-count x snapshot combinations)
- `breathing_circle_test.dart` -- widget animation tests

**Verify**: Breathing circle animates at 60fps. Box breathing cycle = 16s. Recovery defaults are sensible.

---

## Phase D4: InsForge Dart Client & Auth

**Goal**: Thin REST client for InsForge, JWT auth. Foundation for sync.

### D4.1 -- InsForge Client (~200-300 lines)

**New directory**: `lib/core/data/insforge/`

- `insforge_config.dart` -- Base URL + anon key (injected via `--dart-define`, never hardcoded)
- `insforge_client.dart` -- HTTP wrapper: JWT header injection, auto-retry on 401, error mapping to `Either<Failure, T>`
- `insforge_auth.dart` -- Sign up/in/out, refresh token, store JWT in `flutter_secure_storage`
- `insforge_exception.dart` -- Typed exceptions mapped from HTTP status codes

**API patterns**:
- PostgREST auto-generated: `GET/POST/PATCH/DELETE /api/database/records/{table}`
- Upserts: `POST` with `Prefer: resolution=merge-duplicates` header
- Auth: JWT (HS256), OAuth 2.0 flows

### D4.2 -- Auth Feature

**New directory**: `lib/features/auth/`

```
auth/
  domain/
    entities/user_profile.dart          -- Freezed: id, email, tier, createdAt
    repositories/auth_repository.dart   -- Interface
  data/
    insforge_auth_repository.dart       -- Implementation
  application/
    auth_notifier.dart                  -- AsyncNotifier: auth state, auto-refresh
  presentation/
    pages/sign_in_page.dart
    widgets/auth_guard.dart             -- Redirects to sign-in if not authenticated
```

**Auth is optional**: Free tier works offline without sign-in. Pro/Bio prompt sign-in for sync.

### D4.3 -- Failure Types

**Modify**: `lib/core/domain/failures/failure.dart`
- Add: `NetworkFailure`, `AuthFailure`, `SyncFailure`

### D4.4 -- Tests

- `insforge_client_test.dart` -- Mock HTTP, test JWT injection, 401 retry, error mapping
- `auth_repository_test.dart` -- Sign in/out flows, token persistence

**Verify**: Client authenticates against test InsForge instance. Token refresh works. No secrets in source.

---

## Phase D5: Sync Engine (~1000 lines)

**Goal**: DIY bidirectional sync solving four explicit risks.

### D5.1 -- Sync Infrastructure

**New directory**: `lib/core/data/sync/`

- `sync_engine.dart` -- Orchestrator: triggers sync, coordinates tables, reports progress
- `outbox.dart` -- Queue: pending records stored in Hive, FIFO ordering, status tracking
- `batch_uploader.dart` -- Uploads batches of 50, sequential with backpressure
- `conflict_resolver.dart` -- LWW by `serverUpdatedAt` for settings, append-only for sessions/readings
- `sync_status.dart` -- Enum + progress: idle/syncing/error/completed, totalPending/uploaded/failed
- `sync_record.dart` -- Freezed: tableName, recordId, payload, status (pending/uploaded/failed), retryCount, lastAttempt
- `sync_providers.dart` -- Riverpod: sync state, auto-triggers (app start, session complete, connectivity change, periodic 5min)

### D5.2 -- Four Risk Solutions

**Risk 1: Clock Skew**
- All mutable records include `serverUpdatedAt` (DateTime?, set by server)
- InsForge PostgreSQL trigger: `BEFORE INSERT OR UPDATE SET server_updated_at = now()`
- Client `updatedAt` is informational only; server time is authoritative
- LWW: `ON CONFLICT DO UPDATE WHERE excluded.server_updated_at > table.server_updated_at`
- **Files affected**: Add `serverUpdatedAt` to `UserSettings`, `TimerSession`, `BiometricSession`, `HrvReading`

**Risk 2: Partial Upload Failure**
- UUID primary keys on all entities (already using UUIDs)
- PostgREST upsert: `Prefer: resolution=merge-duplicates` -> `ON CONFLICT DO UPDATE`
- Outbox marks records `uploaded` only after server 200 response
- On restart: query `status != uploaded`, re-flush
- Duplicates are harmless (idempotent upsert)

**Risk 3: Biometric Ordering**
- `HrvReading.timestamp` = `recordedAt` (sensor capture time, immutable)
- Add `syncedAt` (DateTime?) for when record reached server
- All queries: `ORDER BY timestamp ASC`
- Server index: `(user_id, timestamp)`

**Risk 4: Large Backlog**
- `BatchUploader` takes 50 records at a time from outbox
- Sequential: wait for 200 before next batch
- Failed batch: increment retryCount, exponential backoff (1s, 2s, 4s, max 3 retries per cycle)
- Progress: `SyncStatus(totalPending: 1000, uploaded: 150, failed: 0, currentBatch: 4)`
- Never restart from 0

### D5.3 -- Download (Pull) Sync

- On connect: `GET /table?user_id=eq.{userId}&server_updated_at=gt.{lastPullTimestamp}`
- Store `lastPullTimestamp` per table in SharedPreferences
- Append-only tables: just insert
- Settings: LWW comparison
- Active timer: single-owner lock via `active_device_id` on server

### D5.4 -- InsForge Realtime (Push Notifications)

- Socket.IO subscription to watched tables
- "New session synced" event -> trigger pull
- Realtime is supplementary; pull sync is source of truth
- Handles the "no message replay" limitation: on reconnect, do full delta pull

### D5.5 -- Integration

**Modify**:
- `BiometricRepositoryImpl.syncPendingData()` -- replace stub with real outbox+batch upload
- `SharedPrefsSettingsRepository` -- add sync awareness (push changes to outbox)
- `SessionRepositoryImpl` (from D2) -- integrate outbox

**Add sync fields to entities**:
- `BiometricSession` -- add `serverUpdatedAt`, `syncedAt`
- `HrvReading` -- add `syncedAt`
- Hive models: add corresponding `@HiveField` entries (use new field IDs, never reuse)

### D5.6 -- Tests

- `outbox_test.dart` -- add/mark/retry, persistence across restarts
- `batch_uploader_test.dart` -- batch size, partial failure, retry logic
- `conflict_resolver_test.dart` -- LWW with server timestamps, append-only merge
- `sync_engine_test.dart` -- orchestration, 200 records -> verify order, partial failure scenario, app restart recovery
- Clock skew test: two devices with different local times -> server timestamps win

**Verify**: Create 200 mock records -> sync -> all uploaded. Kill mid-sync -> restart -> resumes correctly.

---

## Phase D6: Desktop BLE & Live HRV (Bio Tier)

**Goal**: Windows BLE working, real heart rate strap connection, live HRV on desktop.

### D6.1 -- Windows BLE

**New file**: `lib/core/platform/ble_platform_initializer.dart`
- Windows: register `flutter_blue_plus_winrt` backend
- macOS/Linux: default `flutter_blue_plus`
- Mobile: default `flutter_blue_plus`

**Modify**: `lib/main.dart` -- call BLE platform initializer before BLE usage.

Existing `BLEDeviceScanner` and `BLEHeartRateService` use `FlutterBluePlus` API which `flutter_blue_plus_winrt` extends. No changes needed to scanner/service code.

### D6.2 -- Biometric Dashboard (Promote from Debug)

**Modify**: `lib/features/biometric/presentation/pages/biometric_debug_page.dart`
- Refactor to `BiometricDashboardPage`
- Add to routes for Bio tier (not just debug mode)
- Add session history, connection status, intensity zones

### D6.3 -- Wire Biometric Sync

With sync engine from D5, biometric data flows:
- HRV readings + sessions queued on save -> outbox -> InsForge
- Sync status visible in settings

### D6.4 -- Tests

- `ble_platform_initializer_test.dart`
- BLE integration with mock (existing mock datasource covers this)
- Test with real hardware when available (Polar H10 / generic HR strap)

**Verify**: Scan, connect, receive RR intervals on Windows. Chart updates in real-time. Data persists and syncs.

---

## Phase D7: AI Recovery & Voice (Bio Tier)

**Goal**: InsForge AI Gateway for personalized recovery, ElevenLabs TTS for voice.

### D7.1 -- AI Recovery Service

**New files**:
- `lib/features/recovery/domain/repositories/recovery_repository.dart` -- Interface
- `lib/features/recovery/data/insforge_ai_recovery_service.dart` -- Calls AI Gateway with biometric snapshot, parses RecoveryProtocol
- `lib/features/recovery/application/recovery_notifier.dart` -- Check tier -> if Bio, call AI -> if fail, fall back to selector

### D7.2 -- Voice Guidance

**New files**:
- `lib/features/breathing/data/voice_guidance_service.dart` -- ElevenLabs TTS via InsForge proxy (key stays server-side)
- `lib/features/breathing/data/tts_cache.dart` -- Cache audio bytes locally by text hash

**Degradation**: TTS unavailable -> text-only instructions. Breathing animation continues regardless.

### D7.3 -- Adaptive Break Timing

New logic in recovery selector:
- HRV crashed -> extend break by 50%
- HRV rising -> suggest shorter break
- HRV stable -> configured duration
- Always a suggestion, user retains control

### D7.4 -- Tests

- AI service: mock HTTP, test response parsing, fallback behavior
- TTS: mock, test caching logic
- Adaptive timing: pure function tests

**Verify**: AI returns personalized recovery. Fallback works when service is down. Voice plays on Windows.

---

## Phase D8: Mobile Expansion & Polish

**Goal**: Bring desktop-proven architecture to mobile, enable cross-device sync.

### D8.1 -- Mobile Activation

- Health Platform Service: activate behind `Platform.isAndroid || Platform.isIOS`
- Background services: `flutter_background_service` (Android) + `background_fetch` (iOS)
- Permission handler: mobile BLE and health permissions
- BLE: standard `flutter_blue_plus` on iOS/Android

### D8.2 -- Cross-Device Sync

**New files**:
- `lib/core/data/insforge/insforge_realtime.dart` -- Socket.IO client for real-time push
- `lib/features/timer/data/active_timer_lock.dart` -- Single-owner: only one device runs timer, explicit handoff

### D8.3 -- Mobile UI

- Responsive: desktop sidebar -> mobile bottom nav
- Touch-optimized controls
- Mobile notifications, app lifecycle

### D8.4 -- Tests

- Cross-device flow: desktop timer -> sync -> view on mobile
- Background BLE on Android foreground service
- Timer lock prevents simultaneous timers

---

## Phase Dependencies

```
D1 --> D2 --> D3
 \           /  \
  --> D4 --> D5 --> D6 --> D7
                            \
                             --> D8
```

- D1 is prerequisite for everything
- D2 and D4 can run in parallel after D1
- D3 depends on D2 (needs session records)
- D5 depends on D4 (needs InsForge client)
- D6 depends on D5 (BLE data needs sync) and D1 (BLE init)
- D7 depends on D5 (AI needs InsForge) and D3 (recovery domain)
- D8 depends on D5, D6, D7

---

## Critical Files to Modify

| File | Phase | Change |
|------|-------|--------|
| `pubspec.yaml` | D1 | Add new deps, document platform guards |
| `lib/core/domain/failures/failure.dart` | D4 | Add NetworkFailure, AuthFailure, SyncFailure |
| `lib/features/settings/domain/entities/user_settings.dart` | D1 | Add id, updatedAt, deviceId, serverUpdatedAt |
| `lib/features/timer/application/timer_notifier.dart` | D2 | Create TimerSession on transitions |
| `lib/features/timer/data/timer_repository_impl.dart` | D2 | Replace InMemoryTimerRepository with Hive |
| `lib/features/biometric/data/repositories/biometric_repository_impl.dart` | D5 | Replace sync stub with real outbox logic |
| `lib/features/biometric/domain/entities/biometric_session.dart` | D5 | Add serverUpdatedAt, syncedAt |
| `lib/features/biometric/domain/entities/hrv_reading.dart` | D5 | Add syncedAt |
| `lib/features/biometric/data/models/*.dart` | D5 | Add new HiveField entries |
| `lib/routing/app_router.dart` | D1+ | Add routes, tier guards |
| `lib/main.dart` | D1, D6 | Entitlement init, BLE platform init |

---

## Doc Updates

After Phase D1 implementation, update:
- `.agents/project-state-and-phases.md` -- Replace Phase 2-8 with D1-D8 structure
- `docs/specs/pulse-implementation-plan.md` -- Add desktop-first strategy section, modular tiers, sync architecture

---

## Verification Strategy

Each phase ends with:
1. `flutter analyze` -- zero warnings
2. `flutter test` -- all tests pass (existing + new)
3. `flutter build windows` -- compiles cleanly
4. Manual verification on Windows desktop
5. Enforcement gates: `powershell -ExecutionPolicy Bypass -File .agents/enforce.ps1`
