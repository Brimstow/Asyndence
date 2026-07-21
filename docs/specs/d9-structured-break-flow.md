# D9 -- Structured Break Flow: Automatic Phase Sequencing

## Context

PULSE D1–D7 are complete. The current break flow requires manual user interaction (a "Start Breathing" / "Not Now" popup) to begin a breathing exercise during break. This creates a jarring transition that contradicts the ultradian rhythm's need for smooth sympathetic↔parasympathetic shifts.

Research (Kleitman BRAC, Ericsson deliberate practice, Huberman Lab breathwork, Brain.fm Focus Loop) confirms that **transition periods between cognitive states are neurologically necessary**. The prefrontal cortex needs a ramp-down (wind-down) to exit sympathetic focus mode and a ramp-up to re-enter it. Breathing exercises bridge these states by actively regulating the autonomic nervous system.

**Design decision (confirmed):** The structured break IS the sum of three phases — wind-down + breathing + ramp-up. The traditional free break (20-minute countdown) remains available as an alternative mode.

---

## Proposed Flow

### Structured Break (default)
```
Focus (90 min) → Wind Down → Breathing → Ramp Up → Focus (90 min)
                    ⏱              ⏱           ⏱
              auto-transition  auto-transition  auto-transition
```
Every arrow is automatic. No popups, no user choice. Total break = windDownSeconds + breathingPattern.totalDurationSeconds + rampUpSeconds.

### Free Break (alternative option)
```
Focus (90 min) → Free Break (20 min countdown) → Completed → Focus
```
Current behavior, unchanged.

---

## Implementation Phases

### Phase 1: Domain — Break Phase Enum & Timer State Extension

**Modified file:** `lib/features/timer/domain/enums/timer_status.dart`

Add two new statuses:
```dart
enum TimerStatus {
  idle,
  focusing,
  paused,
  windDown,       // NEW: wind-down countdown running
  breakTime,      // existing: free break countdown OR structured breathing
  breakPaused,
  rampUp,         // NEW: ramp-up countdown running
  completed,
}
```

`windDown` and `rampUp` are active ticker states (like `focusing` and `breakTime`). The ticker runs during these phases. The user can pause them (transitioning to `paused` with a `statusBeforePause` field to track which active state to resume to).

**New file:** `lib/features/timer/domain/enums/break_phase.dart`

```dart
/// Sub-phase of the break period. Only meaningful when
/// TimerStatus == breakTime and breakMode == structured.
enum BreakPhase {
  /// Wind-down countdown before breathing.
  windDown,

  /// Active breathing exercise (driven by BreathingNotifier).
  breathing,

  /// Ramp-up countdown after breathing.
  rampUp,

  /// Traditional free-break countdown (no breathing).
  freeBreak,
}
```

**New file:** `lib/features/timer/domain/enums/break_mode.dart`

```dart
/// How the user wants breaks to behave.
enum BreakMode {
  /// Structured: Wind Down → Breathing → Ramp Up (automatic).
  structured,

  /// Free: Traditional countdown, no breathing guidance.
  free,
}
```

**Modified file:** `lib/features/timer/domain/enums/timer_event.dart`

Add one new event:
```dart
enum TimerEvent {
  start,
  pause,
  resume,
  skip,
  tick,
  reset,
  phaseComplete,  // NEW: break sub-phase completed, advance to next
}
```

`phaseComplete` is dispatched when:
- Wind-down countdown reaches 0 → advance to breathing
- Breathing exercise completes → advance to ramp-up
- Ramp-up countdown reaches 0 → advance to focusing (or completed)

**Modified file:** `lib/features/timer/domain/entities/timer_state.dart`

Add three new fields:
```dart
@freezed
abstract class TimerState with _$TimerState {
  const factory TimerState({
    required TimerStatus status,
    required int remainingSeconds,
    required int focusDurationSeconds,
    required int breakDurationSeconds,
    required int completedSessions,

    // NEW: Structured break fields
    BreakPhase? breakPhase,
    BreakMode breakMode = BreakMode.structured,
    TimerStatus? statusBeforePause,  // which active state to resume to
  }) = _TimerState;
}
```

