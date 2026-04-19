# Build & Deployment

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [analysis_options.yaml](file://analysis_options.yaml)
- [.agents/ci-cd.md](file://.agents/ci-cd.md)
- [lib/main.dart](file://lib/main.dart)
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/gradle.properties](file://android/gradle.properties)
- [android/local.properties](file://android/local.properties)
- [android/app/src/main/AndroidManifest.xml](file://android/app/src/main/AndroidManifest.xml)
- [ios/Runner/AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [linux/CMakeLists.txt](file://linux/CMakeLists.txt)
- [macos/Runner/Info.plist](file://macos/Runner/Info.plist)
- [windows/CMakeLists.txt](file://windows/CMakeLists.txt)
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
This document provides comprehensive build and deployment guidance for the Flutter application. It covers the Flutter build configuration, platform-specific build processes for Windows, macOS, Linux, Android, and iOS, distribution strategies, pubspec.yaml configuration and dependency management, version control integration, CI/CD pipeline configuration, automated testing, and release management. It also includes troubleshooting tips and optimization strategies to streamline development and delivery.

## Project Structure
The project follows a standard Flutter layout with platform-specific folders for Android, iOS, Windows, macOS, and Linux. The Flutter application entry point is located at lib/main.dart, and the Dart package configuration is defined in pubspec.yaml. Linting and analysis rules are centralized in analysis_options.yaml. CI/CD guidelines are documented in .agents/ci-cd.md.

```mermaid
graph TB
A["pubspec.yaml<br/>Dependencies and assets"] --> B["lib/main.dart<br/>Entry point"]
A --> C["analysis_options.yaml<br/>Lint rules"]
B --> D["android/app/build.gradle.kts<br/>Android build"]
B --> E["ios/Runner/AppDelegate.swift<br/>iOS entry"]
B --> F["linux/CMakeLists.txt<br/>Linux build"]
B --> G["macos/Runner/Info.plist<br/>macOS metadata"]
B --> H["windows/CMakeLists.txt<br/>Windows build"]
D --> I["android/app/src/main/AndroidManifest.xml<br/>Android manifest"]
E --> J["ios/Runner/Info.plist<br/>iOS metadata"]
```

**Diagram sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [lib/main.dart:1-47](file://lib/main.dart#L1-L47)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [linux/CMakeLists.txt:1-129](file://linux/CMakeLists.txt#L1-L129)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)

**Section sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [lib/main.dart:1-47](file://lib/main.dart#L1-L47)

## Core Components
- Flutter SDK and environment: The project targets a specific Flutter SDK version and defines the application version and build metadata.
- Dependencies: Core UI, state management, routing, persistence, platform integrations, and FFI are declared in pubspec.yaml.
- Dev dependencies: Code generation, linters, and testing support are configured for efficient development.
- Linting and analysis: Centralized lint rules enforce consistent code quality and prevent common pitfalls.
- Entry point: The Flutter app initializes platform services and starts the main application shell.

**Section sources**
- [pubspec.yaml:6-39](file://pubspec.yaml#L6-L39)
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)

## Architecture Overview
The build and deployment architecture integrates Flutter’s toolchain with platform-specific build systems and CI/CD pipelines. The CI/CD guidelines define three pipelines: PR Quality Gate, Staging Pipeline, and Production Pipeline, each with distinct goals, thresholds, and distribution channels.

```mermaid
graph TB
subgraph "CI/CD Pipelines"
QG["PR Quality Gate<br/>(< 5 min)"]
ST["Staging Pipeline<br/>(< 15 min)"]
PRD["Production Pipeline<br/>(< 30 min)"]
end
subgraph "Build Targets"
AND["Android APK/AAB"]
IOS["iOS IPA"]
WIN["Windows EXE/MSIX"]
MAC["macOS DMG/APP"]
LNX["Linux DEB/RPM/AppImage"]
end
QG --> ST
ST --> PRD
PRD --> AND
PRD --> IOS
PRD --> WIN
PRD --> MAC
PRD --> LNX
```

**Diagram sources**
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)

**Section sources**
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)

## Detailed Component Analysis

### Flutter Build Configuration and pubspec.yaml
- SDK and environment: The Flutter SDK constraint ensures compatibility across environments.
- Dependencies: UI framework, state management, routing, preferences, functional programming helpers, JSON serialization, window management, tray integration, and FFI are included.
- Dev dependencies: Code generation, linters, and testing utilities are configured for maintainable development.
- Flutter assets: Application icon is registered for asset bundling.

Best practices:
- Keep SDK constraints precise but flexible to allow minor updates.
- Pin major versions for stability; use caret ranges for compatible updates.
- Prefer dev dependencies for code generation to avoid polluting runtime.

**Section sources**
- [pubspec.yaml:6-39](file://pubspec.yaml#L6-L39)

### Android Build Configuration
- Gradle repositories and build directory: Centralized repositories and a shared build directory improve caching and consistency.
- Module evaluation: Subprojects depend on the app module to ensure correct build order.
- Application plugin and Kotlin: Android application plugin, Kotlin Android plugin, and Flutter Gradle Plugin are applied in the correct order.
- Compile and target SDK: Uses Flutter-provided SDK versions for consistency.
- Java/Kotlin compatibility: Java 17 compatibility settings align with modern Android toolchains.
- Default config: Application ID, min/target SDK, version code/name sourced from Flutter environment.
- Build types: Release currently uses debug signing for convenience; production should configure a release keystore.
- Manifest: Launcher activity and intent filters are defined for the main entry point.

Signing and packaging:
- Configure a release keystore and signingConfig for production builds.
- Use bundle (.aab) for Google Play distribution.
- Validate APK size and optimize assets and code.

Store submission:
- Prepare internal testing track, closed testing, or open track.
- Ensure privacy policy and terms links are ready.
- Automate uploads via Fastlane or Google Play Console APIs.

**Section sources**
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)

### iOS Build Configuration
- App delegate: Standard Flutter app delegate setup with plugin registration.
- Info.plist: Bundle identifiers, display names, supported orientations, scene configurations, and versioning are defined.
- Build modes: Use Release configuration for production archives.
- Provisioning and signing: Configure Apple certificates and provisioning profiles for distribution.
- Store submission:
  - Archive with Release configuration.
  - Upload via Xcode Organizer or Transporter.
  - Submit to App Store Connect for review.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Xcode as "Xcode"
participant Cert as "Apple Certificates"
participant ASC as "App Store Connect"
Dev->>Xcode : "Archive Release build"
Xcode->>Cert : "Sign with distribution certificate"
Cert-->>Xcode : "Signed archive"
Xcode->>ASC : "Upload IPA"
ASC-->>Dev : "Ready for review"
```

**Diagram sources**
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)

**Section sources**
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)

### Windows Build Configuration
- CMake configuration: Defines binary name, build modes, compiler settings, and installation steps.
- Flutter integration: Includes Flutter-managed directories and generated plugins.
- Installation: Installs runtime binaries, ICU data, Flutter libraries, and assets into the bundle directory.
- Packaging:
  - Produce EXE and optionally MSIX for Microsoft Store distribution.
  - Ensure correct manifest and icon resources.

```mermaid
flowchart TD
Start(["Configure Windows"]) --> SetVars["Set BINARY_NAME and policies"]
SetVars --> AddFlutter["Add Flutter managed dir and plugins"]
AddFlutter --> BuildModes["Define Debug/Profile/Release"]
BuildModes --> Install["Install binaries and assets"]
Install --> End(["Bundle Ready"])
```

**Diagram sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)

**Section sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)

### macOS Build Configuration
- Info.plist: Bundle identifiers, display names, minimum system version, and main nib/class are defined.
- Build modes: Use Release configuration for production builds.
- Distribution:
  - Produce DMG or APP for Mac App Store or direct distribution.
  - Ensure entitlements and notarization for distribution outside the Mac App Store.

**Section sources**
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)

### Linux Build Configuration
- CMake configuration: Defines binary name, application ID, build modes, compiler settings, and installation steps.
- Flutter integration: Includes Flutter-managed directories and generated plugins.
- Installation: Installs runtime binaries, ICU data, Flutter libraries, and assets into the bundle directory.
- Packaging:
  - Produce DEB, RPM, or AppImage depending on target distribution.
  - Ensure GTK and system dependencies are satisfied.

**Section sources**
- [linux/CMakeLists.txt:1-129](file://linux/CMakeLists.txt#L1-L129)

### CI/CD Pipeline Configuration
- PR Quality Gate:
  - flutter pub get
  - dart format --output=none --set-exit-if-changed
  - flutter analyze --fatal-infos
  - flutter test --coverage
  - Coverage threshold check
  - Dependency vulnerability scan
- Staging Pipeline:
  - Repeats PR Quality Gate checks
  - Integration tests on emulator/simulator
  - Build signed debug artifacts (Android APK + iOS simulator build)
  - Inject staging environment via --dart-define
  - Deploy to Firebase App Distribution (Android) and TestFlight (iOS)
  - Notification to team
- Production Pipeline:
  - Full test suite (unit + widget + integration)
  - Security scan (dependency audit, secret detection)
  - Build release artifacts:
    - Android: --obfuscate --split-debug-info=build/symbols
    - iOS: Release archive with proper provisioning
  - Upload debug symbols to Sentry/Crashlytics
  - Deploy to stores with staged rollout
  - Tag release in Git
  - Post-deploy health checks

Secrets management:
- Android keystore (base64)
- iOS certificates/profiles
- InsForge API keys (staging/production)
- Google Play service account
- App Store Connect API key
- Sentry DSN

Branch strategy:
- Feature/fix branches → develop → staging → main (production)

Quality gates:
- Formatting, analysis, tests, coverage, and vulnerability checks block PR merges.
- Release ships only if integration tests pass, security scans clear, size budgets met, and crash rates acceptable.

**Section sources**
- [.agents/ci-cd.md:1-161](file://.agents/ci-cd.md#L1-L161)

### Automated Testing Integration
- Unit and widget tests: Executed in CI with coverage reporting.
- Integration tests: Run on emulators/simulators in staging pipeline.
- Coverage thresholds: Enforced on domain and application layers.
- Test categories: Unit, widget, integration, and golden tests are part of the testing strategy.

**Section sources**
- [.agents/ci-cd.md:13-51](file://.agents/ci-cd.md#L13-L51)

### Release Management Procedures
- Versioning: Semantic versioning with build numbers tracked in pubspec.yaml.
- Staged rollout: Start small on stores and progressively increase distribution.
- Rollback plan: Revert to previous release if crash rate exceeds threshold.
- Post-deploy monitoring: Track crash rate, ANR rate, API error rate, and user reviews.

**Section sources**
- [.agents/ci-cd.md:55-161](file://.agents/ci-cd.md#L55-L161)

## Dependency Analysis
The Flutter application depends on a curated set of packages for UI, state management, navigation, persistence, platform integrations, and code generation. The dependency graph emphasizes core libraries and their roles.

```mermaid
graph TB
P["pubspec.yaml"] --> F["flutter (sdk)"]
P --> Riverpod["flutter_riverpod"]
P --> Router["go_router"]
P --> SP["shared_preferences"]
P --> WinMgr["window_manager"]
P --> Tray["tray_manager"]
P --> FFI["ffi"]
P --> FP["fpdart"]
P --> Freezed["freezed_annotation"]
P --> JSON["json_annotation"]
subgraph "Dev Dependencies"
Gen["riverpod_generator"]
FreezedGen["freezed"]
JSONSer["json_serializable"]
BR["build_runner"]
MT["mocktail"]
end
```

**Diagram sources**
- [pubspec.yaml:9-33](file://pubspec.yaml#L9-L33)

**Section sources**
- [pubspec.yaml:9-33](file://pubspec.yaml#L9-L33)

## Performance Considerations
- Build optimization:
  - Enable tree shaking and dead code elimination via release builds.
  - Use --obfuscate and split-debug-info for Android to reduce APK size and enable symbolication.
  - Minimize asset sizes and leverage compression.
- Dependency hygiene:
  - Regularly audit dependencies for vulnerabilities.
  - Prefer stable major versions and caret ranges for compatible updates.
- CI performance:
  - Cache Gradle, CocoaPods, and pub dependencies.
  - Parallelize independent jobs and avoid redundant steps in PR Quality Gate.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common build issues and resolutions:
- Android signing failures:
  - Ensure keystore exists and signingConfig is configured for release.
  - Verify keystore passwords and alias are correctly injected in CI.
- iOS archive/signing problems:
  - Confirm distribution certificate and provisioning profile are present in CI keychain.
  - Validate bundle identifiers and target devices.
- Windows packaging issues:
  - Ensure correct manifest and icon resources.
  - Verify installation paths and runtime libraries are bundled.
- macOS notarization:
  - Provide correct Apple credentials and entitlements.
  - Address notarization failures promptly.
- Linux packaging:
  - Confirm GTK and system dependencies are installed.
  - Validate package metadata and permissions.
- CI secrets exposure:
  - Avoid printing secrets; use encrypted variables and inject via environment or flags.
- Coverage and analysis failures:
  - Fix formatting and analyzer errors before merging.
  - Increase test coverage for critical paths.

**Section sources**
- [.agents/ci-cd.md:82-98](file://.agents/ci-cd.md#L82-L98)

## Conclusion
This guide consolidates Flutter build configuration, platform-specific build processes, CI/CD pipelines, and release management for the project. By following the documented practices—secure secrets handling, staged rollouts, rigorous testing, and performance optimizations—you can achieve reliable, repeatable builds and smooth deployments across all supported platforms.

[No sources needed since this section summarizes without analyzing specific files]

## Appendices

### Appendix A: Linting and Analysis Rules
- Centralized lint rules enforce consistent style and catch common issues early.
- Exclude generated files from analysis to keep reports focused.

**Section sources**
- [analysis_options.yaml:1-25](file://analysis_options.yaml#L1-L25)

### Appendix B: Entry Point Behavior
- The main entry initializes platform services conditionally and sets up the app shell with routing and theming.

**Section sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)