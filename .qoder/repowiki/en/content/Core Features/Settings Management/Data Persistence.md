# Data Persistence

<cite>
**Referenced Files in This Document**
- [settings_repository.dart](file://lib/features/settings/domain/repositories/settings_repository.dart)
- [shared_prefs_settings_repository.dart](file://lib/features/settings/data/shared_prefs_settings_repository.dart)
- [user_settings.dart](file://lib/features/settings/domain/entities/user_settings.dart)
- [failure.dart](file://lib/core/domain/failures/failure.dart)
- [either.dart](file://lib/core/utils/either.dart)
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
This document explains the settings data persistence layer, focusing on the repository pattern, dependency injection via Riverpod, and SharedPreferences integration. It covers the SettingsRepository interface design, the SharedPrefsSettingsRepository implementation, load/save operations, error handling with Either and Failure types, serialization/deserialization, and practical usage patterns. Migration strategies and testing approaches are also included.

## Project Structure
The settings persistence layer is organized into domain and data modules:
- Domain defines the contract (interface) and the serializable entity.
- Data implements the contract using SharedPreferences.
- Core utilities provide shared types for error modeling and composition.

```mermaid
graph TB
subgraph "Domain Layer"
SR["SettingsRepository<br/>(interface)"]
US["UserSettings<br/>(entity)"]
end
subgraph "Data Layer"
SPR["SharedPrefsSettingsRepository<br/>(implements SettingsRepository)"]
end
subgraph "Core Utilities"
E["Either<br/>(re-export)"]
F["Failure hierarchy"]
end
SR --> US
SPR --> SR
SPR --> US
SPR --> E
SPR --> F
```

**Diagram sources**
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)

**Section sources**
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)

## Core Components
- SettingsRepository: Defines asynchronous load() returning Either<Failure, UserSettings> and save() returning Either<Failure, void>.
- SharedPrefsSettingsRepository: Implements the repository using SharedPreferences, storing a single JSON string under a fixed key.
- UserSettings: Serializable entity with defaults for focus and break minutes, generated via freezed and json_serializable.
- Failure and Either: Provide structured error handling and functional composition across the persistence layer.

Benefits of the repository pattern:
- Clear separation of concerns between domain and data.
- Testability via interface substitution.
- Single responsibility per module.
- Consistent error modeling with Either and Failure.

**Section sources**
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)

## Architecture Overview
The persistence layer follows a clean architecture pattern:
- Domain declares the contract and data model.
- Data implements the contract using SharedPreferences.
- Either and Failure standardize error handling.

```mermaid
classDiagram
class SettingsRepository {
+load() Future~Either~Failure, UserSettings~~
+save(settings) Future~Either~Failure, void~~
}
class SharedPrefsSettingsRepository {
-_prefs : SharedPreferences
-_key : String
+load() Future~Either~Failure, UserSettings~~
+save(settings) Future~Either~Failure, void~~
}
class UserSettings {
+focusMinutes : int
+breakMinutes : int
+toJson() Map
+fromJson(map) UserSettings
}
class Failure {
<<sealed>>
+userMessage : String
}
class StorageFailure {
+detail : String?
+userMessage : String
}
SettingsRepository <|.. SharedPrefsSettingsRepository
SharedPrefsSettingsRepository --> UserSettings : "serializes/deserializes"
SharedPrefsSettingsRepository --> Failure : "returns on error"
```

**Diagram sources**
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)

## Detailed Component Analysis

### SettingsRepository Interface
Responsibilities:
- Define the contract for loading and saving UserSettings.
- Return Either<Failure, T> to centralize error handling.

Key characteristics:
- Asynchronous operations for I/O safety.
- Strong typing for success and failure branches.

Usage pattern:
- Inject the interface into higher layers (e.g., use cases or providers).
- Callers handle Left(Failure) and Right(T) outcomes uniformly.

**Section sources**
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)

### SharedPrefsSettingsRepository Implementation
Implementation highlights:
- Uses a single SharedPreferences key for the entire settings object.
- Serializes UserSettings to JSON for storage and deserializes on load.
- Wraps exceptions into StorageFailure on errors.

Load() flow:
```mermaid
flowchart TD
Start(["load()"]) --> Read["Read JSON string from SharedPreferences"]
Read --> HasValue{"String present?"}
HasValue --> |No| ReturnEmpty["Return default UserSettings"]
HasValue --> |Yes| Parse["Parse JSON to Map"]
Parse --> Build["Build UserSettings from Map"]
Build --> Done["Return Right(UserSettings)"]
Read --> |Exception| Fail["Wrap as StorageFailure<br/>Return Left(Failure)"]
ReturnEmpty --> Done
Fail --> Done
```

**Diagram sources**
- [shared_prefs_settings_repository.dart:19-29](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L19-L29)

