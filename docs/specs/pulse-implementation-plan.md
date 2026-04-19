# PULSE MVP — Implementation Plan

## Overview
Build Phase 1 (MVP) of PULSE: an ultradian focus timer. The MVP delivers a 90-min focus / 20-min break timer with controls, session counting, customizable durations, and local settings persistence. No backend, no biometrics, no AI, no voice — those layer on in Phase 2+.

**Why timer-only MVP:** Research consensus is ruthless scope cuts. The timer IS the product. Ship it working, then layer the moat (AI recovery, biometrics, voice) on solid foundations. Every phase ends with a running, testable app.

**Platform strategy:** Scaffold for all platforms from the start (free). Develop/test on Windows desktop (your dev machine). Mobile adaptations are Phase 2+.

**Version control:** Jujutsu (jj) v0.40.0 in colocated mode with Git. All commits/pushes via `jj`, not raw `git`.

---

## Version Control: Jujutsu (jj) + NUL Mitigation

### Why Colocated Mode
Flutter tooling, CI services, and most dev tools expect a `.git/` directory. Colocated mode (`jj git init --colocate`) gives you jj's workflow while maintaining Git compatibility.

### The NUL Problem on Windows
**Two sources of `nul` files that break jj ↔ Git sync:**

1. **AI/shell tools creating literal `nul` files** — When bash commands redirect with `> nul` or `2> nul` in Git Bash/MSYS2, it creates a physical file named `nul` instead of discarding output. The correct null device in Git Bash is `/dev/null`.
2. **jj allows committing reserved device names** — Open bug [jj-vcs/jj#8985](https://github.com/jj-vcs/jj/issues/8985). jj doesn't block `nul`, `con`, `prn`, etc. Git rejects them on sync, causing `The path "nul" is invalid` errors. Can leave workspace in a "perma-stale" state.

### Three-Layer Defense

**Layer 1: `.gitignore` — prevent reserved names from ever being tracked**
```gitignore
# Windows reserved device names (prevent jj/git sync breakage)
nul
NUL
con
CON
prn
PRN
aux
AUX
com[1-9]
COM[1-9]
lpt[1-9]
LPT[1-9]
```

**Layer 2: Shell discipline — never redirect to bare `nul`**
All bash commands in this project MUST use `/dev/null` for output redirection, never `nul` or `NUL`. This applies to scripts, CI pipelines, and AI tool commands.

**Layer 3: Recovery procedure** (if a `nul` file slips through)
```powershell
# 1. Rename jj metadata temporarily
Rename-Item -Path .jj -NewName .jj.bak
# 2. Remove the offending file from git
git rm --cached nul 2>$null
git commit -m "fix: remove Windows reserved device name"
# 3. Re-initialize jj
Remove-Item -Path .jj.bak -Recurse -Force
jj git init --colocate
```

### jj Windows Configuration
```powershell
# EOL: keep jj and git in sync (both LF, no conversion)
jj config set --repo working-copy.eol-conversion "none"
git config core.autocrlf input

# PowerShell @ escaping: create alias for @ revset
jj config set --user revset-aliases.HEAD "@"
```

### jj Workflow Commands (replaces git in plan)
| Action | Command |
|--------|---------|
| Initialize | `jj git init --colocate` |
| Status | `jj status` |
| Describe (commit message) | `jj describe -m "message"` |
| Create new change | `jj new` |
| View log | `jj log` |
| Create bookmark (branch) | `jj bookmark create main -r @` |
| Push | `jj git push` |
| Diff | `jj diff` |

---

## Tech Stack (MVP)

| Category | Choice |
|----------|--------|
| Framework | Flutter (stable channel) |
| Language | Dart |
| State Management | Riverpod v2 + codegen (`@riverpod`, `Notifier`, `AsyncNotifier`) |
| Immutable Data | Freezed + json_serializable |
| Error Handling | fpdart (`Either<Failure, Success>`) |
| Routing | go_router |
| Local Persistence | SharedPreferences |
| Code Generation | build_runner |
| Testing | flutter_test + mocktail |

---

## Project Structure

```
pulse/
├── lib/
│   ├── main.dart                           # Entry: ProviderScope + PulseApp
│   ├── app.dart                            # MaterialApp.router + theme + GoRouter
│   │
│   ├── core/                               # ── Shared Kernel ──
│   │   ├── domain/
│   │   │   ├── value_objects/
│   │   │   │   ├── session_id.dart         # Typed UUID wrapper
│   │   │   │   └── duration_minutes.dart   # Validated int (1-240), returns Either
│   │   │   └── failures/
│   │   │       └── failure.dart            # Sealed Failure + StorageFailure, ValidationFailure
│   │   ├── constants/
│   │   │   └── timer_defaults.dart         # 90/20 defaults, min/max bounds
│   │   ├── utils/
│   │   │   └── either.dart                 # Re-export fpdart Either
│   │   └── theme/
│   │       ├── app_theme.dart              # ThemeData factory (light/dark)
│   │       ├── app_colors.dart             # Semantic color palette
│   │       └── app_typography.dart         # TextStyle definitions
│   │
│   ├── features/
│   │   ├── timer/                          # ── Timer Feature ──
│   │   │   ├── domain/
│   │   │   │   ├── entities/
│   │   │   │   │   └── timer_state.dart    # Freezed: status, remaining, durations, sessions
│   │   │   │   ├── enums/
│   │   │   │   │   ├── timer_status.dart   # idle|focusing|paused|breakTime|breakPaused|completed
│   │   │   │   │   └── timer_event.dart    # start|pause|resume|skip|tick|reset
│   │   │   │   ├── logic/
│   │   │   │   │   └── timer_reducer.dart  # Pure: (TimerState, TimerEvent) → TimerState
│   │   │   │   └── repositories/
│   │   │   │       └── timer_repository.dart
│   │   │   ├── application/
│   │   │   │   ├── timer_notifier.dart     # Notifier: manages ticker, delegates to reducer
│   │   │   │   └── providers.dart          # @riverpod declarations
│   │   │   ├── data/
│   │   │   │   └── timer_repository_impl.dart
│   │   │   └── presentation/
│   │   │       ├── pages/
│   │   │       │   └── timer_page.dart     # Main screen (ConsumerWidget)
│   │   │       └── widgets/
│   │   │           ├── timer_display.dart   # Circular progress + MM:SS
│   │   │           ├── timer_controls.dart  # Context-sensitive buttons
│   │   │           ├── session_counter.dart # "Session N"
│   │   │           └── phase_indicator.dart # Focus vs Break label
│   │   │
│   │   └── settings/                       # ── Settings Feature ──
│   │       ├── domain/
│   │       │   ├── entities/
│   │       │   │   └── user_settings.dart  # Freezed: focusMinutes, breakMinutes
│   │       │   └── repositories/
│   │       │       └── settings_repository.dart
│   │       ├── application/
│   │       │   ├── settings_notifier.dart  # AsyncNotifier: load/save settings
│   │       │   └── providers.dart
│   │       ├── data/
│   │       │   └── settings_repository_impl.dart  # SharedPreferences impl
│   │       └── presentation/
│   │           ├── pages/
│   │           │   └── settings_page.dart
│   │           └── widgets/
│   │               ├── duration_picker.dart
│   │               └── settings_tile.dart
│   │
│   └── routing/
│       └── app_router.dart                 # GoRouter: / → Timer, /settings → Settings
│
├── test/
│   ├── unit/
│   │   ├── timer/
│   │   │   ├── timer_reducer_test.dart     # Every state transition (~30 cases)
│   │   │   └── timer_state_test.dart
│   │   ├── settings/
│   │   │   └── user_settings_test.dart
│   │   └── core/
│   │       └── duration_minutes_test.dart
│   └── widget/
│       └── timer/
│           ├── timer_display_test.dart
│           ├── timer_controls_test.dart
│           └── timer_page_test.dart
│
├── pubspec.yaml
├── analysis_options.yaml
└── AGENTS.md (existing)
```

---

## Timer State Machine Design

### State Shape (Freezed)
```
TimerState:
  status:               TimerStatus   # idle|focusing|paused|breakTime|breakPaused|completed
  remainingSeconds:     int           # countdown in current phase
  focusDurationSeconds: int           # configured focus length
  breakDurationSeconds: int           # configured break length
  completedSessions:    int           # full cycles finished
```

### Transition Table

| State \ Event | start | pause | resume | skip | tick | reset |
|---|---|---|---|---|---|---|
| **idle** | focusing (r=focus) | — | — | — | — | — |
| **focusing** | — | paused | — | breakTime (r=break) | r-1; if 0→breakTime | idle (sessions=0) |
| **paused** | — | — | focusing | breakTime (r=break) | — | idle (sessions=0) |
| **breakTime** | — | breakPaused | — | idle (s+1) | r-1; if 0→completed (s+1) | idle (sessions=0) |
| **breakPaused** | — | — | breakTime | idle (s+1) | — | idle (sessions=0) |
| **completed** | focusing (r=focus) | — | — | — | — | idle (sessions=0) |

Key rules:
- **`tick` only fires in active states** (focusing, breakTime) — ignored elsewhere
- **`skip` during focus** → jump to break (work cut short)
- **`skip` during break** → cycle done (sessions++)
- **`reset` from anywhere** → idle with sessions zeroed
- **Session count increments** only when break finishes (natural or skip)
- **The reducer is a total function** — unhandled combos return current state unchanged

---

## Implementation Steps

### Step 0: Environment Setup

**Flutter SDK — install to `B:\flutter`** (your Dev Drive, same SSD as projects, ReFS-optimized for build I/O):
1. `git clone https://github.com/flutter/flutter.git -b stable B:\flutter`
2. Add `B:\flutter\bin` to User PATH (persistent): `setx PATH "%PATH%;B:\flutter\bin"`
3. Run `flutter doctor` to trigger first-time setup + Dart SDK download

**VS 2022 C++ Workload** — your VS 2022 at `E:\Visual-Studio` is missing the C++ desktop tools Flutter requires:
1. Open Visual Studio Installer (or run: `"C:\Program Files (x86)\Microsoft Visual Studio\Installer\vs_installer.exe"`)
2. Click "Modify" on Visual Studio Community 2022
3. Check **"Desktop development with C++"** workload
4. Ensure **"MSVC v143 - VS 2022 C++ x64/x86 build tools"** and **"Windows 10 SDK"** are selected (SDK 10.0.22621.0 already installed, just needs the MSVC tools)
5. Install

**Already present (no action needed):**
- Git v2.53.0
- Windows 10 SDK (10.0.22621.0)

**Verify:** `flutter doctor` — green checkmarks for Flutter, Windows desktop development, and VS 2022

### Step 1: Project Scaffolding
The project directory `b:\Ultradian_timer` already contains `AGENTS.md` and `.agents/`. We scaffold Flutter IN-PLACE around these existing files:
1. Run `flutter create --org com.pulse --project-name pulse b:\Ultradian_timer` — Flutter creates its structure around existing files without overwriting them
2. Verify `.agents/` and `AGENTS.md` survived (they will — `flutter create` only adds, never deletes)
3. Configure `pubspec.yaml` with all MVP dependencies:
   - **Runtime:** `flutter_riverpod`, `riverpod_annotation`, `go_router`, `shared_preferences`, `fpdart`, `freezed_annotation`, `json_annotation`
   - **Dev/codegen:** `riverpod_generator`, `freezed`, `json_serializable`, `build_runner`, `mocktail`, `custom_lint_rules` (optional)
4. Set up `analysis_options.yaml` with strict lints
5. Run `flutter pub get`
6. Initialize version control:
   ```powershell
   jj git init --colocate
   jj config set --repo working-copy.eol-conversion "none"
   git config core.autocrlf input
   jj describe -m "Initial Flutter scaffold"
   jj new
   ```
- **Verify:** `flutter run -d windows` shows default app, `flutter analyze` passes, `jj status` clean

### Step 2: Core Shared Kernel
1. Create `failure.dart` — sealed Failure with StorageFailure, ValidationFailure
2. Create `duration_minutes.dart` — validated value object returning Either
3. Create `session_id.dart` — typed UUID wrapper
4. Create `timer_defaults.dart` — constants (90/20, min/max bounds)
5. Create `either.dart` — fpdart re-export
6. Create theme files (app_colors, app_typography, app_theme)
7. Run `build_runner build` for freezed generation
- **Verify:** `flutter analyze` passes, code gen succeeds

### Step 3: Timer Domain Layer
1. Create `timer_status.dart` enum (6 values)
2. Create `timer_event.dart` enum (6 values)
3. Create `timer_state.dart` freezed class with `TimerState.initial()` factory
4. Create `timer_reducer.dart` — pure function implementing the transition table
5. Create `timer_repository.dart` interface + in-memory impl
- **Verify:** `flutter analyze` passes. Reducer is pure Dart, no Flutter imports.

### Step 4: Timer Application Layer
1. Create `timer_notifier.dart` — Riverpod `Notifier<TimerState>`
   - Manages `Timer.periodic(1 second)` for tick dispatch
   - Delegates all logic to `timerReducer`
   - Reads settings provider for durations on `start()`
   - Cancels ticker when leaving active states
2. Create `providers.dart` with `@riverpod` annotations
3. Run `build_runner build`
- **Verify:** `flutter analyze` passes

### Step 5: Timer Presentation Layer
1. Create `timer_page.dart` — ConsumerWidget composing all widgets
2. Create `timer_display.dart` — circular progress ring + MM:SS text
3. Create `timer_controls.dart` — context-sensitive buttons per status
4. Create `session_counter.dart` — "Session N" text
5. Create `phase_indicator.dart` — Focus/Break label with color
6. Create `app_router.dart` — GoRouter with / and /settings routes
7. Create `app.dart` — MaterialApp.router with theme
8. Update `main.dart` — ProviderScope + PulseApp
- **Verify:** `flutter run -d windows` — full timer UI works end-to-end

### Step 6: Settings Feature
1. Create `user_settings.dart` — freezed class with JSON serialization
2. Create `settings_repository.dart` interface + SharedPreferences impl
3. Create `settings_notifier.dart` — AsyncNotifier for load/save
4. Create `providers.dart` with `@riverpod` annotations
5. Create `settings_page.dart` + `duration_picker.dart` + `settings_tile.dart`
6. Wire timer notifier to read settings providers for durations
- **Verify:** Change focus to 25 min in settings, start timer → counts from 25:00. Restart app → settings persist.

### Step 7: Polish
1. Finalize theme — dark-first, large high-contrast timer numbers
2. Window behavior — default 400x600, min 300x500, title "PULSE"
3. Smooth progress ring animation (interpolate between ticks)
4. Phase transition cross-fade animation
5. Keyboard shortcuts: Space=pause/resume, Escape=reset, Enter=start
- **Verify:** Visual quality on Windows. Keyboard shortcuts work.

### Step 8: Tests
1. `timer_reducer_test.dart` — every transition table cell (~30 tests)
2. `timer_state_test.dart` — equality, copyWith, initial factory
3. `duration_minutes_test.dart` — validation edge cases
4. `user_settings_test.dart` — serialization, defaults, validation
5. `timer_display_test.dart` — renders correct MM:SS from seconds
6. `timer_controls_test.dart` — correct buttons visible per status
7. `timer_page_test.dart` — full cycle scenario with mocked notifier
- **Verify:** `flutter test` — all pass. `flutter test --coverage` — domain 100%.

---

## Verification Summary

| Step | Command | Success |
|------|---------|---------|
| 0 | `flutter doctor` | Windows desktop green |
| 1 | `flutter run -d windows` | Default app renders |
| 2 | `build_runner build && flutter analyze` | Zero warnings |
| 3 | `flutter analyze` | Domain compiles, pure Dart |
| 4 | `flutter analyze` | Application layer compiles |
| 5 | `flutter run -d windows` | Timer UI works, full cycle completable |
| 6 | `flutter run -d windows` | Settings persist, timer reads them |
| 7 | `flutter run -d windows` | Polished visuals, keyboard shortcuts |
| 8 | `flutter test --coverage` | All pass, domain >= 100% |

---

## Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| Timer drift (system sleep) | Use `Stopwatch` for elapsed time, not blind r-1 on each tick |
| Settings changed mid-session | Settings apply on NEXT `start()` only, not during active timer |
| SharedPreferences corruption | Return defaults + log warning on parse failure |
| build_runner slow | Run `build_runner watch` during dev, commit generated files |

---

## What's NOT in MVP (Phase 2+ Backlog)
- Supabase backend + auth
- Biometric integration (Synheart-Wear SDK)
- AI recovery protocols (InsForge AI Gateway)
- Voice narration (ElevenLabs TTS)
- Payments (RevenueCat)
- Cross-device sync
- Session history / statistics
- Mobile UI adaptations
- System tray notifications
