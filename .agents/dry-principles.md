# DRY Principles Guidelines

## What DRY Actually Means

DRY is about eliminating **knowledge duplication**, not code duplication.

> "Every piece of knowledge must have a single, unambiguous, authoritative representation within a system."
> — The Pragmatic Programmer

**Knowledge duplication** = the same business rule, algorithm, or decision exists in two places. Changing the rule requires changing both. This is a bug waiting to happen.

**Incidental similarity** = two pieces of code look alike today but represent different concepts that may diverge. This is NOT duplication. Do not merge them.

---

## The Decision Framework

```
1. I see repeated code
   ↓
2. Is this the same KNOWLEDGE or just similar SYNTAX?
   ├─ Same knowledge → Consider abstracting
   └─ Similar syntax, different reasons to change → STOP. Leave it.
   ↓
3. Have I seen this pattern 3+ times? (Rule of Three)
   ├─ NO → Leave it. Duplication is cheaper than wrong abstraction.
   └─ YES → Go to 4
   ↓
4. Will these pieces ALWAYS change together?
   ├─ YES → Abstract it. Single source of truth.
   ├─ NO → Keep separate. Accept duplication.
   └─ UNSURE → Go to 5
   ↓
5. Is the duplication causing real problems NOW?
   ├─ YES → Abstract carefully.
   └─ NO → Leave it. Revisit when it hurts.
```

---

## When DRY Applies (Do Abstract)

- **Business rules**: A pricing formula, a timer calculation, a validation rule. Must live in one place.
- **Configuration/constants**: A timeout value, an API endpoint, a feature flag. Centralize.
- **Domain models**: A `Session` entity definition. One canonical representation.
- **Algorithms**: A HRV calculation, a recovery protocol selector. Define once.
- **Database schemas**: A table structure. Single migration source of truth.

---

## When DRY Does NOT Apply (Do NOT Abstract)

- **UI code that looks similar** but serves different screens with different evolution paths. Two cards that look the same today may diverge next sprint.
- **Test setup code**. Duplicated test arrangements are more readable than shared fixtures with 8 parameters.
- **Error handling** in different contexts. Each error site has unique recovery logic even if the structure looks alike.
- **DTOs / request objects** that map to different API endpoints. They look similar now but will evolve independently.
- **Validation logic** for different fields. Email validation and username validation both "validate strings" but are fundamentally different rules.

---

## Anti-Patterns to Reject

### The God Utility
```
// BAD: A "utils" file with 40 unrelated functions
utils.dart
  formatDate()
  calculateHRV()
  parseApiResponse()
  buildNotificationPayload()
```
These have nothing in common. Each belongs in its respective domain module.

### The Boolean Flag Abstraction
```dart
// BAD: Merging two different behaviors with a flag
Widget buildCard({required bool isRecovery}) {
  if (isRecovery) {
    // 30 lines of recovery-specific code
  } else {
    // 30 lines of session-specific code
  }
}
```
This is two components forced into one. Split them.

### The Premature Generic
```dart
// BAD: Abstracting before the pattern is clear
abstract class BaseProcessor<T, R> {
  R process(T input);
  bool validate(T input);
  void onError(T input, Exception e);
}
```
If you have only one implementation, you don't have an abstraction — you have indirection.

---

## AHA: Avoid Hasty Abstractions

From Kent C. Dodds and Sandi Metz:

> "Duplication is far cheaper than the wrong abstraction."

**Practice:**
1. Write it once.
2. Write it again (yes, duplicate it).
3. The third time, you now understand the TRUE pattern. Abstract it.
4. If the abstraction requires boolean flags or mode parameters to handle different cases — it's the wrong abstraction. Undo it.

---

## Smell Test for Abstractions

Your abstraction is WRONG if:
- It requires boolean flags or "type" parameters to handle different cases
- It uses conditionals internally to support multiple modes
- You can't name it without "and" / "or" / "depending on"
- Changing one consumer's behavior breaks another consumer
- It's harder to understand than the duplication it replaced

Your abstraction is RIGHT if:
- It has a clear, single-concept name
- All consumers use it the same way
- Changing the abstraction means changing the underlying knowledge for ALL consumers
- It removes complexity rather than relocating it

---

## Cost Comparison

| | Duplication | Wrong Abstraction |
|---|---|---|
| Fix cost | Copy-paste the fix to N places | Untangle shared logic, verify all consumers, likely rewrite |
| Cognitive load | Low — each site is self-contained | High — must trace through layers of indirection |
| Change risk | Local — only affects this site | Global — affects all consumers of the abstraction |
| Discoverability | Obvious — the code is right there | Hidden — must find and understand the shared module |
| Deletion cost | Delete the block | Find all consumers, extract their logic back out, test everything |

**Default to duplication when uncertain. Abstract when the pattern is proven.**
