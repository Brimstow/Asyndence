# Error Handling Guidelines

## Philosophy

Errors are not exceptions — they are expected outcomes that the system must handle gracefully.

**Rules:**
1. Never let an error crash the app silently.
2. Never swallow errors without logging.
3. Never show raw error messages to users.
4. Distinguish between recoverable errors (retry) and fatal errors (inform user, degrade gracefully).

---

## Error Classification

| Category | Example | User Impact | Handling |
|---|---|---|---|
| **Network** | API timeout, no internet, server 500 | Temporary | Retry with backoff, show offline state |
| **Auth** | Token expired, unauthorized | Recoverable | Auto-refresh token, re-authenticate if needed |
| **Validation** | Invalid input, malformed data | Preventable | Show field-level error, prevent submission |
| **Platform** | HealthKit permission denied, watch disconnected | Degraded | Inform user, offer alternative flow |
| **AI Service** | ElevenLabs rate limit, InsForge timeout | Non-critical | Fall back to text-only, retry in background |
| **Fatal** | Corrupted local DB, unrecoverable state | Critical | Log to crash service, show recovery screen |

---

## Structured Error Types

Use sealed classes (or equivalent) for domain errors. Never pass raw exceptions across layer boundaries.

```dart
sealed class Failure {
  String get userMessage;
}

class NetworkFailure extends Failure {
  final int? statusCode;
  final String? serverMessage;
  
  @override
  String get userMessage => 'Connection issue. Check your internet and try again.';
}

class AuthFailure extends Failure {
  @override
  String get userMessage => 'Session expired. Please sign in again.';
}

class BiometricFailure extends Failure {
  final BiometricError reason; // permissionDenied, deviceNotSupported, watchDisconnected
  
  @override
  String get userMessage => switch (reason) {
    BiometricError.permissionDenied => 'Health data access needed. Enable in Settings.',
    BiometricError.watchDisconnected => 'Watch disconnected. Session continues without biometrics.',
    BiometricError.deviceNotSupported => 'Your device doesn\'t support HRV monitoring.',
  };
}

class AiServiceFailure extends Failure {
  @override
  String get userMessage => 'Recovery suggestion unavailable. Try again after your break.';
}
```

---

## Either Pattern for Use Cases

Use cases return `Either<Failure, Success>` — never throw exceptions for expected error paths.

```dart
Future<Either<Failure, RecoveryProtocol>> generateRecovery(BiometricSnapshot snapshot) async {
  try {
    final prescription = await aiService.generatePrescription(snapshot);
    return Right(prescription);
  } on TimeoutException {
    return Left(AiServiceFailure());
  } on AuthException {
    return Left(AuthFailure());
  }
}
```

**Rules:**
- Exceptions are for truly unexpected failures (programming errors, corrupted state).
- Expected error paths (network down, token expired, permission denied) use `Either` or sealed result types.
- Presentation layer maps `Failure` to user-facing messages. Domain never contains UI strings.

---

## Retry Strategy

| Error Type | Retry? | Strategy |
|---|---|---|
| Network timeout | Yes | Exponential backoff: 1s, 2s, 4s, max 3 attempts |
| Server 500 | Yes | Same backoff, max 2 attempts |
| Server 429 (rate limit) | Yes | Respect `Retry-After` header |
| Auth 401 | Once | Refresh token, retry original request once |
| Server 400 (bad request) | No | Log, report bug — this is a client error |
| Permission denied | No | Inform user, offer to open Settings |
| AI service failure | No (for UX) | Fall back to text-only immediately, retry in background |

---

## Graceful Degradation

PULSE must remain usable even when non-critical services fail:

| Service Down | App Behavior |
|---|---|
| InsForge AI Gateway | Timer works. Recovery falls back to default protocol (no AI personalization). |
| ElevenLabs TTS | Timer works. Recovery shows text instructions instead of voice. |
| InsForge Realtime (sync) | Timer works locally. Cross-device sync paused. Resync on reconnect. |
| Synheart-Wear (watch) | Timer works. Session runs without biometric data. Recovery uses default protocol. |
| Internet completely offline | Timer works. All local features work. Cloud features queue and sync later. |

**Core principle:** The timer always works. Everything else degrades gracefully. A user should never be blocked from starting a focus session because a secondary service is down.

---

## Logging and Observability

### What to log:
- All errors (with context: what was the user doing, what was the state)
- API call failures (endpoint, status code, duration)
- State transitions that fail (timer event rejected, sync conflict)

### What NEVER to log:
- Biometric readings (PII)
- Auth tokens or API keys
- User email or personal identifiers
- Full request/response bodies containing health data

### Log levels:
| Level | When | Shipped in Release? |
|---|---|---|
| `debug` | Development tracing | No |
| `info` | Significant state changes | No |
| `warning` | Recoverable issues | Yes (to crash service) |
| `error` | Failures requiring attention | Yes (to crash service) |

---

## User-Facing Error Patterns

### Transient errors (network, timeout):
- Show non-intrusive banner or snackbar
- Include "Retry" action
- Auto-dismiss after successful retry
- Never block the entire screen for a transient error

### Degraded state (service down):
- Show subtle indicator that feature is unavailable
- Explain what still works
- "Voice guidance unavailable. Showing text instructions."

### Critical errors (can't continue):
- Full-screen error with clear explanation
- "What happened" + "What you can do"
- Offer: retry, go to home, contact support
- Log full context to crash reporting service

### Permission errors:
- Explain why the permission matters for their experience
- Deep link to OS Settings
- Never block the core app. Timer works without any permissions.

---

## Anti-Patterns to Reject

```dart
// BAD: Catching everything and doing nothing
try {
  await someOperation();
} catch (_) {} // Silent failure. Bug generator.

// BAD: Showing raw exception to user
catch (e) {
  showDialog(text: e.toString()); // "SocketException: OS Error..."
}

// BAD: Retrying forever
while (true) {
  try { await fetch(); break; } catch (_) { await Future.delayed(1.second); }
}

// BAD: Throwing exceptions for expected cases
if (!user.hasPermission) throw NoPermissionException(); // Use Either instead
```
