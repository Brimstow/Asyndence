## Summary

<!-- Brief description of what this PR does -->

## Type of Change

- [ ] Bug fix
- [ ] New feature
- [ ] Refactoring
- [ ] Platform integration (Windows/macOS/Linux/Android/iOS)
- [ ] Security hardening
- [ ] Documentation
- [ ] CI/CD

## Biometric/Health Data Checklist

_If this PR touches biometric data paths, confirm ALL of the following:_

- [ ] No biometric data (HRV, HR) is logged to console, analytics, or crash reports
- [ ] Encrypted storage used for any persisted health data (Hive AES / flutter_secure_storage)
- [ ] No hardcoded secrets, API keys, or tokens introduced
- [ ] Permission dialogs explain why data is needed (OWASP M6)

_If this PR does NOT touch biometric data, check here:_
- [ ] N/A — no biometric/health data involved

## Architecture Compliance

- [ ] Domain layer has no Flutter/infrastructure imports (Gate 1)
- [ ] No empty catch blocks or `print()` statements (Gate 2)
- [ ] Repository interfaces use `Either<Failure, T>` pattern (Gate 3)
- [ ] No cross-feature imports (Gate 4)
- [ ] Sealed failure classes for error types (Gate 7)

## Testing

- [ ] Unit tests added/updated
- [ ] Widget tests added/updated (if UI changed)
- [ ] All existing tests pass

## How to Test

1.
2.
3.
