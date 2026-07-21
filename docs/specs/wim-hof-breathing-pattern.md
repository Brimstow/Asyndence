# Wim Hof Method Breathing Pattern — Implementation Spec

## Context

The breathing feature currently supports four patterns (Box, 4-7-8, Resonance, Nasal Reduced) — all fixed-timing cyclic patterns. The owner wants to add the authentic Wim Hof Method (WHM) breathing technique as a personal-use-only pattern, gated so it doesn't appear for general users. The WHM introduces two new architectural concepts: **open-ended phases** (retention hold with no target — user decides when to end) and **high phase-count rounds** (30 breath-pairs per round). This spec details the minimal changes to support WHM without disrupting existing patterns.

---

## WHM Technique Summary (Authentic, from Wim Hof's Teaching)

Each session = 3 rounds. Each round has 3 macro-phases:

1. **Power Breaths** — 30 deep diaphragmatic breaths. Inhale fully (~2s, all effort), passive exhale (~2s, let go). Rhythmic, not panicked.
2. **Retention Hold** — After 30th exhale, exhale to ~90% and stop breathing. Hold on near-empty lungs **as long as comfortable** (open-ended). Typical: 1-2 min R1, 2-3 min R2, 3+ min R3.
3. **Recovery Breath** — One deep full inhale to max capacity, hold at top for 15 seconds, release. Begin next round.

Safety: Never practice in/near water, while driving, or standing. Contraindicated for epilepsy, heart disease, pregnancy, uncontrolled hypertension, stroke history, Raynaud's II, kidney failure, recent surgery, syncope history, asthma (caution).

---

## Implementation Plan

### Phase 1: Domain Foundation

#### 1.1 Add `isOpenEnded` to `BreathingPhase`

**File:** `lib/features/breathing/domain/entities/breathing_phase.dart`

Add a single field with backward-compatible default:

```dart
@Default(false) bool isOpenEnded,
```

Update `isSkippable` getter:

```dart
bool get isSkippable => durationSeconds == 0 && !isOpenEnded;
```

Semantic contract:
- `durationSeconds > 0 && !isOpenEnded` — normal timed phase (countdown)
- `durationSeconds == 0 && !isOpenEnded` — skipped phase (existing behavior)
- `isOpenEnded == true` — open-ended phase; reducer counts UP; only `skipPhase` ends it

Run `build_runner` after this change.

#### 1.2 Add `wimHofMethod` to `BreathingPatternType`

**File:** `lib/core/domain/enums/breathing_pattern_type.dart`

```dart
wimHofMethod(
  displayName: 'Wim Hof Method',
  shortDescription: '30 power breaths, open retention, recovery - 3 rounds',
  attribution: 'Developed by Wim Hof. Controlled hyperventilation followed by '
      'breath retention on empty lungs and a recovery breath.',
),
```

Place before `custom`. The compiler will flag all exhaustive switch statements — fix each.

#### 1.3 Add `wimHofMethod()` Factory

**File:** `lib/features/breathing/domain/logic/breathing_patterns.dart`

```dart
BreathingPattern wimHofMethod({
  int breathsPerRound = 30,
  int inhaleSec = 2,
  int exhaleSec = 2,
  int recoveryHoldSec = 15,
  int rounds = 3,
}) {
  final phases = <BreathingPhase>[
    // 30 power breaths: inhale/exhale pairs
    for (var i = 0; i < breathsPerRound; i++) ...[
      BreathingPhase(type: BreathingPhaseType.inhale, durationSeconds: inhaleSec),
      BreathingPhase(type: BreathingPhaseType.exhale, durationSeconds: exhaleSec),
    ],
    // Open-ended retention on empty lungs
    const BreathingPhase(
      type: BreathingPhaseType.holdEmpty,
      durationSeconds: 0,
      isOpenEnded: true,
    ),
    // Recovery breath: deep inhale
    const BreathingPhase(type: BreathingPhaseType.inhale, durationSeconds: 3),
    // Recovery hold at the top
    BreathingPhase(type: BreathingPhaseType.holdFull, durationSeconds: recoveryHoldSec),
  ];

  return BreathingPattern(
    type: BreathingPatternType.wimHofMethod,
    name: BreathingPatternType.wimHofMethod.displayName,
    phases: phases,
    defaultCycles: rounds,
    description: BreathingPatternType.wimHofMethod.shortDescription,
    attribution: BreathingPatternType.wimHofMethod.attribution,
  );
}
```

