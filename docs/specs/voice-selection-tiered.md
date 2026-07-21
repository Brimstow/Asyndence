# Tiered Voice Selection — Spec

**Status:** Draft, ready for implementation
**Owner:** Engineering
**Last updated:** 2026-05-25
**Estimated effort:** ~2 hours (one focused session)

---

## Goal

Let users pick the voice that reads their breath cues, with a curated catalog of **10 voices** gated by `ProductTier` so voice variety becomes a tangible upgrade incentive (free → pro → bio).

The current default voice (Victoria — British) was set in code; this spec turns voice into a per-user setting persisted in `UserSettings`, surfaced via a dropdown in `SettingsPage`, and enforced by the existing tier system.

---

## Why this is "right" instead of hardcoded

- Voice is a taste preference — different users want different voices. One default cannot serve everyone.
- The TTS proxy already accepts `voiceId` per-request (`body.voiceId || CARTESIA_DEFAULT_VOICE_ID`). The data path is wired; only persistence + UI are missing.
- `voiceGuidance` is already gated to `ProductTier.bio`, so any user reaching the dropdown is already a paying user. Adding *premium voices within the paid tier* is pure upcharge surface — no new gate logic, just filtered list rendering.

---

## Voice catalog (10 voices)

All IDs verified against the user's Cartesia account on 2026-05-25 via `GET /voices/`.

| # | Display name              | Voice ID                                | Accent  | Gender | Tier  | Why this voice |
|---|---------------------------|-----------------------------------------|---------|--------|-------|----------------|
| 1 | Casper — Gentle Narrator  | `4f7f1324-1853-48a6-b294-4e78e8036a83` | en-US   | M      | free  | Soft, default-friendly male. |
| 2 | Skylar — Friendly Guide   | `db6b0ed5-d5d3-463d-ae85-518a07d3c2b4` | en-US   | F      | free  | Bright, approachable female. |
| 3 | Victoria — Refined Coord. | `dc30854e-e398-4579-9dc8-16f6cb2c19b9` | en-GB   | F      | pro   | ⭐ Crisp, professional British female. Current code default. |
| 4 | George — Composed         | `4bc3cb8c-adb9-4bb8-b5d5-cbbef950b991` | en-GB   | M      | pro   | Steady British male. |
| 5 | Brooke — Big Sister       | `e07c00bc-4134-4eae-9ea4-1a55fb45746b` | en-US   | F      | pro   | Warm, conversational. |
| 6 | Theo — Modern Narrator    | `79f8b5fb-2cc8-479a-80df-29f7a7cf1a3e` | en-US   | M      | pro   | Polished American male. |
| 7 | Grace — Helpful Hand      | `a4a16c5e-5902-4732-b9b6-2a48efd2e11b` | en-US   | F      | pro   | Reassuring, even-toned. |
| 8 | Jacqueline — Reassuring   | `9626c31c-bec5-4cca-baa8-f8ba9e84c8bc` | en-US   | F      | bio   | Therapy/recovery-grade calm. |
| 9 | Toby — Genuine Guide      | `3d5ce2fb-e56c-42f0-9ed9-4662484063b4` | en-GB   | M      | bio   | Warm, conversational British male. |
| 10| Alistair — Sophisticated  | `c8f7835e-28a3-4f0c-80d7-c1302ac62aae` | en-GB   | M      | bio   | Sophisticated, steady British male. |

**Distribution:** 5F / 5M • 5 en-US / 5 en-GB • 2 free / 5 pro / 3 bio.

**Default voice** (when `voiceId` is null in settings): `4f7f1324-...` (Casper) on free, `dc30854e-...` (Victoria) on pro+.

---

## Architecture

```
┌──────────────────────────────┐
│ SettingsPage                 │
│   VoicePickerDropdown        │  ← reads userSettings.voiceId
└──────────────┬───────────────┘
               │ updateVoiceId(...)
               ▼
┌──────────────────────────────┐
│ SettingsNotifier             │  ← persists to SharedPreferences
└──────────────┬───────────────┘
               │ rebuilds
               ▼
┌──────────────────────────────┐
│ voiceGuidanceServiceProvider │  ← reads voiceId, constructs service
└──────────────┬───────────────┘
               │
               ▼
┌──────────────────────────────┐
│ CartesiaVoiceGuidanceService │  ← passes voiceId per-request
│   _voiceId = settings.voiceId│
└──────────────────────────────┘
```

---

## Data model changes

### 1. New file — `lib/features/breathing/domain/entities/voice_option.dart`

