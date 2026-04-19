# Getting Started

<cite>
**Referenced Files in This Document**
- [README.md](file://README.md)
- [pubspec.yaml](file://pubspec.yaml)
- [lib/main.dart](file://lib/main.dart)
- [android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt](file://android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt)
- [android/app/build.gradle.kts](file://android/app/build.gradle.kts)
- [ios/Runner/AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [linux/runner/my_application.cc](file://linux/runner/my_application.cc)
- [macos/Runner/AppDelegate.swift](file://macos/Runner/AppDelegate.swift)
- [windows/runner/main.cpp](file://windows/runner/main.cpp)
</cite>

## Table of Contents
1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [System Requirements](#system-requirements)
4. [Install Flutter SDK](#install-flutter-sdk)
5. [Environment Setup](#environment-setup)
6. [Install Dependencies](#install-dependencies)
7. [Build From Source](#build-from-source)
8. [Quick Start Tutorial](#quick-start-tutorial)
9. [Architecture Overview](#architecture-overview)
10. [Detailed Component Analysis](#detailed-component-analysis)
11. [Dependency Analysis](#dependency-analysis)
12. [Performance Considerations](#performance-considerations)
13. [Troubleshooting Guide](#troubleshooting-guide)
14. [Conclusion](#conclusion)

## Introduction
This guide helps you install, build, and use the Ultradian Timer application across supported platforms. It covers system requirements, Flutter SDK prerequisites, environment setup, building from source, and a quick start tutorial to configure timer durations, start your first session, and use basic features. It also includes troubleshooting tips and guidance for first-time users on the ultradian rhythm methodology.

## Project Structure
The application is a Flutter project with platform-specific runners for Android, iOS, Linux, macOS, and Windows. The Dart entrypoint initializes platform services and starts the app router with a dark theme.

```mermaid
graph TB
subgraph "Dart App"
MAIN["lib/main.dart"]
end
subgraph "Android"
AND_MAIN["android/app/src/main/kotlin/.../MainActivity.kt"]
end
subgraph "iOS"
IOS_APP["ios/Runner/AppDelegate.swift"]
end
subgraph "Linux"
LNX_APP["linux/runner/my_application.cc"]
end
subgraph "macOS"
MAC_APP["macos/Runner/AppDelegate.swift"]
end
subgraph "Windows"
WIN_MAIN["windows/runner/main.cpp"]
end
MAIN --> AND_MAIN
MAIN --> IOS_APP
MAIN --> LNX_APP
MAIN --> MAC_APP
MAIN --> WIN_MAIN
```

**Diagram sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)
- [android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt#L1-L6)
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [linux/runner/my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)
- [macos/Runner/AppDelegate.swift:1-14](file://macos/Runner/AppDelegate.swift#L1-L14)
- [windows/runner/main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)

**Section sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)

## System Requirements
- Operating systems:
  - Windows
  - macOS
  - Linux
  - Android
  - iOS
- Flutter SDK: See the Flutter SDK constraint in the project configuration.
- Additional platform toolchains:
  - Android: Android Studio and Android SDK/NDK (as configured by Flutter).
  - iOS: Xcode and CocoaPods (as configured by Flutter).
  - Linux: GTK and related libraries (as initialized by the Linux runner).
  - macOS: Xcode and CocoaPods (as configured by Flutter).
  - Windows: Visual Studio Build Tools or equivalent (as configured by Flutter).

**Section sources**
- [pubspec.yaml:6-8](file://pubspec.yaml#L6-L8)

## Install Flutter SDK
- Download and install the Flutter SDK matching the project’s SDK constraint.
- Enable the Flutter device/emulator targets you intend to use (Android emulator, iOS simulator, physical devices, or desktop targets).
- Verify installation with the Flutter doctor command.

[No sources needed since this section provides general guidance]

## Environment Setup
- Configure your IDE/editor for Flutter development.
- Ensure platform toolchains are installed and recognized by Flutter:
  - Android: Android Studio with SDK/NDK.
  - iOS: Xcode with command-line tools.
  - Linux: GTK development libraries.
  - macOS: Xcode with command-line tools.
  - Windows: Visual Studio Build Tools or equivalent.
- Accept licenses and set up developer certificates where required.

[No sources needed since this section provides general guidance]

## Install Dependencies
- Install project dependencies using the package manager configured by Flutter.
- Run the dependency installation command from the project root.

**Section sources**
- [pubspec.yaml:9-33](file://pubspec.yaml#L9-L33)

## Build From Source
- Build the application for a specific platform using Flutter commands.
- Desktop builds require enabling desktop support and running the appropriate Flutter build command.
- Android and iOS builds use platform-specific toolchains and may require signing configurations.

```mermaid
flowchart TD
Start(["Start"]) --> CheckSDK["Verify Flutter SDK and platform toolchains"]
CheckSDK --> InstallDeps["Install dependencies"]
InstallDeps --> SelectTarget["Select target platform"]
SelectTarget --> Build["Run platform build command"]
Build --> Artifacts["Generate artifacts"]
Artifacts --> End(["Done"])
```

[No sources needed since this diagram shows conceptual workflow, not actual code structure]

**Section sources**
- [pubspec.yaml:9-33](file://pubspec.yaml#L9-L33)

## Quick Start Tutorial
Follow these steps to configure timer durations, start your first session, and use basic features:

- Open the application on your platform.
- Navigate to the timer configuration screen.
- Set your desired focus duration and break duration.
- Optionally configure advanced settings such as sessions per ultradian cycle and sound preferences.
- Start the timer and begin your first session.
- Use the controls to pause, resume, and reset the timer as needed.
- After completing a session, review your progress and adjust durations for subsequent sessions.

[No sources needed since this section provides general guidance]

## Architecture Overview
The application initializes platform services depending on the operating system, sets up the window manager on Windows, and runs the main app with a router and theme.

```mermaid
sequenceDiagram
participant OS as "Operating System"
participant Main as "lib/main.dart"
participant WM as "window_manager"
participant App as "PulseApp"
OS->>Main : "Process start"
Main->>Main : "Ensure initialized"
Main->>Main : "Select platform service"
alt "Windows"
Main->>WM : "ensureInitialized()"
end
Main->>Main : "service.initialize()"
Main->>App : "runApp(PulseApp)"
App->>App : "MaterialApp.router with theme"
```

**Diagram sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)

**Section sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)

## Detailed Component Analysis

### Dart Entry Point
- Initializes Flutter binding.
- Chooses a platform service based on the OS.
- Ensures the window manager on Windows.
- Runs the app with Riverpod provider scope and a platform initializer wrapper.

```mermaid
flowchart TD
A["main()"] --> B["Ensure initialized"]
B --> C{"Platform is Windows?"}
C --> |Yes| D["window_manager.ensureInitialized()"]
C --> |No| E["Skip window manager"]
D --> F["Initialize platform service"]
E --> F
F --> G["runApp(PulseApp)"]
```

**Diagram sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)

**Section sources**
- [lib/main.dart:14-32](file://lib/main.dart#L14-L32)

### Android Runner
- The Android activity extends the Flutter activity and hosts the Flutter engine.

**Section sources**
- [android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt:1-6](file://android/app/src/main/kotlin/com/pulse/pulse/MainActivity.kt#L1-L6)

### iOS Runner
- The iOS application delegate integrates the Flutter engine lifecycle.

**Section sources**
- [ios/Runner/AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)

### Linux Runner
- The Linux application creates a GTK window, sets up the Flutter view, and registers plugins.

**Section sources**
- [linux/runner/my_application.cc:23-79](file://linux/runner/my_application.cc#L23-L79)

### macOS Runner
- The macOS application delegate manages the Flutter macOS lifecycle.

**Section sources**
- [macos/Runner/AppDelegate.swift:1-14](file://macos/Runner/AppDelegate.swift#L1-L14)

### Windows Runner
- The Windows entrypoint initializes COM, creates a Flutter window, and runs the message loop.

**Section sources**
- [windows/runner/main.cpp:8-43](file://windows/runner/main.cpp#L8-L43)

## Dependency Analysis
The project depends on Flutter and several Dart packages for routing, state management, persistence, theming, and platform integrations. Development dependencies include generators and linters.

```mermaid
graph LR
APP["pulse (app)"]
FLUTTER["flutter (sdk)"]
ROUTER["go_router"]
STATE["flutter_riverpod"]
ANNOT["riverpod_annotation"]
PREFS["shared_preferences"]
THEME["AppTheme (dark)"]
WM["window_manager"]
TRAY["tray_manager"]
ICON["windows_taskbar"]
APP --> FLUTTER
APP --> ROUTER
APP --> STATE
APP --> ANNOT
APP --> PREFS
APP --> WM
APP --> TRAY
APP --> ICON
```

**Diagram sources**
- [pubspec.yaml:9-33](file://pubspec.yaml#L9-L33)

**Section sources**
- [pubspec.yaml:9-33](file://pubspec.yaml#L9-L33)

## Performance Considerations
- Keep the Flutter SDK and platform toolchains updated to the versions supported by the project.
- Use release builds for performance testing on desktop and mobile.
- Minimize unnecessary rebuilds by avoiding frequent changes to platform-specific build files.
- On desktop, prefer headless or reduced UI during long sessions to conserve resources.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
- Flutter doctor shows missing platform toolchains:
  - Install Android Studio/Xcode as needed.
  - Accept licenses and set up developer certificates.
- Android build fails:
  - Ensure Java compatibility and NDK/SDK paths are configured.
  - Confirm the application ID and signing configuration in the Android build file.
- iOS build fails:
  - Ensure Xcode and CocoaPods are installed and up to date.
  - Run pod install in the iOS directory if required.
- Linux build fails:
  - Install GTK and related development libraries.
  - Ensure the Linux runner compiles with the expected libraries.
- macOS build fails:
  - Ensure Xcode and CocoaPods are installed and up to date.
  - Run pod install in the iOS directory if required.
- Windows build fails:
  - Ensure Visual Studio Build Tools are installed.
  - Verify COM initialization and window creation logic.
- Window manager issues on Windows:
  - Confirm window manager initialization is called only on Windows.
- Dependency resolution errors:
  - Clean and re-fetch dependencies using the Flutter package manager.

**Section sources**
- [android/app/build.gradle.kts:13-20](file://android/app/build.gradle.kts#L13-L20)
- [windows/runner/main.cpp:12-18](file://windows/runner/main.cpp#L12-L18)
- [lib/main.dart:21-23](file://lib/main.dart#L21-L23)

## Conclusion
You are now ready to install, build, and use the Ultradian Timer application across supported platforms. For best results, follow the environment setup and build instructions, then use the quick start tutorial to configure and run your first timer session. Refer to the troubleshooting guide for common issues and consult the platform-specific runners for deeper customization.