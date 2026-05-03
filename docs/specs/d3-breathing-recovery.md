# D3 -- Guided Breathing & Recovery: Implementation Spec

## Context

PULSE D1 (Foundation & Tier Scaffolding) and D2 (Session History & Analytics) are complete. 339 tests passing, 1 pre-existing fail. D3 adds guided breathing exercises (Pro tier), a recovery protocol selector, break-screen integration with pre/post transitions, and audio cues. This is the first feature that layers interactive content onto the break phase, transforming passive breaks into active recovery.

`FeatureFlag.breathingExercises` already exists mapped to `ProductTier.pro`. The `/breathing` route placeholder already exists as a comment in `app_router.dart:50`.

---

## Implementation Phases

### Phase 1: Breathing Domain (pure Dart, zero dependencies)

**New files:**

| # | File | Purpose |
|---|------|---------|
| 1 | `lib/features/breathing/domain/enums/breathing_phase_type.dart` | Enum: `inhale`, `holdFull`, `exhale`, `holdEmpty`. Each has a `label` getter. |
| 2 | `lib/features/breathing/domain/enums/breathing_status.dart` | Enum: `idle`, `inhaling`, `holdingFull`, `exhaling`, `holdingEmpty`, `paused`, `completed` |
| 3 | `lib/features/breathing/domain/enums/breathing_event.dart` | Enum: `start`, `tick`, `pause`, `resume`, `skipPhase`, `stop` |
| 4 | `lib/features/breathing/domain/enums/breathing_pattern_type.dart` | Enum: `boxBreathing`, `breathing478`, `resonanceBreathing`, `nasalReduced`, `custom`. Each carries `displayName`, `shortDescription`, `attribution` via getters. No trademarked names ("Resonance Breathing" not "Coherent Breathing"). |
| 5 | `lib/features/breathing/domain/entities/breathing_phase.dart` | Freezed: `{required BreathingPhaseType type, required int durationSeconds}`. Computed: `bool get isSkippable => durationSeconds == 0`. |
| 6 | `lib/features/breathing/domain/entities/breathing_pattern.dart` | Freezed: `{required BreathingPatternType type, required String name, required List<BreathingPhase> phases, required int defaultCycles, String? description, String? attribution}`. Computed: `cycleDurationSeconds`, `totalDurationSeconds`. |
| 7 | `lib/features/breathing/domain/entities/breathing_state.dart` | Freezed state for the breathing machine: `{required BreathingStatus status, required BreathingPattern pattern, required int currentCycle, required int totalCycles, required int currentPhaseIndex, required int phaseRemainingSeconds, required int totalElapsedSeconds, BreathingStatus? statusBeforePause}`. Computed: `currentPhase`, `phaseProgress` (0.0-1.0), `bool get isActive`. Factory: `BreathingState.initial(pattern, {cycles})`. |
| 8 | `lib/features/breathing/domain/logic/breathing_patterns.dart` | Top-level factory functions returning `BreathingPattern`: `boxBreathing({cycles=4})` (4-4-4-4), `breathing478({cycles=4})` (4-7-8-0), `resonanceBreathing({cycles=6})` (5-0-5-0), `nasalReduced({inhaleSec=3, exhaleSec=6, cycles=5})` (3-0-6-0). Each includes attribution string. |
| 9 | `lib/features/breathing/domain/logic/breathing_reducer.dart` | Pure function: `BreathingState breathingReducer(BreathingState state, BreathingEvent event)`. Follows `timer_reducer.dart` pattern exactly -- nested switch on status then event. Auto-skips zero-duration phases. Helper: `_nextActivePhaseIndex()` scans forward past zero-duration phases, signals cycle boundary. |

**Key design decisions:**
- `statusBeforePause` field in `BreathingState` tracks which active phase to resume to (avoids separate "paused-from-inhaling" states)
- Zero-duration phases are never entered -- reducer skips them via `_nextActivePhaseIndex`
- Reducer is a total function: unrecognized combinations return state unchanged

---

### Phase 2: Breathing Application (Riverpod notifier)

**New files:**