```dart
import 'package:pulse/core/domain/entitlement/product_tier.dart';

class VoiceOption {
  const VoiceOption({
    required this.id,
    required this.displayName,
    required this.description,
    required this.accent,
    required this.gender,
    required this.tier,
  });

  final String id;
  final String displayName;
  final String description;
  final String accent;   // 'en-US' | 'en-GB'
  final String gender;   // 'feminine' | 'masculine'
  final ProductTier tier;
}
```

### 2. New file — `lib/features/breathing/domain/voice_catalog.dart`

```dart
class VoiceCatalog {
  static const List<VoiceOption> all = [
    VoiceOption(
      id: '4f7f1324-1853-48a6-b294-4e78e8036a83',
      displayName: 'Casper — Gentle Narrator',
      description: 'Soft American male, easy to listen to.',
      accent: 'en-US', gender: 'masculine',
      tier: ProductTier.free,
    ),
    VoiceOption(
      id: 'db6b0ed5-d5d3-463d-ae85-518a07d3c2b4',
      displayName: 'Skylar — Friendly Guide',
      description: 'Bright, approachable American female.',
      accent: 'en-US', gender: 'feminine',
      tier: ProductTier.free,
    ),
    // ... 8 more entries (see catalog table above)
  ];

  static VoiceOption byId(String id) =>
      all.firstWhere((v) => v.id == id, orElse: () => all.first);

  static List<VoiceOption> availableFor(ProductTier tier) =>
      all.where((v) => tier.includes(v.tier)).toList();

  static List<VoiceOption> lockedFor(ProductTier tier) =>
      all.where((v) => !tier.includes(v.tier)).toList();
}
```

### 3. `UserSettings` field addition