Save() flow:
```mermaid
flowchart TD
Start(["save(settings)"]) --> Serialize["Serialize settings to JSON"]
Serialize --> Store["Store JSON string in SharedPreferences"]
Store --> Done["Return Right(void)"]
Store --> |Exception| Fail["Wrap as StorageFailure<br/>Return Left(Failure)"]
```

**Diagram sources**
- [shared_prefs_settings_repository.dart:31-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L31-L40)

Key design decisions:
- Single-key storage simplifies migration and reduces fragmentation.
- Defaults are applied when no stored value exists.
- Exceptions are caught and converted to StorageFailure for consistent error signaling.

**Section sources**
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)

### UserSettings Entity
Serialization/Deserialization:
- Freezed and json_serializable generate toJson() and fromJson().
- Defaults ensure backward compatibility if new fields are added later.

Key points:
- focusMinutes and breakMinutes are persisted as integers.
- The entity is designed for JSON interchangeability.

**Section sources**
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)

### Error Handling with Either and Failure
Error modeling:
- Failure is a sealed class with subclasses like StorageFailure and ValidationFailure.
- Either<Failure, T> ensures callers explicitly handle both success and failure paths.

Usage in repository:
- On load/save exceptions, the implementation returns Left(StorageFailure).
- Success paths return Right(...) with the appropriate type.

Benefits:
- Eliminates exception throwing across boundaries.
- Encourages explicit error handling in higher layers.

**Section sources**
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [shared_prefs_settings_repository.dart:20-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L20-L40)

### Dependency Injection via Riverpod
Recommended approach:
- Expose a Provider that returns a SettingsRepository implementation.
- Inject the provider into consumers (use cases, screens, etc.).
- During tests, substitute with a mock repository implementing the same interface.

This keeps dependencies explicit and testable while allowing runtime configuration of the underlying storage mechanism.

[No sources needed since this section provides general guidance]

### Migration Strategies
Current state:
- Single JSON key stores the entire UserSettings object.
- No explicit migration logic exists in the current implementation.

Recommended migration patterns:
- Versioned keys: store a version alongside the JSON and evolve parsing logic.
- Field-wise migration: when loading, check for missing fields and apply defaults.
- Backward compatibility: ensure new fields have defaults so older JSON remains valid.

[No sources needed since this section provides general guidance]

### Examples of Repository Usage Patterns
Typical usage:
- Load settings at startup, handle Left(Failure) by logging or showing a message, and fall back to defaults.
- Save settings after user changes, handle Left(Failure) by retrying or notifying the user.

Testing approach:
- Create a mock repository implementing SettingsRepository.
- Inject the mock via Riverpod provider for unit tests.
- Verify load/save calls and error propagation.

[No sources needed since this section provides general guidance]

## Dependency Analysis
Relationships:
- SharedPrefsSettingsRepository depends on SharedPreferences, UserSettings, Either, and Failure.
- The interface decouples domain from data, enabling substitution and testing.

```mermaid
graph LR
SPR["SharedPrefsSettingsRepository"] --> Prefs["SharedPreferences"]
SPR --> US["UserSettings"]
SPR --> E["Either"]
SPR --> F["Failure"]
SR["SettingsRepository"] --> SPR
US --> JSON["JSON serialization"]
```

**Diagram sources**
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)

**Section sources**
- [shared_prefs_settings_repository.dart:10-42](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L10-L42)
- [settings_repository.dart:5-9](file://lib/features/settings/domain/repositories/settings_repository.dart#L5-L9)
- [user_settings.dart:8-21](file://lib/features/settings/domain/entities/user_settings.dart#L8-L21)
- [either.dart:1-8](file://lib/core/utils/either.dart#L1-L8)
- [failure.dart:1-37](file://lib/core/domain/failures/failure.dart#L1-L37)

## Performance Considerations
- Single-key storage minimizes I/O overhead and avoids fragmentation.
- JSON serialization/deserialization is lightweight for small settings objects.
- Consider batching writes if multiple settings updates occur in quick succession.
- Avoid blocking operations on the main thread; the implementation is async.

[No sources needed since this section provides general guidance]

## Troubleshooting Guide
Common issues and resolutions:
- Load fails: Check StorageFailure details and verify SharedPreferences availability. Consider returning defaults gracefully.
- Save fails: Retry with exponential backoff, log the StorageFailure, and notify the user.
- Corrupted JSON: On parse errors, treat as missing data and rebuild from defaults.

**Section sources**
- [shared_prefs_settings_repository.dart:20-40](file://lib/features/settings/data/shared_prefs_settings_repository.dart#L20-L40)
- [failure.dart:11-22](file://lib/core/domain/failures/failure.dart#L11-L22)

## Conclusion
The settings persistence layer cleanly separates domain and data concerns, uses a repository interface for flexibility, and standardizes error handling with Either and Failure. SharedPreferences provides reliable, simple persistence for small configuration objects. The design supports testing, maintainability, and future enhancements like migrations and improved error recovery.