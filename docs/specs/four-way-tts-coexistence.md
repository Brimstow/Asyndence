# Four-Way TTS Provider Coexistence

**Status:** Implementation in progress
**Created:** 2026-05-23
**Owner:** PULSE / breathing feature
**Depends on:** Existing `VoiceGuidanceService` concrete-class-as-interface pattern

## Goal

Run **four** TTS backends side-by-side behind the existing `VoiceGuidanceService`
public surface so the user can A/B-test voice quality on identical breath cues
**without** touching the production code path or breaking the existing
Piper/ElevenLabs flow.

| Provider     | Mode          | Cost            | Mobile-ready? | Status                      |
|--------------|---------------|-----------------|---------------|-----------------------------|
| Piper        | On-device     | free            | ❌ (subprocess)| existing — kept as default  |
| ElevenLabs   | Cloud (proxy) | paid (per char) | ✅            | existing — kept             |
| **Cartesia** | Cloud (proxy + direct) | paid (15 credits/s) | ✅ | **NEW — full impl**     |
| **Kokoro**   | On-device ONNX| free            | ✅ (Phase 2)  | **NEW — stub w/ TODO**      |

## Non-goals (this iteration)

- Removing Piper or ElevenLabs (decided post-bake-off, separate spec)
- Adding `onnxruntime_v2` dependency (deferred until Kokoro real impl lands)
- Bumping iOS/macOS/Android deployment targets (deferred for same reason)
- Changing `TtsCache` internals (only call-site key prefixing)

## Architecture

```
VoiceGuidanceService (concrete proxy class, public surface)
   ▲ implements
   ├─ PiperVoiceGuidanceService      (lib/features/breathing/data/) — existing
   ├─ OwnerVoiceGuidanceService      (ElevenLabs direct)            — existing
   ├─ CartesiaVoiceGuidanceService   (NEW, direct API)              — full
   └─ KokoroVoiceGuidanceService     (NEW, on-device ONNX)          — stub
```

All four hit the same `TtsCache` instance. Each NEW service prefixes the cache
key with its provider name (`cartesia:<text>`, `kokoro:<text>`) so the
SHA-256-keyed `.mp3` files do not collide across providers during A/B testing.
Existing Piper/ElevenLabs continue to use bare `<text>` keys (no migration).

## Provider switch

`SharedPreferences` key `ttsProvider` (single source of truth, already
persisted via `UserSettings.ttsProvider`):

| Value         | Service                                              |
|---------------|------------------------------------------------------|
| `piper`       | `PiperVoiceGuidanceService` (default)                |
| `elevenlabs`  | `OwnerVoiceGuidanceService` (direct ElevenLabs)      |
| `cartesia`    | `CartesiaVoiceGuidanceService` (direct Cartesia API) |
| `kokoro`      | `KokoroVoiceGuidanceService` (stub returns null)     |

Switch lives in `lib/main.dart`, debug-only. Production keeps the
edge-function-routed `VoiceGuidanceService` proxy class.

## Cartesia direct path

- Endpoint: `POST https://api.cartesia.ai/tts/bytes`
- Headers: `X-API-Key`, `Cartesia-Version: 2026-03-01`, `Content-Type: application/json`
- Body: `{ model_id: "sonic-3.5", transcript, voice: { mode: "id", id }, output_format: { container: "wav", sample_rate: 44100, encoding: "pcm_s16le" } }`
- API key supplied via `--dart-define=CARTESIA_API_KEY=...` (debug only,
  same pattern as `OwnerVoiceGuidanceService` for ElevenLabs)
- Default voice id: `a0e99841-438c-4a64-b679-ae501e7d6091` (Cartesia "Barbershop Man" — placeholder, swap during testing)
- Failure modes: same null-return contract as existing services

## Cartesia proxy path

`insforge_functions/tts-proxy/index.ts` accepts an optional
`provider: "elevenlabs" | "cartesia"` field in the request body. Default
remains `"elevenlabs"` for back-compat. Cartesia branch reads
`CARTESIA_API_KEY` from env vars.

This means production can adopt Cartesia later by flipping the request body
field — zero client code change needed once the server side is in place.

## Kokoro stub

`KokoroVoiceGuidanceService` ships now with:
- Same constructor shape: `({ required TtsCache cache, String? modelPath })`
- `fetchAudio` returns `null` with a debug log explaining the stub state
- `preloadPhrases` returns 0
- `clearCache` and `cachedEntryCount` delegate to `TtsCache`

The stub lets the dropdown option exist immediately so the wiring is testable
end-to-end. The real ONNX implementation is a separate spec
(`docs/specs/kokoro-on-device-tts.md`) and will require:

1. Add `onnxruntime_v2: ^1.23.2+1` to `pubspec.yaml`
2. Bump `ios/Podfile` to `platform :ios, '16.0'` + `use_frameworks! :linkage => :static`
3. Bump `macos/Podfile` to `platform :osx, '14.0'`
4. Add `-keep class ai.onnxruntime.** { *; }` to `android/app/proguard-rules.pro`
5. Implement `misaki`-equivalent G2P in Dart, OR pre-tokenize the fixed cue
   vocabulary at build time and ship phoneme arrays in `assets/voice_phonemes/`
6. Build a model-fetch service that downloads `model_q8f16.onnx` (86 MB) from
   an Insforge storage bucket on first launch, with sha256 verification
7. Plumb CoreML (iOS) / NNAPI (Android) / DirectML (Windows) execution
   providers via `appendDefaultProviders()`

Until those land, the dropdown shows Kokoro as `(stub — not yet implemented)`.

## Files touched

- **NEW** `lib/features/breathing/data/cartesia_voice_guidance_service.dart`
- **NEW** `lib/features/breathing/data/kokoro_voice_guidance_service.dart`
- `lib/main.dart` — extend debug switch to 4 cases
- `lib/features/settings/presentation/pages/settings_page.dart` — 4 dropdown options
- `insforge_functions/tts-proxy/index.ts` — optional provider field

## Acceptance criteria

1. `flutter analyze` clean.
2. Settings page shows 4 voice provider options on debug builds.
3. Selecting `cartesia` and restarting app produces audible Sonic-3.5 voice
   on the next breath cue (provided `--dart-define=CARTESIA_API_KEY=...`).
4. Selecting `kokoro` does not crash; falls back to silent / text-only as
   `fetchAudio` returns null.
5. Switching providers does not corrupt cached audio for the other providers
   (verified by listening to identical cue under each provider).
6. Existing Piper / ElevenLabs paths unaffected — regression-free.

## Cleanup decision (post-bake-off, separate task)

Once user has run real-cue comparisons for ≥1 week:
- If Kokoro real-impl ships and beats Piper → delete `piper/` (~500 MB),
  `piper.exe` subprocess code, `PiperVoiceGuidanceService`.
- If Cartesia beats ElevenLabs → delete the ElevenLabs branch from
  `tts-proxy/index.ts` and `OwnerVoiceGuidanceService`.

Until then: carry all four. Cost is ~200 lines of Dart + cache disk space.
