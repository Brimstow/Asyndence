# PULSE — Project State & Remaining Phases

This document captures the full project state, completed work, and remaining
implementation phases. Written to survive context/memory compaction.

---

## Project Overview

**PULSE** — Ultradian Focus Timer. Flutter desktop+mobile app.
- 90/20 focus/break cycle (configurable via settings)
- Windows-first desktop integration (taskbar, system tray)
- Riverpod v2 state management, freezed entities, go_router navigation
- Clean architecture: domain → application → data/presentation

---

## Current State (as of 2026-05-03)

### What's Built and Working

**Core Timer (MVP)**
- Timer state machine: pure reducer `(TimerState, TimerEvent) → TimerState`
- 6 statuses: idle, focusing, paused, breakTime, breakPaused, completed
- 90-min focus / 20-min break defaults (configurable in settings)
- Start/pause/resume/skip/reset controls
- Session counter tracking completed cycles

**Settings**
- Focus/break duration picker (1-240 min range)
- SharedPrefs persistence via SettingsRepository

**UI**
- Dark theme with AppColors (focusPrimary=#FF6B35, breakPrimary=#4ECDC4, bg=#121212)
- Timer ring painter (custom _RingPainter with progress arc from 12 o'clock)
- Phase indicator, session counter, timer controls
- Settings page with duration pickers
- Keyboard shortcuts (Space, Escape, Enter)
- Layout fix: SingleChildScrollView wrapping timer page Column

**Desktop Platform Integration (Windows)**
- Window title: "PULSE — MM:SS Focus" (reactive via timer_title_formatter.dart)
- Taskbar progress bar (windows_taskbar package)
- System tray with context menus (tray_manager)
- Dynamic taskbar icon with countdown + progress ring

**Dynamic Taskbar Icon**
- `icon_render_spec.dart` — Pure function: TimerState → IconRenderSpec?
- `dynamic_icon_renderer.dart` — dart:ui Canvas: spec → 32x32 PNG
- `windows_icon_ffi.dart` — Win32 FFI bindings + wrapPngInIco
- `windows_platform_service.dart` — Full implementation
- `platform_providers.dart` — Reactive sync with dedup optimization

**macOS & Linux Platform Integration (Phase 1 — COMPLETED)**
- Linux: tray/tooltip/window title, no-op dock/taskbar
- macOS: tray+window, MethodChannel for NSDockTile dock icon
- Swift AppDelegate stub with TODOs

**D1: Foundation & Tier Scaffolding (COMPLETED)**
- Entitlement system: ProductTier/FeatureFlag/EntitlementService/TierGate
- TimerSession entity (Freezed, sync fields) + SessionOutcome enum
- UserSettings sync fields (id, updatedAt, deviceId, serverUpdatedAt)
- Route gating: Biometric route wrapped with TierGate
- main.dart: LocalEntitlementService wired into ProviderScope

**D2: Session History & Analytics (COMPLETED)**
- **Data layer**: TimerSessionRepository (Hive-backed CRUD, typeId=2, unencrypted)
  - `timer_session_repository.dart` — Interface with Either<Failure, T>
  - `timer_session_model.dart` — Hive model with fromDomain/toDomain
  - `local_timer_session_datasource.dart` — Hive box CRUD operations
  - `timer_session_repository_impl.dart` — Wraps datasource with try/catch → Either
  - `timer_session_providers.dart` — Riverpod providers (keepAlive + refreshable)
- **Session recording**: Fire-and-forget side-effects in TimerNotifier
  - start() → _createSession(), cycle complete → _updateSessionCycles()
  - reset() → _finalizeSession(completed|abandoned)
  - Never blocks timer; failures logged via debugPrint
- **Free-tier stats**: FreeTierStats widget on timer page (Today/Week/Streak)
  - `session_stats_providers.dart` — Computed providers watching allTimerSessions
  - `basicStats` added to FeatureFlag as free-tier feature
  - Upgrade nudge hidden for Pro+ users
- **Session history page**: Pro-gated via TierGate in router
  - `session_history_notifier.dart` — Freezed state + DateFilter (allTime/thisWeek/thisMonth)
  - `session_card.dart` — Dumb widget with date, duration, cycles, outcome badge
  - `session_history_page.dart` — Filter chips + ListView + empty state
- **Analytics dashboard**: Pro-gated via TierGate in router
  - `summary_cards.dart` — 2x2 grid: Total Sessions, Avg Focus, Completion, Streak
  - `daily_focus_chart.dart` — fl_chart BarChart (14 days), RepaintBoundary
  - `analytics_page.dart` — Dashboard page
- **Pure domain logic**:
  - `streak_calculator.dart` — calculateCurrentStreak() + sessionsPerDay()
  - `session_export_service.dart` — exportToCsv() + exportToJson()
- **Export UI**: `export_button.dart` — Format picker + file write + snackbar
- **Routes**: /history and /analytics added with TierGate wrapping
- **Strategy**: Silent data collection (all tiers record), gated visualization (Pro views)

### Test Count: 339 tests passing, 1 pre-existing fail

**D2 new tests (67 tests):**
- timer_session_model: 6 tests (fromDomain, toDomain, fallback)
- streak_calculator: 14 tests (streak + sessionsPerDay)
- session_export_service: 10 tests (CSV + JSON)
- timer_session_repository_impl: 12 tests (all CRUD + error paths)
- session_card: 5 widget tests
- summary_cards: 6 widget tests
- daily_focus_chart: 3 widget tests
- free_tier_stats: 4 widget tests
- session_history_page: 4 page tests
- analytics_page: 3 page tests
- timer_notifier_session_recording: 6 tests (create, no-dup, finalize, resilience, logging)

**Pre-existing tests (272 pass, 1 fail):**
- 1 FAIL: device_connection_button_test (pre-existing duplicate_definition error)

**D3: Guided Breathing & Recovery (COMPLETED 2026-05-02)**
- Breathing engine: breathing_state FSM (Freezed), breathing_reducer (pure), breathing_patterns factory
- 4 patterns: box breathing, 4-7-8, resonant breathing, custom
- BreathingNotifier: @Riverpod(keepAlive), wall-clock ticker
- Recovery domain: RecoveryProtocol, recovery_selector (time-of-day + session heuristics)
- Audio cues: JustAudioCueService (abstract interface + just_audio impl + noop test double)
- Settings integration: 6 new fields in UserSettings (breathing/audio prefs)
- Breathing presentation: breathing_circle (CustomPainter 60fps), controls, pattern_selector, breathing_page
- Break screen integration: wind_down_overlay, break_breathing_prompt, ramp_up_overlay
- Break prompt 3-strike dismiss rule via break_prompt_providers
- Cross-feature shared types moved to core/: BreathingPatternType, recovery_bridge_providers
- 136 D3-specific tests, total 483 tests passing

**D4: InsForge Dart Client & Auth (COMPLETED 2026-05-03)**
- **InsForge config**: `insforge_config.dart` -- reads INSFORGE_URL/INSFORGE_API_KEY from --dart-define
  - Default URL: `https://vm45sc7k.us-west.insforge.app`
  - Project: "Ultradian focus timer" (id: 04917346-23a9-4d07-8be5-e40cc858d080)
  - AppKey: vm45sc7k, Region: us-west
- **Token storage**: `token_storage.dart` -- FlutterSecureStorage wrapper (pulse_access_token, pulse_refresh_token)
- **InsForge client**: `insforge_client.dart` (~200 lines) -- REST wrapper
  - JWT header injection, apikey header, 15s timeout
  - Auto-refresh on 401 (retry once), error mapping to Failure types
  - PostgREST upsert with `Prefer: resolution=merge-duplicates`
  - API: get<T>, post<T>, patch<T>, delete, upsert<T>
- **Desktop OAuth**: `desktop_oauth_handler.dart` -- local HTTP server on random port + browser
  - Handles query param and URL fragment token delivery
  - 60s timeout, OAuthTokens result
- **Auth domain**: AuthUser (Freezed), AuthRepository (abstract, Either<Failure,T>)
- **Auth implementation**: `insforge_auth_repository.dart`
  - JWT base64Url decode for user extraction
  - Error mapping: 409=accountExists, 422=weakPassword, 401=invalidCredentials, 403=emailNotVerified
  - restoreSession gracefully returns null on failure
- **Auth providers**: Injectable providers (UnimplementedError override pattern in main.dart)
  - tokenStorageProvider, insForgeClientProvider, insForgeConfigProvider
  - authRepositoryProvider, currentUserProvider, isAuthenticatedProvider
- **Auth notifier**: @Riverpod(keepAlive) with session restore on build()
  - signIn, signUp, signInWithGoogle, signOut
- **Auth presentation**: SignInPage (email/password + Google OAuth toggle) + AuthStatusChip (compact nav)
- **Failure types added**: NetworkFailure (statusCode, 429 rate limit), AuthFailure (6 reasons), SyncFailure
- **Integration**: main.dart (init + overrides), app_router (/sign-in), timer_page (chip), settings_page (account section)
- **Cross-feature fix**: `core/providers/auth_exports.dart` barrel re-export for Gate 4 compliance
- **Auth is optional** -- free tier works fully offline without sign-in
- 83 D4-specific tests, total **566 tests passing, 0 errors, 0 warnings**
- InsForge auth endpoints: POST /api/auth/users, /sessions, GET /oauth/{provider}, /sessions/current, DELETE /sessions, POST /sessions/refresh

### Dependencies
```yaml
# Core
flutter_riverpod: ^2.6.1
riverpod_annotation: ^2.6.1
freezed_annotation: 2.4.4
go_router: ^15.1.2
shared_preferences: ^2.5.3
fpdart: ^1.1.0
uuid: ^4.5.1
# Desktop platform
window_manager: ^0.5.1
windows_taskbar: ^1.1.2
tray_manager: ^0.5.2
ffi: ^2.1.3
# Storage
hive_ce: ^2.6.0
flutter_secure_storage: ^9.2.2
# Networking
http: ^1.3.0
connectivity_plus: ^6.1.4
rxdart: ^0.28.0
url_launcher: ^6.3.0
# BLE
flutter_blue_plus: ^1.32.0
# Visualization
fl_chart: ^0.69.0
```

---

## Remaining Phases / Roadmap

> **PIVOT (2026-05-02)**: Shifted from original phase progression to desktop-first
> modular architecture. See `desktop-first-modular-pivot.md` for full plan.
> Original phases preserved below for reference — new D-phases supersede them.

### D1: Foundation & Tier Scaffolding
**Status: COMPLETED (2026-05-02)**

- pubspec.yaml cleanup: uuid, http, connectivity_plus added; platform guards documented
- Entitlement system: ProductTier/FeatureFlag/EntitlementService/TierGate
- TimerSession entity (Freezed, sync fields) + SessionOutcome enum
- UserSettings sync fields (id, updatedAt, deviceId, serverUpdatedAt)
- main.dart: LocalEntitlementService wired into ProviderScope
- Route gating: Biometric route wrapped with TierGate

### D2: Session History & Analytics (Pro tier)
**Status: COMPLETED (2026-05-02)**

- TimerSessionRepository (Hive-backed CRUD, typeId=2)
- TimerNotifier fire-and-forget session recording
- Session history page (Pro-gated, date filters)
- Analytics dashboard (Pro-gated, summary cards + bar chart)
- Free-tier stats widget (Today/Week/Streak on timer page)
- Streak calculator (pure domain logic)
- Data export (CSV/JSON) with UI
- 67 new tests, all passing

### D3: Guided Breathing (Pro tier)
**Status: COMPLETED (2026-05-02)**

- Breathing exercise engine (box breathing, 4-7-8, resonant, custom patterns)
- Animated breathing circle widget (CustomPainter 60fps)
- Post-break breathing prompts with 3-strike dismiss
- Recovery protocol integration (time-of-day + session heuristics)
- Audio cue service (just_audio implementation)
- 136 new tests, total 483 passing

### D4: InsForge Dart Client & Auth
**Status: COMPLETED (2026-05-03)**

- Thin InsForge REST client (~200 lines, http + JWT auto-refresh)
- Auth flow (email/password + Google OAuth, desktop OAuth via local HTTP server)
- Token storage (FlutterSecureStorage)
- Auth UI (SignInPage + AuthStatusChip)
- Failure types: NetworkFailure, AuthFailure (6 reasons), SyncFailure
- Auth is optional — free tier works fully offline
- 83 new tests, total 566 passing

### D5: Desktop BLE + Biometric (Bio tier)
**Status: Not started**

- flutter_blue_plus_winrt for Windows BLE (auto-resolves)
- Polar H10 heart rate service integration
- Mock BLE data source for development
- Live HRV display + biometric session recording
- Desktop ↔ wearable direct connection (no phone intermediary)

### D6: AI Recovery + Voice (Bio tier)
**Status: Not started**

- InsForge AI Gateway integration
- Recovery recommendation engine
- ElevenLabs TTS for voice guidance
- Graceful degradation: AI down → default protocol, TTS down → text-only

### D7: Cross-Device Sync
**Status: Not started**

- Bidirectional sync: Desktop ↔ InsForge ↔ Mobile ↔ Wearable
- Session transfer (desktop idle → offer to mobile)
- Offline queue with resync on reconnect

### D8: Payment, CI/CD, Polish
**Status: Not started**

- Payment integration for tier upgrades
- CI/CD pipeline (PR gate, staging, production)
- Security hardening (cert pinning, obfuscation)
- Visual polish + golden tests

---

### Original Phases (Pre-Pivot Reference)

<details>
<summary>Click to expand original phase plan</summary>

#### Phase 1: macOS & Linux Platform Integration
**Status: COMPLETED (2026-04-26)**

- macOS: `MacosPlatformService` with MethodChannel for NSDockTile dock icon
- Linux: `LinuxPlatformService` with tray/tooltip/window title
- 10 new tests

#### Phase 2: Biometric Integration (Synheart-Wear)
- Interface: BiometricProvider, HRV trend classification, Intensity classifier
- BLE/SDK, encrypted data flow, graceful degradation

#### Phase 3: AI Recovery Prescriptions
- InsForge AI Gateway, ElevenLabs TTS, Recovery protocol selector

#### Phase 4: Cross-Device Sync
- InsForge Realtime WebSocket, session transfer, offline queue

#### Phase 5: Payment & Monetization
- RevenueCat, paywall, subscription flow

#### Phase 6: CI/CD Pipeline Setup
- Three pipelines, staged rollout, secrets management

#### Phase 7: Security Hardening
- flutter_secure_storage, cert pinning, obfuscation, pre-release checklist

#### Phase 8: Visual Polish & Golden Tests
- Golden tests for custom painters, breathing circle animation

</details>

---

## Architecture Reference

### File Structure
```
lib/
├── core/
│   ├── constants/timer_defaults.dart       — Default 90/20 durations
│   ├── data/
│   │   ├── entitlement/
│   │   │   └── local_entitlement_service.dart — SharedPrefs-backed tier storage
│   │   └── insforge/
│   │       ├── insforge_config.dart         — Compile-time env config (D4)
│   │       ├── insforge_client.dart         — REST wrapper ~200 lines (D4)
│   │       ├── token_storage.dart           — FlutterSecureStorage JWT (D4)
│   │       └── desktop_oauth_handler.dart   — Local HTTP server OAuth (D4)
│   ├── domain/
│   │   ├── entitlement/
│   │   │   ├── product_tier.dart           — Free/Pro/Bio enum with hierarchy
│   │   │   ├── feature_flag.dart           — 17 features mapped to tiers
│   │   │   └── entitlement_service.dart    — Abstract interface
│   │   ├── failures/failure.dart           — Sealed Failure types + NetworkFailure, AuthFailure, SyncFailure (D4)
│   │   └── value_objects/                  — DurationMinutes, SessionId
│   ├── platform/
│   │   ├── platform_service.dart           — Abstract interface
│   │   ├── noop_platform_service.dart      — No-op fallback
│   │   ├── windows_platform_service.dart   — Windows: window+taskbar+tray+icon
│   │   ├── macos_platform_service.dart     — macOS: tray+window+MethodChannel dock icon
│   │   ├── linux_platform_service.dart     — Linux: tray+window, no-op dock/taskbar
│   │   ├── windows_icon_ffi.dart           — Win32 FFI + ICO builder
│   │   ├── icon_render_spec.dart           — Pure: TimerState → IconRenderSpec
│   │   ├── dynamic_icon_renderer.dart      — Pure: IconRenderSpec → PNG bytes
│   │   ├── timer_title_formatter.dart      — Pure: TimerState → window title
│   │   ├── tray_menu_builder.dart          — Pure: status → tray menu items
│   │   ├── platform_providers.dart         — Riverpod reactive bridge
│   │   └── platform_initializer.dart       — Widget that activates sync
│   ├── presentation/
│   │   └── widgets/
│   │       └── tier_gate.dart              — Gating widget with upgrade prompt
│   ├── providers/
│   │   ├── app_providers.dart              — Cross-feature UserSettings facade
│   │   ├── entitlement_providers.dart      — Tier/access Riverpod providers
│   │   └── auth_exports.dart               — Barrel re-export for auth (D4, Gate 4 fix)
│   ├── theme/                              — AppColors, AppTheme, AppTypography
│   └── utils/                              — time_format, either helpers
├── features/
│   ├── timer/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── timer_state.dart        — FSM state (freezed)
│   │   │   │   └── timer_session.dart      — Durable session record (freezed, sync fields)
│   │   │   ├── enums/
│   │   │   │   ├── timer_status.dart       — 6 FSM statuses
│   │   │   │   ├── timer_event.dart        — FSM events
│   │   │   │   └── session_outcome.dart    — completed/abandoned/inProgress
│   │   │   └── logic/
│   │   │       ├── timer_reducer.dart    — Pure (TimerState, TimerEvent) → TimerState
│   │   │       └── streak_calculator.dart — calculateCurrentStreak + sessionsPerDay (D2)
│   │   ├── application/
│   │   │   ├── timer_notifier.dart       — Riverpod notifier + session recording
│   │   │   ├── timer_session_providers.dart — Datasource/repo/session list providers (D2)
│   │   │   ├── session_stats_providers.dart — Computed stat providers (D2)
│   │   │   └── session_history_notifier.dart — History page state + date filters (D2)
│   │   ├── domain/
│   │   │   ├── repositories/timer_session_repository.dart — CRUD interface (D2)
│   │   │   └── services/session_export_service.dart — CSV/JSON export (D2)
│   │   ├── data/
│   │   │   ├── models/timer_session_model.dart — Hive model typeId=2 (D2)
│   │   │   ├── datasources/local_timer_session_datasource.dart — Hive box (D2)
│   │   │   └── timer_session_repository_impl.dart — Either-wrapped impl (D2)
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── timer_page.dart        — Main timer + FreeTierStats + nav buttons
│   │       │   ├── session_history_page.dart — Pro-gated history list (D2)
│   │       │   └── analytics_page.dart    — Pro-gated dashboard (D2)
│   │       └── widgets/
│   │           ├── timer_display.dart, timer_controls.dart, etc.
│   │           ├── free_tier_stats.dart    — Today/Week/Streak stats (D2)
│   │           ├── session_card.dart       — Session list card (D2)
│   │           ├── summary_cards.dart      — 2x2 stat grid (D2)
│   │           ├── daily_focus_chart.dart  — fl_chart bar chart (D2)
│   │           └── export_button.dart      — CSV/JSON export dialog (D2)
│   ├── settings/
│   │   ├── domain/    — UserSettings (freezed + sync fields), SettingsRepository interface
│   │   ├── application/ — SettingsNotifier
│   │   ├── data/      — SharedPrefsSettingsRepository
│   │   └── presentation/ — SettingsPage (+ACCOUNT section D4), DurationPicker, SettingsTile
│   ├── auth/            — (D4) InsForge authentication
│   │   ├── domain/      — AuthUser (Freezed), AuthRepository interface
│   │   ├── application/ — auth_notifier, auth_providers (injectable)
│   │   ├── data/        — insforge_auth_repository (JWT decode, error mapping)
│   │   └── presentation/ — SignInPage, AuthStatusChip
│   └── biometric/     — BLE scanner, HR service, HRV entities, debug page (Bio tier)
├── routing/app_router.dart                 — go_router: /, /settings, /biometric, /history, /analytics, /sign-in
└── main.dart                               — Bootstrap: platform, entitlement, Hive init, async init
```

### Dependency Rule (always enforced)
```
presentation → application → domain ← data
                                ↑
                    (domain never imports outward)
```

### Key Design Patterns
- **Pure functions** for state machines and data transforms (timer_reducer, buildIconSpec, renderIconPng, formatWindowTitle, buildTrayMenu, streak_calculator, session_export_service)
- **Interface + implementation** at platform boundaries (PlatformService, EntitlementService, TimerSessionRepository)
- **Freezed** for immutable entities with value equality (TimerState, UserSettings, TimerSession)
- **Riverpod** for reactive state + dependency injection
- **fpdart Either** for error paths in use cases
- **Dedup optimization** in reactive providers (skip render if spec unchanged)
- **Tier gating** via TierGate widget + canAccessProvider for feature access control
- **Sync-ready entities** with id, synced, createdAt, updatedAt, deviceId fields
- **Fire-and-forget side-effects** for session recording (never blocks timer, failures logged)
- **Silent data collection** pattern: record all tiers, gate visualization to Pro

### Flutter Path on This Machine
`B:/flutter/bin/flutter.bat`

---

## .agents/ Sub-Files Summary (for quick recall)

| File | Key Rules |
|---|---|
| modular-design.md | Dependencies inward. Feature isolation. Shared kernel = value objects + interfaces only. Split at 3+ files, 3+ consumers. |
| dry-principles.md | DRY = knowledge duplication, not code. Rule of Three. AHA: Avoid Hasty Abstractions. Duplication < wrong abstraction. |
| paradigms.md | OOP for entities/interfaces. Functional for state machines/transforms. Reactive for streams. Declarative for UI. Don't mix within one function. |
| security.md | Health data = PII. AES-256-GCM at rest. HTTPS + cert pinning. Never log biometrics. flutter_secure_storage for tokens. Pre-release checklist. |
| testing.md | 80-90% domain coverage. Unit < 1s. Mock all deps via interfaces. Integration = happy paths on device. Golden tests for custom painters only. |
| ci-cd.md | PR gate <5min. Staging <15min. Production <30min. Staged rollout. Secrets in CI env vars. Three-pipeline architecture. |
| error-handling.md | Either<Failure, T> for use cases. Sealed Failure types. Retry with backoff for network. Graceful degradation: timer always works. Never swallow errors. |
