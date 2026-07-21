# Wind-Down & Ramp-Up Voice Commentary — Research-Backed Copy

**Status:** Spec / copy library. Not yet wired.
**Owner:** Designer-engineer.
**Related:** [`docs/specs/d3-breathing-recovery.md`](./d3-breathing-recovery.md), [`docs/specs/four-way-tts-coexistence.md`](./four-way-tts-coexistence.md), [`lib/features/breathing/application/breathing_notifier.dart`](../../lib/features/breathing/application/breathing_notifier.dart) (`_voicePhrases`).

---

## 1. Why this exists

The structured-break flow is `Focus → Wind-Down (120 s) → Breathing → Ramp-Up (60 s) → Focus`. Today only the breathing phase has voice commentary (`Breathe in / Hold / Breathe out / Well done`). The wind-down and ramp-up windows have a passive border glow and silence — which the literature says is the wrong choice when the goal is parasympathetic transition.

Three findings from the research (sources at the bottom) drive this spec:

1. **Voice guidance beats visual for subjective calm.** Moraveji et al., *You can't force calm* (UIST'12). Visual guides drove more respiratory change but less felt calm — visual recruits effort. Voice with silence between cues maps directly onto breath.
2. **The verbal close-out is the cognitive payload, not the breathing.** Sophie Leroy's attention-residue work + Bluma Zeigarnik's open-loop tension. Brainjet's *State Shift Reset* prescribes the close-out phrase spoken aloud — silent thinking is measurably weaker.
3. **Cognitive-stress recovery is fast and transient; physical-stress recovery is sustained.** *Light-guided resonant breathing* study, Nature Sci Reports 2025. PULSE users come off cognitive load, so wind-down should front-load the PNS shift, not spread it evenly.
4. **Sport-psych pre-performance routines must be short (5–15 s), punctual, and immediate to the performance moment** — Orbach & Blumenstein 2022; JSCR sprint study (effects decay with elapsed time). Validates firing Layer C at T−5 s exactly, not earlier. Also: **external focus of attention beats internal during pre-performance** (NSCA sprint cues review) — so the ramp-up's B and C layers must be external/goal-oriented, not somatic, to avoid the choking pattern. The A layer can stay internal for re-anchoring; the pivot to external happens at B.

---

## 2. Structural template (universal)

Every window has three layered cues. Two motif phrases recur across all tones:

- **Cold-open (Layer A):** _"Now... let's wind down."_ / _"Now... let's ramp up."_ — the unmistakable phase-flip signal. Always the first thing the user hears when entering a window, regardless of tone.
- **Hand-off (Wind-down Layer C):** _"Let the exhale lead."_ — the universal bridge into the breathing pattern.

| Window | Layer | Trigger | Function |
|---|---|---|---|
| Wind-Down | **A. Open** | T = 0 (entering wind-down) | Close the work loop verbally |
| Wind-Down | **B. Settle** | T ≈ window/2 | Somatic descent — jaw, shoulders, gaze |
| Wind-Down | **C. Hand-off** | T = window − 5 s | Permission cue into the breath |
| Breathing | (existing per-phase cues) | Phase transitions | Inhale / Hold / Exhale / Well done |
| Ramp-Up | **A. Re-anchor** | T = 0 (entering ramp-up) | Return to physical body |
| Ramp-Up | **B. Re-orient** | T ≈ window/2 | Sensory widening — sound, room |
| Ramp-Up | **C. Prime** | T = window − 5 s | Implementation intention out loud |

At default settings (120 s wind-down, 60 s ramp-up), this gives **6 spoken lines per cycle** — sparse enough to never feel like a podcast, dense enough to scaffold the transition.

But the user can drag wind-down 0–300 s and ramp-up 0–180 s. The cue plan must adapt at runtime. The full algorithm is in **§4.8 (Time-constraint algorithm)**; the short version:

- Wind-down priority: **A > C > B** — the close-out is the cognitive payload (Leroy / Brainjet).
- Ramp-up priority: **C > A > B** — the Prime layer is the activation moment, which decays with elapsed time (JSCR sprint study).
- If the window is too short to fit a layer with required silence around it, that layer is dropped.
- If the window is too short for even one line + tail, no voice fires for that window (visual cue still plays).

---

## 3. Copy library

Three tones. The user picks one in Settings; default is **Coach**. Each line is 1–2 sentences, target ~3–8 seconds spoken at the existing Piper `lengthScale: 1.1`.

### 3.1 Wind-Down

#### Tone: Clinical (neuroscience-grounded)

| Layer | Phrase |
|---|---|
| A. Open | Now... let's wind down. The focus block is closing — your prefrontal cortex has earned a downshift. |
| B. Settle | Soften your jaw and unclench your hands. The vagus nerve responds to the muscles of the face first. |
| C. Hand-off | Let the exhale lead now. Slowing the breath below six per minute hands the autonomic system to your parasympathetic branch. |

