# AGENTS.md

## Project: Asyndence (Ultradian Focus Timer)

Cross-platform Flutter focus timer with biometric HRV tracking, adaptive breathing exercises, and ambient soundscapes. MIT-licensed client app with an open-core model (hosted backend is separate).

---

## Core Principles

1. **Dependencies point inward.** Domain logic never imports infrastructure, UI, or framework code.
2. **Favor composition over inheritance.** Prefer interfaces + implementations over deep class hierarchies.
3. **Optimize for change, not for reuse.** Code that's easy to delete is better than code that's easy to reuse.
4. **Name things by what they do, not how they're implemented.** `BiometricProvider`, not `SynheartWearWrapper`.
5. **One module, one reason to change.** If a module has two reasons to change, it's two modules.
6. **No machine co-author attribution.** Do not add `Co-authored-by` bot lines to git commits.

---

## Engineering Guidelines

### Modular Design
- Feature modules are self-contained with their own domain, data, and presentation layers.
- Shared kernel is minimal: only cross-cutting concerns (auth, sync, networking) live in `core/`.
- No cross-feature imports. Feature A never imports from Feature B.
- Split when a module has two reasons to change. Keep together when splitting would expose internal details.

### DRY Principles
- DRY applies to knowledge duplication (same business rule in two places), not incidental similarity.
- Follow the AHA principle: avoid premature abstractions. Wait until the Rule of Three before extracting.
- Wrong abstractions are more expensive than duplicated code. Prefer duplication over the wrong abstraction.

### Paradigms
- OOP for stateful entities with lifecycle (timers, sessions, biometric devices).
- Functional for pure data transformations and value objects (HRV metrics, duration calculations).
- Reactive (streams) for real-time data sources (BLE heart rate, timer ticks, breathing cues).
- Declarative for UI (Flutter widget tree, Riverpod providers).

### Security
- OWASP Mobile Top 10 applied to Flutter: secure storage for tokens/keys, no hardcoded secrets.
- Biometric data (HR, HRV) is encrypted at rest and never logged with PII.
- API keys and credentials live in environment variables or secure storage, never in source.
- Pre-release checklist: no debug flags, no test credentials, no verbose logging in production builds.

### Testing
- Unit tests for domain logic, value objects, and state machines (pure, fast, no mocking framework).
- Widget tests for UI components in isolation (pumpWidget, verify state transitions).
- Integration tests for critical user flows (timer lifecycle, auth, BLE connection).
- What NOT to test: framework internals, third-party packages, trivial getters/setters.
- Run: `flutter test test/core test/features test/widget_test.dart`

### CI/CD
- PR gate: `flutter analyze --no-fatal-infos` + unit tests must pass before merge.
- Integration tests run separately (require device/emulator, excluded from CI unit tier).
- Staged rollout for releases: internal track, then beta, then production.
- Quality gate conditions: 0 errors on analyze, all unit tests green, no secrets in diff.

### Error Handling
- Use `Either<Failure, T>` pattern for repository operations. No exceptions in domain layer.
- Sealed failure classes: `NetworkFailure`, `ValidationFailure`, `AuthFailure`, `BiometricFailure`, etc.
- Graceful degradation: offline mode with local-first sync, retry with exponential backoff.
- Logging policy: log errors with context, never log PII or credentials. Use `debugPrint` only in debug builds.
- User-facing errors: friendly message + suggested action. Never expose stack traces to users.
