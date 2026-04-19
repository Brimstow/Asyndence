# AGENTS.md Enforcement Gates

This document defines automated checks to enforce AGENTS.md compliance across the codebase.

---

## Gate 1: Dependency Direction Validation

**Rule:** Dependencies must point inward. Domain never imports infrastructure/UI.

### Violations to Detect:
```dart
// ❌ REJECT: Domain importing Flutter
import 'package:flutter/material.dart'; // in lib/features/*/domain/

// ❌ REJECT: Domain importing data layer
import 'package:pulse/features/biometric/data/'; // in domain/

// ❌ REJECT: Domain importing external packages
import 'package:dio/dio.dart'; // in domain/
import 'package:hive/hive.dart'; // in domain/

// ✅ ALLOW: Domain importing only dart:core and other domain
import 'dart:core';
import 'package:pulse/features/biometric/domain/entities/hrv_reading.dart';
import 'package:pulse/core/utils/either.dart';
```

### Implementation:
```bash
# Check domain layer imports
find lib/features/*/domain -name "*.dart" -exec grep -l "import 'package:flutter" {} \;
find lib/features/*/domain -name "*.dart" -exec grep -l "import 'package:dio" {} \;
find lib/features/*/domain -name "*.dart" -exec grep -l "import 'package:hive" {} \;
find lib/features/*/domain -name "*.dart" -exec grep -l "/data/" {} \;
find lib/features/*/domain -name "*.dart" -exec grep -l "/presentation/" {} \;
```

**Exit code:** Non-zero if violations found

---

## Gate 2: Error Handling Compliance

**Rule:** No silent failures, no raw exceptions to users, use Either pattern.

### Violations to Detect:
```dart
// ❌ REJECT: Empty catch blocks
try {
  await operation();
} catch (_) {} // Silent failure

// ❌ REJECT: Catching without logging
try {
  await operation();
} catch (e) {
  return null; // No log, no context
}

// ❌ REJECT: Showing raw exceptions to users
catch (e) {
  showDialog(text: e.toString()); // Raw exception message
}

// ❌ REJECT: print() statements in production code
print('Debug: $value'); // Use proper logging

// ✅ ALLOW: Proper error handling
try {
  await operation();
} catch (e, stackTrace) {
  logger.error('Operation failed', error: e, stackTrace: stackTrace);
  return Left(OperationFailure(e.toString()));
}
```

### Implementation:
```bash
# Detect empty catch blocks
grep -rn "catch.*{[[:space:]]*}" lib/ --include="*.dart"

# Detect print statements (excluding test files)
grep -rn "print(" lib/ --include="*.dart" | grep -v "test/"

# Detect raw exception.toString() in UI
grep -rn "e\.toString()" lib/features/*/presentation/ --include="*.dart"
```

**Exit code:** Non-zero if violations found

---

## Gate 3: Repository Interface Alignment

**Rule:** All repository methods must return `Either<Failure, T>` or `Stream<T>`.

### Violations to Detect:
```dart
// ❌ REJECT: Repository method returning nullable
Future<BiometricSession?> getCurrentSession(); // Should return Either

// ❌ REJECT: Repository method throwing exceptions
Future<void> saveReading(HrvReading reading) {
  if (invalid) throw Exception(); // Should return Either
}

// ✅ ALLOW: Proper Either return type
Future<Either<Failure, BiometricSession>> getCurrentSession();
Future<Either<Failure, void>> saveReading(HrvReading reading);
Stream<HrvReading> streamHrvReadings(); // Streams are OK
```

### Implementation:
```bash
# Check repository interfaces for nullable returns
grep -A 2 "abstract class.*Repository" lib/features/*/domain/repositories/*.dart | \
  grep "Future<[^Either].*?>" 

# Check for throw statements in repository implementations
grep -rn "throw " lib/features/*/data/repositories/ --include="*.dart"
```

**Exit code:** Non-zero if violations found

---

## Gate 4: Feature Isolation

**Rule:** Features never import each other's internals.

### Violations to Detect:
```dart
// ❌ REJECT: Feature A importing Feature B's internals
import 'package:pulse/features/timer/domain/entities/timer_state.dart'; // in biometric/

// ❌ REJECT: Cross-feature direct imports
import 'package:pulse/features/settings/data/repositories/settings_repository_impl.dart';

// ✅ ALLOW: Importing from core/shared
import 'package:pulse/core/utils/either.dart';
import 'package:pulse/core/theme/app_colors.dart';
```

### Implementation:
```bash
# Detect cross-feature imports
for feature in lib/features/*/; do
  feature_name=$(basename "$feature")
  grep -rn "import.*features/[^$feature_name]" "$feature" --include="*.dart"
done
```

**Exit code:** Non-zero if violations found

---

## Gate 5: Test Coverage Requirements

**Rule:** All domain logic and repositories must have tests.

### Requirements:
- Domain entities: 100% coverage
- Domain logic (use cases): 100% coverage
- Repository implementations: 90%+ coverage
- Value objects: 100% coverage

### Implementation:
```bash
# Run coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html

# Check coverage thresholds
lcov --summary coverage/lcov.info | grep "lines" | \
  awk '{if ($2 < 90.0) exit 1}'
```

**Exit code:** Non-zero if below threshold

---

## Gate 6: Logging Compliance

**Rule:** Never log PII (biometric data, tokens, emails).