- `breakPhase`: Only meaningful when `status == breakTime`. Indicates which sub-phase of structured break is active.
- `breakMode`: Whether the user configured structured or free breaks. Determines reducer behavior on focus→break transition.
- `statusBeforePause`: When paused, remembers whether we were in `focusing`, `windDown`, `breakTime`, or `rampUp` so resume returns to the correct state. This replaces the current hard-coded `paused→focusing` and `breakPaused→breakTime` logic.

---

### Phase 2: Domain — Reducer Extension

**Modified file:** `lib/features/timer/domain/logic/timer_reducer.dart`

The reducer gains handlers for `windDown`, `rampUp`, and `phaseComplete`:

#### `_reduceFocusing` changes
When focus countdown ends (`tick` with `remainingSeconds <= 1`):
- If `breakMode == structured`: transition to `windDown` with `remainingSeconds = windDownSeconds` (from settings, passed via state or lookup)
- If `breakMode == free`: transition to `breakTime` with `remainingSeconds = breakDurationSeconds` (current behavior, unchanged)

**Note:** The reducer is pure and has no access to settings. The wind-down/ramp-up durations are passed via `TimerState` fields added in Phase 1 (see below).

Add to `TimerState`:
```dart
int windDownSeconds,   // from settings, snapshotted at session start
int rampUpSeconds,     // from settings, snapshotted at session start
```

These are set when `TimerState.initial()` is called and remain fixed for the session.

#### New `_reduceWindDown`
```dart
TimerState _reduceWindDown(TimerState state, TimerEvent event) => switch (event) {
  TimerEvent.pause => state.copyWith(
    status: TimerStatus.paused,
    statusBeforePause: TimerStatus.windDown,
  ),
  TimerEvent.skip => _transitionToNextBreakPhase(state),  // skip wind-down, go to breathing
  TimerEvent.tick => state.remainingSeconds <= 1
    ? _transitionToNextBreakPhase(state)  // wind-down done → breathing
    : state.copyWith(remainingSeconds: state.remainingSeconds - 1),
  TimerEvent.reset => _resetToIdle(state),
  _ => state,
};
```

#### New `_reduceRampUp`
```dart
TimerState _reduceRampUp(TimerState state, TimerEvent event) => switch (event) {
  TimerEvent.pause => state.copyWith(
    status: TimerStatus.paused,
    statusBeforePause: TimerStatus.rampUp,
  ),
  TimerEvent.skip => _transitionToFocus(state),  // skip ramp-up, go to focus
  TimerEvent.tick => state.remainingSeconds <= 1
    ? _transitionToFocus(state)  // ramp-up done → focus
    : state.copyWith(remainingSeconds: state.remainingSeconds - 1),
  TimerEvent.reset => _resetToIdle(state),
  _ => state,
};
```

#### Modified `_reduceBreakTime` (structured breathing phase)
When `breakPhase == breathing`:
- `tick` is a no-op (breathing has its own notifier/ticker)
- `phaseComplete` → transition to `rampUp` with `remainingSeconds = rampUpSeconds`
- `pause` → `breakPaused` (pauses both timer and breathing)
- `skip` → skip breathing, go to rampUp or directly to focusing

When `breakPhase == freeBreak`:
- Current behavior unchanged (tick decrements, end → completed)

#### Modified `_reducePaused`
Use `statusBeforePause` to determine resume target:
```dart
TimerEvent.resume => state.copyWith(
  status: state.statusBeforePause ?? TimerStatus.focusing,
  statusBeforePause: null,
),
```

#### New `_transitionToNextBreakPhase`
```dart
TimerState _transitionToNextBreakPhase(TimerState state) => switch (state.breakPhase) {
  BreakPhase.windDown => state.copyWith(
    status: TimerStatus.breakTime,
    breakPhase: BreakPhase.breathing,
    remainingSeconds: 0,  // breathing has its own timer
  ),
  _ => _transitionToFocus(state),  // fallback
};
```

#### New `_transitionToFocus`
```dart
TimerState _transitionToFocus(TimerState state) => state.copyWith(
  status: TimerStatus.focusing,
  remainingSeconds: state.focusDurationSeconds,
  breakPhase: null,
);
```

**Key design decision:** The `phaseComplete` event bridges the breathing notifier completion back to the timer reducer. The timer notifier (not the reducer) is responsible for dispatching this event when the breathing notifier reaches `BreathingStatus.completed`.

---

### Phase 3: Application — Timer Notifier & Breathing Bridge