One "cycle" = one full WHM round (63 phases: 60 power-breath phases + 1 retention + 1 recovery inhale + 1 recovery hold). When the reducer wraps from last phase back to phase 0, it increments the cycle counter — one WHM round completed.

#### 1.4 Modify Reducer for Open-Ended Phases

**File:** `lib/features/breathing/domain/logic/breathing_reducer.dart`

Four targeted changes:

**A. `_handleTick` — count UP for open-ended phases:**

```dart
BreathingState _handleTick(BreathingState state) {
  final newElapsed = state.totalElapsedSeconds + 1;

  // Open-ended phase: count up, never auto-advance.
  if (state.currentPhase.isOpenEnded) {
    return state.copyWith(
      phaseRemainingSeconds: state.phaseRemainingSeconds + 1,
      totalElapsedSeconds: newElapsed,
    );
  }

  // Existing countdown logic unchanged...
}
```

For open-ended phases, `phaseRemainingSeconds` is repurposed as an elapsed counter (counts up from 0). Only `skipPhase` advances past it.

**B. `_findNextActivePhase` — don't skip open-ended phases:**

Change the condition from `phases[i].durationSeconds > 0` to:

```dart
if (phases[i].durationSeconds > 0 || phases[i].isOpenEnded) return i;
```

**C. `_startExercise` — handle open-ended first phase:**

When setting `phaseRemainingSeconds`, use `0` if the phase is open-ended:

```dart
phaseRemainingSeconds: phase.isOpenEnded ? 0 : phase.durationSeconds,
```

**D. `_advanceToNextPhase` — initialize open-ended next phase at 0:**

Both places that set `phaseRemainingSeconds: phase.durationSeconds` need the guard:

```dart
phaseRemainingSeconds: phase.isOpenEnded ? 0 : phase.durationSeconds,
```

#### 1.5 Update `BreathingState` Computed Properties

**File:** `lib/features/breathing/domain/entities/breathing_state.dart`

Update `phaseProgress`:

```dart
double get phaseProgress {
  if (currentPhase.isOpenEnded) return 0.0; // No progress — open-ended
  final total = currentPhase.durationSeconds;
  if (total == 0) return 1.0;
  return 1.0 - (phaseRemainingSeconds / total);
}
```

Add convenience getter:

```dart
bool get isOpenEndedPhase => currentPhase.isOpenEnded;
```

Run `build_runner` (only needed if adding the getter to the freezed class body, which is in the non-generated extension — no rebuild needed for hand-written getters on `const BreathingState._()` body).

#### 1.6 Create WHM Helper Functions

**New file:** `lib/features/breathing/domain/logic/whm_helpers.dart`

Pure functions (no Flutter imports) for WHM-specific display data:

```dart
bool isWhmPattern(BreathingState state) =>
    state.pattern.type == BreathingPatternType.wimHofMethod;

/// Returns the current breath number (1-based) during power breaths, or null.
int? whmBreathNumber(BreathingState state) {
  if (!isWhmPattern(state)) return null;
  final retentionIndex = _retentionPhaseIndex(state.pattern);
  if (state.currentPhaseIndex >= retentionIndex) return null;
  return (state.currentPhaseIndex ~/ 2) + 1;
}

/// Total breaths per round (derived from pattern structure).
int whmTotalBreaths(BreathingPattern pattern) =>
    _retentionPhaseIndex(pattern) ~/ 2;

/// Current macro-phase within a WHM round.
enum WhmRoundPhase { powerBreathing, retention, recoveryInhale, recoveryHold }

WhmRoundPhase whmCurrentRoundPhase(BreathingState state) {
  final ri = _retentionPhaseIndex(state.pattern);
  final idx = state.currentPhaseIndex;
  if (idx < ri) return WhmRoundPhase.powerBreathing;
  if (idx == ri) return WhmRoundPhase.retention;
  if (idx == ri + 1) return WhmRoundPhase.recoveryInhale;
  return WhmRoundPhase.recoveryHold;
}

/// Human-readable label for the current WHM phase.
String whmPhaseLabel(BreathingState state) {
  final phase = whmCurrentRoundPhase(state);
  return switch (phase) {
    WhmRoundPhase.powerBreathing => state.currentPhase.type.label, // "Inhale"/"Exhale"
    WhmRoundPhase.retention => 'Retention',
    WhmRoundPhase.recoveryInhale => 'Recovery',
    WhmRoundPhase.recoveryHold => 'Hold',
  };
}

/// Index of the open-ended retention phase in the pattern.
int _retentionPhaseIndex(BreathingPattern pattern) =>
    pattern.phases.indexWhere((p) => p.isOpenEnded);
```

---

### Phase 2: Application Layer

#### 2.1 Modify Notifier for Open-Ended Ticker

**File:** `lib/features/breathing/application/breathing_notifier.dart`

The wall-clock-anchored `_onTick` logic needs to handle open-ended phases:

```dart
void _onTick() {
  final anchor = _tickStartedAt;
  if (anchor == null) return;

  // Open-ended phase: simple tick dispatch, no drift correction.
  if (state.currentPhase.isOpenEnded) {
    final previousPhaseIndex = state.currentPhaseIndex;
    final previousStatus = state.status;
    state = breathingReducer(state, BreathingEvent.tick);
    _maybeFirePhaseTransition(previousStatus, previousPhaseIndex);
    return;
  }

  // Existing wall-clock-anchored countdown logic unchanged...
}
```

In `_startTicker`: when the current phase is open-ended, set `_tickStartSeconds = 0`.

After phase transitions detected in `_onTick`: if the new phase is open-ended, re-anchor with `_tickStartSeconds = 0`.

#### 2.2 Personal-Use Gating

**File:** `lib/features/breathing/application/breathing_providers.dart`

Update `availableBreathingPatterns` to conditionally include WHM:

```dart
@riverpod
List<BreathingPattern> availableBreathingPatterns(
  AvailableBreathingPatternsRef ref,
) {
  final patterns = [
    boxBreathing(),
    breathing478(),
    resonanceBreathing(),
    nasalReduced(),
  ];

  final settings = ref.watch(settingsNotifierProvider).valueOrNull;
  if (kDebugMode || (settings?.enablePersonalPatterns ?? false)) {
    patterns.add(wimHofMethod());
  }

  return patterns;
}
```

Update `_patternForType`:

```dart
BreathingPatternType.wimHofMethod => wimHofMethod(),
```

#### 2.3 Add `enablePersonalPatterns` to `UserSettings`

**File:** `lib/features/settings/domain/entities/user_settings.dart`

Add field:

```dart
@Default(false) bool enablePersonalPatterns,
```

Run `build_runner`.

#### 2.4 Add Toggle to `SettingsNotifier`

**File:** `lib/features/settings/application/settings_notifier.dart`

```dart
Future<void> updateEnablePersonalPatterns(bool enabled) async {
  final current = state.valueOrNull ?? const UserSettings();
  final updated = current.copyWith(enablePersonalPatterns: enabled);
  await _persist(updated);
}
```

---

### Phase 3: Presentation Layer

#### 3.1 BreathingPage — WHM-Aware Display

**File:** `lib/features/breathing/presentation/pages/breathing_page.dart`

Import `whm_helpers.dart`. In the active/paused `_buildContent`:

**Phase label:** Replace `breathingState.currentPhase.type.label` with:

```dart
phaseLabel: breathingState.status == BreathingStatus.paused
    ? 'Paused'
    : isWhmPattern(breathingState)
        ? whmPhaseLabel(breathingState)
        : breathingState.currentPhase.type.label,
```

**Breath counter:** During WHM power breaths, show "Breath N of M" as a subtitle. Add a conditional widget between the circle and pattern name:

```dart
if (isWhmPattern(breathingState)) ...[
  final breathNum = whmBreathNumber(breathingState);
  if (breathNum != null)
    Text('Breath $breathNum of ${whmTotalBreaths(breathingState.pattern)}', ...),
],
```

**Cycle label:** Pass label prefix to CycleProgressIndicator:

```dart
CycleProgressIndicator(
  currentCycle: breathingState.currentCycle,
  totalCycles: breathingState.totalCycles,
  labelPrefix: isWhmPattern(breathingState) ? 'Round' : 'Cycle',
),
```

**Skip label for retention:** Pass a context-sensitive label to BreathingControls:

```dart
BreathingControls(
  status: breathingState.status,
  skipLabel: breathingState.isOpenEndedPhase ? 'End Hold' : null,
  ...
),
```

**Open-ended flag to circle:**

```dart
BreathingCircle(
  ...
  isOpenEnded: breathingState.isOpenEndedPhase,
),
```

#### 3.2 BreathingCircle — Open-Ended Mode

**File:** `lib/features/breathing/presentation/widgets/breathing_circle.dart`

Add `bool isOpenEnded = false` parameter.

When `isOpenEnded`:
- Display elapsed time as `M:SS` (format `phaseRemainingSeconds` which counts up) instead of plain countdown integer
- Keep circle at contracted scale (0.6) for `holdEmpty` retention
- Gentle glow pulse continues (existing animation)

#### 3.3 BreathingControls — Optional Skip Label

**File:** `lib/features/breathing/presentation/widgets/breathing_controls.dart`

Add `String? skipLabel` parameter. Use `skipLabel ?? 'Skip'` for the label text.

#### 3.4 CycleProgressIndicator — Label Prefix

**File:** `lib/features/breathing/presentation/widgets/cycle_progress_indicator.dart`

Add `String labelPrefix = 'Cycle'` parameter. Use `'$labelPrefix $currentCycle of $totalCycles'`.

#### 3.5 Settings Page — Debug Toggle

**File:** `lib/features/settings/presentation/pages/settings_page.dart`

Inside the existing `if (kDebugMode)` debug section, add a toggle for `enablePersonalPatterns`:

```dart
SwitchListTile(
  title: const Text('Personal Patterns (WHM)'),
  value: settings.enablePersonalPatterns,
  onChanged: (v) => notifier.updateEnablePersonalPatterns(v),
),
```

#### 3.6 WHM Safety Dialog (One-Time)

**New file:** `lib/features/breathing/presentation/widgets/whm_safety_dialog.dart`

A simple `AlertDialog` shown once before the first WHM session:
- Lists contraindications (epilepsy, heart disease, pregnancy, etc.)
- Environmental warnings (never near water, driving, standing)
- "I understand" button to dismiss
- Acknowledgment persisted via a standalone SharedPreferences key: `whm_safety_acknowledged`

The BreathingPage checks this before calling `startExercise` for WHM patterns. If not acknowledged, show dialog first, then start on confirmation.

---

### Phase 4: Tests

#### New Test Files

1. **`test/features/breathing/domain/logic/whm_reducer_test.dart`** — Tests open-ended phase behavior:
   - Tick on open-ended phase increments `phaseRemainingSeconds` (counts up)
   - Open-ended phase never auto-advances
   - `skipPhase` during open-ended advances to recovery inhale
   - Full round cycle: 30 breaths → retention → skip → recovery → hold → next round
   - Completion after all rounds

2. **`test/features/breathing/domain/logic/whm_helpers_test.dart`** — Tests WHM helper functions:
   - `whmBreathNumber` returns correct 1-based count
   - `whmCurrentRoundPhase` returns correct phase for various indices
   - `whmPhaseLabel` returns correct human-readable labels
   - Non-WHM patterns return null/defaults

3. **`test/features/breathing/application/personal_patterns_test.dart`** — Tests gating:
   - WHM not in `availableBreathingPatterns` when `enablePersonalPatterns == false`
   - WHM included when `enablePersonalPatterns == true`

