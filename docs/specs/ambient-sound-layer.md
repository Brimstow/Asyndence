# Ambient Sound Layer — Implementation Spec

## Context

PULSE currently delivers audio through a single channel: voice/cue playback (TTS commentary + phase chimes) via `just_audio`. Wind-down, breathing, and ramp-up phases run against silence between voice cues, which creates abrupt cognitive transitions and loses the parasympathetic "hand-off" that ambient apps (Calm, Endel, Loóna) achieve with continuous backgrounds.

This spec adds a **second, independent audio channel** for looping ambient texture (brown noise, rain, dawn chorus). The two channels stay flat (no ducking) — users mix via dual on-screen sliders. Voice scheduling, TTS provider selection, and the existing cue pipeline are **not** modified.

The reference UX is the dual-slider breathing screen pattern (voice icon left, music note right), with a track picker living only in Settings to keep the active screen calm.

---

## Goals & Non-Goals

**Goals:**
- A second AudioPlayer channel running in parallel with the voice/cue channel
- Per-phase locked catalog with persistent last-used defaults
- Dual independent volume sliders on the breathing screen
- 3 s crossfade between phase transitions and track changes; 2.5 s fade-out at session end
- DRY-compliant constants (`AmbientDefaults`) — a single source of truth for crossfade duration, default tracks, asset paths

**Non-goals (v1):**
- No ducking / sidechaining between voice and ambient
- No cross-phase track sharing (sounds are bound to their phase)
- No on-screen track picker (volume only on-screen; track selection in Settings)
- No Pro-tier gating yet — all ambient tracks ship to all users (gating decision deferred to research brief)
- No procedural/generative audio (Endel-style); all assets are pre-recorded loops

---

## Architecture

```
┌────────────────────────────────────────────────────────┐
│                  Timer / Phase State                   │
│            (existing — TimerNotifier, etc.)            │
└────────────────┬───────────────────┬───────────────────┘
                 │                   │
                 │ phase change      │ phase change
                 ▼                   ▼
   ┌─────────────────────┐  ┌──────────────────────┐
   │   VoiceChannel      │  │  AmbientChannel      │
   │   (just_audio)      │  │  (flutter_soloud)    │
   │   — TTS + cues      │  │  — looping OGG       │
   │   — existing        │  │  — NEW               │
   └─────────────────────┘  └──────────────────────┘
                 │                   │
                 └────────┬──────────┘
                          ▼
                 ┌────────────────┐
                 │ Audio Hardware │
                 └────────────────┘
```

The two channels do not communicate. Each owns its own player, volume, and lifecycle. Coupling is one-directional: `TimerNotifier` phase transitions trigger ambient track changes (via Riverpod `ref.listen`), the same way they currently trigger voice cues.

**Why `flutter_soloud` for ambient (not `just_audio`):**
- Native OGG Vorbis decode, no temp-file hack required for looping
- `LoopingType.loop` provides gapless seamless loops out of the box
- Per-handle volume control (independent of global volume) — needed for crossfade
- Already in `pubspec.yaml` (used by D3/D9), no new dependency

---

## Implementation Phases

### Phase 1 — Ambient Domain (pure Dart, zero dependencies)

**New files:**

| # | File | Purpose |
|---|------|---------|
| 1 | `lib/features/ambient_sound/domain/enums/ambient_phase.dart` | Enum: `windDown`, `breathing`, `rampUp`. Mirrors timer phase semantics. |
| 2 | `lib/features/ambient_sound/domain/enums/ambient_track_id.dart` | Enum: `none`, `brownNoise`, `forestRain`, `riverStream`, `forestMorning`, `oceanWave`, `dawnChorus`. Each carries `displayName`, `assetPath`, `compatiblePhases` (List<AmbientPhase>) via getters. |
| 3 | `lib/features/ambient_sound/domain/entities/ambient_track.dart` | Freezed: `{required AmbientTrackId id, required String displayName, required String assetPath, required List<AmbientPhase> compatiblePhases, required String attribution}`. |
| 4 | `lib/features/ambient_sound/domain/entities/ambient_settings.dart` | Freezed: `{required AmbientTrackId windDownTrack, required AmbientTrackId breathingTrack, required AmbientTrackId rampUpTrack, required double voiceVolume, required double ambientVolume, required bool enabled}`. Factory: `AmbientSettings.defaults()` reads from `AmbientDefaults`. |
| 5 | `lib/features/ambient_sound/domain/failures/ambient_failure.dart` | Sealed: `AssetLoadFailure`, `PlaybackFailure`, `EngineNotInitializedFailure`. Conforms to Gate 7. |
| 6 | `lib/features/ambient_sound/domain/repositories/ambient_settings_repository.dart` | Interface: `Future<Either<AmbientFailure, AmbientSettings>> load()`, `Future<Either<AmbientFailure, Unit>> save(AmbientSettings)`. Conforms to Gate 3. |
| 7 | `lib/features/ambient_sound/domain/logic/track_catalog.dart` | Pure function `List<AmbientTrack> tracksForPhase(AmbientPhase)`. Wraps `AmbientTrackId` enum filtering — no I/O. |