**Modified file:** `lib/features/timer/application/timer_notifier.dart`

Changes:
1. `start()` snapshots `windDownSeconds`, `rampUpSeconds`, and `breakMode` from settings into `TimerState`
2. `_syncTicker` updated: `windDown` and `rampUp` are active ticker states
3. `_dispatch` watches for status transitions that require side effects:
   - `focusing → windDown`: play wind-down audio chime
   - `windDown → breakTime(breathing)`: auto-start breathing exercise
   - `breakTime(breathing) → rampUp`: breathing completed (dispatched via bridge)
   - `rampUp → focusing`: play session start chime, auto-start focus
4. `pause()` / `resume()` updated to handle `windDown`/`rampUp` pause/resume via `statusBeforePause`

**New file:** `lib/core/providers/break_phase_bridge_providers.dart`

Bridges the breathing notifier completion to the timer notifier without cross-feature imports:

```dart
/// Watches the BreathingNotifier and dispatches `phaseComplete` to the
/// TimerNotifier when a structured breathing exercise finishes.
///
/// Only active when the timer is in breakTime + breakPhase == breathing.
@riverpod
void breakPhaseBridge(BreakPhaseBridgeRef ref) {
  final timerState = ref.watch(timerNotifierProvider);
  final breathingState = ref.watch(breathingNotifierProvider);

  // Only bridge when timer is in structured breathing phase
  if (timerState.status != TimerStatus.breakTime) return;
  if (timerState.breakPhase != BreakPhase.breathing) return;

  // When breathing completes, advance the timer to ramp-up
  if (breathingState.status == BreathingStatus.completed) {
    ref.read(timerNotifierProvider.notifier).phaseComplete();
  }
}
```

This provider is watched by the `TimerPage` so it stays alive during the break period.

**Modified file:** `lib/features/timer/application/timer_notifier.dart`

Add public method:
```dart
void phaseComplete() => _dispatch(TimerEvent.phaseComplete);
```

The notifier's `_dispatch` method also handles the auto-start breathing side effect:
```dart
// In _dispatch, after state transition:
if (previousStatus == TimerStatus.windDown &&
    state.status == TimerStatus.breakTime &&
    state.breakPhase == BreakPhase.breathing) {
  _autoStartBreathing();
}
```

```dart
void _autoStartBreathing() {
  final settings = ref.read(settingsNotifierProvider).valueOrNull;
  if (settings == null) return;

  // Determine pattern: user preference or auto-recommend
  final recovery = ref.read(recommendedRecoveryProvider);
  final patternType = settings.preferredBreathingPattern != null
    ? BreathingPatternType.values.firstWhere(
        (t) => t.name == settings.preferredBreathingPattern,
        orElse: () => BreathingPatternType.boxBreathing,
      )
    : recovery?.breathingPattern ?? BreathingPatternType.boxBreathing;

  final pattern = _patternForType(patternType);
  final cycles = recovery?.breathingCycles;

  ref.read(breathingNotifierProvider.notifier).startExercise(
    pattern,
    cycles: cycles,
  );
}
```

**Pause coordination:** When the user pauses during structured breathing, both the timer and breathing notifiers must pause:
```dart
// In _dispatch, when pause is dispatched during breakTime(breathing):
if (state.status == TimerStatus.breakPaused &&
    state.breakPhase == BreakPhase.breathing) {
  ref.read(breathingNotifierProvider.notifier).pause();
}
```

Resume coordination:
```dart
if (previousStatus == TimerStatus.breakPaused &&
    state.status == TimerStatus.breakTime &&
    state.breakPhase == BreakPhase.breathing) {
  ref.read(breathingNotifierProvider.notifier).resume();
}
```

---

### Phase 4: Settings — Break Mode Toggle

**Modified file:** `lib/features/settings/domain/entities/user_settings.dart`

Add one new field:
```dart
@Default('structured') String breakMode,  // 'structured' or 'free'
```

Using String (not enum) to match the `preferredBreathingPattern` pattern already in the codebase, and because `BreakMode` is in the timer domain — settings shouldn't import timer domain types.

**Modified file:** `lib/features/settings/application/settings_notifier.dart`

Add method:
```dart
Future<void> updateBreakMode(String mode) async {
  final current = state.valueOrNull ?? const UserSettings();
  final updated = current.copyWith(breakMode: mode);
  await _persist(updated);
}
```

