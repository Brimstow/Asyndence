# D4: InsForge Dart Client & Auth

## Context

PULSE has completed D1-D3 (483 tests, 0 errors, Windows build working). The next phase adds the InsForge REST client and authentication, enabling future sync (D5) and AI features (D7). Auth is optional -- free tier continues to work fully offline without sign-in.

**InsForge backend** (live, active):
- Base URL: `https://vm45sc7k.us-west.insforge.app`
- API key: injected via `--dart-define=INSFORGE_API_KEY=ik_9c70...` (never hardcoded)
- Auth: email/password + Google OAuth + GitHub OAuth enabled
- Email verification: required, via code
- JWT: HS256, claims `{sub, email, role, iat, exp}`
- PostgREST: `/api/database/records/{table}`, upsert via `Prefer: resolution=merge-duplicates`
- Database: 4 tables with RLS (`auth.uid() = user_id`) already created

**Auth endpoints** (verified from docs):
- Sign-up: `POST /api/auth/users` `{email, password, name}`
- Sign-in: `POST /api/auth/sessions` `{email, password}`
- OAuth: `GET /api/auth/oauth/{provider}?redirectTo={callback}`
- Session: `GET /api/auth/sessions/current`
- Token: `Authorization: Bearer <token>` header

---

## Implementation Steps

### Step 1: Failure Types

**Modify** `lib/core/domain/failures/failure.dart`

Add to sealed hierarchy:

```dart
enum AuthFailureReason { invalidCredentials, emailNotVerified, tokenExpired, accountExists, weakPassword, unknown }

class NetworkFailure extends Failure {
  final int? statusCode;
  final String? serverMessage;
}

class AuthFailure extends Failure {
  final AuthFailureReason reason;
  final String? detail;
}

class SyncFailure extends Failure {
  final String message;
  final String? tableName;
}
```

### Step 2: InsForge Config

**New** `lib/core/data/insforge/insforge_config.dart`

Value class reading `String.fromEnvironment('INSFORGE_URL')` and `String.fromEnvironment('INSFORGE_API_KEY')`. Default URL: `https://vm45sc7k.us-west.insforge.app`. Getter `isConfigured` checks `apiKey.isNotEmpty`.

### Step 3: Token Storage

**New** `lib/core/data/insforge/token_storage.dart`

Wraps `FlutterSecureStorage`. Methods: `saveTokens`, `getAccessToken`, `getRefreshToken`, `clearTokens`, `hasTokens`. Keys: `pulse_access_token`, `pulse_refresh_token`.

### Step 4: InsForge Client (~200-300 lines)

**New** `lib/core/data/insforge/insforge_client.dart`

Generic REST wrapper. Constructor takes `InsForgeConfig`, `TokenStorage`, `http.Client`.

Public API:
- `get<T>(path, {queryParams, fromJson})` -> `Future<Either<Failure, T>>`
- `post<T>(path, {body, fromJson})` -> `Future<Either<Failure, T>>`
- `patch<T>(path, {body, fromJson})` -> `Future<Either<Failure, T>>`
- `delete(path)` -> `Future<Either<Failure, void>>`
- `upsert<T>(table, body, {fromJson})` -- POST to `/api/database/records/{table}` with `Prefer: resolution=merge-duplicates`

Internals:
- JWT header injection from TokenStorage
- `apikey` header from config
- Auto-refresh on 401: call `/api/auth/sessions/current`, retry once
- Error mapping: 400->NetworkFailure, 401->auto-refresh then AuthFailure, 422->ValidationFailure, 500+->NetworkFailure, SocketException->NetworkFailure
- 15s timeout on all requests

### Step 5: Auth Domain

**New** `lib/features/auth/domain/entities/auth_user.dart` -- Freezed:
```dart
@freezed class AuthUser { id (String), email (String), displayName (String?), createdAt (DateTime) }
```

**New** `lib/features/auth/domain/repositories/auth_repository.dart` -- Interface:
```dart
abstract interface class AuthRepository {
  Future<Either<Failure, AuthUser>> signUp(String email, String password, String name);
  Future<Either<Failure, AuthUser>> signIn(String email, String password);
  Future<Either<Failure, AuthUser>> signInWithOAuth(String provider);
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, AuthUser?>> restoreSession();
  AuthUser? get currentUser;
}
```

