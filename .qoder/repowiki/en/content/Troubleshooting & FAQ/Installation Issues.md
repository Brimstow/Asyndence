# Installation Issues

<cite>
**Referenced Files in This Document**
- [pubspec.yaml](file://pubspec.yaml)
- [README.md](file://README.md)
- [android/local.properties](file://android/local.properties)
- [android/gradle.properties](file://android/gradle.properties)
- [android/gradlew.bat](file://android/gradlew.bat)
- [android/gradle/wrapper/gradle-wrapper.properties](file://android/gradle/wrapper/gradle-wrapper.properties)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [android/build.gradle.kts](file://android/build.gradle.kts)
- [ios/Runner/AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [ios/Runner.xcworkspace/contents.xcworkspacedata](file://ios/Runner.xcworkspace/contents.xcworkspacedata)
- [linux/CMakeLists.txt](file://linux/CMakeLists.txt)
- [linux/flutter/CMakeLists.txt](file://linux/flutter/CMakeLists.txt)
- [windows/CMakeLists.txt](file://windows/CMakeLists.txt)
- [windows/flutter/CMakeLists.txt](file://windows/flutter/CMakeLists.txt)
- [lib/main.dart](file://lib/main.dart)
- [analysis_options.yaml](file://analysis_options.yaml)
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

## Introduction
This document provides a comprehensive troubleshooting guide for installation issues across all supported platforms (Android, iOS, Windows, macOS, Linux). It focuses on dependency resolution problems, build configuration errors, platform-specific setup issues, Flutter SDK compatibility, missing native dependencies, and environment configuration errors. It also includes step-by-step solutions, diagnostic commands, log analysis techniques, verification steps, and remedies for permission issues, antivirus interference, and network connectivity problems.

## Project Structure
The project is a Flutter application with platform-specific build configurations:
- Flutter SDK and Dart dependencies are declared in pubspec.yaml.
- Android uses Gradle/Kotlin with Java 17 compatibility and Flutter Gradle Plugin.
- iOS uses Xcode workspace and Swift application delegate.
- Windows and Linux use CMake-based builds with Flutter tool integration.
- macOS mirrors iOS configuration.

```mermaid
graph TB
A["pubspec.yaml<br/>Flutter SDK & Dart deps"] --> B["Android Gradle Build"]
A --> C["iOS Xcode Build"]
A --> D["Linux CMake Build"]
A --> E["Windows CMake Build"]
A --> F["macOS Xcode Build"]
B --> B1["android/local.properties"]
B --> B2["android/gradle.properties"]
B --> B3["android/app/build.gradle.kts"]
B --> B4["android/build.gradle.kts"]
B --> B5["android/gradle/wrapper/gradle-wrapper.properties"]
C --> C1["ios/Runner/AppDelegate.swift"]
C --> C2["ios/Runner.xcworkspace/contents.xcworkspacedata"]
D --> D1["linux/CMakeLists.txt"]
D --> D2["linux/flutter/CMakeLists.txt"]
E --> E1["windows/CMakeLists.txt"]
E --> E2["windows/flutter/CMakeLists.txt"]
F --> F1["macOS Xcode workspace"]
```

**Diagram sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/build.gradle.kts:1-25](file://android/build.gradle.kts#L1-L25)
- [android/gradle/wrapper/gradle-wrapper.properties:1-6](file://android/gradle/wrapper/gradle-wrapper.properties#L1-L6)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [ios/Runner.xcworkspace/contents.xcworkspacedata:1-8](file://ios/Runner.xcworkspace/contents.xcworkspacedata#L1-L8)
- [linux/CMakeLists.txt:1-129](file://linux/CMakeLists.txt#L1-L129)
- [linux/flutter/CMakeLists.txt:1-89](file://linux/flutter/CMakeLists.txt#L1-L89)
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)

**Section sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)
- [README.md:1-18](file://README.md#L1-L18)

## Core Components
- Flutter SDK requirement and Dart dependencies define the baseline for all platforms.
- Android Gradle build enforces Java 17 compatibility and integrates the Flutter Gradle Plugin.
- iOS Xcode workspace and Swift delegate integrate with Flutter’s plugin registration.
- Linux and Windows CMake builds integrate with Flutter tool ephemeral artifacts and generated plugins.

Key configuration anchors:
- Flutter SDK version and Dart dependencies: [pubspec.yaml:6-39](file://pubspec.yaml#L6-L39)
- Android Java 17 and plugin ordering: [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- Android Gradle wrapper distribution: [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)
- Linux pkg-config GTK/GLib/GIO requirements: [linux/flutter/CMakeLists.txt:23-28](file://linux/flutter/CMakeLists.txt#L23-L28)
- Windows Flutter tool backend invocation: [windows/flutter/CMakeLists.txt:92-101](file://windows/flutter/CMakeLists.txt#L92-L101)

**Section sources**
- [pubspec.yaml:6-39](file://pubspec.yaml#L6-L39)
- [android/app/build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)
- [linux/flutter/CMakeLists.txt:23-28](file://linux/flutter/CMakeLists.txt#L23-L28)
- [windows/flutter/CMakeLists.txt:92-101](file://windows/flutter/CMakeLists.txt#L92-L101)

## Architecture Overview
The build pipeline relies on platform-specific toolchains orchestrated by Flutter:
- Flutter tool generates ephemeral artifacts and CMake glue for each platform.
- Android uses Gradle with Java 17 and the Flutter Gradle Plugin.
- iOS uses Xcode and Swift with GeneratedPluginRegistrant integration.
- Linux and Windows use CMake to assemble Flutter libraries and plugins.

```mermaid
graph TB
subgraph "Flutter Toolchain"
FT["flutter command"]
EP["Ephemeral Artifacts<br/>linux/windows/flutter/CMakeLists.txt"]
end
subgraph "Android"
AG["Gradle Wrapper<br/>gradle-wrapper.properties"]
AJ["Java 17 Settings"]
AP["Flutter Gradle Plugin"]
end
subgraph "iOS"
IX["Xcode Workspace"]
IS["Swift AppDelegate"]
end
subgraph "Linux"
LC["CMakeLists.txt"]
LEP["linux/flutter/CMakeLists.txt"]
end
subgraph "Windows"
WC["CMakeLists.txt"]
WEP["windows/flutter/CMakeLists.txt"]
end
FT --> EP
FT --> AG
FT --> IX
FT --> LC
FT --> WC
EP --> LEP
EP --> WEP
AG --> AJ --> AP
IX --> IS
```

**Diagram sources**
- [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)
- [android/app/build.gradle.kts:1-6](file://android/app/build.gradle.kts#L1-L6)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [linux/flutter/CMakeLists.txt:1-89](file://linux/flutter/CMakeLists.txt#L1-L89)
- [windows/flutter/CMakeLists.txt:1-110](file://windows/flutter/CMakeLists.txt#L1-L110)

## Detailed Component Analysis

### Android Installation Troubleshooting
Common issues:
- JAVA_HOME not set or invalid directory.
- Gradle wrapper download failure due to network or proxy.
- Java version mismatch (must be 17).
- Android SDK path misconfiguration.
- Out-of-memory during Gradle builds.

Step-by-step fixes:
1. Verify JAVA_HOME points to a valid JDK 17 installation and is on PATH.
2. Confirm Gradle wrapper distribution URL is reachable; retry if blocked by firewall/proxy.
3. Ensure Java 17 compatibility in Gradle and Kotlin options.
4. Validate Android SDK path in local.properties matches installed SDK.
5. Increase Gradle memory via org.gradle.jvmargs in gradle.properties.

Diagnostic commands:
- Check Java: java -version
- Check Gradle: ./gradlew --version
- Clean and rebuild: ./gradlew clean && ./gradlew build

Verification steps:
- Successful Gradle sync in Android Studio.
- Flutter doctor shows no Android-related warnings.

```mermaid
flowchart TD
Start(["Android Install"]) --> JHome["Check JAVA_HOME"]
JHome --> JOK{"JAVA_HOME valid?"}
JOK --> |No| FixJ["Set JAVA_HOME to JDK 17"]
JOK --> |Yes| GradleWrap["Verify Gradle Wrapper URL"]
GradleWrap --> WrapOK{"Downloadable?"}
WrapOK --> |No| NetFix["Fix network/proxy"]
WrapOK --> |Yes| Java17["Ensure Java 17 in Gradle/Kotlin"]
Java17 --> SDKPath["Check Android SDK Path"]
SDKPath --> SDKOK{"Path correct?"}
SDKOK --> |No| FixSDK["Update local.properties"]
SDKOK --> |Yes| Memory["Increase Gradle memory if needed"]
Memory --> Rebuild["./gradlew clean && ./gradlew build"]
Rebuild --> Done(["Success"])
```

**Diagram sources**
- [android/gradlew.bat:19-46](file://android/gradlew.bat#L19-L46)
- [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)

**Section sources**
- [android/gradlew.bat:19-46](file://android/gradlew.bat#L19-L46)
- [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)
- [android/gradle.properties:1-3](file://android/gradle.properties#L1-L3)

### iOS Installation Troubleshooting
Common issues:
- Xcode workspace/project not recognized.
- Missing GeneratedPluginRegistrant registration.
- Swift compiler or toolchain issues.

Step-by-step fixes:
1. Open ios/Runner.xcworkspace in Xcode.
2. Ensure GeneratedPluginRegistrant is registered in AppDelegate.
3. Validate Xcode command-line tools and selected simulator/device.

Diagnostic commands:
- flutter doctor -v
- pod install (in ios/ directory if CocoaPods is used)
- xcodebuild -workspace Runner.xcworkspace -scheme Runner -destination 'platform=iOS Simulator,name=iPhone 15'

Verification steps:
- Xcode builds and runs without plugin registration errors.
- flutter run succeeds from terminal.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Xcode as "Xcode"
participant Runner as "Runner.xcworkspace"
participant AppDel as "AppDelegate.swift"
Dev->>Runner : Open workspace
Runner-->>Dev : Project loaded
Dev->>AppDel : Ensure plugin registration
AppDel-->>Dev : Registered
Dev->>Xcode : Build and run
Xcode-->>Dev : Success
```

**Diagram sources**
- [ios/Runner.xcworkspace/contents.xcworkspacedata:1-8](file://ios/Runner.xcworkspace/contents.xcworkspacedata#L1-L8)
- [ios/Runner/AppDelegate.swift:13-15](file://ios/Runner/AppDelegate.swift#L13-L15)

**Section sources**
- [ios/Runner.xcworkspace/contents.xcworkspacedata:1-8](file://ios/Runner.xcworkspace/contents.xcworkspacedata#L1-L8)
- [ios/Runner/AppDelegate.swift:13-15](file://ios/Runner/AppDelegate.swift#L13-L15)

### Windows Installation Troubleshooting
Common issues:
- Missing Windows SDK or toolchain.
- CMake generator or version mismatch.
- Flutter tool backend invocation failures.
- Permission issues writing to build/install directories.

Step-by-step fixes:
1. Install Visual Studio with Desktop development with C++ workload.
2. Ensure CMake 3.14+ is installed and on PATH.
3. Verify FLUTTER_ROOT and environment variables are set.
4. Run CMake configure with proper generator (Visual Studio 16 2019 or newer).
5. Grant write permissions to build and install directories.

Diagnostic commands:
- cmake --version
- flutter doctor -v
- cmake --preset default (if preset exists)
- Build: cmake --build build --config Release

Verification steps:
- CMake generates solution files.
- Visual Studio opens and builds successfully.
- flutter run --release executes without errors.

```mermaid
flowchart TD
Start(["Windows Install"]) --> VS["Install Visual Studio + C++"]
VS --> CMake["Install CMake 3.14+"]
CMake --> Env["Set FLUTTER_ROOT and PATH"]
Env --> Gen["Select CMake Generator"]
Gen --> Backend["Flutter Tool Backend Invocation"]
Backend --> Perm["Fix Permissions if needed"]
Perm --> Build["cmake --build build --config Release"]
Build --> Done(["Success"])
```

**Diagram sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:92-101](file://windows/flutter/CMakeLists.txt#L92-L101)

**Section sources**
- [windows/CMakeLists.txt:1-109](file://windows/CMakeLists.txt#L1-L109)
- [windows/flutter/CMakeLists.txt:92-101](file://windows/flutter/CMakeLists.txt#L92-L101)

### Linux Installation Troubleshooting
Common issues:
- Missing GTK/GLib/GIO development packages.
- pkg-config not installed or not on PATH.
- Incorrect CMake minimum version.
- Flutter tool ephemeral artifacts not generated.

Step-by-step fixes:
1. Install GTK 3, GLib, GIO development packages (e.g., libgtk-3-dev, libglib2.0-dev, libgio2.0-dev).
2. Ensure pkg-config is installed and on PATH.
3. Upgrade CMake to meet minimum required version.
4. Run flutter pub get and flutter pub run build_runner if code generation is required.

Diagnostic commands:
- pkg-config --modversion gtk+-3.0
- flutter doctor -v
- cmake --version
- sudo apt install libgtk-3-dev libglib2.0-dev libgio2.0-dev pkg-config

Verification steps:
- CMake finds GTK/GLib/GIO via pkg-config.
- flutter run executes without pkg-config errors.

```mermaid
flowchart TD
Start(["Linux Install"]) --> Pkg["Install GTK/GLib/GIO dev packages"]
Pkg --> PCfg["Ensure pkg-config installed"]
PCfg --> CMin["Upgrade CMake to minimum version"]
CMin --> FlutterGet["flutter pub get"]
FlutterGet --> Build["flutter run"]
Build --> Done(["Success"])
```

**Diagram sources**
- [linux/CMakeLists.txt:29-47](file://linux/CMakeLists.txt#L29-L47)
- [linux/flutter/CMakeLists.txt:23-28](file://linux/flutter/CMakeLists.txt#L23-L28)

**Section sources**
- [linux/CMakeLists.txt:29-47](file://linux/CMakeLists.txt#L29-L47)
- [linux/flutter/CMakeLists.txt:23-28](file://linux/flutter/CMakeLists.txt#L23-L28)

### macOS Installation Troubleshooting
Common issues:
- Xcode workspace not recognized.
- Swift compiler or toolchain issues.
- Missing plugin registration similar to iOS.

Step-by-step fixes:
1. Open macos/Runner.xcworkspace in Xcode.
2. Ensure GeneratedPluginRegistrant is registered in AppDelegate.
3. Validate Xcode command-line tools and selected simulator/device.

Diagnostic commands:
- flutter doctor -v
- xcodebuild -workspace Runner.xcworkspace -scheme Runner -destination 'platform=macOS,name=MyMac'

Verification steps:
- Xcode builds and runs without plugin registration errors.
- flutter run succeeds from terminal.

```mermaid
sequenceDiagram
participant Dev as "Developer"
participant Xcode as "Xcode"
participant Runner as "Runner.xcworkspace"
participant AppDel as "AppDelegate.swift"
Dev->>Runner : Open workspace
Runner-->>Dev : Project loaded
Dev->>AppDel : Ensure plugin registration
AppDel-->>Dev : Registered
Dev->>Xcode : Build and run
Xcode-->>Dev : Success
```

**Diagram sources**
- [macos/Runner.xcworkspace/contents.xcworkspacedata](file://macos/Runner.xcworkspace/contents.xcworkspacedata)
- [ios/Runner/AppDelegate.swift:13-15](file://ios/Runner/AppDelegate.swift#L13-L15)

**Section sources**
- [macos/Runner.xcworkspace/contents.xcworkspacedata](file://macos/Runner.xcworkspace/contents.xcworkspacedata)
- [ios/Runner/AppDelegate.swift:13-15](file://ios/Runner/AppDelegate.swift#L13-L15)

## Dependency Analysis
Key dependencies and their roles:
- Flutter SDK version pins the toolchain and runtime.
- Android Gradle Plugin depends on Java 17 and compile/target SDK versions.
- Linux build depends on GTK/GLib/GIO via pkg-config.
- Windows build depends on Flutter tool backend and Visual Studio generator.

```mermaid
graph LR
PS["pubspec.yaml<br/>SDK & deps"] --> AND["Android Gradle"]
PS --> IOS["iOS Xcode"]
PS --> LIN["Linux CMake"]
PS --> WIN["Windows CMake"]
PS --> MAC["macOS Xcode"]
AND --> AND_SDK["compileSdk/targetSdk/minSdk via Flutter"]
LIN --> GTK["GTK/GLib/GIO via pkg-config"]
WIN --> VS["Visual Studio + CMake"]
```

**Diagram sources**
- [pubspec.yaml:6-39](file://pubspec.yaml#L6-L39)
- [android/app/build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)
- [linux/flutter/CMakeLists.txt:23-28](file://linux/flutter/CMakeLists.txt#L23-L28)
- [windows/flutter/CMakeLists.txt:92-101](file://windows/flutter/CMakeLists.txt#L92-L101)

**Section sources**
- [pubspec.yaml:6-39](file://pubspec.yaml#L6-L39)
- [android/app/build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)
- [linux/flutter/CMakeLists.txt:23-28](file://linux/flutter/CMakeLists.txt#L23-L28)
- [windows/flutter/CMakeLists.txt:92-101](file://windows/flutter/CMakeLists.txt#L92-L101)

## Performance Considerations
- Increase Gradle memory allocation to reduce OOM during large builds.
- Use incremental builds and clean builds judiciously.
- Ensure sufficient disk space for Flutter ephemeral artifacts and generated plugins.
- Keep Flutter SDK, Android Studio/Xcode, and CMake updated to minimize rework.

## Troubleshooting Guide

### Flutter SDK Compatibility Problems
Symptoms:
- flutter doctor reports incompatible Dart/Flutter versions.
- Build fails due to SDK constraints.

Remediation:
- Align Flutter SDK to the version required by pubspec.yaml.
- Run flutter upgrade and flutter pub get to reconcile dependencies.

Verification:
- flutter doctor -v shows no SDK mismatches.

**Section sources**
- [pubspec.yaml:6-7](file://pubspec.yaml#L6-L7)

### Missing Native Dependencies
Symptoms:
- Linux: pkg-config cannot find GTK/GLib/GIO.
- Windows: Flutter tool backend fails to generate artifacts.

Remediation:
- Install GTK/GLib/GIO development packages on Linux.
- Install Visual Studio with C++ desktop development on Windows.
- Ensure CMake and Visual Studio generators are available.

Verification:
- pkg-config --modversion gtk+-3.0 succeeds on Linux.
- CMake generates solution files on Windows.

**Section sources**
- [linux/flutter/CMakeLists.txt:23-28](file://linux/flutter/CMakeLists.txt#L23-L28)
- [windows/flutter/CMakeLists.txt:92-101](file://windows/flutter/CMakeLists.txt#L92-L101)

### Environment Configuration Errors
Symptoms:
- JAVA_HOME not set or invalid.
- Android SDK path incorrect.
- Flutter not on PATH.

Remediation:
- Set JAVA_HOME to a JDK 17 installation.
- Update android/local.properties to point to the correct SDK path.
- Add Flutter and Dart to PATH.

Verification:
- java -version and flutter doctor -v succeed.

**Section sources**
- [android/gradlew.bat:19-46](file://android/gradlew.bat#L19-L46)
- [android/local.properties:1-2](file://android/local.properties#L1-L2)

### Permission Issues
Symptoms:
- CMake install or build directory write failures.
- Gradle wrapper download failures behind corporate firewalls.

Remediation:
- Grant write permissions to build and install directories.
- Configure proxy for Gradle wrapper downloads.

Verification:
- Write to build directory succeeds.
- ./gradlew build completes without permission errors.

**Section sources**
- [windows/CMakeLists.txt:65-70](file://windows/CMakeLists.txt#L65-L70)
- [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)

### Antivirus Interference
Symptoms:
- Build artifacts deleted mid-build.
- Gradle wrapper download blocked.

Remediation:
- Add project directories to antivirus exclusions.
- Allow flutter and gradle executables through antivirus.

Verification:
- Build completes without mid-process deletions.

**Section sources**
- [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)

### Network Connectivity Problems
Symptoms:
- Gradle wrapper download timeouts.
- Flutter tool unable to fetch dependencies.

Remediation:
- Configure system proxy or use a VPN.
- Retry after ensuring network stability.

Verification:
- ./gradlew build succeeds after connectivity restored.

**Section sources**
- [android/gradle/wrapper/gradle-wrapper.properties:5-5](file://android/gradle/wrapper/gradle-wrapper.properties#L5-L5)

### Verification Steps Across Platforms
- Android: flutter run from terminal; verify device/simulator connected.
- iOS: flutter run; open ios/Runner.xcworkspace in Xcode.
- Windows: flutter run --release; verify Visual Studio solution builds.
- Linux: flutter run; verify GTK/GLib/GIO availability.
- macOS: flutter run; open macos/Runner.xcworkspace in Xcode.

**Section sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)

## Conclusion
Installation issues typically stem from environment configuration, dependency resolution, and platform toolchain mismatches. By aligning Flutter SDK versions, ensuring native dependencies are present, configuring environment variables correctly, and addressing network and permission concerns, most installation failures can be resolved systematically. Use the platform-specific diagnostics and verification steps outlined above to confirm a successful setup.