**Modified file:** `lib/features/settings/presentation/pages/settings_page.dart`

Add a "Break Mode" toggle in the "TIMER DURATIONS" section:
- SegmentedButton or Switch: "Structured" (default) / "Free Break"
- When "Structured" is selected, the "Break Duration" picker is replaced by a read-only summary showing the total structured break duration (wind-down + breathing + ramp-up)
- When "Free Break" is selected, the existing "Break Duration" picker is shown

**Run `build_runner`** to regenerate `.freezed.dart` and `.g.dart` for UserSettings.

---

### Phase 5: Presentation — Timer Page Overlays

**Modified file:** `lib/features/timer/presentation/widgets/wind_down_overlay.dart`

Transform from a passive border glow to an active countdown:
- Show "Wind Down" label + countdown (mm:ss) in the center of the screen
- Keep the existing border glow animation (orange→teal gradient)
- Add a "Skip" button to advance directly to breathing
- Self-managing: shows on `TimerStatus.windDown`, disappears otherwise
- Convert from `ConsumerWidget` to `ConsumerStatefulWidget` for the countdown timer

**New file:** `lib/features/timer/presentation/widgets/inline_breathing_overlay.dart`

Shows the breathing circle inline on the timer page during structured breathing:
- Reuses `BreathingCircle` widget from the breathing feature
- Shows pattern name, cycle counter, phase label
- Shows "Skip" button to skip breathing and advance to ramp-up
- Shows "Pause" / "Resume" controls
- Self-managing: shows on `TimerStatus.breakTime` + `breakPhase == breathing`, disappears otherwise

This is the biggest UI change: the breathing exercise renders as an overlay on the timer page rather than navigating to `/breathing`. The `/breathing` route still exists for standalone breathing exercises.

**Modified file:** `lib/features/timer/presentation/widgets/ramp_up_overlay.dart`

Transform from a static card to an active countdown:
- Show "Ramp Up" label + countdown (mm:ss)
- Keep the intention prompt text ("Take a moment to set your intention")
- Add "Skip" button to start focus immediately
- Convert from `ConsumerWidget` to `ConsumerStatefulWidget` for the countdown timer

**Modified file:** `lib/features/timer/presentation/widgets/break_breathing_prompt.dart`

This widget is only shown in **free break mode**. In structured mode, the inline breathing overlay replaces it. Add a guard:
```dart
if (settings.breakMode != 'free') return const SizedBox.shrink();
```

**Modified file:** `lib/features/timer/presentation/pages/timer_page.dart`

Add the `InlineBreathingOverlay` and `BreakPhaseBridge` watcher to the Stack:
```dart
const WindDownOverlay(),
const InlineBreathingOverlay(),  // NEW
const RampUpOverlay(),
BreakBreathingPrompt(),           // only shows in free break mode
```

Add a consumer that watches `breakPhaseBridgeProvider` to keep the bridge alive:
```dart
// Invisible widget that keeps the bridge provider alive
Consumer(builder: (context, ref, _) {
  ref.watch(breakPhaseBridgeProvider);
  return const SizedBox.shrink();
}),
```

---

### Phase 6: Timer Notifier Lifecycle Integration

**Modified file:** `lib/features/timer/application/timer_notifier.dart`

The `_syncTicker` method must treat `windDown` and `rampUp` as active states:
```dart
void _syncTicker(TimerStatus previous, TimerStatus current) {
  final wasActive = previous == TimerStatus.focusing ||
      previous == TimerStatus.breakTime ||
      previous == TimerStatus.windDown ||
      previous == TimerStatus.rampUp;
  final isActive = current == TimerStatus.focusing ||
      current == TimerStatus.breakTime ||
      current == TimerStatus.windDown ||
      current == TimerStatus.rampUp;
  // ... rest unchanged
}
```

**Persistence:** `_persistState` must save the new fields:
```dart
final json = jsonEncode({
  'status': snapshot.status.name,
  'remainingSeconds': snapshot.remainingSeconds,
  'focusDurationSeconds': snapshot.focusDurationSeconds,
  'breakDurationSeconds': snapshot.breakDurationSeconds,
  'completedSessions': snapshot.completedSessions,
  'breakPhase': snapshot.breakPhase?.name,
  'breakMode': snapshot.breakMode.name,
  'windDownSeconds': snapshot.windDownSeconds,
  'rampUpSeconds': snapshot.rampUpSeconds,
  'statusBeforePause': snapshot.statusBeforePause?.name,
});
```