#### Tone: Coach (performance, default)

| Layer | Phrase |
|---|---|
| A. Open | Now... let's wind down. That block is done — step out of the work, you don't need to carry it into the break. |
| B. Settle | Drop your shoulders. Unclench your jaw. The body has to settle before the breath will. |
| C. Hand-off | Let the exhale lead. The breathing pattern starts in five seconds. |

#### Tone: Calm (mindfulness)

| Layer | Phrase |
|---|---|
| A. Open | Now... let's wind down. The work is finished for now — let the screen fall away and notice you're still here. |
| B. Settle | Soften your gaze. Feel the weight of your body where it touches the chair. |
| C. Hand-off | Let the exhale lead. The breath will take it from here. |

### 3.2 Ramp-Up

#### Tone: Clinical

| Layer | Phrase |
|---|---|
| A. Re-anchor | Now... let's ramp up. The breath cycle is complete — heart rate variability is elevated, and that recovery carries into the next block. |
| B. Re-orient | Notice the room around you. Widen your visual field; ambient awareness primes attentional readiness. |
| C. Prime | Name the single next action out loud or in your head, then begin. Implementation intentions roughly double follow-through. |

#### Tone: Coach (default)

| Layer | Phrase |
|---|---|
| A. Re-anchor | Now... let's ramp up. Breathing is done — feel your feet on the floor and your hands where they are. |
| B. Re-orient | Open your eyes wider. Look at the screen, the room, the light. Come back into the space. |
| C. Prime | Say the next thing you'll work on, out loud. Then go. |

#### Tone: Calm

| Layer | Phrase |
|---|---|
| A. Re-anchor | Now... let's ramp up. The breath is complete — let your awareness return to the body: feet, hands, the chair. |
| B. Re-orient | Listen to the room. The sounds, the light, the space you're in. |
| C. Prime | When you're ready, name what you'll do next, and begin. |

---

## 4. Implementation notes (handoff to engineering)

### 4.1 Where the cues fire

`lib/features/timer/application/timer_notifier.dart` already drives the structured-break state machine through `BreakPhase` (`windDown → breathing → rampUp → freeBreak`). Voice cues mount on three signals:

- **Layer A** — fire on phase enter (`previousPhase != currentPhase` for wind-down or ramp-up).
- **Layer B** — fire when remaining time crosses `phaseDurationSeconds / 2`. Drop if the phase is < 30 s.
- **Layer C** — fire when remaining time reaches **5 seconds**, so the line finishes by the boundary.

### 4.2 Reuse the existing voice path

Don't build a new pipeline. The breathing flow already has:

- `VoiceGuidanceService` (Cartesia / Piper / Kokoro / ElevenLabs) — proxy-routed in production.
- `TtsCache` for byte caching.
- `AudioCueService.playBytes(Uint8List)` for playback.
- `_maybePreloadVoicePhrases` pattern in [breathing_notifier.dart](../../lib/features/breathing/application/breathing_notifier.dart) — call once on `_autoStartBreathing`'s parent transition (focus → windDown) and pass all six phrases for the active tone.

### 4.3 Settings surface

Add to [`UserSettings`](../../lib/features/settings/domain/entities/user_settings.dart) (Freezed — requires `build_runner`):

```dart
@Default('coach') String breakCommentaryTone   // 'clinical' | 'coach' | 'calm'
@Default(true)    bool breakCommentaryEnabled
```

In [`settings_page.dart`](../../lib/features/settings/presentation/pages/settings_page.dart), under the existing Break Mode block:

- Toggle: *Voice commentary during breaks* (gates everything).
- Dropdown: *Commentary tone* — Coach / Calm / Clinical.

When `breakCommentaryEnabled = false` or `windDownSeconds = 0` / `rampUpSeconds = 0` for that respective window, the cues for that window do not fire.

### 4.4 Centralization (DRY)

All copy lives in one constant map keyed by `(BreakPhase, Layer, Tone)`. One file, no duplicates:
`lib/features/breathing/data/break_commentary_phrases.dart`

This is the canonical source — never inline these strings in widgets or notifiers.

### 4.5 Tier gating

Voice commentary is a TTS feature. Same `FeatureFlag.breathingExercises` gate as existing voice guidance — Bio tier only. Free / Pro tiers see the visual border glow but no voice.

### 4.6 Test coverage (per `.agents/testing.md`)

- Unit: phrase map is exhaustive across `(phase × layer × tone)` — no missing combos.
- Widget: settings toggle round-trips through Hive.
- Notifier: cues fire at A (enter), B (mid), C (T−5 s). Cues skip when phase < 30 s for B. Cues never fire when commentary toggle is off.

### 4.7 Acceptance — verify before merge

