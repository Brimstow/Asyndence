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

## Current State (as of 2026-04-26)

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
  - idle → returns spec (dimmed, progress=0, shows "90")
  - focusing → orange arc, not dimmed
  - paused → orange arc, dimmed
  - breakTime → teal arc, not dimmed
  - breakPaused → teal arc, dimmed
  - completed → returns null (restore static icon)
  - displayText: minutes if ≥60s ("90"), else ":SS" format (":09")
  - progress = 1.0 - (remainingSeconds / totalSeconds) [fraction elapsed]
- `dynamic_icon_renderer.dart` — dart:ui Canvas: spec → 32x32 PNG
  - Dark background, track ring, progress arc, centered text
  - Dimmed arc at 40% opacity
- `windows_icon_ffi.dart` — Win32 FFI bindings
  - FindWindowW, SendMessageW/WM_SETICON, LoadImageW, DestroyIcon
  - wrapPngInIco() — PNG → ICO format converter
- `windows_platform_service.dart` — Full implementation
  - updateDynamicIcon: PNG → ICO → temp file → LoadImageW → WM_SETICON
  - clearDynamicIcon: restore original icon from exe
  - GDI handle cleanup (destroy old after setting new)
- `platform_providers.dart` — Reactive sync with dedup optimization
  - Tracks lastIconSpec, skips render if unchanged
- Interface: `platform_service.dart` has updateDynamicIcon + clearDynamicIcon
- Noop: `noop_platform_service.dart` has empty stubs

**macOS & Linux Platform Integration (Phase 1 — COMPLETED)**
- `linux_platform_service.dart` — Full Linux desktop integration
  - Tray icon/tooltip/menu via tray_manager + window title via window_manager
  - Taskbar progress + dynamic dock icon = intentional no-ops (no standard Linux API)
  - TrayListener: left-click shows/focuses window, right-click opens context menu
- `macos_platform_service.dart` — Full macOS desktop integration
  - Tray + window title via tray_manager/window_manager (cross-platform)
  - Dynamic dock icon via MethodChannel `com.pulse.platform/dock_icon`
    - `updateDockIcon` — sends raw PNG bytes to Swift
    - `clearDockIcon` — restores default dock icon
  - Taskbar progress = no-op (deferred)
  - Errors caught + logged, never rethrown (reactive sync safety)
- `macos/Runner/AppDelegate.swift` — MethodChannel stub registered
  - `applicationDidFinishLaunching` registers handler on `com.pulse.platform/dock_icon`
  - `updateDockIcon` / `clearDockIcon` stubs with TODO comments for NSDockTile impl
  - Requires Mac to compile; TODOs document exact NSImage → NSDockTile steps
- `main.dart` — Platform routing: Windows/macOS/Linux each get their service
  - `window_manager.ensureInitialized()` now runs on all 3 desktop platforms
  - Fallback: NoopPlatformService for mobile/web/unknown
- `assets/app_icon.png` — 32x32 PNG tray icon for macOS/Linux (from xcassets)
- `pubspec.yaml` — Added `assets/app_icon.png` to asset bundle

### Test Count: 133 tests passing

- timer_reducer: 32 tests
- icon_render_spec: 18 tests
- dynamic_icon_renderer: 7 tests
- windows_icon_ffi (ICO builder): 8 tests
- timer_title_formatter: 7 tests
- tray_menu_builder: 7 tests
- time_format: 8 tests
- duration_minutes: 7 tests
- user_settings: 8 tests
- timer_state: 6 tests (incl. copyWith)
- timer_controls: 6 tests
- timer_display: 4 tests
- macos_platform_service: 6 tests (MethodChannel contract + error handling + no-ops)
- linux_platform_service: 4 tests (no-op verification)

### Dependencies
```yaml
flutter_riverpod: ^2.6.1
riverpod_annotation: ^2.6.1
freezed_annotation: ^3.0.0
go_router: ^15.1.2
shared_preferences: ^2.5.3
fpdart: ^1.1.0
window_manager: ^0.5.1
windows_taskbar: ^1.1.2
tray_manager: ^0.5.2
ffi: ^2.1.3
```

---

## Remaining Phases / Roadmap

### Phase 1: macOS & Linux Platform Integration
**Status: COMPLETED (2026-04-26)**

- macOS: `MacosPlatformService` with MethodChannel for NSDockTile dock icon
  - Swift AppDelegate stub with TODO comments (needs Mac to compile + test)
  - Tray + window title working via cross-platform packages
- Linux: `LinuxPlatformService` with tray/tooltip/window title
  - Dynamic dock icon = intentional no-op (no standard API)
- main.dart: Platform routing for Windows/macOS/Linux + NoopPlatformService fallback
- window_manager.ensureInitialized() runs on all 3 desktop platforms
- 10 new tests (6 macOS MethodChannel contract, 4 Linux no-op verification)