**Session recording:** `_createSession` and `_finalizeSession` should record the break mode. The `TimerSession` entity gets a `breakMode` field for analytics.

---

### Phase 7: Skip & Reset Behavior

**Skip during wind-down:** Advance directly to breathing. Wind-down countdown is discarded.
**Skip during breathing:** Stop the breathing exercise and advance to ramp-up.
**Skip during ramp-up:** Start focus immediately. Ramp-up countdown is discarded.
**Skip during free break:** Current behavior (breakTime → idle, session++).

**Reset (any phase):** Nuclear reset to idle. Stop any active breathing exercise. Clear session count.

The timer notifier's `reset()` method must also stop the breathing notifier:
```dart
void reset() {
  // Stop breathing if active
  final breathingState = ref.read(breathingNotifierProvider);
  if (breathingState.isActive) {
    ref.read(breathingNotifierProvider.notifier).stop();
  }
  // ... existing reset logic
}
```

---

## WHM Safety Guard

If `preferredBreathingPattern` is set to `wimHofMethod`, auto-starting WHM requires the one-time safety acknowledgment. The auto-start logic must check:

```dart
void _autoStartBreathing() {
  // ... pattern selection ...

  if (pattern.type == BreathingPatternType.wimHofMethod) {
    final prefs = SharedPreferences.getInstance();
    final acknowledged = prefs.getBool('whm_safety_acknowledged') ?? false;
    if (!acknowledged) {
      // Fall back to box breathing instead of auto-starting WHM
      pattern = boxBreathing();
    }
  }

  ref.read(breathingNotifierProvider.notifier).startExercise(pattern, cycles: cycles);
}
```

---

## Tier Gating

- **Structured break (wind-down + breathing + ramp-up):** Requires Pro tier (`FeatureFlag.breathingExercises`)
- **Free break:** Available to all tiers (Free, Pro, Bio)
- **Free-tier users:** See only the "Break Duration" picker. No structured break option, no wind-down/ramp-up sliders.
- **Pro-tier users:** See the "Break Mode" toggle and all structured break controls.

---

## Test Strategy

### Domain Tests (pure Dart, zero mocks)

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/timer/domain/logic/timer_reducer_test.dart` | +30 | windDown tick/pause/resume/skip, rampUp tick/pause/resume/skip, phaseComplete transitions, structured vs free break flow, statusBeforePause round-trip |
| `test/features/timer/domain/enums/break_phase_test.dart` | ~3 | Enum values, name mapping |
| `test/features/timer/domain/enums/break_mode_test.dart` | ~3 | Enum values, name mapping |

Key reducer test scenarios:
- Full structured cycle: idle → focusing → windDown → breakTime(breathing) → rampUp → focusing
- Wind-down skip → breathing starts immediately
- Breathing skip → ramp-up starts immediately
- Ramp-up skip → focus starts immediately
- Pause during windDown → resume returns to windDown
- Pause during breathing → both notifiers pause
- Pause during rampUp → resume returns to rampUp
- Free break mode → current behavior unchanged
- reset during any structured break phase → idle, breathing stopped

### Application Layer Tests (ProviderContainer + mocks)

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/timer/application/timer_notifier_structured_test.dart` | ~15 | Auto-start breathing on wind-down complete, phaseComplete dispatch, breathing→rampUp bridge, pause/resume coordination, reset stops breathing, WHM safety guard, tier gating |
| `test/core/providers/break_phase_bridge_providers_test.dart` | ~6 | Bridge fires phaseComplete on breathing completion, ignores non-structured states, ignores breathing pause/resume |