In [`lib/features/settings/domain/entities/user_settings.dart`](file:///b:/Ultradian_timer/lib/features/settings/domain/entities/user_settings.dart):

```dart
// Selected voice for breath-cue TTS. Null = use tier-appropriate default.
@Default(null) String? voiceId,
```

Then run:
```powershell
B:\flutter\bin\dart.bat run build_runner build --delete-conflicting-outputs
```

### 4. `SettingsNotifier` mutator

In [`lib/features/settings/application/settings_notifier.dart`](file:///b:/Ultradian_timer/lib/features/settings/application/settings_notifier.dart):

```dart
Future<void> updateVoiceId(String? voiceId) async {
  final current = state.valueOrNull ?? const UserSettings();
  final updated = current.copyWith(voiceId: voiceId);
  await _persist(updated);
}
```

---

## Provider wiring

### Modify `voiceGuidanceServiceProvider`

The provider must `watch` user settings and rebuild when `voiceId` changes.

```dart
final voiceGuidanceServiceProvider = Provider<VoiceGuidanceService>((ref) {
  final settings = ref.watch(settingsNotifierProvider).valueOrNull;
  final tier = ref.watch(currentTierProvider);
  final selectedVoiceId = settings?.voiceId
      ?? _defaultVoiceForTier(tier);

  // ... existing provider lookup logic ...
  return CartesiaVoiceGuidanceService(
    httpClient: httpClient,
    cache: cache,
    voiceId: selectedVoiceId,
  );
});

String _defaultVoiceForTier(ProductTier tier) =>
    tier == ProductTier.free
      ? '4f7f1324-1853-48a6-b294-4e78e8036a83' // Casper (free)
      : 'dc30854e-e398-4579-9dc8-16f6cb2c19b9'; // Victoria (pro+)
```

---

## Cache strategy

The current cache prefix `cartesia-mp3-victoria:` is global. With per-user voice selection, two users with different voices on the same machine would collide.

**Fix:** Include `_voiceId` in the cache prefix.

In `CartesiaVoiceGuidanceService`:

```dart
String _cacheKey(String text) =>
    'cartesia-mp3-v3:${_voiceId.substring(0, 8)}:$text';
```

This auto-namespaces by voice — switching voices replays the first cue while the new bytes synthesize, then caches normally per-voice. No explicit cache eviction needed.

Bump prefix to `v3:` so historical `cartesia-mp3-victoria:` entries don't shadow the new keys.

---

## UI: VoicePickerDropdown

New widget in [`lib/features/settings/presentation/widgets/voice_picker_dropdown.dart`](file:///b:/Ultradian_timer/lib/features/settings/presentation/widgets/voice_picker_dropdown.dart):

- Single dropdown grouped visually by tier
- Available voices: regular item, tap selects
- Locked voices: greyed out with **lock icon** + tier label ("Pro" / "Bio Premium")
- Tapping a locked voice does nothing OR shows a tier-upgrade snackbar (decide during impl)
- Each item has a subtitle showing accent + description

Layout sketch:

```
┌─ Voice ─────────────────────────────┐
│ [▼] Victoria — Refined British      │
└─────────────────────────────────────┘
   ▼ when expanded:
   ─── Free ──────────
   • Casper — Gentle Narrator (en-US)
   • Skylar — Friendly Guide (en-US)
   ─── Pro ───────────
   • Victoria — Refined Coord (en-GB) ✓ selected
   • George — Composed (en-GB)
   • Brooke — Big Sister (en-US)
   • Theo — Modern Narrator (en-US)
   • Grace — Helpful Hand (en-US)
   ─── Bio Premium 🔒 ─
   🔒 Jacqueline — Reassuring  [Upgrade to Bio]
   🔒 Toby — Genuine Guide
   🔒 Alistair — Sophisticated
```

Place the dropdown in `SettingsPage` directly below the existing TTS provider selector, inside the `voiceGuidance` feature gate.

---

## Acceptance criteria

1. ✅ Free user sees only Casper and Skylar; other 8 are locked-rendered.
2. ✅ Pro user sees free + pro voices unlocked, bio voices locked.
3. ✅ Bio user sees all 10 voices unlocked.
4. ✅ Selecting a voice and waiting for the next cue plays in that voice.
5. ✅ Selected voice persists across app restarts.
6. ✅ Cache hits when re-selecting a previously-used voice (no re-synthesis).
7. ✅ Cache misses on first phrase of a newly-selected voice (correctly re-synthesizes).
8. ✅ Tier downgrade (e.g. bio → pro via debug menu) with a bio voice selected: voice falls back to the tier-default rather than crashing.
9. ✅ All 10 voice IDs return 200 from Cartesia (validated by an integration test that hits `/voices/{id}` for each catalog entry).

---

## Test plan

- **Unit:** `VoiceCatalog.availableFor` / `lockedFor` for each tier.
- **Unit:** `_defaultVoiceForTier` returns sane defaults.
- **Widget:** `VoicePickerDropdown` renders 2 voices for free, 7 for pro, 10 for bio.
- **Widget:** Tapping a locked voice does not call `updateVoiceId`.
- **Integration:** End-to-end — select Victoria, trigger cue, assert `_voiceId` reaches the HTTP body.
- **Manual:** Audition each of the 10 voices in dev with the same phrase ("Breathe in slowly through your nose"). Confirm none sound jarring or robotic.

---

## Out of scope (explicit non-goals)

- ❌ User-uploaded voice clones (Cartesia supports it but adds compliance + storage complexity).
- ❌ Per-phase voices (different voice for inhale vs exhale). Single voice per user.
- ❌ Voice preview button in the dropdown (nice-to-have, defer).
- ❌ Server-side voice catalog (10 voices in code is fine; revisit at 30+).
- ❌ Tier-upgrade purchase flow integration. Locked items show "Upgrade" CTA but the CTA is a no-op until billing lands.
- ❌ ElevenLabs voice catalog. This spec is Cartesia-only; ElevenLabs uses a separate `_voiceId` constant in `OwnerVoiceGuidanceService` and stays as-is.

---

## Files touched

**New:**
- `lib/features/breathing/domain/entities/voice_option.dart`
- `lib/features/breathing/domain/voice_catalog.dart`
- `lib/features/settings/presentation/widgets/voice_picker_dropdown.dart`
- `test/features/breathing/domain/voice_catalog_test.dart`
- `test/features/settings/presentation/widgets/voice_picker_dropdown_test.dart`

**Modified:**
- `lib/features/settings/domain/entities/user_settings.dart` (+ regen `.freezed.dart` / `.g.dart`)
- `lib/features/settings/application/settings_notifier.dart`
- `lib/features/settings/presentation/pages/settings_page.dart`
- `lib/features/breathing/data/cartesia_voice_guidance_service.dart` (cache prefix → `cartesia-mp3-v3:<voice8>:`)
- `lib/features/breathing/application/voice_guidance_service_provider.dart` (the actual provider file — adjust import if name differs)

**Unchanged:**
- `insforge_functions/tts-proxy/index.ts` — already accepts `voiceId` per-request. The proxy default constant stays as a server-side fallback only.

---

## Implementation order

1. Add `voiceId` field to `UserSettings`, regen Freezed.
2. Create `VoiceOption` and `VoiceCatalog`.
3. Wire `voiceGuidanceServiceProvider` to read settings.
4. Update cache prefix in `CartesiaVoiceGuidanceService` to include `_voiceId`.
5. Build `VoicePickerDropdown` widget.
6. Wire dropdown into `SettingsPage`.
7. Write tests (unit + widget).
8. Manual audition pass — verify each voice in-app.
9. Update [`AGENTS.md`](file:///b:/Ultradian_timer/AGENTS.md) if any new architecture rules emerge.