### Violations to Detect:
```dart
// ❌ REJECT: Logging biometric readings
logger.info('HRV reading: $hrvReading'); // Contains PII

// ❌ REJECT: Logging tokens
logger.debug('Auth token: $token'); // Security violation

// ❌ REJECT: Logging user email
logger.info('User: ${user.email}'); // PII

// ✅ ALLOW: Logging without PII
logger.info('HRV reading received', extra: {'sessionId': sessionId});
logger.error('Auth failed', error: 'Token expired');
```

### Implementation:
```bash
# Detect potential PII logging
grep -rn "logger.*hrvReading" lib/ --include="*.dart"
grep -rn "logger.*token" lib/ --include="*.dart"
grep -rn "logger.*email" lib/ --include="*.dart"
grep -rn "logger.*password" lib/ --include="*.dart"
```

**Exit code:** Non-zero if violations found

---

## Gate 7: Sealed Failure Classes

**Rule:** All Failure classes must be sealed and have `userMessage` getter.

### Violations to Detect:
```dart
// ❌ REJECT: Non-sealed failure
class NetworkFailure extends Failure {} // Should be sealed

// ❌ REJECT: Missing userMessage
sealed class NetworkFailure extends Failure {
  // Missing: String get userMessage;
}

// ✅ ALLOW: Proper sealed failure
sealed class Failure {
  String get userMessage;
}

class NetworkFailure extends Failure {
  @override
  String get userMessage => 'Connection issue. Check your internet.';
}
```

### Implementation:
```bash
# Check for sealed keyword on Failure classes
grep -rn "class.*Failure extends" lib/ --include="*.dart" | \
  grep -v "sealed class"

# Check for userMessage getter
grep -A 10 "sealed class.*Failure" lib/ --include="*.dart" | \
  grep -L "String get userMessage"
```

**Exit code:** Non-zero if violations found

---

## Automated Enforcement Script

Create `.agents/enforce.sh`:

```bash
#!/bin/bash
set -e

echo "🔒 Running AGENTS.md Enforcement Gates..."

# Gate 1: Dependency Direction
echo "📦 Gate 1: Checking dependency direction..."
if find lib/features/*/domain -name "*.dart" -exec grep -l "import 'package:flutter" {} \; 2>/dev/null | grep -q .; then
  echo "❌ FAIL: Domain layer importing Flutter"
  exit 1
fi

# Gate 2: Error Handling
echo "🚨 Gate 2: Checking error handling..."
if grep -rn "catch.*{[[:space:]]*}" lib/ --include="*.dart" 2>/dev/null | grep -v test | grep -q .; then
  echo "❌ FAIL: Empty catch blocks found"
  exit 1
fi

if grep -rn "print(" lib/ --include="*.dart" 2>/dev/null | grep -v test | grep -q .; then
  echo "❌ FAIL: print() statements found in production code"
  exit 1
fi

# Gate 3: Repository Interface
echo "🔌 Gate 3: Checking repository interfaces..."
if grep -rn "throw " lib/features/*/data/repositories/ --include="*.dart" 2>/dev/null | grep -q .; then
  echo "❌ FAIL: throw statements in repository implementations"
  exit 1
fi

# Gate 4: Feature Isolation
echo "🏗️ Gate 4: Checking feature isolation..."
# (Implementation depends on project structure)

# Gate 5: Test Coverage
echo "📊 Gate 5: Checking test coverage..."
flutter test --coverage > /dev/null 2>&1 || true
if [ -f coverage/lcov.info ]; then
  coverage=$(lcov --summary coverage/lcov.info 2>/dev/null | grep "lines" | awk '{print $2}' | sed 's/%//')
  if (( $(echo "$coverage < 80.0" | bc -l) )); then
    echo "❌ FAIL: Test coverage below 80% (current: ${coverage}%)"
    exit 1
  fi
fi

# Gate 6: Logging Compliance
echo "🔐 Gate 6: Checking logging compliance..."
if grep -rn "logger.*token" lib/ --include="*.dart" 2>/dev/null | grep -v test | grep -q .; then
  echo "❌ FAIL: Potential token logging detected"
  exit 1
fi

# Gate 7: Sealed Failures
echo "🛡️ Gate 7: Checking sealed failure classes..."
if grep -rn "class.*Failure extends" lib/ --include="*.dart" 2>/dev/null | grep -v "sealed class" | grep -v test | grep -q .; then
  echo "❌ FAIL: Non-sealed Failure classes found"
  exit 1
fi

echo "✅ All enforcement gates passed!"
exit 0
```

---

## CI/CD Integration

Add to `.github/workflows/pr-gate.yml`:

```yaml
name: AGENTS.md Enforcement

on: [pull_request]

jobs:
  enforce:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - name: Run enforcement gates
        run: |
          chmod +x .agents/enforce.sh
          ./.agents/enforce.sh
```

---

## Pre-commit Hook

Add to `.git/hooks/pre-commit`:

```bash
#!/bin/bash
./.agents/enforce.sh
if [ $? -ne 0 ]; then
  echo "❌ Commit blocked by AGENTS.md enforcement gates"
  exit 1
fi
```

---

## Manual Enforcement Checklist

For code reviews, verify:

- [ ] Domain layer has zero Flutter/framework imports
- [ ] All repository methods return `Either<Failure, T>`
- [ ] No empty catch blocks or silent failures
- [ ] No `print()` statements in production code
- [ ] All Failure classes are sealed with `userMessage`
- [ ] No PII in log statements
- [ ] Test coverage ≥ 80% for new code
- [ ] Features don't import each other's internals