### Step 6: Desktop OAuth Handler

**New** `lib/core/data/insforge/desktop_oauth_handler.dart`

Desktop OAuth flow (no WebView):
1. `HttpServer.bind('127.0.0.1', 0)` -- random port
2. Open browser to `{baseUrl}/api/auth/oauth/{provider}?redirectTo=http://localhost:{port}/callback`
3. Listen for callback, extract tokens from query params
4. Send "Authentication successful" HTML response, shutdown server
5. Includes JS fallback for fragment-based token delivery (`#access_token=...` -> re-sends as query params)
6. 60s timeout

Requires `url_launcher` (add to pubspec).

### Step 7: Auth Data Layer

**New** `lib/features/auth/data/insforge_auth_repository.dart`

Implements `AuthRepository`. Constructor takes `InsForgeClient`, `TokenStorage`, `DesktopOAuthHandler`.

- `signUp`: POST `/api/auth/users`, then auto-signIn. 409->accountExists, 422->weakPassword
- `signIn`: POST `/api/auth/sessions`. Store tokens, decode JWT payload (base64 middle segment) to build AuthUser. 401->invalidCredentials, 403+unverified->emailNotVerified
- `signInWithOAuth`: delegates to DesktopOAuthHandler, stores tokens, decodes JWT
- `signOut`: clear tokens, best-effort DELETE `/api/auth/sessions/current`
- `restoreSession`: read stored tokens, validate via GET `/api/auth/sessions/current`, refresh if expired, return null if no tokens (not an error)

### Step 8: Auth Providers

**New** `lib/features/auth/application/auth_providers.dart`

Following existing pattern (`@Riverpod(keepAlive: true)` + `UnimplementedError`):

- `tokenStorageProvider` -- overridden in main.dart
- `insForgeClientProvider` -- overridden in main.dart
- `authRepositoryProvider` -- creates InsForgeAuthRepository from above
- `currentUserProvider` -- derived from auth notifier
- `isAuthenticatedProvider` -- derived `currentUser != null`

### Step 9: Auth Notifier

**New** `lib/features/auth/application/auth_notifier.dart`

`@Riverpod(keepAlive: true) class AuthNotifier extends AsyncNotifier<AuthUser?>`

- `build()`: calls `restoreSession()`, returns user or null (never throws)
- `signIn(email, password)` -> `Future<Either<Failure, AuthUser>>`
- `signUp(email, password, name)` -> `Future<Either<Failure, AuthUser>>`
- `signInWithGoogle()` -> `Future<Either<Failure, AuthUser>>`
- `signOut()` -> clears state to `AsyncData(null)`

### Step 10: Auth Presentation

**New** `lib/features/auth/presentation/pages/sign_in_page.dart`

ConsumerStatefulWidget:
- Email + password fields with validation
- "Sign In" / "Create Account" toggle (adds name field for sign-up)
- "Continue with Google" button
- Error display from `failure.userMessage`
- Loading state (disabled buttons, spinner)
- On success: `context.go('/')`

**New** `lib/features/auth/presentation/widgets/auth_status_chip.dart`

Compact ConsumerWidget for timer page nav:
- Not authenticated: "Sign In" text button
- Authenticated: user email with sign-out menu

### Step 11: Integration

**Modify** `pubspec.yaml` -- add `url_launcher: ^6.3.0`

**Modify** `lib/main.dart` -- after SharedPreferences init:
```
InsForgeConfig.fromEnvironment()
TokenStorage()
http.Client()
InsForgeClient(config, tokenStorage, httpClient)
```
Add to ProviderScope overrides: `tokenStorageProvider`, `insForgeClientProvider`

**Modify** `lib/routing/app_router.dart` -- add `/sign-in` route (no tier gate)

**Modify** `lib/features/timer/presentation/pages/timer_page.dart` -- add `AuthStatusChip` to top-right nav row

