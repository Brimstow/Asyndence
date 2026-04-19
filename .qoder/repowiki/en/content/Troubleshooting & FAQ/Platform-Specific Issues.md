# Platform-Specific Issues

<cite>
**Referenced Files in This Document**
- [main.cpp](file://windows/runner/main.cpp)
- [utils.h](file://windows/runner/utils.h)
- [utils.cpp](file://windows/runner/utils.cpp)
- [AndroidManifest.xml](file://android/app/src/main/AndroidManifest.xml)
- [build.gradle.kts](file://android/app/build.gradle.kts)
- [Info.plist](file://ios/Runner/Info.plist)
- [AppDelegate.swift](file://ios/Runner/AppDelegate.swift)
- [Info.plist](file://macos/Runner/Info.plist)
- [my_application.cc](file://linux/runner/my_application.cc)
- [pubspec.yaml](file://pubspec.yaml)
- [dynamic_icon_renderer_test.dart](file://test/core/platform/dynamic_icon_renderer_test.dart)
- [windows_icon_ffi_test.dart](file://test/core/platform/windows_icon_ffi_test.dart)
- [tray_menu_builder_test.dart](file://test/core/platform/tray_menu_builder_test.dart)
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
This document provides platform-specific troubleshooting guidance for Windows, macOS, Linux, Android, and iOS. It focuses on observable integration points in the codebase and manifests, including taskbar integration, dynamic icon rendering, tray menu construction, sandbox and entitlements, desktop environment integration, package manager and SDK configuration, and platform-specific lifecycle behaviors. The goal is to help diagnose and resolve common issues users encounter when building, installing, or running the application on each platform.

## Project Structure
The repository follows a Flutter multi-platform layout with platform-specific runners and configuration files. Key areas relevant to platform troubleshooting include:
- Windows native runner and utilities
- Android manifest and Gradle configuration
- iOS and macOS Info.plist files
- Linux GTK application integration
- Shared Flutter dependencies and assets

```mermaid
graph TB
subgraph "Windows"
WMain["windows/runner/main.cpp"]
WUtilsH["windows/runner/utils.h"]
WUtilsCPP["windows/runner/utils.cpp"]
end
subgraph "Android"
AMF["android/app/src/main/AndroidManifest.xml"]
AGradle["android/app/build.gradle.kts"]
end
subgraph "iOS"
IOSInfo["ios/Runner/Info.plist"]
IOSApp["ios/Runner/AppDelegate.swift"]
end
subgraph "macOS"
MACInfo["macos/Runner/Info.plist"]
end
subgraph "Linux"
LApp["linux/runner/my_application.cc"]
end
subgraph "Shared"
Pubspec["pubspec.yaml"]
end
WMain --> Pubspec
WUtilsH --> WMain
WUtilsCPP --> WMain
AMF --> Pubspec
AGradle --> Pubspec
IOSInfo --> Pubspec
IOSApp --> Pubspec
MACInfo --> Pubspec
LApp --> Pubspec
```

**Diagram sources**
- [main.cpp:1-44](file://windows/runner/main.cpp#L1-L44)
- [utils.h:1-20](file://windows/runner/utils.h#L1-L20)
- [utils.cpp:1-66](file://windows/runner/utils.cpp#L1-L66)
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)

**Section sources**
- [pubspec.yaml:1-39](file://pubspec.yaml#L1-L39)

## Core Components
This section highlights platform-specific components and their roles in integration and diagnostics.

- Windows native runner and console attachment
  - The Windows entry point initializes COM, attaches or creates a console for logging, sets up a Flutter window, and runs the message loop.
  - Utilities handle UTF-16 to UTF-8 conversion and command-line argument extraction.

- Android manifest and Gradle configuration
  - Manifest defines the main activity, exported flag, hardware acceleration, and queries for text processing.
  - Gradle config specifies compile/target SDK, minSdk, and JVM compatibility.

- iOS and macOS Info.plist
  - iOS Info.plist defines scene configuration, supported orientations, and related metadata.
  - macOS Info.plist defines bundle metadata and main nib/class.

- Linux GTK application integration
  - The Linux application adapts UI header bar behavior based on the desktop environment and registers the Flutter view upon activation.

- Dynamic icon rendering and tray menu construction
  - Tests demonstrate dynamic PNG icon generation and Windows ICO wrapping behavior, plus tray menu item construction across timer statuses.

**Section sources**
- [main.cpp:8-42](file://windows/runner/main.cpp#L8-L42)
- [utils.h:7-17](file://windows/runner/utils.h#L7-L17)
- [utils.cpp:10-65](file://windows/runner/utils.cpp#L10-L65)
- [AndroidManifest.xml:6-27](file://android/app/src/main/AndroidManifest.xml#L6-L27)
- [build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)
- [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48)
- [Info.plist:5-31](file://macos/Runner/Info.plist#L5-L31)
- [my_application.cc:23-79](file://linux/runner/my_application.cc#L23-L79)
- [dynamic_icon_renderer_test.dart:42-100](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L100)
- [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64)
- [tray_menu_builder_test.dart:10-91](file://test/core/platform/tray_menu_builder_test.dart#L10-L91)

## Architecture Overview
The platform-specific architecture centers on each OS’s native entry point and configuration files, with shared Flutter dependencies and assets. The following diagram maps the primary integration points.

```mermaid
graph TB
subgraph "Windows"
WEntry["WinMain<br/>main.cpp"]
WUtils["Console & Args<br/>utils.cpp/.h"]
WTaskbar["Taskbar Integration<br/>windows_taskbar"]
WTray["Tray Manager<br/>tray_manager"]
end
subgraph "Android"
AMF["AndroidManifest.xml"]
AGradle["build.gradle.kts"]
AAssets["Assets<br/>pubspec.yaml"]
end
subgraph "iOS"
IOSInfo["Info.plist"]
IOSApp["AppDelegate.swift"]
end
subgraph "macOS"
MACInfo["Info.plist"]
end
subgraph "Linux"
LApp["my_application.cc"]
LGTK["GTK Integration"]
end
subgraph "Shared"
Pubspec["pubspec.yaml"]
end
WEntry --> WUtils
WEntry --> WTaskbar
WEntry --> WTray
AMF --> AGradle
AMF --> AAssets
IOSInfo --> IOSApp
LApp --> LGTK
Pubspec --> WTaskbar
Pubspec --> WTray
```

**Diagram sources**
- [main.cpp:8-42](file://windows/runner/main.cpp#L8-L42)
- [utils.h:7-17](file://windows/runner/utils.h#L7-L17)
- [utils.cpp:10-65](file://windows/runner/utils.cpp#L10-L65)
- [AndroidManifest.xml:1-46](file://android/app/src/main/AndroidManifest.xml#L1-L46)
- [build.gradle.kts:1-45](file://android/app/build.gradle.kts#L1-L45)
- [Info.plist:1-71](file://ios/Runner/Info.plist#L1-L71)
- [AppDelegate.swift:1-17](file://ios/Runner/AppDelegate.swift#L1-L17)
- [Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)
- [my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149)
- [pubspec.yaml:9-24](file://pubspec.yaml#L9-L24)

## Detailed Component Analysis

### Windows Troubleshooting
Windows-specific issues commonly involve console visibility, taskbar integration, dynamic icon rendering, tray menu behavior, and UAC-related permission conflicts. The following diagnostics and resolutions are derived from the native entry point and utilities.

- Console and logging visibility
  - The entry point attempts to attach to a parent console or create a new console when a debugger is present. If logs are missing, verify the console creation path and ensure the process is launched appropriately for debugging scenarios.
  - Related code paths: [main.cpp:12-14](file://windows/runner/main.cpp#L12-L14), [utils.cpp:10-22](file://windows/runner/utils.cpp#L10-L22).

- Taskbar integration
  - The application integrates with Windows taskbar and tray via dedicated packages. If taskbar badges or tray icons fail, confirm package initialization and platform channel wiring.
  - Package references: [pubspec.yaml:21-22](file://pubspec.yaml#L21-L22).

- Dynamic icon rendering and ICO wrapping
  - Dynamic icons are rendered as PNG and wrapped into ICO for Windows. If icons appear corrupted or incorrect sizes, validate the PNG-to-ICO conversion logic and ensure proper dimensions and bit depth.
  - Test coverage for PNG signature and dimensions: [dynamic_icon_renderer_test.dart:42-100](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L100).
  - Test coverage for ICO header fields and payload placement: [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64).

- Tray menu construction
  - The tray menu builder constructs context menus based on timer status. If menu items are missing or misordered, verify the builder logic and ensure platform actions are registered.
  - Test coverage for menu labels and separators: [tray_menu_builder_test.dart:10-91](file://test/core/platform/tray_menu_builder_test.dart#L10-L91).

- UAC permission conflicts
  - Elevated privileges can cause unexpected behavior with file system access, registry writes, or shell integration. Run the application with appropriate privileges and verify access to protected locations.

```mermaid
sequenceDiagram
participant OS as "Windows OS"
participant Runner as "WinMain<br/>main.cpp"
participant Utils as "Console & Args<br/>utils.cpp/.h"
participant Taskbar as "Taskbar Integration"
participant Tray as "Tray Manager"
OS->>Runner : "Process start"
Runner->>Utils : "Attach or create console"
Utils-->>Runner : "Console ready"
Runner->>Taskbar : "Initialize taskbar integration"
Runner->>Tray : "Initialize tray manager"
Runner-->>OS : "Message loop running"
```

**Diagram sources**
- [main.cpp:8-42](file://windows/runner/main.cpp#L8-L42)
- [utils.h:7-17](file://windows/runner/utils.h#L7-L17)
- [utils.cpp:10-22](file://windows/runner/utils.cpp#L10-L22)
- [pubspec.yaml:21-22](file://pubspec.yaml#L21-L22)

**Section sources**
- [main.cpp:8-42](file://windows/runner/main.cpp#L8-L42)
- [utils.h:7-17](file://windows/runner/utils.h#L7-L17)
- [utils.cpp:10-22](file://windows/runner/utils.cpp#L10-L22)
- [dynamic_icon_renderer_test.dart:42-100](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L100)
- [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64)
- [tray_menu_builder_test.dart:10-91](file://test/core/platform/tray_menu_builder_test.dart#L10-L91)
- [pubspec.yaml:21-22](file://pubspec.yaml#L21-L22)

### macOS Troubleshooting
macOS issues often center around sandbox restrictions, entitlements, and system integration. The Info.plist and entitlements files define runtime behavior and capabilities.

- Sandbox restrictions
  - If the app requires filesystem or network access, ensure sandboxing policies permit the necessary operations. Review entitlements and Info.plist keys controlling behavior.

- Entitlements problems
  - Verify that entitlements files (e.g., debug and release) are included and correctly configured for the target build. Missing entitlements can prevent notifications, background modes, or secure storage access.

- System integration challenges
  - Confirm Info.plist keys for scene configuration, supported orientations, and main storyboard/nib are set correctly. Incorrect keys can lead to launch failures or UI anomalies.

```mermaid
flowchart TD
Start(["macOS Launch"]) --> LoadInfo["Load Info.plist"]
LoadInfo --> CheckEntitlements["Verify Entitlements"]
CheckEntitlements --> SandboxCheck{"Sandbox Enabled?"}
SandboxCheck --> |Yes| RestrictOps["Restrict Operations"]
SandboxCheck --> |No| FullAccess["Full Access Allowed"]
RestrictOps --> SystemInt["System Integration"]
FullAccess --> SystemInt
SystemInt --> End(["App Running"])
```

**Diagram sources**
- [Info.plist:1-33](file://macos/Runner/Info.plist#L1-L33)

**Section sources**
- [Info.plist:5-31](file://macos/Runner/Info.plist#L5-L31)

### Linux Troubleshooting
Linux integration relies on GTK and desktop environment detection. Issues often arise from desktop environment differences, window manager behavior, and plugin registration.

- Desktop environment integration
  - The application detects GNOME Shell and adjusts UI accordingly. On non-GNOME X11 environments, it falls back to a traditional title bar. If UI appears incorrect, verify environment detection and window manager name.

- Plugin registration and activation
  - Ensure Flutter plugins are registered during application activation and that the view is realized before rendering. Confirm signal handlers for first-frame events are connected.

- Distribution compatibility
  - Verify GTK and platform plugin availability across distributions. Some environments may require additional packages for audio, graphics, or input support.

```mermaid
flowchart TD
Start(["Linux Startup"]) --> DetectEnv["Detect Desktop Environment"]
DetectEnv --> IsGNOME{"GNOME Shell?"}
IsGNOME --> |Yes| HeaderBar["Use Header Bar"]
IsGNOME --> |No| TitleBar["Use Title Bar"]
HeaderBar --> RegisterPlugins["Register Plugins"]
TitleBar --> RegisterPlugins
RegisterPlugins --> RealizeView["Realize Flutter View"]
RealizeView --> FirstFrame["Connect First Frame Signal"]
FirstFrame --> End(["App Ready"])
```

**Diagram sources**
- [my_application.cc:23-79](file://linux/runner/my_application.cc#L23-L79)

**Section sources**
- [my_application.cc:23-79](file://linux/runner/my_application.cc#L23-L79)

### Android Troubleshooting
Android issues frequently relate to manifest permissions, service lifecycle, hardware acceleration, and SDK configuration. The manifest and Gradle files define these behaviors.

- Manifest permissions and queries
  - Ensure the main activity is exported and properly configured. The manifest includes queries for text processing. If text selection or related features fail, verify intent filters and queries.

- Hardware acceleration
  - Hardware acceleration is enabled for the activity. If rendering artifacts occur, check GPU drivers and enable software rendering as a diagnostic step.

- SDK and build configuration
  - The Gradle file sets compile/target SDK and minSdk. Mismatched SDK levels can cause build or runtime errors. Verify versions align with the development environment and device capabilities.

```mermaid
sequenceDiagram
participant AAPT as "Android Build Tools"
participant Gradle as "build.gradle.kts"
participant Manifest as "AndroidManifest.xml"
participant Device as "Device Runtime"
AAPT->>Gradle : "Resolve SDK versions"
Gradle-->>AAPT : "Resolved compile/target/minSdk"
AAPT->>Manifest : "Validate activity and queries"
Manifest-->>AAPT : "Manifest OK"
AAPT-->>Device : "APK with hardware acceleration"
```

**Diagram sources**
- [build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)
- [AndroidManifest.xml:6-27](file://android/app/src/main/AndroidManifest.xml#L6-L27)

**Section sources**
- [AndroidManifest.xml:6-27](file://android/app/src/main/AndroidManifest.xml#L6-L27)
- [build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)

### iOS Troubleshooting
iOS issues often revolve around Info.plist configuration, scene delegates, and App Store review compliance. The Info.plist and AppDelegate define lifecycle and capabilities.

- Scene configuration and delegate
  - The Info.plist defines scene configuration and supported orientations. If the app fails to launch or rotates incorrectly, verify scene keys and orientation arrays.

- App lifecycle and plugin registration
  - The AppDelegate participates in Flutter engine initialization. Ensure plugin registration occurs during engine setup to avoid missing platform channels.

- App Store review considerations
  - Confirm that Info.plist keys and capabilities align with App Store guidelines. Avoid requesting unnecessary permissions or capabilities that could trigger rejection.

```mermaid
sequenceDiagram
participant iOS as "iOS System"
participant Info as "Info.plist"
participant AppDel as "AppDelegate.swift"
participant Flutter as "Flutter Engine"
iOS->>Info : "Read scene configuration"
Info-->>iOS : "Scene config OK"
iOS->>AppDel : "Launch with options"
AppDel->>Flutter : "Initialize implicit engine"
Flutter-->>AppDel : "Plugins registered"
AppDel-->>iOS : "Ready"
```

**Diagram sources**
- [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48)
- [AppDelegate.swift:5-15](file://ios/Runner/AppDelegate.swift#L5-L15)

**Section sources**
- [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48)
- [AppDelegate.swift:5-15](file://ios/Runner/AppDelegate.swift#L5-L15)

## Dependency Analysis
Shared dependencies influence platform integration. The following diagram shows key platform-related dependencies and their roles.

```mermaid
graph LR
Pubspec["pubspec.yaml"]
WindowsTaskbar["windows_taskbar"]
TrayManager["tray_manager"]
WindowManager["window_manager"]
Pubspec --> WindowsTaskbar
Pubspec --> TrayManager
Pubspec --> WindowManager
```

**Diagram sources**
- [pubspec.yaml:21-22](file://pubspec.yaml#L21-L22)

**Section sources**
- [pubspec.yaml:21-22](file://pubspec.yaml#L21-L22)

## Performance Considerations
- Windows
  - Prefer efficient icon rendering and minimize heavy operations on the UI thread. Ensure tray updates are batched to reduce overhead.
- macOS/Linux
  - Respect environment-provided UI patterns to avoid extra redraws. Use platform-native widgets where available.
- Android/iOS
  - Keep hardware acceleration enabled and monitor GPU usage. Disable only for diagnostics.

## Troubleshooting Guide

### Windows
- Taskbar integration failures
  - Verify taskbar package initialization and ensure the process has necessary privileges for shell integration.
  - References: [pubspec.yaml:21-22](file://pubspec.yaml#L21-L22), [main.cpp:27-33](file://windows/runner/main.cpp#L27-L33).

- Dynamic icon rendering issues
  - Confirm PNG signature and dimensions match expectations; validate ICO wrapping logic for correct header fields and payload offsets.
  - References: [dynamic_icon_renderer_test.dart:42-100](file://test/core/platform/dynamic_icon_renderer_test.dart#L42-L100), [windows_icon_ffi_test.dart:15-64](file://test/core/platform/windows_icon_ffi_test.dart#L15-L64).

- Tray menu problems
  - Ensure menu builder produces the correct labels and separators for each timer status and that platform actions are registered.
  - References: [tray_menu_builder_test.dart:10-91](file://test/core/platform/tray_menu_builder_test.dart#L10-L91).

- UAC permission conflicts
  - Run with appropriate privileges and verify access to protected locations. Reinstall or repair permissions if necessary.
  - References: [main.cpp:12-14](file://windows/runner/main.cpp#L12-L14), [utils.cpp:10-22](file://windows/runner/utils.cpp#L10-L22).

### macOS
- Sandbox restrictions
  - Adjust entitlements and Info.plist keys to permit required operations. Test with reduced sandbox to isolate issues.
  - References: [Info.plist:5-31](file://macos/Runner/Info.plist#L5-L31).

- Entitlements problems
  - Validate debug and release entitlements files and ensure they are included in the build.
  - References: [Info.plist:5-31](file://macos/Runner/Info.plist#L5-L31).

- System integration challenges
  - Confirm scene configuration and supported orientations in Info.plist.
  - References: [Info.plist:5-31](file://macos/Runner/Info.plist#L5-L31).

### Linux
- Desktop environment integration issues
  - Verify GNOME detection logic and fallback behavior for non-GNOME environments.
  - References: [my_application.cc:23-79](file://linux/runner/my_application.cc#L23-L79).

- Distribution compatibility
  - Ensure GTK and platform plugin packages are installed. Test on multiple distributions to confirm compatibility.
  - References: [my_application.cc:1-149](file://linux/runner/my_application.cc#L1-L149).

### Android
- Manifest permissions
  - Confirm activity export status and queries for text processing. Remove or adjust unnecessary permissions.
  - References: [AndroidManifest.xml:6-27](file://android/app/src/main/AndroidManifest.xml#L6-L27).

- Service lifecycle issues
  - Ensure services are declared and started according to Android lifecycle requirements. Use foreground services where necessary.
  - References: [AndroidManifest.xml:6-27](file://android/app/src/main/AndroidManifest.xml#L6-L27).

- Hardware acceleration problems
  - Enable hardware acceleration and verify GPU drivers. Temporarily disable for diagnostics.
  - References: [AndroidManifest.xml:13-13](file://android/app/src/main/AndroidManifest.xml#L13-L13).

### iOS
- App Store review issues
  - Align Info.plist keys and capabilities with App Store guidelines. Avoid requesting unnecessary permissions.
  - References: [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48).

- Device-specific compatibility
  - Verify supported orientations and scene configuration for target devices.
  - References: [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48).

### Diagnostic Tools and Strategies
- Windows
  - Use console attachment for logs and verify command-line argument handling.
  - References: [utils.cpp:24-42](file://windows/runner/utils.cpp#L24-L42).

- macOS/Linux
  - Inspect environment variables and desktop session details to confirm UI adaptation.
  - References: [my_application.cc:36-44](file://linux/runner/my_application.cc#L36-L44).

- Android/iOS
  - Validate build configuration and manifest entries against device capabilities.
  - References: [build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31), [AndroidManifest.xml:6-27](file://android/app/src/main/AndroidManifest.xml#L6-L27), [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48).

**Section sources**
- [main.cpp:12-14](file://windows/runner/main.cpp#L12-L14)
- [utils.cpp:24-42](file://windows/runner/utils.cpp#L24-L42)
- [my_application.cc:36-44](file://linux/runner/my_application.cc#L36-L44)
- [build.gradle.kts:8-31](file://android/app/build.gradle.kts#L8-L31)
- [AndroidManifest.xml:6-27](file://android/app/src/main/AndroidManifest.xml#L6-L27)
- [Info.plist:29-48](file://ios/Runner/Info.plist#L29-L48)

## Conclusion
Platform-specific issues are often rooted in native entry points, configuration files, and shared dependencies. By validating console and argument handling on Windows, manifest and SDK settings on Android, Info.plist and entitlements on macOS/iOS, and GTK integration on Linux, teams can systematically diagnose and resolve most integration problems. Use the referenced tests and configuration files as checkpoints for expected behavior and ensure packages like windows_taskbar and tray_manager are properly initialized.