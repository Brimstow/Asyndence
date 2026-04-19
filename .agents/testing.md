# Testing Guidelines

## Testing Philosophy

Test what matters. Don't chase 100% coverage — chase confidence in critical paths.

**Target coverage:** 80-90% on business logic (domain + application layers). UI coverage is secondary.

**Priority order:**
1. Domain logic (timer state machine, intensity classifier, recovery selector) — must be 100% covered
2. Application use cases (orchestration, error paths) — 90%+
3. Integration points (API clients, platform channels) — key paths tested
4. Widget/UI — critical user flows only, not every visual permutation

---

## Test Types and When to Use Each

### Unit Tests
**What:** Test a single function, class, or method in isolation.
**When:** Domain logic, pure functions, state machines, data transformations.
**Tools:** `flutter_test`, `mocktail` for mocking.

**Rules:**
- Unit tests must be **fast** (< 1 second total for the suite).
- No I/O, no network, no file system, no platform channels.
- Mock all dependencies via interfaces (this is why we define interfaces in the domain layer).
- One assertion per test is ideal. Multiple assertions are acceptable if testing one logical behavior.

**What to test:**
```dart
// Timer state machine — every event produces expected state
test('TimerTicked decrements remaining time', () {
  final state = TimerState(remaining: 90, status: Status.running);
  final result = reduce(state, TimerTicked());
  expect(result.remaining, 89);
});

// Recovery protocol selector — biometric input maps to correct protocol
test('crashed HRV selects full NSDR protocol', () {
  final snapshot = BiometricSnapshot(hrvTrend: HrvTrend.crashed);
  final protocol = selectRecovery(snapshot, timeOfDay: afternoon, sessionCount: 2);
  expect(protocol.type, RecoveryType.fullNsdr);
  expect(protocol.duration, greaterThanOrEqualTo(Duration(minutes: 10)));
});
```

---

### Widget Tests
**What:** Test a single widget's behavior and rendering in isolation.
**When:** Interactive components, form inputs, conditional rendering.
**Tools:** `flutter_test` with `WidgetTester`.

**Rules:**
- Test **behavior**, not pixel layout. "Does tapping Start begin the timer?" not "Is the button 48px tall?"
- Provide mock dependencies via Riverpod overrides or dependency injection.
- Don't test framework behavior (don't test that `Text` renders text).

**What to test:**
- Timer display shows correct remaining time from state
- Tapping pause fires correct event
- Recovery card renders correct protocol type
- Error states show appropriate UI

---

### Integration Tests
**What:** Test multiple components working together, including real platform interactions.
**When:** Critical user flows end-to-end. Session start → focus → break → recovery.
**Tools:** `integration_test` package, `patrol` for native interactions.

**Rules:**
- Keep integration tests focused on **happy paths** and **critical error paths**.
- Run on real devices or emulators (not unit test runner).
- Acceptable to be slow (30-60 seconds per test). Run in CI on push to `staging`/`main`, not on every commit.
- Use a test backend or mock server. Never hit production APIs in tests.

**Critical flows to integration test:**
```
1. App launch → timer visible → start session → timer counts down
2. Session completes → recovery screen appears → breathing animation runs
3. Desktop idle detected → transfer notification sent → mobile receives
4. Biometric stream connects → readings appear in session view
5. Paywall appears → purchase flow → premium features unlock
```

---

### Golden Tests (Visual Regression)
**What:** Snapshot UI rendering and compare against a baseline image.
**When:** Design system components, custom painters (timer ring, breathing circle).
**Tools:** `flutter_test` golden support, `golden_toolkit`.

**Rules:**
- Only for **design system components** and custom visual elements.
- Set `FLUTTER_TEST_FONT` in CI to avoid platform font differences.
- Update goldens deliberately when design changes. Never auto-update.
- Keep golden tests in the design system package, not in feature code.

---

## Testing the Hard Parts (PULSE-Specific)

### Testing Real-Time Streams (Biometrics)
```dart
// Use a fake stream that emits controlled data
final fakeProvider = FakeBiometricProvider();
fakeProvider.emit(BiometricReading(hr: 72, hrv: 45));

// Verify downstream state reacts correctly
await tester.pump();
expect(find.text('72 BPM'), findsOneWidget);
```

### Testing the Timer State Machine
The timer is a pure function: `(State, Event) → State`. Test every transition:
```
Running + Tick → remaining decreases
Running + Pause → Paused
Running + Complete → Recovery
Paused + Resume → Running
Recovery + Complete → Idle
```

### Testing AI-Generated Content
Don't test the AI output content (it's non-deterministic). Test:
- That the correct input is sent to the AI service
- That the response is parsed correctly
- That errors from the AI service are handled gracefully
- Mock the AI service in all tests

### Testing Cross-Device Sync
- Mock the WebSocket/Realtime channel
- Emit "desktop idle" event from mock
- Verify mobile state transitions to "transfer offered"
- Test timeout behavior (what if mobile doesn't respond?)

---

## Test Organization

```
test/
├── unit/
│   ├── timer/           # Timer state machine tests
│   ├── biometrics/      # Intensity classifier tests
│   ├── recovery/        # Recovery protocol selector tests
│   └── models/          # Domain model tests (serialization, validation)
├── widget/
│   ├── timer_ring/      # Timer display widget tests
│   ├── recovery_card/   # Recovery UI tests
│   └── breathing/       # Breathing circle animation tests
└── integration/
    ├── session_flow/    # Full session lifecycle
    ├── sync_flow/       # Cross-device handoff
    └── payment_flow/    # Subscription purchase
```

---

## Test Naming Convention

```dart
test('[unit under test] [scenario] [expected result]', () {
  // ...
});

// Examples:
test('reduce TimerTicked when running decrements remaining by 1', () {});
test('selectRecovery afternoon with crashed HRV returns full NSDR', () {});
test('BiometricProvider startSession emits readings within 5 seconds', () {});
```

---

## What NOT to Test

- Flutter framework behavior (Text renders, Navigator pushes)
- Third-party package internals (Riverpod's caching, Dio's retry logic)
- Trivial getters/setters with no logic
- Generated code (freezed, json_serializable output)
- AI response content (non-deterministic)

---

## CI Test Tiers

| Trigger | Tests Run | Time Budget |
|---|---|---|
| Every commit (PR) | Unit + Widget + Lint + Analyze | < 5 minutes |
| Push to `develop` | Unit + Widget + Integration (emulator) | < 15 minutes |
| Push to `staging` | All + Golden + Device farm | < 30 minutes |
| Push to `main` (release) | All + Security scan + Performance | < 45 minutes |