**Key design decisions:**
- `compatiblePhases` lives on the enum, not in a separate map → impossible to add a track without declaring its phase compatibility (compile-time safety).
- `AmbientSettings.defaults()` delegates to `AmbientDefaults` (DRY, mirrors `TimerDefaults` per project memory `4591831c`).
- Repository returns `Either<AmbientFailure, T>` — no exceptions cross the domain boundary.

---

### Phase 2 — DRY Constants & Defaults

**New file:**

| # | File | Purpose |
|---|------|---------|
| 8 | `lib/core/constants/ambient_defaults.dart` | Single source of truth: `crossfadeDurationMs = 3000`, `sessionEndFadeMs = 2500`, `defaultVoiceVolume = 0.8`, `defaultAmbientVolume = 0.5`, `defaultWindDownTrack = AmbientTrackId.brownNoise`, `defaultBreathingTrack = AmbientTrackId.forestRain`, `defaultRampUpTrack = AmbientTrackId.dawnChorus`, `enabledByDefault = true`, `assetBasePath = 'assets/audio/ambient/'`. |

**Rule:** No literal value (duration, default track, path string) appears anywhere outside this file. Enforced by Gate 1 lint sweep before merge.

---

### Phase 3 — Ambient Infrastructure (flutter_soloud wrapper)

**New files:**

| # | File | Purpose |
|---|------|---------|
| 9 | `lib/features/ambient_sound/infrastructure/ambient_audio_engine.dart` | Abstract interface: `Future<Either<AmbientFailure, Unit>> initialize()`, `Future<Either<AmbientFailure, Unit>> playLooping(AmbientTrackId, {double initialVolume})`, `Future<Either<AmbientFailure, Unit>> crossfadeTo(AmbientTrackId, {required Duration duration})`, `Future<void> setVolume(double)`, `Future<void> pause()`, `Future<void> resume()`, `Future<Either<AmbientFailure, Unit>> fadeOutAndStop({required Duration duration})`, `Future<void> dispose()`. |
| 10 | `lib/features/ambient_sound/infrastructure/soloud_ambient_engine.dart` | flutter_soloud implementation. Holds two `SoundHandle`s during crossfade (old + new), ramps volumes linearly over `crossfadeDurationMs` via `Timer.periodic(50ms)`, then disposes the old handle. Loads OGG via `loadAsset` (asset-bundle path). |
| 11 | `lib/features/ambient_sound/infrastructure/noop_ambient_engine.dart` | No-op implementation for tests and `AmbientTrackId.none`. |

**Key design decisions:**
- The engine is **format-agnostic at the interface level** — if we ever swap to `just_audio` for ambient, only `soloud_ambient_engine.dart` changes.
- Crossfade is done at the engine level (not in the controller) because it requires holding two handles and per-handle volume — controller-level crossfade would leak infrastructure concerns.
- `AmbientTrackId.none` short-circuits to the no-op engine path; no asset load, no handle.

---

### Phase 4 — Ambient Application (Riverpod notifier)

**New files:**

| # | File | Purpose |
|---|------|---------|
| 12 | `lib/features/ambient_sound/application/ambient_state.dart` | Freezed: `{required AmbientSettings settings, required AmbientTrackId? currentlyPlaying, required AmbientPhase? activePhase, required bool isInitialized, AmbientFailure? lastError}`. |
| 13 | `lib/features/ambient_sound/application/ambient_notifier.dart` | `@Riverpod(keepAlive: true) class AmbientNotifier extends _$AmbientNotifier`. Public API: `Future<void> initialize()`, `Future<void> onPhaseChanged(AmbientPhase)`, `Future<void> setVoiceVolume(double)`, `Future<void> setAmbientVolume(double)`, `Future<void> setTrackForPhase(AmbientPhase, AmbientTrackId)`, `Future<void> setEnabled(bool)`, `Future<void> pauseAll()`, `Future<void> resumeAll()`, `Future<void> endSession()`. Persists settings via repository on every mutation. |
| 14 | `lib/features/ambient_sound/application/ambient_providers.dart` | `ambientSettingsRepositoryProvider` (throws if not overridden), `ambientAudioEngineProvider` (keepAlive, throws if not overridden — same pattern as `audioCueServiceProvider` in D3). |

