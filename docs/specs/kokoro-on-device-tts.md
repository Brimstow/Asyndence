# Kokoro 82M On-Device TTS — Production Spec

**Status:** DRAFT — awaiting architecture sign-off before quest execution
**Created:** Phase 2 prep
**Owner:** PULSE TTS subsystem
**Predecessor:** [`four-way-tts-coexistence.md`](./four-way-tts-coexistence.md)

---

## 1. Why this spec exists

Today PULSE has 4 TTS providers wired up: Piper (local subprocess, desktop only), ElevenLabs (proxy), Cartesia (direct + soon proxy), and Kokoro (stub returning `null`). Cartesia covers all 6 platforms via HTTPS at low cost (~$1/mo per active user with caching). **Kokoro is therefore not on the critical path for shipping.** This spec exists so that *if* one of the three triggers below materializes, we have a pre-validated execution plan ready to drop into quest mode.

### Triggers that promote this from "deferred" to "active"
1. **Offline complaint volume** — paying users report TTS breaking on plane/subway/poor WiFi
2. **Privacy positioning needed** — "100% on-device" becomes a marketing axis (likely on iOS App Store reviews from biohacker segment)
3. **Latency floor hit** — Cartesia ~90ms TTFB + 200-400ms RTT becomes audibly out of sync with breathing cadence on slow networks

Until one of those is real and measurable, **leave Kokoro as the stub**.

---

## 2. Goal & non-goals

**Goal:** Replace [`KokoroVoiceGuidanceService`](../../lib/features/breathing/data/kokoro_voice_guidance_service.dart) stub with a working ONNX-based on-device TTS implementation that:
- Runs on Windows, macOS, Linux, iOS, Android (5 platforms — web excluded)
- Generates English speech using Kokoro 82M v1.0 ONNX model
- Returns 24kHz PCM WAV bytes compatible with existing [`flutter_soloud`](../../lib/features/breathing/data/services/soloud_cue_service.dart) playback
- Time-to-first-audio ≤ 500ms after warmup (cold start ≤ 8s acceptable on first session)
- Total disk footprint ≤ 100MB on mobile, ≤ 200MB on desktop
- No additional API keys or network calls during inference (download only on first run)

**Non-goals:**
- Web platform support (ONNX WASM runtime is too heavy)
- Streaming audio output (full-utterance synthesis is fine for breathing cues ≤ 10s)
- Voice cloning, fine-tuning, or training
- Multi-language support beyond English (Kokoro v1.0 supports more, but PULSE is English-only)
- Replacing Cartesia (Kokoro is the *free/offline tier*, Cartesia stays as premium cloud)

---

## 3. Architecture decisions to lock

Each fork below has a recommendation. **User must sign off (or override) before quest execution.**

### 3.1 G2P engine (text → ARPAbet phonemes)

| Option | Pros | Cons | Files affected |
|---|---|---|---|
| **A. espeak-ng via Dart FFI** ⭐ recommended | Already have espeak-ng binaries at [`piper/piper/espeak-ng-data/`](../../piper/piper/espeak-ng-data/); ~2-5MB native | New FFI bindings layer; Android needs prebuilt `.so` per ABI | +1 new pkg `dart_espeak_ng` or custom FFI; native binaries per platform |
| B. Misaki Dart port | Zero native deps; pure Dart | Doesn't exist — would need to write from Python source (~3k LOC, 2-3 weeks) | New `lib/features/breathing/data/g2p/` package |
| C. Server-side phonemizer | No client work | Defeats "on-device" promise — kills primary reason for Kokoro existing | Skip — does not satisfy goal |