### Phase 2: Biometric Integration (Synheart-Wear)
**Status: Specified in .agents/ docs, not started**

- Interface already defined: `BiometricProvider` (readings stream, start/stop session)
- Implementation: `SynheartBiometricProvider` via BLE/SDK
- HRV trend classification: crashed/declining/stable/rising
- Intensity classifier: `(HrvReading[]) → IntensityLevel`
- Data flow: watch → phone → backend (encrypted)
- Security: AES-256-GCM at rest, HTTPS + cert pinning in transit
- Never log biometric readings (PII)
- Must degrade gracefully: timer works without watch

### Phase 3: AI Recovery Prescriptions
**Status: Specified in .agents/ docs, not started**

- AI service interface: generate recovery based on biometric snapshot
- InsForge AI Gateway integration (API key in CI env var, never in source)
- ElevenLabs TTS for voice guidance (key on backend only)
- Recovery protocol selector: `(BiometricSnapshot, TimeOfDay, SessionCount) → RecoveryProtocol`
- Recovery types: fullNsdr, shortBreathwork, microReset
- AI output is non-deterministic — test input/parse/error-handling, not content
- Degradation: fall back to default protocol, text-only if TTS unavailable

### Phase 4: Cross-Device Sync
**Status: Specified in .agents/ docs, not started**

- InsForge Realtime WebSocket for session transfer
- Desktop idle → offer transfer to mobile
- Mobile receives session state, continues timer
- Mock WebSocket for testing; test timeout behavior
- Sync queue when offline, resync on reconnect

### Phase 5: Payment & Monetization
**Status: Specified in .agents/ docs, not started**

- RevenueCat integration (public key acceptable in source)
- Paywall before premium features
- Subscription purchase flow (test with mock server, never production API)
- Integration test: paywall → purchase → premium unlocks

### Phase 6: CI/CD Pipeline Setup
**Status: Guidelines in .agents/ci-cd.md, not implemented**

- Three pipelines: PR Quality Gate (<5min), Staging (<15min), Production (<30min)
- PR gate: format, analyze, test, coverage threshold, dependency scan
- Staging: + integration tests, signed debug build, Firebase App Distribution
- Production: + security scan, obfuscated build, staged rollout (5%→25%→100%)
- Branch strategy: feature/* → develop → staging → main
- Secrets in CI encrypted variables, injected via --dart-define
- Post-deploy: monitor crash rate (alert at 0.5%, halt at 1%)

### Phase 7: Security Hardening
**Status: Guidelines in .agents/security.md, partially addressed**

- [x] No hardcoded secrets in current code
- [ ] flutter_secure_storage for tokens
- [ ] Certificate pinning for API endpoints
- [ ] --obfuscate in release builds
- [ ] Debug logging disabled in release
- [ ] App masked in task switcher
- [ ] Pre-release security checklist (in security.md)

### Phase 8: Visual Polish & Golden Tests
**Status: Partial**

- Custom painters (_RingPainter, dynamic icon renderer) are candidates for golden tests
- Set FLUTTER_TEST_FONT in CI for cross-platform consistency
- Design system components: extract into shared package if/when needed
- Breathing circle animation for recovery (not yet built)

---

## Architecture Reference

### File Structure
```
lib/
├── core/
│   ├── constants/timer_defaults.dart       — Default 90/20 durations
│   ├── domain/
│   │   ├── failures/failure.dart           — Sealed Failure types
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
│   ├── theme/                              — AppColors, AppTheme, AppTypography
│   └── utils/                              — time_format, either helpers
├── features/
│   ├── timer/
│   │   ├── domain/    — TimerState (freezed), TimerStatus, TimerEvent, timer_reducer
│   │   ├── application/ — TimerNotifier (Riverpod)
│   │   ├── data/      — TimerRepositoryImpl
│   │   └── presentation/ — TimerPage, TimerDisplay, TimerControls, PhaseIndicator, SessionCounter
│   └── settings/
│       ├── domain/    — UserSettings (freezed), SettingsRepository interface
│       ├── application/ — SettingsNotifier
│       ├── data/      — SharedPrefsSettingsRepository
│       └── presentation/ — SettingsPage, DurationPicker, SettingsTile
├── routing/app_router.dart                 — go_router config
└── main.dart                               — Bootstrap: platform detection, async init
```

### Dependency Rule (always enforced)
```
presentation → application → domain ← data
                                ↑
                    (domain never imports outward)
```

### Key Design Patterns
- **Pure functions** for state machines and data transforms (timer_reducer, buildIconSpec, renderIconPng, formatWindowTitle, buildTrayMenu)
- **Interface + implementation** at platform boundaries (PlatformService)
- **Freezed** for immutable entities with value equality (TimerState, UserSettings)
- **Riverpod** for reactive state + dependency injection
- **fpdart Either** for error paths in use cases
- **Dedup optimization** in reactive providers (skip render if spec unchanged)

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