**Modify** `lib/features/settings/presentation/pages/settings_page.dart` -- add "Account" section (email + sign out when authenticated, sign in button when not)

### Step 12: Code Gen & Verification

`dart run build_runner build --delete-conflicting-outputs`

---

## File Manifest

### New Files (15 source + generated)

| Path | Purpose |
|------|---------|
| `lib/core/data/insforge/insforge_config.dart` | Base URL + API key config |
| `lib/core/data/insforge/token_storage.dart` | JWT persistence |
| `lib/core/data/insforge/insforge_client.dart` | Generic REST wrapper |
| `lib/core/data/insforge/desktop_oauth_handler.dart` | Desktop OAuth flow |
| `lib/features/auth/domain/entities/auth_user.dart` | Freezed user entity |
| `lib/features/auth/domain/repositories/auth_repository.dart` | Abstract interface |
| `lib/features/auth/data/insforge_auth_repository.dart` | Implementation |
| `lib/features/auth/application/auth_providers.dart` | Riverpod providers |
| `lib/features/auth/application/auth_notifier.dart` | AsyncNotifier<AuthUser?> |
| `lib/features/auth/presentation/pages/sign_in_page.dart` | Sign-in/sign-up page |
| `lib/features/auth/presentation/widgets/auth_status_chip.dart` | Nav bar auth indicator |

### Modified Files (5)

| Path | Change |
|------|--------|
| `lib/core/domain/failures/failure.dart` | +NetworkFailure, +AuthFailure, +SyncFailure |
| `lib/main.dart` | Init InsForgeConfig, TokenStorage, InsForgeClient; add overrides |
| `lib/routing/app_router.dart` | Add `/sign-in` route |
| `lib/features/timer/presentation/pages/timer_page.dart` | Add AuthStatusChip |
| `lib/features/settings/presentation/pages/settings_page.dart` | Add Account section |
| `pubspec.yaml` | Add `url_launcher: ^6.3.0` |

---

## Test Plan (~82 new tests)

| Test File | Count | Coverage |
|-----------|-------|----------|
| `test/core/domain/failures/failure_test.dart` | ~9 | NetworkFailure, AuthFailure (all reasons), SyncFailure |
| `test/core/data/insforge/insforge_config_test.dart` | ~4 | fromEnvironment, isConfigured, defaults |
| `test/core/data/insforge/token_storage_test.dart` | ~7 | save/get/clear/has with mock SecureStorage |
| `test/core/data/insforge/insforge_client_test.dart` | ~18 | GET/POST/PATCH/DELETE, error mapping, 401 refresh, timeout, headers |
| `test/core/data/insforge/desktop_oauth_handler_test.dart` | ~5 | Server start, callback, timeout |
| `test/features/auth/domain/entities/auth_user_test.dart` | ~3 | Equality, JSON, copyWith |
| `test/features/auth/data/insforge_auth_repository_test.dart` | ~14 | All auth flows, JWT decode, error mapping |
| `test/features/auth/application/auth_notifier_test.dart` | ~10 | State transitions, restore, error handling |
| `test/features/auth/presentation/pages/sign_in_page_test.dart` | ~8 | Form, validation, success nav, Google button |
| `test/features/auth/presentation/widgets/auth_status_chip_test.dart` | ~4 | Authenticated/unauthenticated states |

**Target: 483 + 82 = ~565 tests**

---

## Verification

1. `flutter pub get` -- url_launcher resolves
2. `dart run build_runner build --delete-conflicting-outputs` -- freezed/riverpod gen
3. `flutter analyze` -- 0 errors, 0 warnings
4. `flutter test` -- ~565 tests pass
5. `flutter build windows` -- compiles
6. `powershell -ExecutionPolicy Bypass -File .agents/enforce.ps1` -- all gates pass
7. Manual: app launches without `--dart-define` args -> timer works, auth chip shows "Sign In"

---

## NOT Included (deferred)

- Sync engine (D5)
- Email verification code entry UI (user verifies via email, retries sign-in)
- Password reset flow
- Server-fed tier upgrades (entitlement stays local)
- Socket.IO realtime (D5/D7)