#### Modified Test Files

4. **`test/features/breathing/domain/logic/breathing_patterns_test.dart`** — Add WHM factory tests:
   - Default: 63 phases, 3 cycles
   - Phase sequence: 60 inhale/exhale pairs, 1 open-ended holdEmpty, 1 inhale, 1 holdFull
   - Custom `breathsPerRound` parameter works
   - Open-ended phase has `isOpenEnded == true` and `durationSeconds == 0`

5. **`test/features/breathing/domain/logic/breathing_reducer_test.dart`** — Verify existing tests still pass (no changes needed if existing patterns unaffected).

6. **`test/features/breathing/application/breathing_providers_test.dart`** — Update pattern count expectations (4 → 4 or 5 depending on flag).

---

## Files Summary

### Modified (15 files)

| File | Change |
|------|--------|
| `lib/features/breathing/domain/entities/breathing_phase.dart` | Add `isOpenEnded` field |
| `lib/core/domain/enums/breathing_pattern_type.dart` | Add `wimHofMethod` variant |
| `lib/features/breathing/domain/logic/breathing_patterns.dart` | Add `wimHofMethod()` factory |
| `lib/features/breathing/domain/logic/breathing_reducer.dart` | Open-ended phase handling (4 changes) |
| `lib/features/breathing/domain/entities/breathing_state.dart` | `phaseProgress` guard + `isOpenEndedPhase` |
| `lib/features/breathing/application/breathing_notifier.dart` | Open-ended ticker behavior |
| `lib/features/breathing/application/breathing_providers.dart` | Conditional WHM inclusion, mapping |
| `lib/features/settings/domain/entities/user_settings.dart` | Add `enablePersonalPatterns` |
| `lib/features/settings/application/settings_notifier.dart` | Add toggle method |
| `lib/features/settings/presentation/pages/settings_page.dart` | Debug toggle |
| `lib/features/breathing/presentation/pages/breathing_page.dart` | WHM-aware display logic |
| `lib/features/breathing/presentation/widgets/breathing_circle.dart` | Open-ended display mode |
| `lib/features/breathing/presentation/widgets/breathing_controls.dart` | Optional skip label |
| `lib/features/breathing/presentation/widgets/cycle_progress_indicator.dart` | Label prefix |
| `lib/features/breathing/presentation/widgets/pattern_selector.dart` | WHM card safety indicator (subtle) |

### New (4 files)

| File | Purpose |
|------|---------|
| `lib/features/breathing/domain/logic/whm_helpers.dart` | Pure WHM state derivation functions |
| `lib/features/breathing/presentation/widgets/whm_safety_dialog.dart` | One-time safety warning |
| `test/features/breathing/domain/logic/whm_reducer_test.dart` | Reducer tests for open-ended phases |
| `test/features/breathing/domain/logic/whm_helpers_test.dart` | WHM helper function tests |

### Generated (requires `dart run build_runner build`)

- `breathing_phase.freezed.dart`
- `user_settings.freezed.dart` + `user_settings.g.dart`
- `breathing_providers.g.dart`
- `settings_notifier.g.dart`

---

## Verification

1. **`dart run build_runner build --delete-conflicting-outputs`** — Regenerate Freezed/Riverpod code
2. **`flutter analyze`** — Zero errors (exhaustive switches resolved, no import violations)
3. **`flutter test`** — All existing + new tests pass
4. **Manual smoke test:**
   - Enable "Personal Patterns" toggle in Settings (debug section)
   - Navigate to Breathing page, confirm WHM card appears alongside existing 4
   - Select WHM — safety dialog appears on first use
   - Acknowledge, exercise starts: 30 power breaths with breath counter
   - After 30th exhale, retention phase: circle shows count-up M:SS, "End Hold" button visible
   - Tap "End Hold" — recovery inhale + 15s hold countdown
   - Round 2 begins automatically. Verify "Round 2 of 3" indicator
   - Complete all 3 rounds — completed state
   - Disable "Personal Patterns" toggle — WHM card disappears
   - Existing patterns (Box, 4-7-8, etc.) work identically to before