**Recommendation: A.** You already have espeak-ng working for Piper on desktop, and ports exist for mobile (e.g., [`flutter_tts`](https://pub.dev/packages/flutter_tts) bundles it on iOS/Android).

**Open question for user:** Are you willing to bundle ~5-15MB of espeak-ng native binaries per platform?

### 3.2 ONNX runtime package

| Option | Pros | Cons |
|---|---|---|
| **A. `onnxruntime_v2: ^1.23.2+1`** ⭐ recommended | Active, supports CoreML/NNAPI/DirectML EPs, Flutter 3.x compatible | Larger native dep (~25MB per platform) |
| B. `flutter_onnxruntime` | Smaller | Older, CPU-only on most platforms |
| C. Direct FFI to ORT C API | Smallest | ~1k LOC of Dart bindings; maintenance burden |

**Recommendation: A.** EP acceleration matters — fp16 model on CoreML is ~3-4x faster than CPU on iPhone.

### 3.3 Model variant per platform

| Platform | Variant | Size | Why |
|---|---|---|---|
| iOS / Android | `kokoro-v1_0.q8f16.onnx` | 86 MB | Smallest viable; CoreML/NNAPI accept q8 weights |
| macOS / Windows / Linux | `kokoro-v1_0.fp16.onnx` | 163 MB | Better quality, plenty of disk |

**Open question:** Acceptable to ship two variants and pick at runtime by platform? Or unify on q8f16 everywhere to simplify?

### 3.4 Voice embedding strategy

Kokoro v1.0 ships 54 voices as separate `.bin` embeddings (~512KB each, 28MB total).

| Option | Pros | Cons |
|---|---|---|
| **A. Bundle 1 default voice + lazy-download others** ⭐ recommended | App stays small | Network needed for voice swap |
| B. Bundle all 54 in app | Pure offline once installed | +28MB IPA/APK |
| C. All voices download on first run | Smallest install | First launch needs network |

**Recommendation: A.** Default to one calm voice (`af_bella` or similar — to be evaluated). Voice swap UI in settings triggers per-voice download.

### 3.5 Model hosting

| Option | Pros | Cons |
|---|---|---|
| **A. InsForge storage bucket** ⭐ recommended | You already have InsForge; auth-gated; signed URLs | InsForge bandwidth costs |
| B. GitHub release assets | Free, predictable | Public; rate limits; not auth-gated |
| C. HuggingFace Hub direct | Authoritative source; free | No auth; rate limits |

**Recommendation: A.** Bucket name: `tts-models`. Anonymous read for paid tier; RLS-gated for entitlement check.

### 3.6 Mobile platform floor

| Platform | Floor | Why |
|---|---|---|
| iOS | 16.0 | CoreML EP requires iOS 16+ for fp16/q8 ops |
| macOS | 14.0 | Same CoreML constraint |
| Android | API 26 (8.0) | NNAPI EP fully stabilized; pre-26 falls back to CPU which is too slow |

**Open question:** Bumping Android floor from current minSdk (likely 21) to 26 cuts ~5% of devices per StatCounter. Acceptable?

### 3.7 Cold-start strategy

| Option | UX |
|---|---|
| **A. Pre-warm in background on app start** ⭐ recommended | First TTS call is fast; ~3-5s of CPU on launch |
| B. Lazy-load on first call | Visible 3-8s pause when user starts breathing |
| C. Progress UI with "Preparing voice…" overlay | Honest but adds a screen |

**Recommendation: A.** Run model load in an isolate during the existing splash/init phase.

### 3.8 Text-only fallback

If Kokoro fails (download error, OOM, model corrupt) → **fall back to existing text-only breathing cues silently**. Match `VoiceGuidanceService.fetchAudio` returning `null` semantics; UI already handles this for Piper failures.

---

## 4. Quest-ready execution phases

Each phase is a self-contained quest task with clear acceptance.

### Phase K-1 — Native dependency setup
**Files:**
- [`pubspec.yaml`](../../pubspec.yaml) — add `onnxruntime_v2: ^1.23.2+1`, espeak-ng FFI package
- [`ios/Podfile`](../../ios/Podfile) — bump platform to 16.0
- [`macos/Podfile`](../../macos/Podfile) — bump platform to 14.0
- [`android/app/build.gradle.kts`](../../android/app/build.gradle.kts) — minSdk 26, ndk version, proguard rules
- [`windows/CMakeLists.txt`](../../windows/CMakeLists.txt) — verify DirectML provider links
- [`linux/CMakeLists.txt`](../../linux/CMakeLists.txt) — verify CPU provider links

**Acceptance:** `B:\flutter\bin\flutter.bat build apk --debug` and equivalents succeed on all 5 platforms with onnxruntime_v2 linked.

### Phase K-2 — G2P pipeline (text → phonemes)
**Files (new):**
- `lib/features/breathing/data/tts/g2p/espeak_ng_g2p.dart` — Dart wrapper around espeak-ng
- `lib/features/breathing/data/tts/g2p/g2p_service.dart` — interface
- Native binaries: `assets/espeak/<platform>/`

**Acceptance:** Unit test: `g2p.phonemize("Inhale slowly") == [list of ARPAbet token IDs]` matches Python misaki output.

### Phase K-3 — Model download service
**Files (new):**
- `lib/features/breathing/data/tts/kokoro_model_downloader.dart` — fetch from InsForge bucket, SHA-256 verify, write to `path_provider`'s `getApplicationSupportDirectory`
- `lib/features/breathing/presentation/widgets/voice_download_progress.dart` — progress UI in Settings

**InsForge ops:**
- Create bucket `tts-models` via [`insforge-cli`](../../README.md): `insforge-cli storage create tts-models --public-read=auth`
- Upload `kokoro-v1_0.q8f16.onnx` (mobile), `kokoro-v1_0.fp16.onnx` (desktop), `voices/af_bella.bin`
- Set RLS: read allowed for `tier IN ('free','pro','bio')` (Kokoro is the *free* tier, so all users)

**Acceptance:** First-run download completes with progress UI; subsequent launches use cached file; checksum mismatch triggers re-download.

### Phase K-4 — ONNX inference engine
**Files (new):**
- `lib/features/breathing/data/tts/kokoro_session.dart` — wraps `OrtSession`, handles tensor I/O, voice embedding loading, provider selection (CoreML/NNAPI/DirectML/CPU)
- `lib/features/breathing/data/tts/kokoro_audio_decoder.dart` — float32 → PCM16 → WAV bytes

**Acceptance:** Integration test: session.synthesize(phonemes, "af_bella") returns non-empty WAV bytes; bytes play through flutter_soloud and produce intelligible speech.

### Phase K-5 — Promote stub to real implementation
**Files:**
- [`lib/features/breathing/data/kokoro_voice_guidance_service.dart`](../../lib/features/breathing/data/kokoro_voice_guidance_service.dart) — replace stub body with real pipeline (G2P → ONNX → decode → cache)

**Acceptance:** Toggle to "kokoro" in debug TTS dropdown → breathing session uses on-device voice with no network calls.

### Phase K-6 — Pre-warm on app start
**Files:**
- [`lib/main.dart`](../../lib/main.dart) — kick off model load in isolate during init
- New: `lib/features/breathing/application/kokoro_warmup_provider.dart`

**Acceptance:** First TTS call after app launch is < 500ms TTFB.

### Phase K-7 — Settings: voice picker UI
**Files:**
- [`lib/features/settings/presentation/pages/settings_page.dart`](../../lib/features/settings/presentation/pages/settings_page.dart) — add voice dropdown when `ttsProvider == 'kokoro'`
- Trigger lazy download on voice change

**Acceptance:** User can pick from 5 default voices; non-default voices download on first selection.

### Phase K-8 — Production gating
**Files:**
- [`lib/main.dart`](../../lib/main.dart) — make Kokoro available in `else` (release) branch as a real choice, not just debug
- Update tier-gating: free tier gets Kokoro by default; bio/pro can opt into Cartesia

**Acceptance:** Release build with `ttsProvider=kokoro` works end-to-end with no debug-only paths.

---

## 5. Out-of-scope (explicit non-work)

- Replacing Piper subprocess on desktop (Piper stays as the desktop quick-win until Kokoro phase 5 ships)
- Replacing Cartesia (Kokoro is *additive*, not a replacement)
- Custom voice training / cloning
- Streaming TTS output mid-utterance
- Web platform support
- Languages other than English

---

## 6. Risks & mitigations

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| espeak-ng FFI binding complexity blows up scope | Medium | 1-2 wk slip | Spike Phase K-2 first, abort to misaki port if needed |
| iOS App Store rejects 86MB+ on-device model | Low | Ship blocker | Use App Thinning + on-demand resources for model download |
| Android NNAPI EP unstable on some OEM devices | Medium | Fallback to CPU = slow | Detect & fall back gracefully; log to Crashlytics |
| InsForge bandwidth costs balloon if 86MB downloaded by every user | Medium | $$$ | Cache CDN in front, or move to GitHub Releases |
| Cold-start CPU spike on launch hurts perceived perf | Low | UX | Defer warmup until after first frame; or trigger on first navigation to breathing screen |

---

## 7. Acceptance criteria for spec sign-off

User must respond yes/no to each before quest execution:
1. ☐ G2P engine: espeak-ng FFI, OK to bundle ~5-15MB native binaries per platform?
2. ☐ Mobile platform floors: iOS 16, macOS 14, Android 26 — acceptable?
3. ☐ Two model variants (q8f16 mobile, fp16 desktop) — OK or unify on q8f16?
4. ☐ Voice strategy: bundle 1 default + lazy-download others — OK?
5. ☐ Model hosting: InsForge `tts-models` bucket — OK?
6. ☐ Cold-start: pre-warm in isolate on launch — OK?
7. ☐ Free-tier default: Kokoro on mobile, Piper on desktop — OK?

When all 7 are confirmed, this spec promotes to ACTIVE and quest tasks K-1 through K-8 become executable.

---

## 8. References

- Kokoro 82M v1.0 model card: https://huggingface.co/hexgrad/Kokoro-82M
- ONNX export discussion: https://github.com/thewh1teagle/kokoro-onnx
- onnxruntime_v2 Flutter: https://pub.dev/packages/onnxruntime_v2
- Misaki (Python G2P): https://github.com/hexgrad/misaki
- espeak-ng: already vendored at [`piper/piper/espeak-ng-data/`](../../piper/piper/espeak-ng-data/)
- Predecessor spec: [`four-way-tts-coexistence.md`](./four-way-tts-coexistence.md)
