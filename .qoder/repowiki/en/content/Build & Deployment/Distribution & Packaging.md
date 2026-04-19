# Distribution & Packaging

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/local.properties](file://android/local.properties)
- [android/app/src/main/AndroidManifest.xml](file://android/app/src/main/AndroidManifest.xml)
- [android/app/src/main/res/values/styles.xml](file://android/app/src/main/res/values/styles.xml)
- [android/app/src/main/res/drawable/launch_background.xml](file://android/app/src/main/res/drawable/launch_background.xml)
- [ios/Runner/Info.plist](file://ios/Runner/Info.plist)
- [ios/Runner/Base.lproj/LaunchScreen.storyboard](file://ios/Runner/Base.lproj/LaunchScreen.storyboard)
- [macos/Runner/Info.plist](file://macos/Runner/Info.plist)
- [macos/Runner/AppDelegate.swift](file://macos/Runner/AppDelegate.swift)
- [web/manifest.json](file://web/manifest.json)
- [windows/runner/runner.exe.manifest](file://windows/runner/runner.exe.manifest)
- [linux/runner/my_application.cc](file://linux/runner/my_application.cc)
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
This document explains how to distribute and package the application across Android, iOS, macOS, Windows, Linux, and Web targets. It covers app icon configuration, splash screen setup, asset management via pubspec.yaml, platform-specific packaging requirements, manifest and plist configurations, code signing, certificate management, store submission guidelines, and release management procedures.

## Project Structure
The project follows a Flutter multi-platform architecture with platform-specific folders for Android, iOS, macOS, Windows, Linux, and Web. Platform packaging is configured through Gradle/Kotlin DSL for Android, Xcode configuration for Apple platforms, CMake for Linux, and native Windows manifests. Asset and icon resources are centralized in platform-specific directories and referenced in pubspec.yaml.

```mermaid
graph TB
subgraph "Flutter Root"
P["pubspec.yaml"]
end
subgraph "Android"
A1["AndroidManifest.xml"]
A2["build.gradle.kts"]
A3["local.properties"]
A4["res/values/styles.xml"]
A5["res/drawable/launch_background.xml"]
end
subgraph "iOS"
I1["Info.plist"]
I2["LaunchScreen.storyboard"]
end
subgraph "macOS"
M1["Info.plist"]
M2["AppDelegate.swift"]
end
subgraph "Web"
W1["manifest.json"]
end
subgraph "Windows"
X1["runner.exe.manifest"]
end
subgraph "Linux"
L1["my_application.cc"]
end
P --> A1
P --> I1
P --> M1
P --> W1
A2 --> A3
A1 --> A4
A4 --> A5
I1 --> I2
M1 --> M2
X1 -.->|"Windows packaging"| X1
L1 -.->|"Linux packaging"| L1
```

**Diagram sources**
- [pubspec.yaml:35-39](file://pubspec.yaml#L35-L39)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/app/src/main/res/values/styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [android/app/src/main/res/drawable/launch_background.xml:1-13](file://android/app/src/main/res/drawable/launch_background.xml#L1-L13)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/Base.lproj/LaunchScreen.storyboard:1-38](file://ios/Runner/Base.lproj/LaunchScreen.storyboard#L1-L38)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [macos/Runner/AppDelegate.swift:1-14](file://macos/Runner/AppDelegate.swift#L1-L14)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)

**Section sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/main/res/values/styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [android/app/src/main/res/drawable/launch_background.xml:1-13](file://android/app/src/main/res/drawable/launch_background.xml#L1-L13)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/Base.lproj/LaunchScreen.storyboard:1-38](file://ios/Runner/Base.lproj/LaunchScreen.storyboard#L1-L38)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [macos/Runner/AppDelegate.swift:1-14](file://macos/Runner/AppDelegate.swift#L1-L14)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)

## Core Components
- App icons and assets
  - pubspec.yaml declares assets including the Windows icon file path.
  - iOS and macOS define app icons via Xcode asset catalogs.
  - Android defines app icons via mipmap resources.
  - Web defines a PWA manifest with icon entries.
- Splash screens
  - Android splash theme and drawable are configured under res/values and res/drawable.
  - iOS splash is configured via LaunchScreen.storyboard.
- Platform packaging
  - Android uses Gradle/Kotlin DSL with applicationId, minSdk/targetSdk, and version fields derived from Flutter.
  - iOS and macOS metadata and entitlements are configured via Info.plist and entitlements files.
  - Windows and Linux packaging rely on native manifests and application initialization logic.

**Section sources**
- [pubspec.yaml:35-39](file://pubspec.yaml#L35-L39)
- [android/app/src/main/res/values/styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [android/app/src/main/res/drawable/launch_background.xml:1-13](file://android/app/src/main/res/drawable/launch_background.xml#L1-L13)
- [ios/Runner/Base.lproj/LaunchScreen.storyboard:1-38](file://ios/Runner/Base.lproj/LaunchScreen.storyboard#L1-L38)
- [android/app/build.gradle.kts:22-31](file://android/app/build.gradle.kts#L22-L31)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)

## Architecture Overview
The distribution pipeline integrates Flutter’s build system with platform-native packaging tools. The flow begins with pubspec.yaml asset declarations, followed by platform-specific configuration and finally platform packaging steps.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Pub as "pubspec.yaml"
participant And as "Android Gradle"
participant iOS as "Xcode Build"
participant Mac as "Xcode Build"
participant Win as "MSVC/Wix"
participant Lin as "CMake/Linux"
participant Web as "PWA Manifest"
Dev->>Pub : "Run flutter pub get and build"
Pub-->>And : "Assets and version info"
Pub-->>iOS : "Info.plist and assets"
Pub-->>Mac : "Info.plist and entitlements"
Pub-->>Win : "Manifest and resources"
Pub-->>Lin : "CMake and app init"
Pub-->>Web : "manifest.json and icons"
And->>And : "assembleRelease with signing config"
iOS->>iOS : "Archive and export"
Mac->>Mac : "Archive and notarize"
Win->>Win : "Build installer"
Lin->>Lin : "Package app bundle"
Web->>Web : "Serve PWA"
```

**Diagram sources**
- [pubspec.yaml:35-39](file://pubspec.yaml#L35-L39)
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

## Detailed Component Analysis

### Android Packaging and Signing
- Application identity and SDK versions
  - applicationId, minSdk, targetSdk, versionCode, and versionName are set from Flutter defaults.
- Release signing
  - The release build currently uses the debug signing config. Replace with a proper keystore and signingConfig for production.
- Manifest and splash
  - AndroidManifest.xml sets the launcher activity and queries.
  - styles.xml and launch_background.xml configure the splash theme and background.

```mermaid
flowchart TD
Start(["Configure Android Release"]) --> CheckSigning["Check signingConfig in build.gradle.kts"]
CheckSigning --> HasKeyStore{"Keystore configured?"}
HasKeyStore --> |No| SetupKeyStore["Create keystore and set signingConfig"]
HasKeyStore --> |Yes| VerifyGradle["Verify applicationId/minSdk/targetSdk/versionCode/versionName"]
SetupKeyStore --> VerifyGradle
VerifyGradle --> BuildRelease["flutter build apk/aab --release"]
BuildRelease --> End(["Distribute APK/AAB"])
```

**Diagram sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [android/app/build.gradle.kts:22-31](file://android/app/build.gradle.kts#L22-L31)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/main/res/values/styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [android/app/src/main/res/drawable/launch_background.xml:1-13](file://android/app/src/main/res/drawable/launch_background.xml#L1-L13)

**Section sources**
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/app/src/main/AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [android/app/src/main/res/values/styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [android/app/src/main/res/drawable/launch_background.xml:1-13](file://android/app/src/main/res/drawable/launch_background.xml#L1-L13)

### iOS and macOS Packaging
- Metadata and permissions
  - Info.plist defines bundle identifiers, display names, supported orientations, scenes, and version fields.
- Splash screen
  - iOS LaunchScreen.storyboard defines the launch interface.
- Entitlements and notarization
  - macOS entitlements files are present for debug and release builds.
- App Store Connect distribution
  - Archive and export via Xcode Organizer; ensure correct provisioning profiles and certificates.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Xcode as "Xcode"
participant Cert as "Apple Certificates"
participant ASC as "App Store Connect"
Dev->>Xcode : "Open Runner.xcworkspace"
Dev->>Xcode : "Select target and scheme"
Dev->>Xcode : "Product > Archive"
Xcode-->>Dev : "Archive ready"
Dev->>ASC : "Upload via Xcode Organizer"
ASC-->>Dev : "Processing and availability"
```

**Diagram sources**
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/Base.lproj/LaunchScreen.storyboard:1-38](file://ios/Runner/Base.lproj/LaunchScreen.storyboard#L1-L38)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [macos/Runner/AppDelegate.swift:1-14](file://macos/Runner/AppDelegate.swift#L1-L14)

**Section sources**
- [ios/Runner/Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [ios/Runner/Base.lproj/LaunchScreen.storyboard:1-38](file://ios/Runner/Base.lproj/LaunchScreen.storyboard#L1-L38)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [macos/Runner/AppDelegate.swift:1-14](file://macos/Runner/AppDelegate.swift#L1-L14)

### Windows Packaging
- Manifest configuration
  - runner.exe.manifest sets DPI awareness and supported OS identifiers.
- Installer creation
  - Use MSVC toolchain and WiX or external tools to produce installers. Ensure the executable is properly signed.

```mermaid
flowchart TD
Start(["Windows Build"]) --> Manifest["Validate runner.exe.manifest"]
Manifest --> BuildExe["flutter build windows"]
BuildExe --> SignExe["Sign EXE with code signing certificate"]
SignExe --> Package["Create installer (MSI/MSU/other)"]
Package --> End(["Distribute Installer"])
```

**Diagram sources**
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)

**Section sources**
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)

### Linux Packaging
- Application initialization
  - my_application.cc sets up the GTK window, title bar, size, and background color. It also registers plugins and handles lifecycle events.
- Packaging
  - Use CMake to build and package the application per distribution guidelines.

```mermaid
flowchart TD
Start(["Linux Build"]) --> Init["Initialize GTK window and Flutter view"]
Init --> RegisterPlugins["Register plugins"]
RegisterPlugins --> RunApp["Run application lifecycle"]
RunApp --> Package["Package as distro-appropriate format"]
Package --> End(["Distribute"])
```

**Diagram sources**
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)

**Section sources**
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)

### Web Packaging (PWA)
- PWA manifest
  - manifest.json defines app name, display mode, background/theme colors, orientation, and icon assets.
- Hosting
  - Serve static assets from the build output directory.

```mermaid
flowchart TD
Start(["Web Build"]) --> Manifest["Validate manifest.json"]
Manifest --> Icons["Ensure icon assets exist"]
Icons --> Build["flutter build web"]
Build --> Host["Deploy to web server or CDN"]
Host --> End(["Accessible as PWA"])
```

**Diagram sources**
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

**Section sources**
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

### Asset Management via pubspec.yaml
- Assets declaration
  - pubspec.yaml lists assets such as the Windows icon file. Ensure all referenced assets exist in the repository.
- Icon configuration
  - Windows icon path is declared here; ensure the file exists at the specified location.
- Material design usage
  - Flutter material design is enabled for platform consistency.

```mermaid
flowchart TD
Start(["pubspec.yaml"]) --> Assets["Declare assets and icons"]
Assets --> Verify["Verify asset paths exist"]
Verify --> Build["flutter pub get and build"]
Build --> End(["Assets included in builds"])
```

**Diagram sources**
- [pubspec.yaml:35-39](file://pubspec.yaml#L35-L39)

**Section sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)

## Dependency Analysis
- Flutter SDK and toolchain
  - pubspec.yaml pins the Flutter SDK version and declares dependencies.
- Platform-specific build tools
  - Android Gradle plugin and Kotlin DSL, Xcode build system, CMake for Linux, and MSVC for Windows.
- Asset and icon dependencies
  - Platform-specific asset directories and manifest files depend on declared assets.

```mermaid
graph LR
FlutterSDK["Flutter SDK"] --> PubSpec["pubspec.yaml"]
PubSpec --> Android["Android Gradle"]
PubSpec --> iOS["Xcode Build"]
PubSpec --> macOS["Xcode Build"]
PubSpec --> Web["Web Build"]
PubSpec --> Linux["CMake"]
PubSpec --> Windows["MSVC/CMake"]
```

**Diagram sources**
- [pubspec.yaml:6-31](file://pubspec.yaml#L6-L31)
- [android/app/build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

**Section sources**
- [pubspec.yaml:6-31](file://pubspec.yaml#L6-L31)
- [android/app/build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [web/manifest.json:1-36](file://web/manifest.json#L1-L36)

## Performance Considerations
- Keep asset sizes optimized for fast loading on mobile and web.
- Minimize unnecessary assets in pubspec.yaml to reduce build times.
- Use platform-specific optimizations (e.g., DPI-aware assets on Android, scalable vector assets where applicable).

## Troubleshooting Guide
- Android release signing missing
  - Symptom: Release build fails or uses debug signing.
  - Resolution: Configure a keystore and set signingConfig in build.gradle.kts.
- Android splash not appearing
  - Symptom: Blank screen during launch.
  - Resolution: Verify styles.xml and launch_background.xml are correctly configured and referenced.
- iOS splash not displaying
  - Symptom: Launches directly to app content.
  - Resolution: Confirm LaunchScreen.storyboard is set in Info.plist and assets are present.
- macOS entitlements missing
  - Symptom: Features requiring entitlements fail at runtime.
  - Resolution: Ensure DebugProfile.entitlements and Release.entitlements are correctly configured.
- Windows installer issues
  - Symptom: Installer fails or executable not signed.
  - Resolution: Sign the executable with a valid code signing certificate and ensure manifest settings are correct.
- Linux packaging errors
  - Symptom: Build fails or missing dependencies.
  - Resolution: Ensure CMake configuration and system dependencies are installed; verify application initialization logic.

**Section sources**
- [android/app/build.gradle.kts:33-39](file://android/app/build.gradle.kts#L33-L39)
- [android/app/src/main/res/values/styles.xml:1-19](file://android/app/src/main/res/values/styles.xml#L1-L19)
- [android/app/src/main/res/drawable/launch_background.xml:1-13](file://android/app/src/main/res/drawable/launch_background.xml#L1-L13)
- [ios/Runner/Base.lproj/LaunchScreen.storyboard:1-38](file://ios/Runner/Base.lproj/LaunchScreen.storyboard#L1-L38)
- [macos/Runner/Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [windows/runner/runner.exe.manifest:1-15](file://windows/runner/runner.exe.manifest#L1-L15)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)

## Conclusion
This guide consolidates distribution and packaging practices across platforms. Ensure platform-specific configurations are aligned with pubspec.yaml assets, apply secure code signing, and follow store submission guidelines for each platform. Regularly validate manifests, plists, and entitlements to maintain reliable releases.

## Appendices
- Store submission guidelines
  - Android: Publish to Google Play Console; ensure privacy policy and terms links.
  - iOS/macOS: Submit via App Store Connect; ensure screenshots, descriptions, and compliance.
  - Windows: Publish via Microsoft Store or distribute installers; ensure digital signature.
  - Linux: Distribute via package managers or repositories; ensure desktop integration.
  - Web: Deploy PWA to HTTPS host; verify manifest and service worker behavior.
- Release management
  - Versioning: Increment versionCode/versionName consistently across platforms.
  - Testing: Validate builds on real devices/emulators before release.
  - Rollback: Maintain previous build artifacts until confident in new release stability.