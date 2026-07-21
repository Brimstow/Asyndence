# Voice Offline Strategy — Graceful Degradation

**Status:** Implementation ready (Kokoro path deferred — see `docs/specs/kokoro-on-device-tts.md`)
**Author:** PULSE team
**Last revised:** 2026-05-25

## 1. Goal

Make voice guidance behavior **predictable and visible** when the user is offline or running on a platform without on-device TTS. The user must always know:

1. Whether spoken commentary will play.
2. Why it isn't playing if it's silent.
3. What they can do about it (turn on wifi / pick a different provider / wait for Kokoro).

## 2. Reality check — what already works offline

| Audio path | Source | Offline behavior |
|---|---|---|
| Phase tones (inhale / exhale / hold / start / complete) | `SoloudCueService` reads bundled WAVs from `assets/audio/` | ✅ Always works |
| Spoken commentary | `VoiceGuidanceService` (Cartesia / ElevenLabs / Piper / Kokoro) | ❌ Cloud variants need internet; Piper is desktop-only; Kokoro is stub |

**So offline ≠ silence.** Phase tones still play. The user loses *spoken* commentary unless they're on desktop with Piper.

## 3. Platform × connectivity matrix

| Platform | Online | Offline | Default `ttsProvider` |
|---|---|---|---|
| Windows / macOS / Linux | proxy / Piper | **Piper** (auto-degrade) | `'piper'` |
| iOS / Android | proxy | ❌ no TTS — phase tones + on-screen text only | `'cartesia-proxy'` |
| Web | proxy | ❌ no TTS | `'cartesia-proxy'` |

Mobile/web offline + cloud provider = **no spoken commentary**. The user must be told.

## 4. Acceptance criteria

### 4.1 Platform-aware default
- **Given** a fresh install on iOS, Android, or web
- **When** the app first reads `UserSettings.ttsProvider`
- **Then** the value resolves to `'cartesia-proxy'`, not `'piper'`

Implementation: `voice_providers.dart` computes a platform-aware default when the persisted setting is `'piper'` *and* the platform doesn't support Piper. Don't mutate `UserSettings`; just route around it. Resilient to future installs from Hive snapshots created on a different platform.

### 4.2 Connectivity awareness
- A `connectivityProvider` wraps `Connectivity().onConnectivityChanged` (already a project dependency, used by sync) and exposes `bool isOnline` plus a stream.
- `voiceGuidanceServiceProvider` watches it. Provider rebuilds when connectivity flips so degradation happens within a few seconds, not at next app launch.

### 4.3 Auto-degrade on desktop
- **Given** the user is on Windows/macOS/Linux **and** has selected `'cartesia'`, `'cartesia-proxy'`, or `'elevenlabs'`
- **When** `connectivityProvider` reports offline
- **Then** the active service silently routes through `PiperVoiceGuidanceService` instead, *without* changing the user's persisted choice
- **When** connectivity returns
- **Then** the active service is the user's chosen cloud provider again

### 4.4 User-facing offline warning (mobile/web)
- **Given** the user is on iOS, Android, or web
- **When** they open Settings → Voice
- **Then** a persistent advisory banner is visible:
  > *"Voice coaching uses our cloud voice service. Without internet, you'll still hear breath cues — but no spoken guidance until on-device voice ships."*
- **When** they start a breathing session and `connectivityProvider.isOnline == false`
- **Then** a one-time `SnackBar` appears:
  > *"Offline — phase tones only. Spoken coaching needs internet."*

### 4.5 Honest logs
Today the proxy client returns `null` silently on network failure. After this work, the call site logs once at warn level:
```
VoiceGuidanceService: synth failed (offline) — falling back to phase tones only
```
(One log per session, not per phrase, to avoid log spam during a session.)

## 5. Out of scope

- **Kokoro on-device TTS** — separate spec. When Kokoro lands, the mobile/web *offline* row of the matrix above flips from "phase tones only" to "Kokoro full TTS" and `'kokoro'` becomes the offline-fallback provider.
- **Voice picker UI** — separate spec at `docs/specs/voice-selection-tiered.md`.
- **Auto-retry on flaky connection** — out of scope; Cartesia caching already absorbs short hiccups.

## 6. Files touched

- `lib/features/breathing/application/voice_providers.dart` — platform-aware default + connectivity-aware routing
- `lib/core/providers/connectivity_provider.dart` (new) — Riverpod wrapper around `connectivity_plus`
- `lib/features/settings/presentation/pages/settings_page.dart` — advisory banner in voice section
- `lib/features/breathing/application/breathing_notifier.dart` *or* the screen that initiates a session — pre-session offline toast
- `lib/features/breathing/data/voice_guidance_service.dart` — single warn-level log on first failure per session

## 7. Implementation order (deliberate)

1. **Spec** (this file) ✅
2. **Platform-aware default** — fixes the silent iOS bug; tiniest change, biggest immediate value
3. **Connectivity provider** — pure plumbing, no UX change yet
4. **Offline auto-degrade on desktop** — depends on 3
5. **Settings advisory banner + session-start toast** — depends on 3
6. **Single warn log on first failure per session** — small polish

Steps 2 and 3 are independent and can ship separately. Steps 4 and 5 ship after 3.

## 8. Test plan

- **Manual:** disable wifi on Windows desktop → start session → confirm Piper voice plays.
- **Manual:** disable wifi on iOS simulator → open Settings → confirm advisory banner visible. Start session → confirm offline toast.
- **Unit:** mock `connectivityProvider` returning `false`; assert `voiceGuidanceServiceProvider` returns `PiperVoiceGuidanceService` on desktop and the cloud `VoiceGuidanceService` on mobile.
- **Unit:** mock `defaultTargetPlatform = TargetPlatform.iOS`; persist `ttsProvider = 'piper'`; assert active service is the cloud `VoiceGuidanceService`, not Piper.