| # | File | Purpose |
|---|------|---------|
| 10 | `lib/features/breathing/application/breathing_notifier.dart` | `@Riverpod(keepAlive: true) class BreathingNotifier extends _$BreathingNotifier`. Manages `Timer.periodic(1s)` ticker with wall-clock anchoring (same drift-free approach as `TimerNotifier._onTick`). Public API: `startExercise(pattern, {cycles})`, `pause()`, `resume()`, `skipPhase()`, `stop()`. Fires audio cues as fire-and-forget side effects on phase transitions. |
| 11 | `lib/features/breathing/application/breathing_providers.dart` | `selectedBreathingPatternProvider` (default or user-selected), `isBreathingActiveProvider` (derived from notifier state). |

---

### Phase 3: Recovery Domain (pure Dart, zero dependencies)

**New files:**

| # | File | Purpose |
|---|------|---------|
| 12 | `lib/features/recovery/domain/enums/recovery_type.dart` | Enum: `fullBreathing` (5+ min), `shortBreathwork` (2-3 min), `microReset` (30-60s) |
| 13 | `lib/features/recovery/domain/entities/recovery_protocol.dart` | Freezed: `{required RecoveryType type, required String title, required String description, required int durationSeconds, BreathingPatternType? breathingPattern, int? breathingCycles}` |
| 14 | `lib/features/recovery/domain/entities/biometric_snapshot.dart` | Freezed placeholder for Bio tier (D7): `{required double avgRmssd, required double hrvTrend, required int sessionDurationMinutes}` |
| 15 | `lib/features/recovery/domain/logic/recovery_selector.dart` | Pure function: `RecoveryProtocol selectRecovery({required int hour, required int sessionCount, BiometricSnapshot? snapshot})`. Decision matrix without biometrics: first break -> microReset; morning+1-2 sessions -> resonance 3min; afternoon+1-3 -> box 5min; evening -> 4-7-8 5min; 4+ sessions -> resonance 2min; late night -> 4-7-8 3min. With biometrics (future): declining HRV -> 4-7-8 calming; stable -> resonance; improving -> microReset. |
| 16 | `lib/features/recovery/application/recovery_providers.dart` | `recommendedRecoveryProvider` -- watches `allTimerSessionsProvider`, counts today's sessions, calls `selectRecovery(hour: now.hour, sessionCount: todayCount)`. |

---

### Phase 4: Audio Cues (data layer)

**New dependency in `pubspec.yaml`:** `just_audio: ^0.9.40`, `just_audio_windows: ^0.2.2`

**New asset directory:** `assets/audio/` with 6 WAV files (200-600 Hz bells/bowls):
- `phase_inhale.wav`, `phase_exhale.wav`, `phase_hold.wav`
- `session_start.wav`, `session_complete.wav`, `wind_down.wav`

**New files:**

| # | File | Purpose |
|---|------|---------|
| 17 | `lib/features/breathing/data/services/audio_cue_service.dart` | Abstract interface: `initialize()`, `playPhaseTransition(from, to)`, `playSessionStart()`, `playSessionComplete()`, `playWindDownWarning()`, `setVolume(double)`, `dispose()` |
| 18 | `lib/features/breathing/data/services/just_audio_cue_service.dart` | Implementation using `just_audio`. Pre-loads all players on `initialize()`. Pools 2-3 `AudioPlayer` instances. Checks `UserSettings.audioEnabled` before playing. WAV format for low latency. |
| 19 | `lib/features/breathing/data/services/noop_audio_cue_service.dart` | No-op implementation for tests. |
| 20 | `lib/features/breathing/application/audio_providers.dart` | `audioCueServiceProvider` (keepAlive, throws if not overridden -- same pattern as `localTimerSessionDatasourceProvider`). |

---

### Phase 5: Settings Integration

**Modified file:** `lib/features/settings/domain/entities/user_settings.dart`

Add 6 new fields (all with `@Default` for backward compatibility):
```
@Default(true) bool audioEnabled
@Default(true) bool visualCuesEnabled
@Default(0.7) double audioVolume           // 0.0-1.0
@Default(120) int windDownSeconds          // 0-300, 0=disabled
@Default(60) int rampUpSeconds             // 0-180, 0=disabled
@Default(null) String? preferredBreathingPattern  // BreathingPatternType.name or null=auto
```