**Phase change wiring** (no new file — modify existing):
`lib/features/timer/application/timer_notifier.dart` — add `ref.listen(timerStateProvider, (prev, next) => ref.read(ambientNotifierProvider.notifier).onPhaseChanged(_mapToAmbient(next.phase)))`. Pause/resume forwards to `pauseAll()`/`resumeAll()`. Session-complete calls `endSession()` (triggers fade-out).

---

### Phase 5 — Ambient Data (SharedPreferences repository)

**New file:**

| # | File | Purpose |
|---|------|---------|
| 15 | `lib/features/ambient_sound/data/repositories/shared_preferences_ambient_repository.dart` | Implements `AmbientSettingsRepository`. Stores under key `ambient.settings.v1` as JSON. On read failure, returns `AmbientSettings.defaults()` and logs (no PII — Gate 6). |

---

### Phase 6 — Presentation (UI)

**New files:**

| # | File | Purpose |
|---|------|---------|
| 16 | `lib/features/ambient_sound/presentation/widgets/ambient_volume_rail.dart` | Vertical slider widget shown on the breathing screen. Two instances: voice (icon: `Icons.record_voice_over`) and ambient (icon: `Icons.music_note`). Tap-to-mute, drag-to-adjust. Reads/writes through `AmbientNotifier`. |
| 17 | `lib/features/ambient_sound/presentation/widgets/ambient_track_picker_tile.dart` | Settings tile: per-phase dropdown listing tracks where `compatiblePhases.contains(phase)`. Includes "None" option. Uses existing `_SettingsDropdown<T>` from project memory `Flutter dropdown DRY extraction skill`. |
| 18 | `lib/features/ambient_sound/presentation/pages/ambient_settings_section.dart` | Composite widget mounted inside `SettingsPage`: master enable toggle + 3 picker tiles + global voice/ambient volume sliders (mirrored from breathing screen). |

**Modified files:**

| File | Change |
|------|--------|
| `lib/features/breathing/presentation/pages/breathing_page.dart` | Add `Stack` overlay: two `AmbientVolumeRail` widgets positioned left and right of the breathing circle (matches reference screenshot). Rails fade in on screen entry, hide during pause overlay (per memory: "Conditional hiding of base widgets during overlay activation"). |
| `lib/features/settings/presentation/pages/settings_page.dart` | Mount `AmbientSettingsSection` between voice settings and timer settings. |

---

### Phase 7 — Asset Acquisition & Compression

**Asset directory:** `assets/audio/ambient/` (new), with 6 OGG Vorbis files:

| File | Phase | Source candidate | License |
|------|-------|------------------|---------|
| `brown_noise.ogg` | wind-down | Generated via SoX or pulled from Pixabay | Pixabay License (commercial OK, no attribution) |
| `forest_rain.ogg` | breathing | Freesound.org "rain on leaves loop" CC0 | CC0 |
| `river_stream.ogg` | breathing | Freesound.org "small stream loop" CC0 | CC0 |
| `forest_morning.ogg` | breathing | Freesound.org "dawn forest light" CC0/CC-BY | CC0 (filter on download) |
| `ocean_wave.ogg` | breathing | Freesound.org "long-period ocean swell" CC0 | CC0 |
| `dawn_chorus.ogg` | ramp-up | Freesound.org "dawn chorus loop" CC0 | CC0 |

**Compression command (per file):**
```bash
ffmpeg -i input.wav -c:a libvorbis -q:a 4 -ac 1 -ar 44100 output.ogg
```
Target: 30-60 s seamless loop, mono, ~600 KB/min equivalent → ~300-600 KB per file.

**Bundle size impact:** ~3 MB added to app (acceptable for desktop; revisit when mobile platforms ship per `Phased Flutter Multi-Platform Roadmap` memory).

**Attribution file:** `assets/audio/ambient/ATTRIBUTIONS.md` — required for any CC-BY tracks. Update `pubspec.yaml` `assets:` list to include the directory.

---

## DRY Constraints

Per project memory `4591831c-fb11-4236-a961-44303d8bd02c`, all of the following live **only** in `lib/core/constants/ambient_defaults.dart`:

- Crossfade duration (3000 ms)
- Session-end fade duration (2500 ms)
- Default voice volume (0.8)
- Default ambient volume (0.5)
- Per-phase default track IDs
- Asset base path string
- Default-enabled flag

Any literal duplication in `AmbientSettings`, `AmbientNotifier`, `SoLoudAmbientEngine`, or UI files fails review.