### Widget Tests (ProviderScope overrides)

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/timer/presentation/widgets/wind_down_overlay_test.dart` | ~6 | Shows countdown on windDown status, hidden on other statuses, skip button, respects windDownSeconds=0 |
| `test/features/timer/presentation/widgets/inline_breathing_overlay_test.dart` | ~6 | Shows breathing circle during structured break, hidden during free break, skip/pause controls |
| `test/features/timer/presentation/widgets/ramp_up_overlay_test.dart` | ~5 | Shows countdown on rampUp status, hidden on other statuses, skip button, respects rampUpSeconds=0 |
| `test/features/timer/presentation/widgets/break_breathing_prompt_test.dart` | +2 | Hidden in structured mode, shown in free break mode |

### Settings Tests

| Test File | Cases | Focus |
|-----------|-------|-------|
| `test/features/settings/domain/entities/user_settings_test.dart` | +3 | breakMode field defaults, copyWith, JSON roundtrip |

**Estimated total: ~80 new tests across 8 test files.**

---

## File Inventory Summary

| Category | New Files | Modified Files |
|----------|-----------|---------------|
| Timer domain | 2 (break_phase.dart, break_mode.dart) | 4 (timer_status.dart, timer_event.dart, timer_state.dart, timer_reducer.dart) |
| Timer application | 0 | 1 (timer_notifier.dart) |
| Core providers | 1 (break_phase_bridge_providers.dart) | 0 |
| Settings domain | 0 | 1 (user_settings.dart) |
| Settings application | 0 | 1 (settings_notifier.dart) |
| Settings presentation | 0 | 1 (settings_page.dart) |
| Timer presentation | 1 (inline_breathing_overlay.dart) | 4 (wind_down_overlay.dart, ramp_up_overlay.dart, break_breathing_prompt.dart, timer_page.dart) |
| Tests | 8 new | 1 modified |
| **Total** | **12** | **13** |

---

## Verification

After implementation, run:

1. `B:\flutter\bin\flutter.bat pub run build_runner build --delete-conflicting-outputs` — Freezed/Riverpod codegen
2. `B:\flutter\bin\flutter.bat analyze` — zero new issues
3. `B:\flutter\bin\flutter.bat test` — all tests pass
4. `B:\flutter\bin\flutter.bat build windows` — compiles cleanly
5. Manual verification on Windows:
   - Structured mode: Focus → Wind Down countdown → auto-start breathing → Ramp Up countdown → auto-start next focus
   - Skip wind-down → breathing starts immediately
   - Skip breathing → ramp-up starts immediately
   - Skip ramp-up → focus starts immediately
   - Pause/resume works during all phases
   - Reset during any phase stops everything
   - Free break mode: current behavior unchanged (20 min countdown, prompt shows)
   - Settings: Break Mode toggle, structured summary shows total duration
   - Free tier: no structured break option visible
   - WHM auto-start blocked without safety acknowledgment
6. `powershell -ExecutionPolicy Bypass -File .agents/enforce.ps1` — all gates pass

---

## Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| Timer state machine complexity | Medium | New statuses follow exact same pattern as focusing/breakTime. Reducer remains pure and total. Each status handler is <20 lines. |
| Breathing–timer coordination | High | Bridge provider in core/providers/ (same pattern as recovery_bridge_providers.dart). Pause/resume coordinated in timer notifier. |
| Inline breathing overlay perf | Medium | Reuse existing BreathingCircle with RepaintBoundary. No new animation code. |
| UserSettings migration | Low | `breakMode` has `@Default('structured')`. Missing key deserializes to default. |
| Feature cross-contamination | High | Bridge provider lives in core/providers/. Timer feature never imports breathing feature directly. Enforcement gate 4 catches violations. |
| Existing tests break | Medium | Free break mode (current default for existing sessions) is unchanged. New statuses are additive. Add statusBeforePause backward compat. |
| Auto-start feels intrusive | Low | User chose structured mode explicitly. Skip button always visible. Wind-down seconds can be set to 0 to skip. |

---

## Research Basis

- **Kleitman (1950s):** Basic Rest-Activity Cycle — 90-min oscillation between high/low arousal states
- **Ericsson (1993):** Elite performers practice in ≤90 min sessions with genuine breaks between
- **Huberman Lab:** Slow breathing (5-6 bpm) links parasympathetic and CNS activities; physiological sigh for rapid calm; box breathing for prefrontal cortex activation
- **Brain.fm Focus Loop:** Three-phase framework (Prime → Perform → Recover) with explicit 5-min neural warm-up and warm-down
- **Zaccaro et al. (2018, PMC6137615):** Slow breathing enhances autonomic, cerebral, and psychological flexibility
- **DeskTime (2025):** Top performers average 75 min work + 33 min rest
