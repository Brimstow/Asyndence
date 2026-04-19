# Programming Paradigms Guidelines

## Core Principle

Use the right paradigm for the right problem. Not everything is an object. Not everything is a function. Not everything is a stream.

> "If your problem is about **what something is** → OOP fits."
> "If your problem is about **how data changes** → Functional fits."
> "If your problem is about **when things happen** → Reactive fits."
> "If your problem is about **what the result looks like** → Declarative fits."

---

## Decision Matrix

| Problem Type | Paradigm | Why |
|---|---|---|
| Domain entities with identity and lifecycle | **OOP** | Encapsulation of state + behavior. Polymorphism for variants. |
| Data transformations, calculations, mappings | **Functional** | Pure functions. Same input → same output. No side effects. Trivially testable. |
| Asynchronous event streams, real-time data flow | **Reactive** | Streams handle backpressure, composition of async sources, time-based operations. |
| UI layout, configuration, query definitions | **Declarative** | Describe WHAT you want, not HOW to get it. Framework handles execution. |
| Platform adapters, infrastructure boundaries | **OOP** | Interfaces + implementations. Dependency inversion at boundaries. |
| State machines, protocol logic | **Functional** | Pure state transitions: (State, Event) → State. No hidden mutation. |
| Coordinating multiple async sources | **Reactive** | Combine, merge, debounce, throttle — stream operators handle complexity. |

---

## OOP: When and How

### Use OOP for:
- Domain models: `Session`, `BiometricSnapshot`, `RhythmConfig`
- Service interfaces: `BiometricProvider`, `RecoveryEngine`, `CoachingService`
- Infrastructure adapters: `SynheartBiometricProvider`, `ElevenLabsTtsClient`
- Long-lived stateful services: connection managers, session orchestrators

### OOP rules in this project:
- **Favor interfaces over inheritance.** Deep class hierarchies are banned. One level of abstraction max.
- **No anemic models.** If a class is just data with getters/setters, use a value object or record instead.
- **Encapsulate what varies.** The `BiometricProvider` interface hides whether data comes from Synheart, HealthKit, or a mock.
- **Single responsibility.** One class, one reason to change.

### OOP anti-patterns to avoid:
- `BaseAnything` classes with 5+ methods that subclasses override selectively
- Manager/Handler/Processor classes that do too many things
- Inheritance for code reuse (use composition instead)
- Mutable state scattered across 10 object fields with no clear lifecycle

---

## Functional: When and How

### Use Functional for:
- Timer state machine: `(TimerState, TimerEvent) → TimerState`
- Recovery protocol selection: `(BiometricSnapshot, TimeOfDay, SessionCount) → RecoveryProtocol`
- Intensity classification: `(HrvReading[]) → IntensityLevel`
- Data mappings: API response → domain model, domain model → UI state
- Validation: input → Either<Failure, ValidatedInput>

### Functional rules in this project:
- **Pure functions have no side effects.** They don't read from or write to external state. They don't call APIs. They don't print. They receive all inputs as parameters and return a result.
- **Immutable data.** State is never mutated in place. New state is created from old state + event.
- **Composition over orchestration.** Chain small functions: `validate → transform → classify → decide`.
- **Total functions.** Handle all cases. No exceptions for expected scenarios. Use `Either`, `Option`, or sealed classes for failure paths.

### Functional patterns to use:
```dart
// State machine as a pure function
TimerState reduce(TimerState current, TimerEvent event) {
  return switch (event) {
    TimerStarted() => current.copyWith(status: Status.running),
    TimerTicked() => current.copyWith(remaining: current.remaining - 1),
    TimerPaused() => current.copyWith(status: Status.paused),
    SessionCompleted() => TimerState.recovery(duration: current.config.breakLength),
  };
}
```

### Functional anti-patterns to avoid:
- Impure functions pretending to be pure (secretly reading global state)
- Overuse of monads or category theory abstractions that obscure intent
- Point-free style that's clever but unreadable
- Pure functions that take 8+ parameters (your decomposition is wrong)

---

## Reactive: When and How

### Use Reactive for:
- Biometric data stream from Synheart-Wear SDK
- InsForge Realtime WebSocket events (session transfer, sync)
- UI state subscriptions (Riverpod providers)
- Timer tick emissions
- Cross-device event coordination

### Reactive rules in this project:
- **Streams for continuous data.** Heart rate readings, timer ticks, real-time sync events.
- **Futures for one-shot operations.** API calls, database queries, file reads.
- **Never mix.** Don't wrap a Future in a Stream or vice versa without good reason.
- **Handle backpressure.** If biometric readings arrive faster than UI can render, use `throttle` or `sample`.
- **Clean up subscriptions.** Every `listen()` must have a corresponding `cancel()`. Prefer Riverpod's automatic lifecycle management.

### Reactive patterns to use:
```dart
// Combining multiple streams
final sessionState = Rx.combineLatest3(
  timerStream,
  biometricStream,
  syncStream,
  (timer, bio, sync) => SessionState(timer: timer, biometrics: bio, sync: sync),
);
```

### Reactive anti-patterns to avoid:
- Nested stream subscriptions (use operators: `switchMap`, `flatMap`, `combineLatest`)
- Streams that emit once and complete (that's a Future, use a Future)
- Unmanaged subscriptions that leak memory
- Overuse of `BehaviorSubject` / `StateController` when a simple `StateProvider` suffices

---

## Declarative: When and How

### Use Declarative for:
- Flutter widget trees (UI is a function of state)
- Database queries (SQL)
- AI prompt templates (describe desired output, not steps)
- Configuration and routing definitions

### Declarative rule:
- Describe **what** the result should be, not **how** to compute it step-by-step.
- The framework, database engine, or AI model handles execution.

---

## Mixing Paradigms: The Integration Rules

Paradigms coexist within a single feature. The key is clear boundaries:

```
┌─────────────────────────────────────────────┐
│  Presentation (Declarative)                  │
│  Flutter widgets. UI = f(state).             │
├─────────────────────────────────────────────┤
│  State Management (Reactive)                 │
│  Riverpod providers. Streams. Subscriptions. │
├─────────────────────────────────────────────┤
│  Application Logic (Functional)              │
│  Pure use cases. State reducers. Mappers.    │
├─────────────────────────────────────────────┤
│  Domain (OOP)                                │
│  Entities. Interfaces. Value objects.        │
├─────────────────────────────────────────────┤
│  Infrastructure (OOP)                        │
│  Adapters. API clients. Platform channels.   │
└─────────────────────────────────────────────┘
```

**Do not mix paradigms WITHIN a single function or class.** A function is either pure or it has side effects. A class either manages state or it transforms data. Mixing signals confusion.

---

## Quick Reference: "Which paradigm do I use here?"

Ask these questions in order:

1. Am I describing UI layout or configuration? → **Declarative**
2. Am I handling events that arrive over time? → **Reactive**
3. Am I transforming data or computing a result from inputs? → **Functional**
4. Am I modeling a thing with identity, lifecycle, or behavior? → **OOP**

If multiple apply, the OUTERMOST layer's paradigm wins for the container, and inner logic follows its own paradigm. Example: A Riverpod provider (reactive container) that calls a pure reducer function (functional logic) that operates on a domain entity (OOP model).