1. Phrases preload during focus phase (cache warm by the time wind-down enters).
2. No phrase leaks into idle / focusing / breakTime-free states.
3. Spoken duration of every phrase is ≤ 10 seconds at lengthScale 1.1 (Layer A is wider because it carries the cold-open motif; B and C still target ≤ 8 s).
4. Toggling tone in settings mid-cycle does not cut off an in-flight phrase but next phrase uses the new tone.
5. Layer A always opens with the kickoff motif ("Now... let's wind down." / "Now... let's ramp up.") regardless of tone.

### 4.8 Time-constraint algorithm (variable-window scheduling)

Users can drag the wind-down (0–300 s) and ramp-up (0–180 s) sliders. Voice cues must adapt without overlapping each other, without spilling past the window boundary, and without compressing the silence the literature requires between lines.

**Constants (all in seconds):**

```
MIN_GAP    = 4   // minimum silence between cues (Moraveji "You can't force calm" + Stanford "Just Breathe")
TAIL       = 1   // C must finish at least 1 s before the window boundary so it doesn't bleed into the next phase
```

**Per-phrase data — store next to the copy in `break_commentary_phrases.dart`:**

Each phrase entry carries an `estimatedSeconds` (rounded up). On first generation the audio file's actual duration is read and cached; the constant is the bootstrap value when the cache is empty. Approximate values from word count at Piper `lengthScale: 1.1` (~150 wpm):

| Tone | windDown.A | windDown.B | windDown.C | rampUp.A | rampUp.B | rampUp.C |
|---|---|---|---|---|---|---|
| Coach | 7 | 5 | 4 | 6 | 4 | 4 |
| Calm | 6 | 4 | 3 | 6 | 3 | 4 |
| Clinical | 9 | 7 | 8 | 9 | 6 | 7 |

_(Layer A includes ≈2 s for the "Now... let's wind down." / "Now... let's ramp up." prefix.)_

**Tier thresholds for window of duration `W`:**

```
THREE_LAYER_MIN = aSec + MIN_GAP + bSec + MIN_GAP + cSec + TAIL
TWO_LAYER_MIN   = aSec + MIN_GAP + cSec + TAIL
ONE_LAYER_MIN   = priorityLayerSec + TAIL
```

**Decision (executed every time the phase starts, for that specific tone):**

```dart
if (W >= THREE_LAYER_MIN) {
  schedule(A, t: 0);
  schedule(C, t: W - cSec - TAIL);
  // B sits in the middle of the silence between A's end and C's start
  final silenceWindow = (W - cSec - TAIL) - aSec;
  schedule(B, t: aSec + (silenceWindow - bSec) / 2);
} else if (W >= TWO_LAYER_MIN) {
  schedule(A, t: 0);
  schedule(C, t: W - cSec - TAIL);
} else if (W >= ONE_LAYER_MIN) {
  // Wind-down keeps A (close-out is the payload).
  // Ramp-up keeps C (Prime is the activation moment that decays with time).
  if (phase == BreakPhase.windDown) schedule(A, t: 0);
  else                              schedule(C, t: W - cSec - TAIL);
} else {
  // Window too short to speak anything. Visual cue still plays.
}
```

**Worked thresholds (rounded up):**

| Tone | Window | 1-layer min | 2-layer min | 3-layer min |
|---|---|---|---|---|
| Coach | wind-down | 8 s | 16 s | 25 s |
| Coach | ramp-up | 5 s | 15 s | 23 s |
| Calm | wind-down | 7 s | 14 s | 21 s |
| Calm | ramp-up | 5 s | 15 s | 22 s |
| Clinical | wind-down | 10 s | 22 s | 33 s |
| Clinical | ramp-up | 8 s | 22 s | 32 s |

_(Wind-down 1-layer min = aSec + TAIL because A is the survivor; ramp-up 1-layer min = cSec + TAIL because C is the survivor.)_

**Worked plan at common user settings (Coach default):**

| Window | Setting (s) | Tier | Cues fired | Schedule |
|---|---|---|---|---|
| Wind-down | 0 | off | — | silent |
| Wind-down | 7 | sub-min | — | silent |
| Wind-down | 30 | 3 | A, B, C | A@0, B@13, C@25 |
| Wind-down | 60 | 3 | A, B, C | A@0, B@26, C@55 |
| Wind-down | 120 (default) | 3 | A, B, C | A@0, B@56, C@115 |
| Wind-down | 300 | 3 | A, B, C | A@0, B@146, C@295 |
| Ramp-up | 0 | off | — | silent |
| Ramp-up | 10 | 1 | C only | C@5 |
| Ramp-up | 20 | 2 | A, C | A@0, C@15 |
| Ramp-up | 60 (default) | 3 | A, B, C | A@0, B@26, C@55 |
| Ramp-up | 180 | 3 | A, B, C | A@0, B@86, C@175 |