---

## Test Strategy

Per `.agents/testing.md` (Gate 5: ≥80% coverage on domain + application layers).

| Layer | Test type | Files |
|-------|-----------|-------|
| Domain | Unit | `test/features/ambient_sound/domain/track_catalog_test.dart`, `ambient_settings_test.dart` |
| Application | Riverpod ProviderContainer | `test/features/ambient_sound/application/ambient_notifier_test.dart` — uses `NoopAmbientEngine` and in-memory repository |
| Data | Unit | `test/features/ambient_sound/data/shared_preferences_ambient_repository_test.dart` |
| Infrastructure | NOT unit-tested | `SoLoudAmbientEngine` requires real audio hardware; covered by manual smoke test only |
| Integration | Widget | `test/features/ambient_sound/presentation/ambient_volume_rail_test.dart` — golden test of slider layout |

**Critical assertions:**
- Phase change triggers `crossfadeTo` exactly once
- Track change while playing triggers `crossfadeTo` exactly once (no double-play)
- Pause-then-resume restores the same handle (no track restart from 0:00)
- `AmbientTrackId.none` never calls real engine
- Settings persist across `ProviderContainer` recreation
- Voice volume slider does NOT alter ambient volume (channel isolation)

---

## Integration Points

| Existing system | Interaction | Risk |
|-----------------|-------------|------|
| `TimerNotifier` phase state machine | Listen-only via `ref.listen` — fire-and-forget per memory `Fire-and-forget async side-effects in state machines` | Low — additive |
| `BreathingNotifier` | None directly; phase transitions surface through `TimerNotifier` | None |
| `VoiceGuidanceService` (Cartesia edge function) | None — channels are independent | None |
| `AudioCueService` (just_audio) | None — separate player instances | None — verified via test |
| `SettingsPage` UI | Mount one new `AmbientSettingsSection` widget | Low |
| `SharedPreferences` | New key `ambient.settings.v1` | None — namespaced |

---

## Implementation Order (PR breakdown)

Per project memory `Three-Batch Architectural Change Strategy`, ship in additive zero-blast-radius PRs:

| PR | Scope | Files | Gate |
|----|-------|-------|------|
| **PR 1** | Domain + DRY constants | Files 1-8 | Gates 1, 3, 5, 7 — pure Dart, no UI yet |
| **PR 2** | Infrastructure + repository + notifier (no UI wiring) | Files 9-15 | Gates 2, 5, 6 — engine isolated, can be invoked from a debug menu |
| **PR 3** | Asset acquisition + compression + ATTRIBUTIONS.md | `assets/audio/ambient/*.ogg` | Manual smoke test on Windows |
| **PR 4** | UI (settings + volume rails) + TimerNotifier wiring | Files 16-18, modifications | Gates 4, 5 — feature visible end-to-end |

Each PR is independently mergeable; PR 1-3 ship dark (no UI surface), PR 4 lights it up.

---

## Open Research Items (non-blocking)

These are tracked separately and do not gate v1:

1. **Free vs. Pro-tier monetization split** — survey of Calm, Endel, Brain.fm, Othership, Loóna pricing patterns for ambient catalogs. Output: short brief recommending whether v2 should gate any tracks behind `ProductTier.pro`.
2. **Optimal ramp-up audio** — papers on auditory sympathetic activation, plus app conventions (sleep-cycle alarms, Headspace's "wake-up" sounds). Output: short brief proposing whether to keep dawn chorus, add light wind / rising bowl / café ambience, or replace.

Both deliverables: `docs/specs/ambient-research-{tier-split,rampup-audio}.md`.

---

## Compliance Checklist (per AGENTS.md)

- [x] Gate 1 — Dependency direction: domain has zero Flutter/infrastructure imports
- [x] Gate 2 — No empty catches, no `print()` (use existing logger per `Structured audio debug logging standard` memory)
- [x] Gate 3 — Repository returns `Either<AmbientFailure, T>`
- [x] Gate 4 — Feature isolation: `lib/features/ambient_sound/` does not import from other feature dirs
- [x] Gate 5 — Test coverage targeting ≥80% on domain + application
- [x] Gate 6 — No PII in logs (only track IDs, never user audio settings as content)
- [x] Gate 7 — Sealed `AmbientFailure` class
- [x] Gate 8 — This spec persisted to `docs/specs/`; Cipher upload after PR 4 lands
- [x] DRY — `AmbientDefaults` single source of truth
- [x] Composition over inheritance — engine is interface + impl, no abstract classes with logic
- [x] Name by behavior — `AmbientAudioEngine`, not `SoLoudWrapper`
