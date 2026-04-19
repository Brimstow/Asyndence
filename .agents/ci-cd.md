# CI/CD Guidelines

## Pipeline Architecture

Three-pipeline approach:

1. **PR Quality Gate** — Runs on every pull request. Fast. Blocks merge if failing.
2. **Staging Pipeline** — Runs on push to `develop`/`staging`. Builds signed artifacts. Deploys to testers.
3. **Production Pipeline** — Runs on push to `main` or release tag. Obfuscates, uploads symbols, deploys to stores.

---

## PR Quality Gate (< 5 minutes)

Runs on every PR. Must pass before merge is allowed.

```
Steps:
1. flutter pub get
2. dart format --output=none --set-exit-if-changed .
3. flutter analyze --fatal-infos
4. flutter test --coverage
5. Coverage threshold check (fail if < 80% on domain/application layers)
6. Dependency vulnerability scan (flutter pub outdated --mode=null-safety)
```

**Rules:**
- This pipeline must stay under 5 minutes. If it exceeds that, move slower tests to staging.
- `flutter analyze` must pass with zero warnings in domain and application layers.
- Format check is non-negotiable. No style debates in PRs.

---

## Staging Pipeline (< 15 minutes)

Triggers on push to `develop` or `staging` branch.

```
Steps:
1. All PR gate checks (format, analyze, unit tests)
2. Integration tests on emulator/simulator
3. Build signed debug artifact (Android APK + iOS simulator build)
4. Inject staging environment config via --dart-define
5. Deploy to Firebase App Distribution (Android) + TestFlight (iOS)
6. Notify team (Slack/Discord webhook)
```

**Rules:**
- Uses staging API endpoints, staging InsForge project.
- Signed with debug/staging keystore (NOT production).
- Testers receive builds automatically. No manual upload.

---

## Production Pipeline (< 30 minutes)

Triggers on push to `main` or published GitHub release.

```
Steps:
1. Full test suite (unit + widget + integration)
2. Security scan (dependency audit, secret detection)
3. Build release artifacts:
   - Android: --obfuscate --split-debug-info=build/symbols
   - iOS: Release archive with proper provisioning
4. Upload debug symbols to Sentry/Crashlytics
5. Deploy:
   - Android → Google Play (staged rollout: 5% → 25% → 100%)
   - iOS → App Store Connect (manual release after review)
6. Tag release in git
7. Post-deploy health check (crash rate monitoring for 24h)
```

**Rules:**
- Production builds are ALWAYS obfuscated.
- Debug symbols are ALWAYS uploaded for crash deobfuscation.
- Staged rollout is mandatory. Never 100% on day one.
- Rollback plan: revert to previous release if crash rate exceeds 1% threshold.

---

## Secrets in CI

| Secret | Storage Location | Injected How |
|---|---|---|
| Android keystore (base64) | CI encrypted variable | Decoded at build time, never committed |
| iOS certificates/profiles | CI encrypted variable or Fastlane match | Keychain import during build |
| InsForge API key (staging) | CI environment variable | `--dart-define=INSFORGE_KEY=$SECRET` |
| InsForge API key (production) | CI environment variable (production env) | Same mechanism, different variable |
| Google Play service account | CI encrypted variable | Used by Fastlane/upload action |
| App Store Connect API key | CI encrypted variable | Used by Fastlane for iOS deployment |
| Sentry DSN | CI environment variable | Injected at build time |

**Rules:**
- Never echo secrets in CI logs. Use `--quiet` flags.
- Separate CI environments: `staging` secrets can't access `production` secrets.
- Rotate keys quarterly or immediately on suspected exposure.

---

## Branch Strategy

```
main (production) ← staging ← develop ← feature/*
                                        ← fix/*
```

| Branch | Purpose | Pipeline | Deploy Target |
|---|---|---|---|
| `feature/*`, `fix/*` | Development work | PR Quality Gate | — |
| `develop` | Integration branch | Staging Pipeline | Firebase App Distribution / TestFlight |
| `staging` | Pre-release validation | Staging Pipeline (extended) | Beta testers |
| `main` | Production releases | Production Pipeline | App Store / Play Store |

---

## Quality Gates (Block Conditions)

A PR cannot merge if ANY of these fail:

- [ ] `dart format` check fails (code not formatted)
- [ ] `flutter analyze` has errors or warnings
- [ ] Unit/widget tests fail
- [ ] Coverage drops below threshold on changed files
- [ ] Known critical dependency vulnerability detected

A release cannot ship if:

- [ ] Integration tests fail on device
- [ ] Security scan finds High/Critical issues
- [ ] Build size exceeds defined budget (APK < 50MB, IPA < 100MB)
- [ ] Crash rate in staging exceeds 0.5%

---

## Environment Configuration

Three environments, completely isolated:

| Environment | Backend | API Keys | Build Mode | Logging |
|---|---|---|---|---|
| `dev` | Local/dev InsForge project | Dev keys | Debug | Verbose |
| `staging` | Staging InsForge project | Staging keys | Profile | Structured |
| `production` | Production InsForge project | Production keys | Release | Errors only |

Configuration injected at build time via `--dart-define`. Never stored in committed files.

---

## Monitoring Post-Deploy

After every production release, monitor for 48 hours:

- **Crash rate** — Must stay below 1%. Alert at 0.5%.
- **ANR rate** (Android) — Must stay below 0.5%.
- **API error rate** — Compare to pre-release baseline.
- **User reviews** — Watch for new 1-star reviews mentioning crashes.
- **Staged rollout progression** — Only advance if metrics are healthy.

If any metric breaches threshold: halt rollout, investigate, patch or rollback.