**Pause / skip / reset behavior:**

- On `BreathingEvent.pause` mid-window: any unfired scheduled cue is held; the elapsed-time clock pauses; on resume the schedule re-anchors against the new wall-clock.
- On `BreathingEvent.skipPhase` or `stop`: cancel all pending cues for the current phase and stop any in-flight playback. Don't try to fire C at the boundary if the user already skipped past it.
- On user dragging the window slider mid-session: ignore. Slider changes only take effect on the next cycle. (Recomputing schedules during an active window invites overlaps.)

**Test cases:**

- Window = `THREE_LAYER_MIN - 1`: drops to 2-layer.
- Window = `TWO_LAYER_MIN - 1`: drops to 1-layer.
- Window = `ONE_LAYER_MIN - 1`: silent.
- Window = exactly `THREE_LAYER_MIN`: fires 3 layers with zero slack on both ends.
- Wind-down 1-layer fires A; ramp-up 1-layer fires C — priority swap is asserted.
- Skip mid-window cancels all pending cues with no audio leaking into the next phase.

---

## 5. Sources

- Moraveji, Olson, Nguyen, Saadat. *You can't force calm: designing and evaluating respiratory regulating interfaces for calming technology.* UIST '12. https://dl.acm.org/doi/10.1145/2380296.2380326
- Paredes et al. *Just Breathe: In-Car Interventions for Guided Slow Breathing.* Stanford Pervasive Wellbeing Tech. https://med.stanford.edu/content/dam/sm/pervasivewellbeingtech/documents/JustBreathe.pdf
- *Effectiveness of Just-in-Time Adaptive Interventions for Reducing Stress and Stabilizing Cardiac Autonomic Function.* JMIR 2025. https://www.jmir.org/2025/1/e69582
- Bonomini et al. *The Effect of Breath Pacing on Task Switching and Working Memory.* CONICET preprint.
- *Light-guided resonant breathing enhances psychophysiological stress recovery in a simulated office environment.* Scientific Reports, Nature, 2025. https://preview-www.nature.com/articles/s41598-025-24813-y
- Brainjet, *State Shift Reset.* https://brainjet.me/practices/state-shift-reset/
- Unplug.live, *Songwriting Secrets for Guided Meditation Hosts.* https://unplug.live/songwriting-secrets-for-guided-meditation-hosts-borrowing-ba
- StudioAnya, *How To Transition Back After Meditation.* https://studioanya.com/how-to-transition-back-after-meditation/
- Goalsandprogress.com, *Focus Rituals for Work Transitions.* / *Focus Recovery After Interruptions: 3-Phase Protocol.*
- Neurosity, *Best Techniques to Regain Flow After Interruptions.* https://neurosity.co/guides/best-techniques-flow-after-interruptions
- Hapday, *10-Min Meditation Reset.* https://hapday.app/en/time-frame-solution-10-min-meditation-reset/
- Yoga Medicine, *Yoga Nidra Manual 2026.* https://yogamedicine.com/wp-content/uploads/2026/01/YM-Yoga-Nidra-Manual-2026.pdf
- Satyananda, *Yoga Nidra* — rotation-of-consciousness opening/closing template.
- Leroy, S. *Why is it so hard to do my work? The challenge of attention residue.* (cited in transition-ritual literature.)
- Gollwitzer & Sheeran, *Implementation intentions and goal achievement: A meta-analysis.* (cited; d ≈ 0.65 effect on follow-through.)
- Orbach, I. & Blumenstein, B. *Preparatory routines for emotional regulation in performance enhancement.* Frontiers in Psychology, 2022. https://www.frontiersin.org/articles/10.3389/fpsyg.2022.948512/pdf
- *Time Interval Moderates the Relationship Between Psyching-up and Actual Sprint Performance.* Journal of Strength & Conditioning Research. https://journals.lww.com/nsca-jscr/fulltext/2014/11000/time_interval_moderates_the_relationship_between.29.aspx
- Abdoli, B. et al. *Mind and body: Psychophysiological profiles of instructional and motivational self-talk.* Psychophysiology. https://onlinelibrary.wiley.com/doi/10.1111/psyp.13586
- Essex Research Repository. *The Effects of Psyching-Up on Maximal Force Production: A Systematic Review.* https://repository.essex.ac.uk/36831/
- Van Raalte, J. L., Brewer, B. W., Cornelius, A. E., Keeler, M., & Gudjenov, C. *Effects of a Mental Warmup on the Workout Readiness and Stress of College Student Exercisers.* JFMK 2019.
- NSCA. *Coaching Instructions and Cues for Enhancing Sprint Performance.* https://www.nsca.com/contentassets/149a04fefb5340d4914290480580b1d6/coaching-instructions-and-cues-for-enhancing-sprint-performance.pdf
