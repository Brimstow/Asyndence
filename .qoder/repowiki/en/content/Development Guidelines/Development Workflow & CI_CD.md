# Development Workflow & CI/CD

<cite>
**Referenced Files in This Document**
- [AGENTS.md](file://AGENTS.md)
- [.agents/ci-cd.md](file://.agents/ci-cd.md)
- [.agents/project-state-and-phases.md](file://.agents/project-state-and-phases.md)
- [.agents/testing.md](file://.agents/testing.md)
- [.agents/modular-design.md](file://.agents/modular-design.md)
- [.agents/dry-principles.md](file://.agents/dry-principles.md)
- [.agents/paradigms.md](file://.agents/paradigms.md)
- [.agents/security.md](file://.agents/security.md)
- [analysis_options.yaml](file://analysis_options.yaml)
- [pubspec.yaml](file://pubspec.yaml)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Core Components](#core-components)
4. [Architecture Overview](#architecture-overview)
5. [Detailed Component Analysis](#detailed-component-analysis)
6. [Dependency Analysis](#dependency-analysis)
7. [Performance Considerations](#performance-considerations)
8. [Troubleshooting Guide](#troubleshooting-guide)
9. [Conclusion](#conclusion)
10. [Appendices](#appendices)

## Introduction
This document describes the end-to-end development lifecycle for the PULSE Ultradian Focus Timer project, including branching and merging strategies, code review and pull request guidelines, automated testing in CI pipelines, build verification, and deployment automation. It also documents feature development, bug fixes, release management, and the QODO workflow automation system and agent-based development practices that guide decisions across the project.

## Project Structure
The repository is a Flutter application with platform targets for Android, iOS, Windows, macOS, and Linux. The codebase follows a layered clean architecture with a strong separation between domain, application, data, and presentation layers. A set of agent-driven guidelines governs design, testing, CI/CD, security, and modularity.

```mermaid
graph TB
subgraph "Flutter Application"
MAIN["lib/main.dart"]
ROUTING["lib/routing/app_router.dart"]
CORE["lib/core/"]
FEATURES["lib/features/"]
end
subgraph "Platform Integrations"
WIN["android/"]
IOS["ios/"]
W["windows/"]
M["macos/"]
LNX["linux/"]
end
subgraph "Testing"
TESTS["test/"]
end
subgraph "Docs & Agents"
AG["AGENTS.md"]
AG1[".agents/ci-cd.md"]
AG2[".agents/testing.md"]
AG3[".agents/modular-design.md"]
AG4[".agents/dry-principles.md"]
AG5[".agents/paradigms.md"]
AG6[".agents/security.md"]
AG7[".agents/project-state-and-phases.md"]
end
MAIN --> ROUTING
MAIN --> CORE
MAIN --> FEATURES
CORE --> WIN
CORE --> IOS
CORE --> W
CORE --> M
CORE --> LNX
TESTS --> CORE
TESTS --> FEATURES
AG --> AG1
AG --> AG2
AG --> AG3
AG --> AG4
AG --> AG5
AG --> AG6
AG --> AG7
```

**Diagram sources**
- [AGENTS.md:1-78](file://AGENTS.md#L1-L78)
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)
- [.agents/testing.md:1-195](file://.agents/testing.md#L1-L195)
- [.agents/modular-design.md:1-124](file://.agents/modular-design.md#L1-L124)
- [.agents/dry-principles.md:1-142](file://.agents/dry-principles.md#L1-L142)
- [.agents/paradigms.md:1-172](file://.agents/paradigms.md#L1-L172)
- [.agents/security.md:1-115](file://.agents/security.md#L1-L115)
- [.agents/project-state-and-phases.md:1-259](file://.agents/project-state-and-phases.md#L1-L259)

**Section sources**
- [AGENTS.md:1-78](file://AGENTS.md#L1-L78)
- [.agents/project-state-and-phases.md:190-246](file://.agents/project-state-and-phases.md#L190-L246)

## Core Components
- Clean architecture layers: domain (pure logic), application (use cases/state), data (implementations), presentation (widgets).
- Riverpod v2 for reactive state and dependency injection.
- Freezed entities and sealed failure types for immutability and explicit error handling.
- go_router for navigation.
- Platform integrations: Windows taskbar progress, system tray, dynamic taskbar icon; macOS/Linux planned.
- CI/CD three-pipeline architecture: PR Quality Gate, Staging, Production.
- Agent-driven development: modular design, DRY principles, paradigms, testing, security, and project phases.

**Section sources**
- [.agents/project-state-and-phases.md:18-86](file://.agents/project-state-and-phases.md#L18-L86)
- [.agents/project-state-and-phases.md:190-246](file://.agents/project-state-and-phases.md#L190-L246)
- [.agents/ci-cd.md:3-10](file://.agents/ci-cd.md#L3-L10)
- [.agents/testing.md:1-14](file://.agents/testing.md#L1-L14)

## Architecture Overview
The system enforces strict dependency direction and feature isolation. Domain logic remains agnostic of frameworks and infrastructure. Platform-specific implementations are isolated behind interfaces and activated at runtime.

```mermaid
graph LR
PRE["Presentation<br/>Widgets, Pages"] --> APP["Application<br/>Use Cases, State Notifiers"]
APP --> DOM["Domain<br/>Entities, Value Objects, Interfaces"]
DOM -. "never imports outward" .- DATA["Data<br/>Implementations, Repositories"]
subgraph "Platform Layer"
PS["PlatformService (interface)"]
WIN["WindowsPlatformService"]
MAC["MacosPlatformService (planned)"]
LNX["LinuxPlatformService (planned)"]
end
PS --> WIN
PS --> MAC
PS --> LNX
```

**Diagram sources**
- [.agents/project-state-and-phases.md:228-233](file://.agents/project-state-and-phases.md#L228-L233)
- [.agents/modular-design.md:105-121](file://.agents/modular-design.md#L105-L121)

**Section sources**
- [.agents/modular-design.md:3-18](file://.agents/modular-design.md#L3-L18)
- [.agents/project-state-and-phases.md:228-233](file://.agents/project-state-and-phases.md#L228-L233)

## Detailed Component Analysis

### Development Lifecycle Phases
The project tracks completed work and remaining phases, including desktop platform integration, biometric integration, AI recovery prescriptions, cross-device sync, payment/monetization, CI/CD setup, security hardening, and visual polish.

```mermaid
flowchart TD
START(["Initial Concept"]) --> MVP["Core Timer MVP"]
MVP --> DESKTOP["Windows Integration<br/>Taskbar, Tray, Dynamic Icon"]
DESKTOP --> PHASES["Remaining Phases:<br/>macOS/Linux, Biometrics, AI Recovery, Sync, Payments, CI/CD, Security, Visual Polish"]
PHASES --> RELEASE["Release Planning"]
RELEASE --> MONITOR["Post-Deploy Monitoring"]
```

**Section sources**
- [.agents/project-state-and-phases.md:18-86](file://.agents/project-state-and-phases.md#L18-L86)
- [.agents/project-state-and-phases.md:104-186](file://.agents/project-state-and-phases.md#L104-L186)

### Branching and Merge Strategies
- Branches: feature/*, fix/*, develop, staging, main.
- Merge to develop for integration; promote to staging for pre-release validation; main for production.
- Pull Requests must pass the PR Quality Gate before merge.

```mermaid
flowchart LR
F["feature/* or fix/*"] --> D["develop"]
D --> S["staging"]
S --> M["main"]
```

**Section sources**
- [.agents/ci-cd.md:101-114](file://.agents/ci-cd.md#L101-L114)

### Code Review and Pull Request Guidelines
- PR Quality Gate must pass: formatting, analysis, unit/widget tests, coverage thresholds, dependency vulnerability scan.
- PRs cannot merge if any quality gate fails.
- Emphasize DRY principles, paradigm-appropriate design, and modular boundaries.

```mermaid
flowchart TD
PR["Open PR"] --> GATE["Quality Gate"]
GATE --> PASS{"All checks pass?"}
PASS --> |No| HOLD["Address issues and re-run"]
PASS --> |Yes| MERGE["Merge to develop"]
MERGE --> STAGE["Staging Pipeline"]
STAGE --> PROD["Production Pipeline"]
```

**Section sources**
- [.agents/ci-cd.md:13-31](file://.agents/ci-cd.md#L13-L31)
- [.agents/ci-cd.md:117-126](file://.agents/ci-cd.md#L117-L126)
- [.agents/dry-principles.md:16-37](file://.agents/dry-principles.md#L16-L37)
- [.agents/paradigms.md:135-158](file://.agents/paradigms.md#L135-L158)

### Automated Testing in CI Pipelines
- PR gate: format, analyze, unit/widget tests, coverage threshold, dependency scan.
- Staging: PR gate plus integration tests, signed debug artifacts, distribution to testers.
- Production: full suite, security scan, obfuscated builds, staged rollout, symbol upload, post-deploy monitoring.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Repo as "Repo"
participant CI as "CI"
participant Gate as "PR Gate"
participant Stage as "Staging Pipeline"
participant Prod as "Production Pipeline"
Dev->>Repo : Push feature branch
Repo->>CI : Trigger PR gate
CI->>Gate : Run format, analyze, unit/widget tests, coverage, vuln scan
Gate-->>CI : Pass/Fail
Dev->>Repo : Open PR
Repo->>CI : Gate again on PR updates
Dev->>Repo : Merge to develop
Repo->>CI : Trigger staging
CI->>Stage : Run integration tests, build signed artifacts, deploy to testers
Dev->>Repo : Merge to staging/main
Repo->>CI : Trigger production
CI->>Prod : Full tests, security scan, obfuscate, staged rollout, symbol upload
```

**Diagram sources**
- [.agents/ci-cd.md:13-72](file://.agents/ci-cd.md#L13-L72)

**Section sources**
- [.agents/ci-cd.md:13-72](file://.agents/ci-cd.md#L13-L72)
- [.agents/testing.md:187-195](file://.agents/testing.md#L187-L195)

### Build Verification and Deployment Automation
- Build flags: obfuscation, split debug info for Android; Release archive for iOS.
- Symbols uploaded to Sentry/Crashlytics.
- Staged rollout: 5% → 25% → 100%.
- Post-deploy health checks: crash rate, ANR rate, API error rate, user reviews.

```mermaid
flowchart TD
BUILD["Build Artifacts"] --> SYMBOLS["Upload Debug Symbols"]
SYMBOLS --> DEPLOY["Deploy to Stores"]
DEPLOY --> ROLL["Staged Rollout"]
ROLL --> MON["Monitor Metrics"]
MON --> DECIDE{"Metrics OK?"}
DECIDE --> |Yes| NEXT["Advance to next tier"]
DECIDE --> |No| PATCH["Investigate, Patch or Rollback"]
```

**Section sources**
- [.agents/ci-cd.md:55-78](file://.agents/ci-cd.md#L55-L78)
- [.agents/ci-cd.md:150-160](file://.agents/ci-cd.md#L150-L160)

### Feature Development and Bug Fixes
- Follow modular design: single responsibility, inward-pointing dependencies, feature isolation.
- Use paradigms appropriately: OOP for entities/interfaces, functional for pure state machines/data transforms, reactive for streams, declarative for UI.
- Apply DRY principles: avoid premature abstraction; wait for the third occurrence; ensure unified knowledge representation.

```mermaid
flowchart TD
IDEA["Feature/Bug Idea"] --> DESIGN["Design with Agents"]
DESIGN --> MOD["Modular Design"]
MOD --> PARA["Paradigm Selection"]
PARA --> DRY["DRY Principles"]
DRY --> IMPLEMENT["Implement"]
IMPLEMENT --> TEST["Test (Unit/Widget/Integration)"]
TEST --> REVEIW["Code Review"]
REVEIW --> PR["Pull Request"]
```

**Section sources**
- [.agents/modular-design.md:21-58](file://.agents/modular-design.md#L21-L58)
- [.agents/paradigms.md:14-25](file://.agents/paradigms.md#L14-L25)
- [.agents/dry-principles.md:16-37](file://.agents/dry-principles.md#L16-L37)

### Release Management
- Release triggers: push to main or published GitHub release.
- Quality gates for release: integration tests, security scan, build size budget, crash rate thresholds.
- Rollback plan: revert to previous release if crash rate exceeds threshold.

```mermaid
flowchart TD
READY["Ready for Release"] --> QA["QA Checks"]
QA --> PASS{"All gates pass?"}
PASS --> |No| HOLD["Hold release, address issues"]
PASS --> |Yes| BUILD["Build Release Artifacts"]
BUILD --> DEPLOY["Deploy to Stores"]
DEPLOY --> MON["Post-Deploy Monitoring"]
```

**Section sources**
- [.agents/ci-cd.md:117-133](file://.agents/ci-cd.md#L117-L133)
- [.agents/ci-cd.md:74-78](file://.agents/ci-cd.md#L74-L78)

### QODO Workflow Automation and Agent-Based Development
- AGENTS.md lists conditional agent sub-files for modular design, DRY, paradigms, security, testing, CI/CD, and error handling.
- Core principles apply continuously: inward dependencies, composition over inheritance, optimize for change, naming by behavior, single reason to change.
- Project-state-and-phases.md enumerates roadmap phases and current state, ensuring context survives memory constraints.

```mermaid
graph TB
AG["AGENTS.md"]
MD[".agents/modular-design.md"]
DP[".agents/dry-principles.md"]
PA[".agents/paradigms.md"]
SE[".agents/security.md"]
TE[".agents/testing.md"]
CI[".agents/ci-cd.md"]
PP[".agents/project-state-and-phases.md"]
AG --> MD
AG --> DP
AG --> PA
AG --> SE
AG --> TE
AG --> CI
AG --> PP
```

**Diagram sources**
- [AGENTS.md:9-78](file://AGENTS.md#L9-L78)
- [.agents/project-state-and-phases.md:248-259](file://.agents/project-state-and-phases.md#L248-L259)

**Section sources**
- [AGENTS.md:9-78](file://AGENTS.md#L9-L78)
- [.agents/project-state-and-phases.md:69-78](file://.agents/project-state-and-phases.md#L69-L78)

## Dependency Analysis
The project’s dependency configuration and lint rules reinforce disciplined development and testing.

```mermaid
graph TB
PUB["pubspec.yaml"]
AO["analysis_options.yaml"]
PUB --> DEPS["Runtime Dependencies"]
PUB --> DEV["Dev Dependencies"]
AO --> LINT["Linter Rules"]
AO --> ERR["Analyzer Errors"]
```

**Diagram sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)

**Section sources**
- [pubspec.yaml:9-33](file://pubspec.yaml#L9-L33)
- [analysis_options.yaml:3-25](file://analysis_options.yaml#L3-L25)

## Performance Considerations
- Favor fast unit tests (< 1s total) and keep integration tests focused on critical flows.
- Use staged rollout to limit blast radius and enable rapid rollback.
- Enforce coverage thresholds on domain/application layers to maintain confidence in critical paths.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and remedies:
- PR blocked by formatting or analysis failures: run formatter and analyzer locally; resolve domain/application warnings.
- Coverage drop: add targeted tests for newly changed logic; avoid testing trivial getters or generated code.
- Dependency vulnerability detected: update affected packages; consult security.md for secrets management and rotation procedures.
- Post-deploy crash spikes: halt rollout, investigate, patch or rollback to previous release.

**Section sources**
- [.agents/ci-cd.md:117-133](file://.agents/ci-cd.md#L117-L133)
- [.agents/testing.md:177-184](file://.agents/testing.md#L177-L184)
- [.agents/security.md:80-85](file://.agents/security.md#L80-L85)

## Conclusion
The PULSE project employs a robust, agent-guided development workflow with a clear CI/CD pipeline, disciplined testing strategy, and security-first practices. By adhering to modular design, paradigm-appropriate solutions, and staged releases, the team can iterate quickly while maintaining reliability and user safety.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### CI/CD Pipeline Summary
- PR Quality Gate: format, analyze, unit/widget tests, coverage threshold, dependency scan.
- Staging Pipeline: PR gate + integration tests + signed debug artifacts + tester distribution.
- Production Pipeline: full suite + security scan + obfuscated builds + staged rollout + symbol upload + post-deploy monitoring.

**Section sources**
- [.agents/ci-cd.md:13-72](file://.agents/ci-cd.md#L13-L72)

### Testing Strategy Summary
- Target 80–90% coverage on domain/application layers.
- Unit tests: fast, pure logic, mocked dependencies.
- Widget tests: behavior-focused.
- Integration tests: critical flows on device/emulator.
- Golden tests: design system components and custom painters.

**Section sources**
- [.agents/testing.md:1-14](file://.agents/testing.md#L1-L14)
- [.agents/testing.md:187-195](file://.agents/testing.md#L187-L195)

### Security Practices Summary
- Treat biometric data as sensitive health data; apply encryption at rest/transit, certificate pinning, and secure storage.
- Never hardcode secrets; inject via build-time configuration.
- Pre-release security checklist and runtime protections (obfuscation, masking, anti-tampering).

**Section sources**
- [.agents/security.md:3-11](file://.agents/security.md#L3-L11)
- [.agents/security.md:68-114](file://.agents/security.md#L68-L114)