**Modified file:** `lib/features/settings/presentation/pages/settings_page.dart`

Add "Breathing & Audio" section:
- Toggle: Audio cues
- Toggle: Visual cues
- Soft warning text if both disabled: "All breathing cues are off. You won't receive guidance during sessions." (non-blocking, informational only)
- Slider: Audio volume
- Dropdown: Preferred pattern (Auto-recommend / Box / 4-7-8 / Resonance / Nasal Reduced)
- Slider: Wind-down duration (0-5 min, labeled "Off" at 0)
- Slider: Ramp-up duration (0-3 min, labeled "Off" at 0)

**Run `build_runner`** to regenerate `.freezed.dart` and `.g.dart` for UserSettings.

---

### Phase 6: Breathing Presentation

**Modified file:** `lib/core/theme/app_colors.dart`

Add 3 breathing colors (teal family with luminosity shifts):
```dart
// Breathing phases -- teal family
static const Color breathingInhale = Color(0xFF5EDDD4);  // brighter teal
static const Color breathingHold = Color(0xFF45B7AA);     // muted teal
static const Color breathingExhale = Color(0xFF3EBDB4);   // deeper teal
```

**New files:**

| # | File | Purpose |
|---|------|---------|
| 21 | `lib/features/breathing/presentation/pages/breathing_page.dart` | ConsumerWidget with CallbackShortcuts (Space=pause/resume, Escape=stop). Layout: top=cycle counter ("Cycle 2 of 4"), center=BreathingCircle with phase label+countdown inside, bottom=controls+pattern name+attribution. Back button -> `context.go('/')`. |
| 22 | `lib/features/breathing/presentation/widgets/breathing_circle.dart` | StatefulWidget with `SingleTickerProviderStateMixin`. AnimationController drives CustomPainter at 60fps. Circle scales 0.6->1.0 on inhale, holds, contracts 1.0->0.6 on exhale. Glow via `MaskFilter.blur(BlurStyle.normal, sigma)` with sigma pulsing 2-6. Color shifts per phase (breathingInhale/Hold/Exhale). `RepaintBoundary` wraps for perf. Receives status, phaseProgress, phaseLabel, phaseRemainingSeconds via constructor (dumb widget). |
| 23 | `lib/features/breathing/presentation/widgets/breathing_controls.dart` | Dumb StatelessWidget. Callbacks: onPause, onResume, onSkipPhase, onStop. Shows Pause vs Resume based on status. Stop always visible. Skip = subtle text button. Follows `timer_controls.dart` pattern. |
| 24 | `lib/features/breathing/presentation/widgets/pattern_selector.dart` | Grid of 4 built-in patterns. Each card: name, timing summary ("4-4-4-4"), description, attribution footnote. Tap starts exercise with that pattern. |
| 25 | `lib/features/breathing/presentation/widgets/technique_attribution.dart` | Reusable widget. One-line attribution text + expandable "About this technique" section (collapsed by default). No external links. |
| 26 | `lib/features/breathing/presentation/widgets/phase_flash_border.dart` | Visual cue: subtle border glow that flashes on phase transitions. TweenAnimationBuilder with BoxDecoration glow. Respects `visualCuesEnabled` setting. |
| 27 | `lib/features/breathing/presentation/widgets/cycle_progress_indicator.dart` | Shows "Cycle 2 of 4" with dot indicators or text. |

---

### Phase 7: Break Screen Integration

**New files:**

