# Security Guidelines

## Context: PULSE Handles Biometric Health Data

PULSE collects, transmits, and stores HRV, heart rate, and energy self-reports. This is **sensitive health data** subject to:
- GDPR Article 9 (special category: health data)
- Apple HealthKit/Google Health Connect privacy requirements
- App Store/Play Store health data policies

Security is not optional. A breach of biometric data is irreversible — you cannot change someone's heart rate patterns like you can change a password.

---

## OWASP Mobile Top 10 — Applied to PULSE

### M1: Improper Credential Usage
- **Never** hardcode API keys, InsForge tokens, or ElevenLabs keys in source.
- Store secrets in platform keystores: Android Keystore / iOS Keychain via `flutter_secure_storage`.
- Use `--dart-define` for build-time environment injection. Never ship debug configs to production.
- Rotate API keys on suspected leakage immediately.

### M3: Insecure Authentication/Authorization
- Use InsForge Auth (OAuth2/PKCE flow). Never roll custom auth.
- Access tokens: short-lived (15 min). Refresh tokens: stored in secure storage only.
- Biometric auth (Face ID / fingerprint) as optional MFA layer for sensitive actions (account deletion, data export).
- Server-side authorization for all data access. Never trust client-side role checks.

### M5: Insecure Communication
- HTTPS only. No HTTP, not even in development.
- Certificate/SPKI pinning for InsForge API and ElevenLabs API endpoints.
- Validate TLS certificates. Reject self-signed in production.
- Use `dio` with interceptors for all network calls. Add certificate pinning via `dio_certificate_pinning` or equivalent.

### M6: Inadequate Privacy Controls
- Biometric data (HRV, HR) is PII. Classify and treat accordingly.
- Request only necessary HealthKit/Health Connect permissions. Explain why in permission dialogs.
- Provide data export and deletion functionality (GDPR right to erasure).
- Never log biometric readings to console, analytics, or crash reports.

### M9: Insecure Data Storage
- **Never** store biometric data in SharedPreferences, plain SQLite, or unencrypted files.
- Use encrypted local storage (Hive with AES, or `flutter_secure_storage` for tokens).
- Clear all cached biometric data on logout and account deletion.
- Mask app content in task switcher (`FLAG_SECURE` on Android, lifecycle snapshot protection on iOS).
- Disable keyboard autocomplete on sensitive input fields.

### M10: Insufficient Cryptography
- AES-256-GCM for data at rest.
- Never hardcode encryption keys. Derive from platform keystore.
- Use well-tested packages (`encrypt`, `pointycastle`). Never roll custom crypto.

---

## Biometric Data Protection Rules

These rules are non-negotiable for any code that touches HRV, heart rate, or health data:

1. **Minimize collection.** Only collect what's needed for the current session. Don't hoard historical raw readings client-side.
2. **Encrypt in transit.** All biometric data from watch → phone → backend travels over encrypted channels only.
3. **Encrypt at rest.** Local biometric cache uses encrypted storage. Backend uses encrypted columns.
4. **Anonymize for AI.** When sending data to InsForge AI Gateway for recovery prescriptions, strip direct identifiers. Send session metrics, not raw user-linked readings.
5. **Retention limits.** Define and enforce data retention. Raw HRV readings older than 90 days should be aggregated and raw data deleted.
6. **User control.** Users can view, export, and delete all their biometric data from within the app.
7. **No third-party sharing.** Biometric data is never shared with third-party analytics, ad networks, or any external service beyond the AI processing pipeline.

---

## Secrets Management

### What goes where:

| Secret | Storage | Notes |
|---|---|---|
| InsForge API key | CI environment variable → injected via `--dart-define` at build time | Never in source |
| ElevenLabs API key | Backend Edge Function environment variable | Never on client |
| User auth tokens | `flutter_secure_storage` (Keychain/Keystore) | Short-lived, auto-refresh |
| Encryption keys | Platform keystore (hardware-backed) | Never exported, never logged |
| RevenueCat public key | Acceptable in source (public key by design) | — |

### Rules:
- `.env` files are **gitignored**. Always. No exceptions.
- No secret in any file that is committed to version control.
- CI/CD secrets stored in GitHub Secrets / Codemagic encrypted variables.
- If a key leaks, rotate immediately. Assume compromise. No "it was only for a second."

---

## Runtime Security

- **Root/jailbreak detection.** Detect compromised devices. Warn user; optionally restrict biometric features on rooted devices.
- **Code obfuscation.** Always build release with `--obfuscate --split-debug-info`.
- **Anti-tampering.** Consider `freeRASP` or Talsec for runtime integrity checks.
- **No debug code in production.** Strip all `print()`, `debugPrint()`, `assert()` with debug flags. Use structured logging via a logger service that is silent in release mode.
- **Prevent screenshot/screen recording** of sensitive health screens (biometric detail views).

---

## Pre-Release Security Checklist

Before every production release:

```
[ ] No hardcoded secrets in source (search for "key", "token", "secret", "password")
[ ] flutter_secure_storage used for all tokens
[ ] HTTPS enforced, certificate pinning active
[ ] --obfuscate flag in release build command
[ ] Debug logging disabled in release mode
[ ] Biometric data encrypted at rest
[ ] App masked in task switcher
[ ] HealthKit/Health Connect permissions minimal and justified
[ ] Data deletion flow tested end-to-end
[ ] Dependency audit: no known vulnerabilities (flutter pub outdated)
[ ] No sensitive data in crash reports or analytics events
```
