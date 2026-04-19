# State Management

<cite>
**Referenced Files in This Document**
- [main.dart](file://lib/main.dart)
- [settings_notifier.dart](file://lib/features/settings/application/settings_notifier.dart)
- [settings_notifier.g.dart](file://lib/features/settings/application/settings_notifier.g.dart)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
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
This document explains the settings state management implementation built with Riverpod. It focuses on the SettingsNotifier class, the async notifier pattern, provider hierarchy, state lifecycle, and practical usage patterns. It also covers asynchronous loading, error handling via the Either type, state transitions, immutable updates using copyWith, and the internal persistence mechanism.

## Project Structure
The settings state management spans three layers:
- Application layer: Riverpod providers and the SettingsNotifier class
- Domain layer: Repository contract defining load/save operations
- Data layer: SharedPreferences-backed repository (referenced but not shown here)

The application bootstraps Riverpod providers and integrates platform-specific services.

```mermaid
graph TB
subgraph "Application Layer"
SP["sharedPreferencesProvider<br/>FutureProvider<SharedPreferences>"]
SR["settingsRepositoryProvider<br/>Provider<SettingsRepository>"]
SN["settingsNotifierProvider<br/>AsyncNotifierProvider<SettingsNotifier, UserSettings>"]
end
subgraph "Domain Layer"
REPO["SettingsRepository<br/>load(), save()"]
end
subgraph "Data Layer"
PREFS["SharedPreferences"]
end
SP --> SR
SR --> REPO
SN --> SP
SN --> SR
REPO --> PREFS
```

**Diagram sources**
- [settings_notifier.g.dart:15-23](file://lib/features/settings/application/settings_notifier.g.dart#L15-L23)
- [settings_notifier.g.dart:35-43](file://lib/features/settings/application/settings_notifier.g.dart#L35-L43)
- [settings_notifier.g.dart:56-65](file://lib/features/settings/application/settings_notifier.g.dart#L56-L65)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

**Section sources**
- [main.dart:26-31](file://lib/main.dart#L26-L31)
- [settings_notifier.g.dart:15-65](file://lib/features/settings/application/settings_notifier.g.dart#L15-L65)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

## Core Components
- sharedPreferencesProvider: A FutureProvider that initializes SharedPreferences asynchronously.
- settingsRepositoryProvider: A Provider that constructs a SettingsRepository backed by SharedPreferences.
- SettingsNotifier: An AsyncNotifier managing UserSettings state with async build, update methods, and internal persistence.

Key responsibilities:
- Async initialization of settings via SharedPreferences
- Loading settings with error recovery using Either
- Immutable updates via copyWith
- Persisting changes through the repository

**Section sources**
- [settings_notifier.dart:10-20](file://lib/features/settings/application/settings_notifier.dart#L10-L20)
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)
- [settings_notifier.g.dart:15-65](file://lib/features/settings/application/settings_notifier.g.dart#L15-L65)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

## Architecture Overview
The provider hierarchy composes three layers:
- FutureProvider for SharedPreferences
- Provider for SettingsRepository
- AsyncNotifierProvider for SettingsNotifier

```mermaid
sequenceDiagram
participant UI as "Widget"
participant SN as "SettingsNotifier"
participant SR as "SettingsRepository"
participant SP as "SharedPreferences"
UI->>SN : Watch settingsNotifierProvider
SN->>SR : Load settings
SR->>SP : Read persisted values
SP-->>SR : Values
SR-->>SN : Either<Failure, UserSettings>
SN->>SN : Fold Either to UserSettings or default
SN-->>UI : AsyncLoading -> AsyncData<UserSettings>
```

**Diagram sources**
- [settings_notifier.dart:27-35](file://lib/features/settings/application/settings_notifier.dart#L27-L35)
- [settings_notifier.g.dart:15-23](file://lib/features/settings/application/settings_notifier.g.dart#L15-L23)
- [settings_notifier.g.dart:35-43](file://lib/features/settings/application/settings_notifier.g.dart#L35-L43)
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart#L7)

## Detailed Component Analysis

### SettingsNotifier class
The SettingsNotifier extends the generated AsyncNotifier base class and manages UserSettings state. It defines:
- build(): Asynchronously loads settings and recovers from failures by returning a default UserSettings instance.
- updateFocusMinutes(minutes): Creates an updated UserSettings using copyWith and persists it.
- updateBreakMinutes(minutes): Same as above for break minutes.
- _persist(settings): Updates the notifier state to AsyncData and saves via the repository.

State lifecycle:
- Initial: AsyncLoading until build completes
- Loaded: AsyncData<UserSettings>
- Error: AsyncError (handled by build fold to default)

Immutable updates:
- Uses copyWith on UserSettings to produce new instances without mutating existing state.

Persistence:
- After computing a new state, sets state = AsyncData(settings)
- Reads the repository from the provider and invokes save(settings)

```mermaid
classDiagram
class SettingsNotifier {
+build() Future<UserSettings>
+updateFocusMinutes(minutes) Future<void>
+updateBreakMinutes(minutes) Future<void>
-_persist(settings) Future<void>
}
class SettingsRepository {
<<interface>>
+load() Future<Either<Failure, UserSettings>>
+save(settings) Future<Either<Failure, void>>
}
SettingsNotifier --> SettingsRepository : "uses via provider"
```

**Diagram sources**
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

**Section sources**
- [settings_notifier.dart:25-55](file://lib/features/settings/application/settings_notifier.dart#L25-L55)

### Provider hierarchy
- sharedPreferencesProvider: Initializes SharedPreferences and exposes it as a FutureProvider.
- settingsRepositoryProvider: Watches sharedPreferencesProvider and constructs a repository implementation.
- settingsNotifierProvider: Watches settingsRepositoryProvider, loads settings in build, and exposes AsyncNotifier state.

```mermaid
graph LR
SP["sharedPreferencesProvider"] --> SR["settingsRepositoryProvider"]
SR --> SN["settingsNotifierProvider"]
SN --> STATE["AsyncData<UserSettings>"]
```

**Diagram sources**
- [settings_notifier.g.dart:15-23](file://lib/features/settings/application/settings_notifier.g.dart#L15-L23)
- [settings_notifier.g.dart:35-43](file://lib/features/settings/application/settings_notifier.g.dart#L35-L43)
- [settings_notifier.g.dart:56-65](file://lib/features/settings/application/settings_notifier.g.dart#L56-L65)

**Section sources**
- [settings_notifier.g.dart:15-65](file://lib/features/settings/application/settings_notifier.g.dart#L15-L65)

### Build method and error handling
- build() watches settingsRepositoryProvider, awaits load(), and folds the Either result:
  - On failure: returns a default UserSettings instance
  - On success: returns the loaded UserSettings
- This ensures the UI receives AsyncData<UserSettings> after the initial async load.

```mermaid
flowchart TD
Start(["build()"]) --> WatchRepo["Watch settingsRepositoryProvider"]
WatchRepo --> Load["await repo.load()"]
Load --> Fold{"Either.fold"}
Fold --> |Left (Failure)| Default["Return default UserSettings"]
Fold --> |Right (Success)| ReturnSettings["Return loaded UserSettings"]
Default --> End(["AsyncData<UserSettings>"])
ReturnSettings --> End
```

**Diagram sources**
- [settings_notifier.dart:27-35](file://lib/features/settings/application/settings_notifier.dart#L27-L35)

**Section sources**
- [settings_notifier.dart:27-35](file://lib/features/settings/application/settings_notifier.dart#L27-L35)

### Update methods and immutable state
- updateFocusMinutes(minutes):
  - Reads current value or default
  - Produces a new UserSettings via copyWith(focusMinutes)
  - Calls _persist(updated)
- updateBreakMinutes(minutes):
  - Same pattern for break minutes

```mermaid
sequenceDiagram
participant UI as "Widget"
participant SN as "SettingsNotifier"
participant Repo as "SettingsRepository"
UI->>SN : updateFocusMinutes(newMinutes)
SN->>SN : Read current or default UserSettings
SN->>SN : updated = current.copyWith(focusMinutes)
SN->>SN : state = AsyncData(updated)
SN->>Repo : save(updated)
Repo-->>SN : Either<Failure, void>
SN-->>UI : AsyncData<UserSettings>
```

**Diagram sources**
- [settings_notifier.dart:37-47](file://lib/features/settings/application/settings_notifier.dart#L37-L47)
- [settings_notifier.dart:49-53](file://lib/features/settings/application/settings_notifier.dart#L49-L53)

**Section sources**
- [settings_notifier.dart:37-53](file://lib/features/settings/application/settings_notifier.dart#L37-L53)

### Internal persistence mechanism
- _persist(settings):
  - Immediately sets state to AsyncData(settings) to reflect UI updates instantly
  - Reads repository from provider and invokes save(settings)
  - The repository returns Either<Failure, void>; the notifier does not handle errors here, deferring to callers

**Section sources**
- [settings_notifier.dart:49-53](file://lib/features/settings/application/settings_notifier.dart#L49-L53)

## Dependency Analysis
- SettingsNotifier depends on:
  - settingsRepositoryProvider for load/save operations
  - sharedPreferencesProvider indirectly via settingsRepositoryProvider
- SettingsRepository is an abstraction; the actual implementation is constructed in settingsRepositoryProvider using SharedPreferences.

```mermaid
graph TB
SN["SettingsNotifier"] --> SR["SettingsRepository"]
SR --> SP["SharedPreferences"]
```

**Diagram sources**
- [settings_notifier.dart:28-30](file://lib/features/settings/application/settings_notifier.dart#L28-L30)
- [settings_notifier.g.dart:17-20](file://lib/features/settings/application/settings_notifier.g.dart#L17-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

**Section sources**
- [settings_notifier.dart:28-30](file://lib/features/settings/application/settings_notifier.dart#L28-L30)
- [settings_notifier.g.dart:17-20](file://lib/features/settings/application/settings_notifier.g.dart#L17-L20)
- [settings_repository.dart:6-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L6-L9)

## Performance Considerations
- KeepAlive providers prevent unnecessary re-initialization across rebuilds.
- Using copyWith ensures immutable updates, enabling efficient Riverpod diffing and selective widget rebuilds.
- Persisting immediately after computing a new state reduces perceived latency for UI updates.

## Troubleshooting Guide
Common scenarios and recovery patterns:
- Initial load failure:
  - build() folds failures to a default UserSettings, ensuring the UI remains responsive
- Save failure:
  - The repository returns Either<Failure, void>; callers should observe AsyncError and surface user-friendly messages
- Stale UI during save:
  - Since _persist sets AsyncData before save, UI reflects the change immediately; if save fails, consider reverting state or surfacing an error

Best practices:
- Always read the latest state via state.valueOrNull before updating
- Use copyWith to produce new UserSettings instances
- Observe AsyncError to present actionable feedback to users

**Section sources**
- [settings_notifier.dart:27-35](file://lib/features/settings/application/settings_notifier.dart#L27-L35)
- [settings_notifier.dart:49-53](file://lib/features/settings/application/settings_notifier.dart#L49-L53)
- [settings_repository.dart:7-8](file://lib/features/settings/domain/repositories/settings_repository.dart#L7-L8)

## Conclusion
The settings state management leverages Riverpod’s AsyncNotifier to provide a robust, asynchronous loading experience backed by SharedPreferences. The provider hierarchy cleanly separates concerns, while the Either-based repository enables graceful error handling. Immutable updates and immediate UI feedback combine to deliver a responsive and predictable user experience.