| # | File | Purpose |
|---|------|---------|
| 28 | `lib/features/timer/presentation/widgets/wind_down_overlay.dart` | ConsumerWidget. Activates when `status == focusing && remainingSeconds <= windDownSeconds`. Subtle border glow transition (orange->teal gradient). Optional soft warning chime via audio service. Self-managing visibility. |
| 29 | `lib/features/timer/presentation/widgets/break_breathing_prompt.dart` | ConsumerStatefulWidget. Shows 2-3s after break starts as a bottom-sheet card. Reads `recommendedRecoveryProvider` for suggestion. "Start Breathing" button navigates to `/breathing`. "Not now" text button immediately visible. Auto-collapses after 15s. Tracks dismissals via `breakPromptDismissCountProvider` -- 3+ dismissals = stop showing for rest of day. Only shows for Pro+ (checks `canAccessProvider(FeatureFlag.breathingExercises)`). |
| 30 | `lib/features/timer/presentation/widgets/ramp_up_overlay.dart` | ConsumerStatefulWidget. Activates on `status == completed`. Shows intention prompt ("What will you focus on?") with gentle countdown (from `rampUpSeconds`). "Skip" button calls `notifier.start()`. Purely presentational -- no timer state changes. |
| 31 | `lib/core/providers/break_prompt_providers.dart` | `BreakPromptDismissCount` notifier (keepAlive). Methods: `dismiss()`, `resetForNewDay()`. Lives in core/providers/ to bridge timer and breathing features without cross-feature imports. |

**Modified file:** `lib/features/timer/presentation/pages/timer_page.dart`

Changes to the Stack children:
1. Add `WindDownOverlay()` -- self-manages visibility based on timer state
2. Add `BreakBreathingPrompt()` -- self-manages visibility based on break status
3. Add `RampUpOverlay()` -- self-manages visibility based on completed status
4. Add breathing nav button to top-right Row:
```dart
IconButton(
  icon: const Icon(Icons.air_rounded),
  tooltip: 'Breathing Exercises',
  onPressed: () => context.go('/breathing'),
),
```

**Modified file:** `lib/routing/app_router.dart`

Replace the comment on line 50 with:
```dart
GoRoute(
  path: '/breathing',
  builder: (context, state) => const TierGate(
    feature: FeatureFlag.breathingExercises,
    child: BreathingPage(),
  ),
),
```

**Modified file:** `lib/main.dart`

Add to initialization:
1. `final audioCueService = JustAudioCueService();`
2. `await audioCueService.initialize();`
3. Add `audioCueServiceProvider.overrideWithValue(audioCueService)` to ProviderScope overrides

**Modified file:** `pubspec.yaml`

Add dependencies and asset directory:
```yaml
dependencies:
  just_audio: ^0.9.40
  just_audio_windows: ^0.2.2

flutter:
  assets:
    - assets/audio/
```

---

## Test Strategy

### Pure Domain Tests (zero mocks)

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/breathing/domain/logic/breathing_reducer_test.dart` | ~40 | Every status x event combination. Zero-duration phase skipping. Cycle transitions. Full exercise completion. Pattern-specific tests (4-7-8 skips holdEmpty, resonance skips both holds). Pause/resume preserves statusBeforePause. |
| `test/features/breathing/domain/logic/breathing_patterns_test.dart` | ~12 | Each pattern has correct phases, durations, cycles. cycleDurationSeconds computed correctly. Custom pattern construction. Attribution strings present. |
| `test/features/breathing/domain/entities/breathing_state_test.dart` | ~8 | initial() factory, computed getters (currentPhase, phaseProgress, isActive), equality, copyWith. |
| `test/features/recovery/domain/logic/recovery_selector_test.dart` | ~30 | 6 time-of-day buckets x 5 session counts (without biometrics). 3 HRV trend ranges x 3 time buckets (with biometrics). Edge cases: sessionCount=0, hour=0, hour=23, null snapshot. |
| `test/features/recovery/domain/entities/recovery_protocol_test.dart` | ~4 | Field storage, equality, JSON roundtrip. |

### Application Layer Tests (ProviderContainer + mocks)

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/breathing/application/breathing_notifier_test.dart` | ~10 | Start/pause/resume lifecycle. Stop mid-exercise. Timer creation/cleanup. Fire-and-forget audio (mock AudioCueService). State transitions match reducer. Wall-clock anchoring. |
| `test/features/breathing/data/services/audio_cue_service_test.dart` | ~6 | Correct asset plays per phase. Respects audioEnabled. Volume control. Graceful on missing asset. |

