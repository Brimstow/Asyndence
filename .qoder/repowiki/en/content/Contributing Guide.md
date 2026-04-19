# Contributing Guide

<cite>
**Referenced Files in This Document**
- [README.md](file://README.md)
- [pubspec.yaml](file://pubspec.yaml)
- [analysis_options.yaml](file://analysis_options.yaml)
- [AGENTS.md](file://AGENTS.md)
- [.agents/modular-design.md](file://.agents/modular-design.md)
- [.agents/testing.md](file://.agents/testing.md)
- [.agents/ci-cd.md](file://.agents/ci-cd.md)
- [.agents/project-state-and-phases.md](file://.agents/project-state-and-phases.md)
- [lib/core/platform/icon_render_spec.dart](file://lib/core/platform/icon_render_spec.dart)
- [test/features/timer/domain/logic/timer_reducer_test.dart](file://test/features/timer/domain/logic/timer_reducer_test.dart)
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
This guide explains how to contribute effectively to the project. It covers development setup, contribution workflow, pull request guidelines, code review expectations, testing requirements, quality standards, CI/CD and deployment procedures, and community engagement. The project follows a clean architecture with strict dependency direction, functional state machines, and a comprehensive testing strategy. It also documents the three-stage CI/CD pipeline and environment configuration.

## Project Structure
The repository is a Flutter application with platform-specific implementations and a strong emphasis on modular design and testing. Key areas:
- lib/core: Shared domain, platform integrations, theme, and utilities
- lib/features: Feature modules (timer, settings) organized by domain/application/data/presentation
- test: Unit, widget, integration, and golden tests aligned with the testing guidelines
- .agents: Methodology and quality guidelines for development, CI/CD, testing, and more
- Platform targets: Android, iOS, Linux, macOS, and Windows

```mermaid
graph TB
subgraph "Core"
CORE["lib/core"]
THEME["Theme & Colors"]
PLATFORM["Platform Services"]
UTILS["Utilities"]
end
subgraph "Features"
TIMER["features/timer"]
SETTINGS["features/settings"]
end
subgraph "Testing"
UNIT["Unit Tests"]
WIDGET["Widget Tests"]
INT["Integration Tests"]
GOLDEN["Golden Tests"]
end
subgraph "Agents"
MODULAR["Modular Design"]
TESTING["Testing Guidelines"]
CI["CI/CD Guidelines"]
end
CORE --> TIMER
CORE --> SETTINGS
TIMER --> UNIT
TIMER --> WIDGET
TIMER --> INT
TIMER --> GOLDEN
TESTING --> UNIT
TESTING --> WIDGET
TESTING --> INT
TESTING --> GOLDEN
MODULAR --> CORE
MODULAR --> TIMER
MODULAR --> SETTINGS
CI --> UNIT
CI --> WIDGET
CI --> INT
```

**Diagram sources**
- [.agents/modular-design.md:1-124](file://.agents/modular-design.md#L1-L124)
- [.agents/testing.md:1-195](file://.agents/testing.md#L1-L195)
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)

**Section sources**
- [.agents/project-state-and-phases.md:190-246](file://.agents/project-state-and-phases.md#L190-L246)

## Core Components
- Clean architecture layers: presentation → application → domain ← data
- Pure functions for state machines and data transformations
- Riverpod for reactive state and dependency injection
- Freezed for immutable entities
- Platform services abstracted behind interfaces (Windows dynamic icon, taskbar, tray)
- Strict dependency direction: domain never imports outward

Key implementation references:
- Icon specification and rendering pipeline for Windows dynamic taskbar icon
- Timer state machine tests validating all transitions

**Section sources**
- [.agents/modular-design.md:3-124](file://.agents/modular-design.md#L3-L124)
- [lib/core/platform/icon_render_spec.dart:1-92](file://lib/core/platform/icon_render_spec.dart#L1-L92)
- [test/features/timer/domain/logic/timer_reducer_test.dart:1-318](file://test/features/timer/domain/logic/timer_reducer_test.dart#L1-L318)

## Architecture Overview
The system enforces dependency direction and feature isolation. Domain logic remains pure and framework-agnostic, while platform integrations live in outer layers. The timer’s state machine is a pure function, enabling exhaustive unit testing.

```mermaid
graph LR
PRESENTATION["Presentation Layer<br/>Widgets, Pages"] --> APPLICATION["Application Layer<br/>Use Cases, State Notifiers"]
APPLICATION --> DOMAIN["Domain Layer<br/>Entities, Value Objects, Interfaces"]
DATA["Data Layer<br/>Repositories, DTOs"] --> APPLICATION
DOMAIN -. "Never imports outward" .- PRESENTATION
DOMAIN -. "Never imports outward" .- DATA
```

**Diagram sources**
- [.agents/modular-design.md:3-124](file://.agents/modular-design.md#L3-L124)

**Section sources**
- [.agents/modular-design.md:77-90](file://.agents/modular-design.md#L77-L90)

## Detailed Component Analysis

### Development Setup
- Install Flutter SDK matching the declared environment
- Fetch dependencies and run analyzer/linter checks
- Use the provided linter configuration for consistent style

Recommended steps:
- flutter pub get
- dart format --set-exit-if-changed .
- flutter analyze
- flutter test

**Section sources**
- [pubspec.yaml:6-8](file://pubspec.yaml#L6-L8)
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [README.md:5-17](file://README.md#L5-L17)

### Contribution Workflow
- Branch strategy: feature/*, fix/* → develop → staging → main
- Create focused feature branches; keep commits small and atomic
- Ensure PR passes the PR Quality Gate before merging

Quality gates:
- Formatting and linting
- Analyzer checks
- Unit and widget tests
- Coverage thresholds on domain/application layers
- Dependency vulnerability scan

**Section sources**
- [.agents/ci-cd.md:101-133](file://.agents/ci-cd.md#L101-L133)

### Pull Request Guidelines
- Describe the change and its motivation
- Link related issues or discussions
- Include test coverage for new logic
- Keep diffs minimal and focused
- Ensure all CI checks pass

Review expectations:
- Adherence to dependency direction and feature isolation
- Consistent use of Riverpod, Freezed, and functional state machines
- No hardcoded secrets; inject via --dart-define

**Section sources**
- [.agents/modular-design.md:14-18](file://.agents/modular-design.md#L14-L18)
- [.agents/ci-cd.md:17-31](file://.agents/ci-cd.md#L17-L31)

### Code Review Process
Reviewers verify:
- Clean architecture compliance
- Correctness of state machine logic
- Test coverage and quality
- Security posture and secrets management
- CI pipeline alignment

**Section sources**
- [.agents/testing.md:5-14](file://.agents/testing.md#L5-L14)
- [.agents/security.md:37-41](file://.agents/security.md#L37-L41)
- [.agents/ci-cd.md:117-133](file://.agents/ci-cd.md#L117-L133)

### Testing Requirements and Quality Standards
- Target 80–90% coverage on domain/application layers
- Unit tests: fast, pure, mocked via interfaces
- Widget tests: behavior-focused, not pixel-perfect
- Integration tests: critical flows on emulator/device
- Golden tests: custom visual components only
- CI tiers: PR gate, staging, production with increasing rigor

```mermaid
flowchart TD
Start(["Run Tests"]) --> Unit["Unit Tests"]
Unit --> Widget["Widget Tests"]
Widget --> Coverage["Coverage Threshold Check"]
Coverage --> |Pass| Integration["Integration Tests"]
Coverage --> |Fail| Stop["Stop PR Gate"]
Integration --> Gate["Quality Gates"]
Gate --> |Pass| Next["Proceed to Pipeline Stage"]
Gate --> |Fail| Stop
```

**Diagram sources**
- [.agents/testing.md:187-195](file://.agents/testing.md#L187-L195)
- [.agents/ci-cd.md:13-31](file://.agents/ci-cd.md#L13-L31)

**Section sources**
- [.agents/testing.md:17-195](file://.agents/testing.md#L17-L195)
- [.agents/ci-cd.md:13-79](file://.agents/ci-cd.md#L13-L79)

### CI/CD Pipeline and Deployment
Three-pipeline architecture:
- PR Quality Gate: format, analyze, unit/widget tests, coverage, dependency scan
- Staging Pipeline: integration tests, signed debug artifacts, distribution to testers
- Production Pipeline: full suite, security scan, obfuscated builds, staged rollout

Secrets management and environment configuration are injected via --dart-define and kept out of source.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant PR as "PR Quality Gate"
participant STG as "Staging Pipeline"
participant PROD as "Production Pipeline"
Dev->>PR : Open PR
PR-->>Dev : Pass/Fail (format, analyze, tests, coverage)
alt PR passes
Dev->>STG : Push to develop/staging
STG-->>Dev : Signed artifacts, tester notifications
Dev->>PROD : Push to main/release
PROD-->>Dev : Staged rollout, post-deploy monitoring
else PR fails
Dev-->>Dev : Fix issues locally
end
```

**Diagram sources**
- [.agents/ci-cd.md:3-10](file://.agents/ci-cd.md#L3-L10)
- [.agents/ci-cd.md:13-79](file://.agents/ci-cd.md#L13-L79)

**Section sources**
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)

### Bug Reporting, Feature Requests, and Documentation Contributions
- Use GitHub Issues for bugs and feature requests
- For documentation improvements, submit a PR with clear rationale
- Include reproduction steps, expected vs. actual behavior, and environment details for bugs

[No sources needed since this section provides general guidance]

### Onboarding Information for New Contributors
- Start with the project state and phases to understand current scope and roadmap
- Review modular design and testing guidelines to align with architecture and testing standards
- Set up the environment using the project’s Flutter SDK and dependency configuration
- Run the PR Quality Gate locally before submitting PRs

**Section sources**
- [.agents/project-state-and-phases.md:18-101](file://.agents/project-state-and-phases.md#L18-L101)
- [.agents/modular-design.md:1-124](file://.agents/modular-design.md#L1-L124)
- [.agents/testing.md:1-195](file://.agents/testing.md#L1-L195)

### Community Engagement Guidelines
- Be respectful and constructive in discussions
- Provide clear context and links to relevant files when proposing changes
- Offer help with testing and documentation alongside code contributions

[No sources needed since this section provides general guidance]

## Dependency Analysis
The project enforces dependency direction and feature isolation. Domain logic depends only on inner layers; outer layers depend on inner ones. This minimizes coupling and improves testability.

```mermaid
graph LR
DOMAIN["Domain"] --> APP["Application"]
APP --> DATA["Data"]
PRESENT["Presentation"] --> APP
DATA -. "No outward imports" .- DOMAIN
PRESENT -. "No outward imports" .- DOMAIN
```

**Diagram sources**
- [.agents/modular-design.md:77-90](file://.agents/modular-design.md#L77-L90)

**Section sources**
- [.agents/modular-design.md:77-90](file://.agents/modular-design.md#L77-L90)

## Performance Considerations
- Keep unit tests fast (< 1s total) by avoiding I/O and mocking dependencies
- Favor pure functions for state machines and data transformations to simplify testing and reasoning
- Use Riverpod’s reactive providers with deduplication to minimize unnecessary recomputation

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Formatting or analyzer failures: run dart format and flutter analyze locally; address errors in domain/application layers
- Test failures: ensure mocks are used via interfaces; verify state machine transitions are covered
- CI timeouts: move slower tests to staging; keep PR gate under 5 minutes
- Secrets exposure risk: never commit secrets; use --dart-define and encrypted CI variables

**Section sources**
- [.agents/ci-cd.md:13-31](file://.agents/ci-cd.md#L13-L31)
- [.agents/testing.md:24-29](file://.agents/testing.md#L24-L29)

## Conclusion
By following the modular design, testing, and CI/CD guidelines, contributors can deliver high-quality, maintainable changes that align with the project’s architecture and quality standards. Engage constructively with the community, keep PRs focused, and ensure all quality gates pass before requesting reviews.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Quick Reference: Agent Files
- Modular Design: dependency direction, feature isolation, shared kernel
- Testing: philosophy, types, organization, naming, CI tiers
- CI/CD: pipeline stages, quality gates, secrets, branch strategy
- Project State & Phases: current status, roadmap, architecture reference

**Section sources**
- [AGENTS.md:1-78](file://AGENTS.md#L1-L78)
- [.agents/modular-design.md:1-124](file://.agents/modular-design.md#L1-L124)
- [.agents/testing.md:1-195](file://.agents/testing.md#L1-L195)
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)
- [.agents/project-state-and-phases.md:1-259](file://.agents/project-state-and-phases.md#L1-L259)