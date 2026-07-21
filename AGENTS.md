# AGENTS.md

## Project: Asyndence (Ultradian Focus Timer)

This file provides conditional guidelines for AI agents and developers working on this codebase. Sub-files contain detailed rules — load only the relevant file for your current task to keep context lean.

---

## Conditional Guidelines

Load a sub-file ONLY when your current task matches its trigger condition.

### `.agents/modular-design.md`

**Load when:** Creating new packages, features, or modules. Deciding where code belongs. Drawing boundaries between layers. Structuring imports or dependencies.

**Covers:** Module boundaries, dependency rules, feature isolation, shared kernel design, when to split vs. when to keep together.

---

### `.agents/dry-principles.md`

**Load when:** Extracting shared logic. Creating abstractions, utilities, or helper functions. Reviewing code for duplication. Deciding whether to deduplicate or leave repeated code.

**Covers:** When DRY applies (knowledge duplication), when it doesn't (incidental similarity), AHA principle, Rule of Three, the cost of wrong abstractions.

---

### `.agents/paradigms.md`

**Load when:** Designing a new component, service, or data flow. Choosing between classes vs. pure functions vs. streams. Structuring state management. Writing business logic or data transformations.

**Covers:** When to use OOP, functional, reactive, or declarative paradigms. Decision matrix. Paradigm selection per problem type.

---

### `.agents/security.md`

**Load when:** Handling user data, auth tokens, API keys, or biometric readings. Implementing storage, network calls, or permission requests. Preparing a release build. Reviewing for vulnerabilities.

**Covers:** OWASP Mobile Top 10 applied to Flutter, biometric data protection rules, secrets management, runtime security, pre-release security checklist.

---

### `.agents/testing.md`

**Load when:** Writing tests, setting up test infrastructure, deciding what to test or what not to test. Reviewing test coverage. Structuring test files.

**Covers:** Unit/widget/integration/golden test strategy, naming conventions, testing real-time streams, testing state machines, CI test tiers, what NOT to test.

---

### `.agents/ci-cd.md`

**Load when:** Configuring pipelines, deployment workflows, or quality gates. Managing build environments, secrets injection, or release processes.

**Covers:** Three-pipeline architecture (PR gate, staging, production), secrets management in CI, branch strategy, quality gate conditions, staged rollout, post-deploy monitoring.

---

### `.agents/error-handling.md`

**Load when:** Implementing error paths, try/catch blocks, user-facing error messages, retry logic, or fallback behavior. Designing for offline/degraded states.

**Covers:** Error classification, Either pattern, retry strategies, graceful degradation rules, logging policy, user-facing error UX patterns, anti-patterns to reject.

---

### `.agents/gate-8-cipher-upload.md`

**Load when:** Completing a development phase or milestone. Ending a session. Uploading context to Cipher memory. Looking for spec files. Wondering where plans/specs are stored.

**Covers:** Spec persistence workflow (`sync-specs.ps1`), Cipher memory upload (`upload-to-cipher.ps1`), what gets captured, agent instructions for context upload, file locations.

**Always apply these rules:**
- Specs created during plan mode **MUST** be persisted to `docs/specs/` before session end.
- After completing a phase or significant feature, run the Cipher upload workflow.
- Never rely on Qoder's AppData cache as the only copy of a spec.

---

## Core Principles (Always Active)

These apply at all times without loading sub-files:

1. **Dependencies point inward.** Domain logic never imports infrastructure, UI, or framework code.
2. **Favor composition over inheritance.** Prefer interfaces + implementations over deep class hierarchies.
3. **Optimize for change, not for reuse.** Code that's easy to delete is better than code that's easy to reuse.
4. **Name things by what they do, not how they're implemented.** `BiometricProvider`, not `SynheartWearWrapper`.
5. **One module, one reason to change.** If a module has two reasons to change, it's two modules.
6. **No machine co-author attribution.** Do not add `Co-authored-by: factory-droid[bot]` or any other machine/bot co-author line to git commits. Commits are authored by the user only.

---

## Enforcement Gates

Automated compliance checks are available to validate adherence to these guidelines:

**Run enforcement checks:**
```bash
# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File .agents/enforce.ps1

# Linux/Mac (Bash)
bash .agents/enforce.sh
```

**What gets checked:**
- ✓ Gate 1: Dependency direction (domain never imports Flutter/infrastructure)
- ✓ Gate 2: Error handling (no empty catch blocks, no print() statements)
- ✓ Gate 3: Repository interfaces (Either<Failure, T> pattern)
- ✓ Gate 4: Feature isolation (no cross-feature imports)
- ✓ Gate 5: Test coverage (≥80% recommended)
- ✓ Gate 6: Logging compliance (no PII in logs)
- ✓ Gate 7: Sealed failure classes
- ✓ Gate 8: Cipher memory upload (captures session context for knowledge retention)

See [`.agents/enforcement-gates.md`](.agents/enforcement-gates.md) for detailed rules and implementation.

**Spec Persistence:**
Sync spec/plan files from Qoder's internal cache to the project repo:
```bash
powershell -ExecutionPolicy Bypass -File .agents/sync-specs.ps1
```
All specs persist in `docs/specs/` — the single source of truth for implementation plans.

**Cipher Memory Upload:**
After successful development sessions, upload context to Cipher memory:
```bash
powershell -ExecutionPolicy Bypass -File .agents/upload-to-cipher.ps1
```

This auto-syncs specs, gathers git context, and prepares a session summary for Cipher ingestion.
See [`.agents/gate-8-cipher-upload.md`](.agents/gate-8-cipher-upload.md) for details.

**Pre-commit hook:** Add to `.git/hooks/pre-commit` to enforce before commits.