### Widget Tests (ProviderScope overrides)

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/breathing/presentation/widgets/breathing_circle_test.dart` | ~5 | RepaintBoundary present. Phase label correct. Countdown displays. Color changes by phase. |
| `test/features/breathing/presentation/pages/breathing_page_test.dart` | ~5 | Full page render. Controls visible. Pattern name shown. Tier gating (free vs pro). |
| `test/features/timer/presentation/widgets/break_breathing_prompt_test.dart` | ~6 | Shows after delay. "Not now" visible. Auto-collapse 15s. 3-strike dismiss rule. Navigates to /breathing. Hidden for free tier. |
| `test/features/timer/presentation/widgets/wind_down_overlay_test.dart` | ~4 | Activates at threshold. Hidden during break. Respects windDownSeconds=0. |
| `test/features/timer/presentation/widgets/ramp_up_overlay_test.dart` | ~4 | Activates on completed. Skip calls start(). Respects rampUpSeconds=0. |

### Settings Tests

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/settings/domain/entities/user_settings_test.dart` | +6 | New fields default correctly. copyWith works. JSON roundtrip with new fields. Missing keys deserialize to defaults. |

**Estimated total: ~140 new tests across 12 test files.**

---

## File Inventory Summary

| Category | New Files | Modified Files |
|----------|-----------|---------------|
| Breathing domain | 9 | 0 |
| Breathing application | 3 | 0 |
| Breathing data/audio | 3 | 0 |
| Breathing presentation | 7 | 0 |
| Recovery domain | 4 | 0 |
| Recovery application | 1 | 0 |
| Break integration | 4 | 0 |
| Audio assets | 6 | 0 |
| Tests | 12 | 1 |
| Modified existing | 0 | 6 |
| **Total** | **~49** | **7** |

**Modified files:** `user_settings.dart`, `app_router.dart`, `main.dart`, `timer_page.dart`, `app_colors.dart`, `pubspec.yaml`, `user_settings_test.dart`

---

## Verification

After implementation, run:

1. `B:\flutter\bin\flutter.bat pub run build_runner build --delete-conflicting-outputs` -- Freezed/Riverpod codegen
2. `B:\flutter\bin\flutter.bat analyze` -- zero new issues
3. `B:\flutter\bin\flutter.bat test` -- all ~479 tests pass (339 existing + ~140 new)
4. `B:\flutter\bin\flutter.bat build windows` -- compiles cleanly
5. Manual verification on Windows:
   - Pattern selector shows 4 patterns with attribution
   - Box breathing animates at 60fps (expand/hold/contract/hold cycle = 16s)
   - 4-7-8 skips holdEmpty phase automatically
   - Resonance skips both holds (smooth 5s in / 5s out)
   - Pause/resume works mid-exercise
   - Audio cues play on phase transitions (bells)
   - Wind-down overlay appears in last 2 min of focus
   - Break breathing prompt appears 2-3s into break, auto-collapses at 15s
   - "Not now" 3x stops prompting
   - Ramp-up overlay shows on break completion
   - Settings: audio/visual toggles, volume slider, wind-down/ramp-up sliders
   - Free tier: no breathing prompt, /breathing shows upgrade prompt
   - Pro tier: full access
6. `powershell -ExecutionPolicy Bypass -File .agents/enforce.ps1` -- all gates pass

---

## Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| Breathing circle animation perf | High | RepaintBoundary isolation. Modest glow sigma (2-6). Profile early with DevTools. Fallback: simpler animation without blur. |
| just_audio Windows latency | Medium | Pre-load all players on init. WAV format (no decode). Pool 2-3 AudioPlayer instances. Fallback: visual-only cues. |
| UserSettings migration | Low | All new fields have @Default values. Missing keys deserialize cleanly. |
| Timer page complexity | Medium | Each overlay is self-contained ConsumerStatefulWidget. TimerPage just places them in Stack. Extract TimerPageOverlays composite if needed. |
| Feature cross-contamination | High | Breathing and recovery have NO imports from timer. Communication via core/providers/ only. Enforcement gate 4 catches violations. |
| Break prompt UX annoyance | Medium | 2-3s delay. "Not now" immediately visible. 15s auto-collapse. 3-strike rule. Configurable wind-down=0 disables entirely. |
