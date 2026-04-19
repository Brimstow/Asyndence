# Modular Design Guidelines

## The Dependency Rule

All source code dependencies point inward. Inner layers know nothing about outer layers.

```
Frameworks & Drivers (outermost)
  → Interface Adapters
    → Use Cases / Application Logic
      → Domain Entities (innermost, pure logic, zero dependencies)
```

**Violations to reject:**
- Domain code importing Flutter, Dio, Supabase, or any framework
- A use case referencing a widget, controller, or API response type
- A shared package depending on an app-specific package

---

## Module Boundary Rules

### When to create a separate module/package

Create a new module when ALL of these are true:
1. It has a distinct responsibility (single reason to change)
2. It can be tested independently without importing sibling modules
3. It has a clear public API (2-5 exports, not 40)
4. Deleting it would not break unrelated features

### When NOT to split

Do NOT create a separate module when:
- It would contain fewer than 3 files
- Its only consumer is a single feature (keep it inside that feature)
- The "shared" code is used in only 2 places (wait for the third — see DRY guidelines)
- Splitting would require passing 5+ parameters across the boundary

---

## Feature Isolation

Each feature is self-contained. Deleting a feature folder should not break other features.

**Structure within a feature:**
```
feature_name/
  ├── domain/        # Entities, value objects, repository interfaces
  ├── application/   # Use cases, state notifiers
  ├── data/          # Repository implementations, DTOs, API calls
  └── presentation/  # Widgets, pages, view models
```

**Cross-feature communication:**
- Features never import each other's internal code
- Shared types live in a `core/` or `shared_kernel/` package
- Features communicate via events, shared state providers, or a mediator — never direct imports

---

## Shared Kernel Design

The shared kernel contains ONLY:
- Domain value objects used across features (e.g., `UserId`, `SessionId`, `Timestamp`)
- Interface contracts (e.g., `BiometricProvider`, `RecoveryEngine`)
- Error types and failure classes
- Constants and configuration schemas

The shared kernel does NOT contain:
- Business logic or workflows
- UI components (those go in a design system package)
- Framework-specific code
- Anything with side effects

---

## Dependency Direction Enforcement

When reviewing or writing code, verify:

```
✓ presentation/ imports from application/
✓ application/ imports from domain/
✓ data/ imports from domain/ (implements interfaces defined there)

✗ domain/ imports from data/
✗ domain/ imports from presentation/
✗ application/ imports from presentation/
✗ Feature A imports from Feature B's internals
```

---

## Package Granularity Guidelines

| Package Size | Judgment |
|---|---|
| 1-2 files | Too small. Merge into parent or sibling. |
| 3-15 files | Healthy. Clear scope, manageable surface. |
| 16-30 files | Watch for mixed concerns. Consider splitting by sub-domain. |
| 30+ files | Almost certainly needs splitting. Apply feature isolation rules. |

---

## Interface Boundaries

Define interfaces at module boundaries. Implementations live in outer layers.

```dart
// In domain/ — defines WHAT, not HOW
abstract class BiometricProvider {
  Stream<BiometricReading> get readings;
  Future<void> startSession();
  Future<void> stopSession();
}

// In data/ — implements HOW
class SynheartBiometricProvider implements BiometricProvider {
  // Platform-specific implementation
}
```

**Rule:** If you can't describe a module's boundary in one sentence, the boundary isn't clear enough.
