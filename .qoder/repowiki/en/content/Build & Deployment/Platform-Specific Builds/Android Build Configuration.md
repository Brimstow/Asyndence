# Android Build Configuration

<cite>
**Referenced Files in This Document**
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/settings.gradle.kts](file://android/settings.gradle.kts)
- [android/gradle.properties](file://android/gradle.properties)
- [android/gradle/wrapper/gradle-wrapper.properties](file://android/gradle/wrapper/gradle-wrapper.properties)
- [android/local.properties](file://android/local.properties)
- [android/app/src/main/AndroidManifest.xml](file://android/app/src/main/AndroidManifest.xml)
- [android/app/src/profile/AndroidManifest.xml](file://android/app/src/profile/AndroidManifest.xml)
- [.agents/ci-cd.md](file://.agents/ci-cd.md)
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
This document explains the Android build configuration for the project, focusing on the Gradle build system, project structure, dependencies, build variants, signing for release builds, APK/AAB generation, Android-specific optimizations, ProGuard/R8 and code shrinking, device compatibility settings, target SDK and minimum SDK, CI/CD integration for automated Android builds and deployment, and common build issues with troubleshooting and performance optimization techniques.

## Project Structure
The Android module is organized under the android directory with a standard Flutter Android application layout:
- Root Gradle build script defines shared repositories and centralized build directory.
- Settings script manages plugin versions and includes the app module.
- App Gradle build script configures the Android application plugin, Kotlin, Flutter Gradle plugin, compile/target SDK, Java/Kotlin options, default configuration (application ID, minSdk, targetSdk, versionCode, versionName), and build types including release signing.
- Gradle properties enable AndroidX and tune JVM memory settings.
- Gradle wrapper specifies the Gradle distribution used.
- Local properties define SDK locations.
- AndroidManifest files define application metadata, activity configuration, hardware acceleration, and permissions for debug/profile builds.

```mermaid
graph TB
A["Root build script<br/>android/build.gradle.kts"] --> B["App module build script<br/>android/app/build.gradle.kts"]
C["Settings script<br/>android/settings.gradle.kts"] --> B
D["Gradle properties<br/>android/gradle.properties"] --> B
E["Gradle wrapper<br/>android/gradle/wrapper/gradle-wrapper.properties"] --> A
F["Local properties<br/>android/local.properties"] --> C
G["Main AndroidManifest<br/>android/app/src/main/AndroidManifest.xml"] --> B
H["Profile AndroidManifest<br/>android/app/src/profile/AndroidManifest.xml"] --> B
```

**Diagram sources**
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/gradle/wrapper/gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/profile/AndroidManifest.xml:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)

**Section sources**
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/gradle/wrapper/gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/profile/AndroidManifest.xml:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)

## Core Components
- Root build script centralizes repository configuration, sets a shared build directory outside the default location, ensures evaluation order with the app module, and registers a clean task.
- Settings script loads the Flutter SDK path from local properties, includes the Flutter tools build, declares repositories, and pins plugin versions for Android Gradle Plugin and Kotlin Android plugin.
- App build script applies Android application, Kotlin Android, and Flutter Gradle plugins; configures namespace, compile SDK, NDK version, Java/Kotlin compatibility to Java 17, default configuration with application ID, minSdk, targetSdk, versionCode, and versionName sourced from Flutter, and release build type signed with debug keys.
- Gradle properties enable AndroidX and configure JVM arguments for Gradle.
- Gradle wrapper defines the Gradle distribution used for builds.
- Manifests define application metadata, exported activity, hardware acceleration, configuration changes, and profile-level internet permission.

**Section sources**
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/gradle/wrapper/gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/profile/AndroidManifest.xml:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)

## Architecture Overview
The Android build architecture integrates Gradle, the Android Gradle Plugin, Kotlin, and the Flutter Gradle Plugin. The Flutter SDK provides compile/target SDK, minSdk, targetSdk, versionCode, and versionName values. The settings script locates the Flutter SDK and includes its Gradle build logic. The app module consumes these values and applies Android and Flutter plugins to produce release artifacts.

```mermaid
graph TB
subgraph "Gradle Layer"
S["settings.gradle.kts<br/>plugin versions & include app"]
R["build.gradle.kts<br/>repositories & build dir"]
P["gradle.properties<br/>android.useAndroidX & JVM args"]
W["gradle-wrapper.properties<br/>Gradle distribution"]
L["local.properties<br/>sdk.dir & flutter.sdk"]
end
subgraph "Flutter Integration"
F["Flutter SDK<br/>compileSdkVersion, minSdkVersion,<br/>targetSdkVersion, versionCode, versionName"]
end
subgraph "App Module"
A["app/build.gradle.kts<br/>AGP + Kotlin + Flutter plugin<br/>android block & buildTypes"]
M1["AndroidManifest.xml<br/>main"]
M2["AndroidManifest.xml<br/>profile"]
end
S --> A
R --> A
P --> A
W --> S
L --> S
F --> A
A --> M1
A --> M2
```

**Diagram sources**
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/gradle/wrapper/gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/profile/AndroidManifest.xml:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)

## Detailed Component Analysis

### Gradle Build Scripts
- Root build script:
  - Declares repositories for Google and Maven Central.
  - Redirects the root build directory to a shared location outside the default path and assigns subproject build directories accordingly.
  - Ensures evaluation depends on the app module.
  - Provides a clean task to remove the consolidated build directory.
- Settings script:
  - Loads Flutter SDK path from local.properties and includes the Flutter tools build.
  - Declares repositories including Gradle Plugin Portal.
  - Pins Android Gradle Plugin and Kotlin Android plugin versions.
  - Includes the app module.
- App build script:
  - Applies Android application, Kotlin Android, and Flutter Gradle plugins in that order.
  - Sets namespace, compileSdk, and NDK version from Flutter.
  - Configures Java/Kotlin compatibility to Java 17.
  - Uses Flutter-provided minSdk, targetSdk, versionCode, and versionName.
  - Defines release build type signed with debug keys for local testing.

```mermaid
flowchart TD
Start(["Evaluate settings.gradle.kts"]) --> LoadProps["Load flutter.sdk from local.properties"]
LoadProps --> IncludeFlutterBuild["Include Flutter tools build"]
IncludeFlutterBuild --> DeclareRepos["Declare repositories"]
DeclareRepos --> PinPlugins["Pin Android Gradle Plugin & Kotlin Android"]
PinPlugins --> IncludeApp["include(':app')"]
Start2(["Evaluate root build.gradle.kts"]) --> Repos["Configure repositories"]
Repos --> SetBuildDir["Set shared build directory"]
SetBuildDir --> SubDirs["Assign subproject build dirs"]
SubDirs --> EvalDep["evaluationDependsOn(':app')"]
EvalDep --> CleanTask["Register clean task"]
Start3(["Evaluate app/build.gradle.kts"]) --> ApplyPlugins["Apply AGP + Kotlin + Flutter plugins"]
ApplyPlugins --> AndroidBlock["Configure namespace, compileSdk, NDK, Java/Kotlin 17"]
AndroidBlock --> DefaultConfig["Set applicationId, minSdk, targetSdk, versionCode, versionName from Flutter"]
DefaultConfig --> BuildTypes["Configure release signing with debug keys"]
```

**Diagram sources**
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)

**Section sources**
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/settings.gradle.kts:1-27](file://android/settings.gradle.kts#L1-L27)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)

### AndroidManifest Configuration
- Main manifest:
  - Declares application label, name placeholder, and icon.
  - Defines the main activity with singleTop launch mode, exported flag, hardware acceleration, configChanges, and intent filter for launcher.
  - Includes Flutter embedding metadata and package visibility queries for text processing.
- Profile manifest:
  - Grants INTERNET permission for development and hot reload scenarios.

```mermaid
sequenceDiagram
participant Gradle as "Gradle Task"
participant ManifestMain as "AndroidManifest.xml (main)"
participant ManifestProfile as "AndroidManifest.xml (profile)"
Gradle->>ManifestMain : "Merge application metadata"
Gradle->>ManifestProfile : "Add INTERNET permission for profile"
ManifestMain-->>Gradle : "Activity exported=true, hardware accelerated"
ManifestProfile-->>Gradle : "Permission granted"
```

**Diagram sources**
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/profile/AndroidManifest.xml:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)

**Section sources**
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/profile/AndroidManifest.xml:1-7](file://android/app/src/profile/AndroidManifest.xml#L1-L7)

### Signing Configuration for Release Builds
- Current release signing uses debug keys for local testing convenience.
- Recommended production hardening:
  - Create a dedicated keystore for release builds.
  - Store keystore credentials securely in CI secrets storage.
  - Define signingConfig for release in Gradle and reference keystore properties from secure inputs.
  - Enforce mandatory upload of debug symbols for crash deobfuscation in CI.

```mermaid
flowchart TD
DevSign["Current: release uses debug keys"] --> ProdPlan["Plan: create keystore<br/>store securely in CI"]
ProdPlan --> DefineConfig["Define signingConfig in Gradle<br/>reference keystore properties"]
DefineConfig --> UploadSymbols["Upload debug symbols in CI"]
UploadSymbols --> Release["Publish release builds"]
```

**Diagram sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [.agents/ci-cd.md:55-92](file://.agents/ci-cd.md#L55-L92)

**Section sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [.agents/ci-cd.md:55-92](file://.agents/ci-cd.md#L55-L92)

### APK and AAB Generation Processes
- APK generation:
  - Use Gradle assembleRelease or Flutter build command with release configuration.
  - Ensure release signing is configured with a proper keystore before publishing.
- AAB (Android App Bundle) generation:
  - Produce an AAB artifact for distribution via Google Play Console.
  - Configure bundle-specific settings in Gradle and sign with a release keystore.
  - Upload AAB to Google Play Console for internal testing, staged rollouts, and production releases.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Gradle as "Gradle Tasks"
participant Keystore as "Release Keystore"
participant Store as "Google Play Console"
Dev->>Gradle : "Assemble release APK/AAB"
Gradle->>Keystore : "Sign release artifacts"
Keystore-->>Gradle : "Signed APK/AAB"
Gradle->>Store : "Upload AAB for staged rollout"
Store-->>Dev : "Distribution status"
```

**Diagram sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [.agents/ci-cd.md:55-92](file://.agents/ci-cd.md#L55-L92)

**Section sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [.agents/ci-cd.md:55-92](file://.agents/ci-cd.md#L55-L92)

### Android-Specific Optimizations, ProGuard/R8, and Code Shrinking
- Java/Kotlin 17 compatibility:
  - Compile and target Java 17 for modern bytecode features and improved performance.
- AndroidX enabled:
  - android.useAndroidX=true ensures compatibility with AndroidX libraries.
- ProGuard/R8 and code shrinking:
  - Enable minification and resource shrinking in release builds.
  - Keep proguard-rules configurations aligned with Flutter plugins and third-party libraries.
  - Preserve reflection and runtime annotations required by the framework and generated code.

```mermaid
flowchart TD
OptIn["Enable AndroidX"] --> Jdk17["Java/Kotlin 17 compatibility"]
Jdk17 --> Shrinking["Enable minification & resource shrinking"]
Shrinking --> Rules["Maintain proguard-rules for plugins & generated code"]
```

**Diagram sources**
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)

**Section sources**
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)

### Device Compatibility, Target SDK, and Minimum SDK
- SDK versions:
  - compileSdk, targetSdk, minSdk, versionCode, and versionName are sourced from the Flutter SDK.
  - Ensure alignment with supported Android versions and platform capabilities.
- Hardware acceleration:
  - Hardware acceleration is enabled in the main manifest for smoother UI rendering.
- Activity configuration:
  - SingleTop launch mode and comprehensive configChanges reduce unnecessary recreation.

```mermaid
classDiagram
class AndroidConfig {
+namespace
+compileSdk
+ndkVersion
+minSdk
+targetSdk
+versionCode
+versionName
+javaVersion
+kotlinJvmTarget
+hardwareAccelerated
+launchMode
+configChanges
}
```

**Diagram sources**
- [android/app/build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)
- [android/app/src/main/AndroidManifest.xml:6-14](file://android/app/src/main/AndroidManifest.xml#L6-L14)

**Section sources**
- [android/app/build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)
- [android/app/src/main/AndroidManifest.xml:6-14](file://android/app/src/main/AndroidManifest.xml#L6-L14)

### CI/CD Integration for Automated Android Builds and Deployment
- Triggers:
  - Production pipeline triggers on pushes to main or published GitHub releases.
- Steps:
  - Run full test suite (unit + widget + integration).
  - Perform security scans (dependency audit, secret detection).
  - Build release artifacts with obfuscation and split debug info for symbol uploads.
  - Upload debug symbols to Sentry/Crashlytics.
  - Deploy to Google Play with staged rollout and manual iOS release after review.
  - Tag releases in Git and perform post-deploy health checks.
- Secrets:
  - Android keystore stored base64 in CI encrypted variables, decoded at build time.
  - iOS certificates/profiles managed via CI encrypted variables or Fastlane match.
  - API keys and service account credentials injected via CI environment variables.

```mermaid
sequenceDiagram
participant SCM as "Source Control"
participant CI as "CI Pipeline"
participant Tests as "Test Suite"
participant Build as "Build Artifacts"
participant Symbols as "Symbol Upload"
participant Store as "Google Play"
SCM->>CI : "Trigger on push/release"
CI->>Tests : "Run unit/widget/integration tests"
Tests-->>CI : "Pass/Fail"
CI->>Build : "Build release APK/AAB with obfuscation"
Build-->>CI : "Artifacts + symbols"
CI->>Symbols : "Upload debug symbols"
CI->>Store : "Staged rollout deployment"
Store-->>CI : "Deployment status"
```

**Diagram sources**
- [.agents/ci-cd.md:55-92](file://.agents/ci-cd.md#L55-L92)

**Section sources**
- [.agents/ci-cd.md:55-92](file://.agents/ci-cd.md#L55-L92)

## Dependency Analysis
- Plugin dependencies:
  - Android Gradle Plugin pinned in settings.
  - Kotlin Android plugin pinned in settings.
  - Flutter Gradle Plugin applied in the app module.
- Repositories:
  - Google and Maven Central declared in root build script and settings script.
- Evaluation order:
  - Root build script ensures subprojects evaluate after the app module.
- Gradle wrapper:
  - Gradle distribution pinned for reproducible builds.

```mermaid
graph LR
AGP["Android Gradle Plugin"] --> Settings["settings.gradle.kts"]
Kotlin["Kotlin Android Plugin"] --> Settings
FlutterAGP["Flutter Gradle Plugin"] --> App["app/build.gradle.kts"]
Repos["Repositories: Google + Maven Central"] --> Root["build.gradle.kts"]
Repos --> Settings
Wrapper["Gradle Wrapper Distribution"] --> Settings
```

**Diagram sources**
- [android/settings.gradle.kts:20-24](file://android/settings.gradle.kts#L20-L24)
- [android/app/build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [android/build.gradle.kts:1-6](file://android/build.gradle.kts#L1-L6)
- [android/gradle/wrapper/gradle-wrapper.properties:5](file://android/gradle/wrapper/gradle-wrapper.properties#L5)

**Section sources**
- [android/settings.gradle.kts:20-24](file://android/settings.gradle.kts#L20-L24)
- [android/app/build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [android/build.gradle.kts:1-6](file://android/build.gradle.kts#L1-L6)
- [android/gradle/wrapper/gradle-wrapper.properties:5](file://android/gradle/wrapper/gradle-wrapper.properties#L5)

## Performance Considerations
- JVM heap and code cache tuning:
  - Increase Gradle JVM max heap, metaspace, and reserved code cache to improve build throughput.
- AndroidX adoption:
  - Enables modern Android libraries and reduces compatibility overhead.
- Java/Kotlin 17:
  - Leverage modern JVM features and improved compiler optimizations.
- Hardware acceleration:
  - Enabled in the main manifest for smoother UI rendering and reduced CPU load.

**Section sources**
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)
- [android/app/src/main/AndroidManifest.xml:13](file://android/app/src/main/AndroidManifest.xml#L13)

## Troubleshooting Guide
- Release signing issues:
  - Symptom: Cannot sign release builds.
  - Resolution: Configure a release signingConfig with a valid keystore and passwords; ensure keystore is securely injected in CI.
- Missing Flutter SDK path:
  - Symptom: Plugin management fails to locate Flutter tools.
  - Resolution: Verify flutter.sdk in local.properties points to the correct Flutter installation.
- Out-of-memory errors during builds:
  - Symptom: Gradle OOM exceptions.
  - Resolution: Increase org.gradle.jvmargs heap and metaspace settings in gradle.properties.
- Manifest merge conflicts:
  - Symptom: Duplicate or conflicting manifest entries.
  - Resolution: Consolidate permissions and metadata in the appropriate manifest; avoid duplication between main and profile manifests.
- Build directory conflicts:
  - Symptom: Parallel builds fail due to shared build directories.
  - Resolution: Use the centralized build directory configured in the root build script.

**Section sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [android/settings.gradle.kts:1-18](file://android/settings.gradle.kts#L1-L18)
- [android/gradle.properties:1](file://android/gradle.properties#L1)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/build.gradle.kts:8-17](file://android/build.gradle.kts#L8-L17)

## Conclusion
The Android build configuration leverages Flutter’s SDK-provided Android settings, pins plugin versions, and centralizes build directories for consistency. Current release signing uses debug keys; production deployments should switch to a dedicated keystore and integrate CI/CD for automated builds, staged rollouts, and symbol uploads. Android-specific optimizations, Java/Kotlin 17 compatibility, AndroidX, and hardware acceleration contribute to performance and maintainability. Following the recommended signing and CI/CD practices will strengthen security and reliability for release builds.

## Appendices
- Additional CI/CD secrets and deployment rules are documented in the CI/CD agent guide.

**Section sources**
- [.agents/ci-cd.md:55-92](file://.agents/ci-cd.md#L55-L92)