# D2: Session History & Analytics — Implementation Plan

## Context

Phase D1 established the entitlement/tier system, TimerSession entity, and sync-ready fields. D2 builds on this foundation to add persistent session recording, a history view, analytics dashboard, streak tracking, and data export. The core architectural decision is the "silent data collection" pattern: record sessions for ALL tiers, gate the visualization to Pro. This follows Strava/Forest conversion patterns and maximizes upgrade potential.

---

## Tiered Analytics Strategy Assessment

The user asked for a research-backed recommendation on how to distribute analytics features across tiers, with some features acting as gated upgrade triggers.

### Research Findings Summary

| Pattern | Conversion Impact | Examples |
|---------|------------------|----------|
| Silent data collection + gated visualization | ~2% conversion, very high LTV | Strava ($415M revenue) |
| Streak-based loss aversion | 176% conversion growth | Duolingo (3% → 8.8%) |
| Free summary tease + gated detail | Standard freemium best practice | Forest, Toggl |
| Blurred/locked card previews | Trending negative; clarity converts better | Industry-wide |
| Reverse trial (7-day Pro free) | 90% of trial starts happen Day 0 | RevenueCat data |

### Recommended Tier Distribution

Keep the **3-tier model** (Free / Pro / Bio). Don't split analytics across tiers — the research shows the main conversion driver is the Free → Pro jump. Splitting analytics between Pro and a higher non-hardware tier dilutes the Pro value proposition without a clear audience segment.

**Free tier — The Hook:**
| Feature | Rationale |
|---------|-----------|
| `timer`, `settings`, `systemTray`, `keyboardShortcuts` | Core utility, always free |
| `sessionCounter` (existing) | Already free |
| **NEW: `basicStats`** | "Sessions today: 3 \| This week: 12 \| Streak: 5 days" visible on timer page. This is the silent-data teaser — users see their data accumulating, creating demand for the full view. Every successful silent-collection app gives a taste. |

**Pro tier — The Unlock:**
| Feature | Rationale |
|---------|-----------|
| `sessionHistory` | Full session list with date filtering |
| `analytics` | Summary cards + daily focus bar chart (14 days) |
| `streakTracking` | Streak calendar/history + **streak freeze** (protect streak on missed day, 1/week). Duolingo's #1 converter. |
| `dataExport` | CSV/JSON export. Small audience but high-intent power users. |
| `breathingExercises` | Keep as Pro for now (D3 scope) |
| **Consider: `weeklyReport`** | Weekly summary notification teasing deeper analytics. Deferred to D4+ but reserve the flag. |

**Bio tier — Unchanged:**
| Feature | Rationale |
|---------|-----------|
| `bleWearable`, `liveHrv`, `biometricHistory`, `aiRecovery`, `adaptiveTiming`, `voiceGuidance` | Hardware-dependent premium features. Clear differentiation. |

### The Conversion Funnel

```
Day 0:   Install, start timer. Session recorded silently.
Day 1-7: User sees "Today: 3 | Week: 8 | Streak: 4 days" on timer page.
Day 7+:  User taps "See analytics →" nudge. Hits TierGate upgrade prompt.
         The prompt shows real data: "23 sessions recorded. See your patterns."
Day 14+: Streak grows. User fears losing it on a missed day.
         "Protect your streak with Pro" nudge appears.
```

### FeatureFlag Changes for D2

Add one new flag to `feature_flag.dart`:
```dart
// Free tier (add)
basicStats(ProductTier.free),  // timer-page summary stats
```

Existing Pro flags (`sessionHistory`, `analytics`, `streakTracking`, `dataExport`) are already correct — no changes needed.

---

## Technical Implementation Plan

### D2.1: Data Layer (TimerSessionRepository + Hive)

**Hive initialization**: Centralize `Hive.init()` in `main.dart`. The biometric datasource's redundant call is idempotent — no breaking change.

#### Files to create:

**`lib/features/timer/domain/repositories/timer_session_repository.dart`** (NEW)
```dart
abstract interface class TimerSessionRepository {
  Future<Either<Failure, TimerSession>> save(TimerSession session);
  Future<Either<Failure, TimerSession?>> getById(String id);
  Future<Either<Failure, List<TimerSession>>> getAll();
  Future<Either<Failure, List<TimerSession>>> getInDateRange(DateTime start, DateTime end);
  Future<Either<Failure, void>> delete(String id);
  Future<Either<Failure, void>> deleteAll();
}
```

**`lib/features/timer/data/models/timer_session_model.dart`** (NEW)
- `@HiveType(typeId: 2)` — next available after HrvReading(0) and BiometricSession(1)
- HiveFields 0-10 mapping all TimerSession fields
- Outcome stored as String (enum `.name`), parsed back with safe fallback
- `fromDomain()` and `toDomain()` conversion methods

**`lib/features/timer/data/datasources/local_timer_session_datasource.dart`** (NEW)
- Unencrypted Hive box (timer sessions aren't sensitive like biometric data)
- `initialize()` opens box (Hive.init already done in main.dart)
- CRUD: `saveSession`, `getSession`, `getAllSessions`, `getSessionsInRange`, `deleteSession`, `clearAll`
- `_ensureInitialized()` guard pattern

**`lib/features/timer/data/timer_session_repository_impl.dart`** (NEW)
- Wraps datasource calls in try/catch → `Either<DatabaseFailure, T>`

#### Files to modify:

**`lib/main.dart`**
- Add `Hive.init(appDocDir.path)` after `WidgetsFlutterBinding.ensureInitialized()`
- Register `TimerSessionModelAdapter` (or use auto-generated registrar)
- Create and initialize `LocalTimerSessionDatasource`
- Add datasource provider override to `ProviderScope`

---

### D2.2: Wire TimerNotifier to Record Sessions

**`lib/features/timer/application/timer_notifier.dart`** (MODIFY)

Add session recording as fire-and-forget side-effects. Timer never breaks from recording failures.

New private state:
- `String? _currentSessionId` — tracks active session UUID

New private methods:
- `_createSession()` — UUID v4, save with `outcome: inProgress`
- `_updateSessionCycles(int cycles)` — update completedCycles
- `_finalizeSession(SessionOutcome outcome)` — set endTime, outcome; invalidate session list provider

Integration points:
| Timer Event | Recording Action |
|-------------|-----------------|
| `start()` from idle (no active session) | `_createSession()` |
| `start()` from completed | Continue existing session (no action) |
| Break finishes (completedSessions increments) | `_updateSessionCycles()` |
| `reset()` from focusing/paused/break | `_finalizeSession(abandoned)` |
| `reset()` from completed | `_finalizeSession(completed)` |

All recording is async fire-and-forget. The synchronous `_dispatch()` → reducer → state update path is never blocked.

**`lib/features/timer/application/timer_session_providers.dart`** (NEW)

Riverpod providers:
- `localTimerSessionDatasourceProvider` — keepAlive, async init
- `timerSessionRepositoryProvider` — keepAlive, wraps datasource
- `allTimerSessionsProvider` — refreshable list of all sessions

---

### D2.3: Streak Calculator (Domain Logic)

**`lib/features/timer/domain/logic/streak_calculator.dart`** (NEW)

Pure functions, no framework imports:
- `int calculateCurrentStreak(List<TimerSession> sessions, {DateTime? today})` — consecutive days with at least 1 completed session, walking back from today
- `Map<DateTime, int> sessionsPerDay(List<TimerSession> sessions, {int days = 14})` — date → count map for the chart

Testability: `today` parameter avoids `DateTime.now()` dependency.

---

### D2.4: Session Export Service (Domain Logic)

**`lib/features/timer/domain/services/session_export_service.dart`** (NEW)

Pure data transformation:
- `String exportToCsv(List<TimerSession> sessions)` — header row + ISO 8601 dates
- `String exportToJson(List<TimerSession> sessions)` — JSON array using `toJson()`

---

### D2.5: Free-Tier Stats Widget

**`lib/features/timer/application/session_stats_providers.dart`** (NEW)

Computed providers watching `allTimerSessionsProvider`:
- `sessionsTodayProvider` — count
- `sessionsThisWeekProvider` — count
- `currentStreakProvider` — from streak calculator
- `totalSessionsProvider` — total count (Pro dashboard)
- `averageFocusMinutesProvider` — avg for completed sessions (Pro)
- `completionRateProvider` — % completed (Pro)
- `dailyFocusMinutesProvider` — last 14 days for chart (Pro)

**`lib/features/timer/presentation/widgets/free_tier_stats.dart`** (NEW)

ConsumerWidget shown on timer page for ALL users:
- Row: "Today: N | Week: N | Streak: N days"
- Conditional upgrade nudge below (hidden for Pro+): "See your full analytics →"

**`lib/features/timer/presentation/pages/timer_page.dart`** (MODIFY)
- Add `FreeTierStats` below `SessionCounter`

**`lib/core/domain/entitlement/feature_flag.dart`** (MODIFY)
- Add `basicStats(ProductTier.free)` flag

---

### D2.6: Session History Page (Pro-gated)

**`lib/features/timer/application/session_history_notifier.dart`** (NEW)
- Manages filtered session list (date range, sort)
- Watches `allTimerSessionsProvider`, applies local filters

**`lib/features/timer/presentation/pages/session_history_page.dart`** (NEW)
- Wrapped in `TierGate(feature: FeatureFlag.sessionHistory)`
- AppBar with title + export action
- Date range filter (All time | This week | This month)
- ListView of SessionCard widgets
- Empty state message

**`lib/features/timer/presentation/widgets/session_card.dart`** (NEW)
- Dumb widget: date, duration, cycles, outcome badge (green/orange)

---

### D2.7: Analytics Dashboard (Pro-gated)

**`lib/features/timer/presentation/pages/analytics_page.dart`** (NEW)
- Wrapped in `TierGate(feature: FeatureFlag.analytics)`
- Summary cards grid + daily focus bar chart

**`lib/features/timer/presentation/widgets/summary_cards.dart`** (NEW)
- 2x2 grid: Total Sessions, Avg Focus Time, Completion Rate, Current Streak
- AppColors.surface cards, AppTypography styles

**`lib/features/timer/presentation/widgets/daily_focus_chart.dart`** (NEW)
- fl_chart BarChart, 14 bars, `AppColors.focusPrimary`
- Touch tooltips, day labels on X-axis

---

### D2.8: Data Export UI (Pro-gated)

**`lib/features/timer/presentation/widgets/export_button.dart`** (NEW)
- Format picker dialog (CSV / JSON)
- Writes to documents directory with timestamped filename
- Success snackbar with file path

---

### D2.9: Routes

**`lib/routing/app_router.dart`** (MODIFY)
- Add `/history` → TierGate(sessionHistory) → SessionHistoryPage
- Add `/analytics` → TierGate(analytics) → AnalyticsPage
- Remove placeholder comments for these routes

---

### D2.10: Tests

| File | Tests | Coverage |
|------|-------|----------|
| `test/features/timer/data/models/timer_session_model_test.dart` | fromDomain/toDomain roundtrip, outcome parsing, null endTime | ~5 tests |
| `test/features/timer/data/datasources/local_timer_session_datasource_test.dart` | CRUD operations, sort order, date range, init guard | ~7 tests |
| `test/features/timer/data/timer_session_repository_impl_test.dart` | Either wrapping, error handling | ~6 tests |
| `test/features/timer/domain/logic/streak_calculator_test.dart` | Consecutive days, gaps, abandoned-only, empty, today parameter | ~9 tests |
| `test/features/timer/domain/services/session_export_service_test.dart` | CSV format, JSON roundtrip, empty list, null fields | ~7 tests |
| `test/features/timer/presentation/widgets/free_tier_stats_test.dart` | Renders counts, upgrade nudge visibility by tier | ~4 tests |
| `test/features/timer/presentation/widgets/session_card_test.dart` | Outcome badges, field rendering | ~4 tests |
| `test/features/timer/presentation/widgets/summary_cards_test.dart` | Four cards, zero handling | ~3 tests |
| `test/features/timer/presentation/widgets/daily_focus_chart_test.dart` | Renders with data, renders empty | ~3 tests |
| `test/features/timer/presentation/pages/session_history_page_test.dart` | TierGate for free, list for pro, empty state | ~4 tests |
| `test/features/timer/presentation/pages/analytics_page_test.dart` | TierGate for free, cards+chart for pro | ~3 tests |
| `test/features/timer/application/timer_notifier_session_recording_test.dart` | Create/update/finalize lifecycle, failure resilience | ~7 tests |

**Estimated: ~62 new tests** (187 existing → ~249 total)

---

## Implementation Sequence

```
D2.1  Data layer (repo + Hive model + datasource + main.dart wiring)
  |
  |-- D2.3  Streak calculator (parallel, pure domain)
  |-- D2.4  Export service (parallel, pure domain)
  |
D2.2  Wire TimerNotifier (depends on D2.1)
  |
D2.5  Free-tier stats widget (depends on D2.1, D2.3)
  |
  |-- D2.6  History page (depends on D2.1, D2.4)
  |-- D2.7  Analytics page (depends on D2.1, D2.3)
  |
D2.8  Export UI (depends on D2.4, D2.6)
D2.9  Routes (depends on D2.6, D2.7)
D2.10 Tests written alongside each sub-task, final verification pass
```

Tests for each sub-task are written alongside it, not deferred to the end.

---

## File Manifest

### New Files (19 source + 12 test = 31)

| Path | Purpose |
|------|---------|
| `lib/features/timer/domain/repositories/timer_session_repository.dart` | Repository interface |
| `lib/features/timer/data/models/timer_session_model.dart` | Hive model (typeId: 2) |
| `lib/features/timer/data/datasources/local_timer_session_datasource.dart` | Hive datasource |
| `lib/features/timer/data/timer_session_repository_impl.dart` | Repository impl |
| `lib/features/timer/application/timer_session_providers.dart` | Data providers |
| `lib/features/timer/application/session_stats_providers.dart` | Computed stat providers |
| `lib/features/timer/application/session_history_notifier.dart` | History state mgmt |
| `lib/features/timer/domain/logic/streak_calculator.dart` | Pure streak logic |
| `lib/features/timer/domain/services/session_export_service.dart` | CSV/JSON export |
| `lib/features/timer/presentation/pages/session_history_page.dart` | History list (Pro) |
| `lib/features/timer/presentation/pages/analytics_page.dart` | Analytics dashboard (Pro) |
| `lib/features/timer/presentation/widgets/free_tier_stats.dart` | Timer page stats (all tiers) |
| `lib/features/timer/presentation/widgets/session_card.dart` | Session display card |
| `lib/features/timer/presentation/widgets/summary_cards.dart` | Analytics summary grid |
| `lib/features/timer/presentation/widgets/daily_focus_chart.dart` | fl_chart bar chart |
| `lib/features/timer/presentation/widgets/export_button.dart` | Export UI |

### Modified Files (5)

| Path | Change |
|------|--------|
| `lib/main.dart` | Hive.init(), adapter registration, datasource init |
| `lib/features/timer/application/timer_notifier.dart` | Session recording side-effects |
| `lib/features/timer/presentation/pages/timer_page.dart` | Add FreeTierStats + nav buttons |
| `lib/routing/app_router.dart` | Add /history, /analytics routes |
| `lib/core/domain/entitlement/feature_flag.dart` | Add basicStats flag |

---

## Verification

1. `B:/flutter/bin/flutter.bat pub get`
2. `dart run build_runner build --delete-conflicting-outputs` — generates Hive adapters + Riverpod providers
3. `B:/flutter/bin/flutter.bat analyze` — 0 new issues
4. `B:/flutter/bin/flutter.bat test` — all pass (target: ~249 total, 0 new failures)
5. Manual: Start timer, complete a session, reset a session → verify sessions appear in Hive
6. Manual: Navigate to /history and /analytics as Pro tier → verify data displays
7. Manual: Navigate to /history as Free tier → verify TierGate shows upgrade prompt
8. Manual: Export CSV → verify file contents
9. Update `.agents/project-state-and-phases.md` — mark D2 complete
