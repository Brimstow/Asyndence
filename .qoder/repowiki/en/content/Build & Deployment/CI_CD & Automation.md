# CI/CD & Automation

<cite>
**Referenced Files in This Document**
- [.agents/ci-cd.md](file://.agents/ci-cd.md)
- [AGENTS.md](file://AGENTS.md)
- [.agents/security.md](file://.agents/security.md)
- [analysis_options.yaml](file://analysis_options.yaml)
- [pubspec.yaml](file://pubspec.yaml)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [macos/Runner/Info.plist](file://macos/Runner/Info.plist)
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
This document describes the CI/CD and automation practices for the project, focusing on the three-tier pipeline architecture, automated testing integration, release automation workflows, secrets management, environment configuration, and cross-platform build coordination. It also covers quality gates, staged rollouts, post-deploy monitoring, and operational maintenance automation.

## Project Structure
The repository follows a Flutter monorepo layout with platform-specific native configurations and a set of agent-guided documents that define CI/CD, security, and testing policies. The CI/CD guidance is centralized in a dedicated agent file and referenced by the top-level agents index.

```mermaid
graph TB
A[".agents/ci-cd.md"] --> B["PR Quality Gate"]
A --> C["Staging Pipeline"]
A --> D["Production Pipeline"]
E["AGENTS.md"] --> A
F["analysis_options.yaml"] --> B
G["pubspec.yaml"] --> B
H["android/app/build.gradle.kts"] --> C
I["android/build.gradle.kts"] --> C
J["ios/Runner/Info.plist"] --> C
K["macos/Runner/Info.plist"] --> C
```

**Diagram sources**
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)
- [AGENTS.md:1-78](file://AGENTS.md#L1-L78)
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [macos/Runner/Info.plist](file://macos/Runner/Info.plist)

**Section sources**
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)
- [AGENTS.md:1-78](file://AGENTS.md#L1-L78)

## Core Components
- Three-pipeline architecture:
  - PR Quality Gate: fast, mandatory for merges.
  - Staging Pipeline: builds signed artifacts and deploys to testers.
  - Production Pipeline: builds release artifacts, uploads symbols, and deploys to stores with staged rollout.
- Quality gates and block conditions ensure correctness and security before merging or releasing.
- Secrets management and environment configuration are enforced via build-time injection and strict separation of environments.
- Post-deploy monitoring and staged rollout guardrails protect production stability.

**Section sources**
- [.agents/ci-cd.md:13-161](file://.agents/ci-cd.md#L13-L161)
- [AGENTS.md:53-57](file://AGENTS.md#L53-L57)

## Architecture Overview
The CI/CD architecture is branch-driven and environment-aware. Each stage enforces stricter checks and uses distinct secrets and deployment targets.

```mermaid
graph TB
subgraph "Branches"
F1["feature/*, fix/*"]
F2["develop"]
F3["staging"]
F4["main"]
end
subgraph "Pipelines"
P1["PR Quality Gate"]
P2["Staging Pipeline"]
P3["Production Pipeline"]
end
subgraph "Environments"
E1["dev"]
E2["staging"]
E3["production"]
end
F1 --> P1
F2 --> P2
F3 --> P2
F4 --> P3
P1 --> E1
P2 --> E2
P3 --> E3
```

**Diagram sources**
- [.agents/ci-cd.md:101-114](file://.agents/ci-cd.md#L101-L114)

**Section sources**
- [.agents/ci-cd.md:101-114](file://.agents/ci-cd.md#L101-L114)

## Detailed Component Analysis

### PR Quality Gate
Purpose: Enforce fast, mandatory checks on every pull request to prevent regressions and maintain quality standards.

Key steps and rules:
- Dependency retrieval, formatting, static analysis, coverage generation, coverage threshold enforcement, and dependency vulnerability scanning.
- Strict time budget (< 5 minutes); slow tests moved to staging.
- Zero tolerance for formatting and analysis failures in domain/application layers.

```mermaid
flowchart TD
Start(["PR opened"]) --> GetDeps["flutter pub get"]
GetDeps --> Format["dart format --set-exit-if-changed"]
Format --> Analyze["flutter analyze --fatal-infos"]
Analyze --> Test["flutter test --coverage"]
Test --> Coverage["Coverage threshold check"]
Coverage --> Vuln["Dependency vulnerability scan"]
Vuln --> GatePass{"All checks pass?"}
GatePass --> |Yes| AllowMerge["Allow merge"]
GatePass --> |No| BlockMerge["Block merge"]
```

**Diagram sources**
- [.agents/ci-cd.md:17-31](file://.agents/ci-cd.md#L17-L31)

**Section sources**
- [.agents/ci-cd.md:13-31](file://.agents/ci-cd.md#L13-L31)

### Staging Pipeline
Purpose: Build signed artifacts and deploy to testers for pre-release validation.

Key steps and rules:
- Re-run PR gate checks.
- Integration tests on emulators/simulators.
- Build signed debug artifacts (Android APK + iOS simulator build).
- Inject staging environment configuration via build-time defines.
- Deploy to distribution channels and notify the team.

```mermaid
sequenceDiagram
participant SCM as "Source Control"
participant CI as "CI Runner"
participant Build as "Build & Sign"
participant Dist as "Distribution"
participant Team as "Team"
SCM->>CI : Push to develop/staging
CI->>CI : Run PR gate checks
CI->>CI : Run integration tests
CI->>Build : Build signed debug artifacts
Build-->>CI : Artifacts + symbols
CI->>Dist : Deploy to distribution channels
Dist-->>Team : Notification
```

**Diagram sources**
- [.agents/ci-cd.md:38-52](file://.agents/ci-cd.md#L38-L52)

**Section sources**
- [.agents/ci-cd.md:34-52](file://.agents/ci-cd.md#L34-L52)

### Production Pipeline
Purpose: Produce production-ready artifacts, upload symbols, and deploy with staged rollout.

Key steps and rules:
- Full test suite (unit + widget + integration).
- Security scan (dependency audit, secret detection).
- Build release artifacts with obfuscation and symbol extraction.
- Upload debug symbols to crash reporting services.
- Deploy to stores with staged rollout and tagging.
- Post-deploy health monitoring for crash rates and ANR.

```mermaid
sequenceDiagram
participant SCM as "Source Control"
participant CI as "CI Runner"
participant QA as "Security & Tests"
participant Build as "Release Build"
participant Stores as "App Stores"
participant Mon as "Monitoring"
SCM->>CI : Push to main/release tag
CI->>QA : Full test suite + security scan
QA-->>CI : Pass/Fail
CI->>Build : Build + obfuscate + split debug info
Build-->>CI : Artifacts + symbols
CI->>Stores : Deploy with staged rollout
Stores-->>Mon : Metrics (crash, ANR)
Mon-->>CI : Health report
```

**Diagram sources**
- [.agents/ci-cd.md:59-79](file://.agents/ci-cd.md#L59-L79)

**Section sources**
- [.agents/ci-cd.md:55-79](file://.agents/ci-cd.md#L55-L79)

### Secrets Management
Secrets are managed securely and injected at build time. The guidance specifies storage locations and injection mechanisms per platform and environment.

```mermaid
graph LR
S1["Android keystore (base64)"] --> I1["Decoded at build time"]
S2["iOS certificates/profiles"] --> I2["Keychain import"]
S3["InsForge API key (staging)"] --> I3["--dart-define"]
S4["InsForge API key (production)"] --> I4["--dart-define"]
S5["Google Play service account"] --> I5["Fastlane/upload action"]
S6["App Store Connect API key"] --> I6["Fastlane"]
S7["Sentry DSN"] --> I7["Build-time inject"]
```

**Diagram sources**
- [.agents/ci-cd.md:84-98](file://.agents/ci-cd.md#L84-L98)

**Section sources**
- [.agents/ci-cd.md:82-98](file://.agents/ci-cd.md#L82-L98)

### Environment Configuration
Three isolated environments are defined with distinct backends, API keys, build modes, and logging levels. Configuration is injected at build time via build-time defines.

```mermaid
graph TB
subgraph "Environments"
D["dev<br/>Local/dev backend<br/>Dev keys<br/>Debug<br/>Verbose"]
S["staging<br/>Staging backend<br/>Staging keys<br/>Profile<br/>Structured"]
P["production<br/>Production backend<br/>Production keys<br/>Release<br/>Errors only"]
end
```

**Diagram sources**
- [.agents/ci-cd.md:140-147](file://.agents/ci-cd.md#L140-L147)

**Section sources**
- [.agents/ci-cd.md:136-147](file://.agents/ci-cd.md#L136-L147)

### Automated Code Quality Checks
Quality checks are enforced by linters and analyzers configured in the repository.

- Static analysis and lint rules are defined centrally.
- CI runs formatting, analysis, and coverage checks as part of the PR gate.

**Section sources**
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [.agents/ci-cd.md:17-31](file://.agents/ci-cd.md#L17-L31)

### Dependency Updates and Security Scanning
- Dependency vulnerability scanning is integrated into the PR Quality Gate and Production Pipeline.
- Pre-release security checklist includes dependency audits and hardening checks.

**Section sources**
- [.agents/ci-cd.md:24-25](file://.agents/ci-cd.md#L24-L25)
- [.agents/ci-cd.md:62-62](file://.agents/ci-cd.md#L62-L62)
- [.agents/security.md:98-114](file://.agents/security.md#L98-L114)

### Cross-Platform Build Coordination
- Android build configuration files define packaging and signing behavior used in staging and production.
- iOS and macOS Info.plist files define app metadata and capabilities used during builds.
- Build-time defines inject environment-specific configuration.

**Section sources**
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [macos/Runner/Info.plist](file://macos/Runner/Info.plist)
- [.agents/ci-cd.md:146-146](file://.agents/ci-cd.md#L146-L146)

### Deployment Strategies and Rollback Procedures
- Staged rollout is mandatory for production deployments.
- Rollback plan is to revert to the previous release if crash rate exceeds the defined threshold.

**Section sources**
- [.agents/ci-cd.md:68-78](file://.agents/ci-cd.md#L68-L78)
- [.agents/ci-cd.md:150-160](file://.agents/ci-cd.md#L150-L160)

### Monitoring Integration
- Post-deploy monitoring focuses on crash rate, ANR rate, API error rate, and user reviews.
- Metrics thresholds guide staged rollout progression and trigger halts or rollbacks.

**Section sources**
- [.agents/ci-cd.md:150-160](file://.agents/ci-cd.md#L150-L160)

### Maintenance Automation
- Automated tasks include dependency audits, secret rotation cadence, and environment segregation.
- Pre-release security checklist automates verification of hardened builds.

**Section sources**
- [.agents/ci-cd.md:97-97](file://.agents/ci-cd.md#L97-L97)
- [.agents/security.md:98-114](file://.agents/security.md#L98-L114)

## Dependency Analysis
The CI/CD process depends on repository-wide quality configuration and platform-specific build settings.

```mermaid
graph TB
AO["analysis_options.yaml"] --> QG["PR Quality Gate"]
PS["pubspec.yaml"] --> QG
AND_APP["android/app/build.gradle.kts"] --> STG["Staging Pipeline"]
AND_ROOT["android/build.gradle.kts"] --> STG
IOS_INFO["ios/Runner/Info.plist"] --> STG
MAC_INFO["macos/Runner/Info.plist"] --> STG
```

**Diagram sources**
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [macos/Runner/Info.plist](file://macos/Runner/Info.plist)

**Section sources**
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)

## Performance Considerations
- Keep PR Quality Gate under the specified time budget by moving heavier tests to staging.
- Use staged rollout to limit blast radius and enable rapid response to anomalies.
- Monitor crash and ANR rates closely during the first 48 hours post-release.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- PR blocked by formatting or analysis failures: resolve formatting and address analysis findings in domain/application layers.
- Coverage threshold failure: improve test coverage for changed files.
- Dependency vulnerability detected: update affected dependencies and re-run scans.
- Build artifacts exceed size budgets: optimize assets and dependencies.
- Post-deploy crash rate breach: halt rollout, investigate, patch, or rollback.

**Section sources**
- [.agents/ci-cd.md:119-133](file://.agents/ci-cd.md#L119-L133)
- [.agents/ci-cd.md:150-160](file://.agents/ci-cd.md#L150-L160)

## Conclusion
The CI/CD and automation strategy emphasizes fast feedback loops, strict quality gates, secure secrets handling, and guarded production releases with staged rollouts and continuous monitoring. The documented practices provide a robust foundation for reliable, repeatable, and secure delivery across platforms.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices
- Agent references:
  - CI/CD guidelines are defined in the CI/CD agent and referenced by the top-level agents index.
  - Security guidance complements CI/CD with secrets management and pre-release hardening.

**Section sources**
- [AGENTS.md:53-57](file://AGENTS.md#L53-L57)
- [.agents/security.md:68-86](file://.agents/security.md#L68-L86)