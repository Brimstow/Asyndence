// Canonical copy library for wind-down and ramp-up voice commentary.
//
// One source of truth — never inline these strings in widgets or notifiers.
// See `docs/specs/wind-down-ramp-up-voice-commentary.md` for the research
// behind each line, the per-tone duration assumptions, and the layered
// scheduling rules.
//
// The `CommentaryWindow`, `CommentaryTone`, and `CommentaryLayer` enums live
// in `domain/enums/break_commentary_enums.dart` (Gate 1: dependency
// direction — the scheduler in domain/ cannot import data/). They are
// re-exported below so legacy call sites that import from this file keep
// resolving the same symbols.

import 'package:asyndence/features/breathing/domain/enums/break_commentary_enums.dart';

export 'package:asyndence/features/breathing/domain/enums/break_commentary_enums.dart';

/// A single spoken line plus its estimated duration (in whole seconds, rounded up)
/// at Piper `lengthScale: 1.1` (~150 wpm). Used by the scheduler to decide which
/// layers fit in a user-configured window.
class BreakCommentaryPhrase {
  const BreakCommentaryPhrase({
    required this.text,
    required this.estimatedSeconds,
  });

  final String text;
  final int estimatedSeconds;
}

/// All phrases keyed by `(window, tone, layer)`.
///
/// 2 windows × 3 tones × 3 layers = 18 entries. The scheduler and tests assert
/// completeness — every combination must be present.
const Map<CommentaryWindow,
        Map<CommentaryTone, Map<CommentaryLayer, BreakCommentaryPhrase>>>
    breakCommentaryPhrases = {
  // -------------------------------------------------------------------------
  // Wind-Down
  // -------------------------------------------------------------------------
  CommentaryWindow.windDown: {
    CommentaryTone.clinical: {
      CommentaryLayer.a: BreakCommentaryPhrase(
        text:
            "Now... let's wind down. The focus block is closing — your prefrontal cortex has earned a downshift.",
        estimatedSeconds: 9,
      ),
      CommentaryLayer.b: BreakCommentaryPhrase(
        text:
            'Soften your jaw and unclench your hands. The vagus nerve responds to the muscles of the face first.',
        estimatedSeconds: 7,
      ),
      CommentaryLayer.c: BreakCommentaryPhrase(
        text:
            'Let the exhale lead now. Slowing the breath below six per minute hands the autonomic system to your parasympathetic branch.',
        estimatedSeconds: 8,
      ),
    },
    CommentaryTone.coach: {
      CommentaryLayer.a: BreakCommentaryPhrase(
        text:
            "Now... let's wind down. That block is done — step out of the work, you don't need to carry it into the break.",
        estimatedSeconds: 7,
      ),
      CommentaryLayer.b: BreakCommentaryPhrase(
        text:
            'Drop your shoulders. Unclench your jaw. The body has to settle before the breath will.',
        estimatedSeconds: 5,
      ),
      CommentaryLayer.c: BreakCommentaryPhrase(
        text:
            'Let the exhale lead. The breathing pattern starts in five seconds.',
        estimatedSeconds: 4,
      ),
    },
    CommentaryTone.calm: {
      CommentaryLayer.a: BreakCommentaryPhrase(
        text:
            "Now... let's wind down. The work is finished for now — let the screen fall away and notice you're still here.",
        estimatedSeconds: 6,
      ),
      CommentaryLayer.b: BreakCommentaryPhrase(
        text:
            'Soften your gaze. Feel the weight of your body where it touches the chair.',
        estimatedSeconds: 4,
      ),
      CommentaryLayer.c: BreakCommentaryPhrase(
        text: 'Let the exhale lead. The breath will take it from here.',
        estimatedSeconds: 3,
      ),
    },
  },

  // -------------------------------------------------------------------------
  // Ramp-Up
  // -------------------------------------------------------------------------
  CommentaryWindow.rampUp: {
    CommentaryTone.clinical: {
      CommentaryLayer.a: BreakCommentaryPhrase(
        text:
            "Now... let's ramp up. The breath cycle is complete — heart rate variability is elevated, and that recovery carries into the next block.",
        estimatedSeconds: 9,
      ),
      CommentaryLayer.b: BreakCommentaryPhrase(
        text:
            'Notice the room around you. Widen your visual field; ambient awareness primes attentional readiness.',
        estimatedSeconds: 6,
      ),
      CommentaryLayer.c: BreakCommentaryPhrase(
        text:
            'Name the single next action out loud or in your head, then begin. Implementation intentions roughly double follow-through.',
        estimatedSeconds: 7,
      ),
    },
    CommentaryTone.coach: {
      CommentaryLayer.a: BreakCommentaryPhrase(
        text:
            "Now... let's ramp up. Breathing is done — feel your feet on the floor and your hands where they are.",
        estimatedSeconds: 6,
      ),
      CommentaryLayer.b: BreakCommentaryPhrase(
        text:
            'Open your eyes wider. Look at the screen, the room, the light. Come back into the space.',
        estimatedSeconds: 4,
      ),
      CommentaryLayer.c: BreakCommentaryPhrase(
        text: "Say the next thing you'll work on, out loud. Then go.",
        estimatedSeconds: 4,
      ),
    },
    CommentaryTone.calm: {
      CommentaryLayer.a: BreakCommentaryPhrase(
        text:
            "Now... let's ramp up. The breath is complete — let your awareness return to the body: feet, hands, the chair.",
        estimatedSeconds: 6,
      ),
      CommentaryLayer.b: BreakCommentaryPhrase(
        text:
            'Listen to the room. The sounds, the light, the space you\'re in.',
        estimatedSeconds: 3,
      ),
      CommentaryLayer.c: BreakCommentaryPhrase(
        text: "When you're ready, name what you'll do next, and begin.",
        estimatedSeconds: 4,
      ),
    },
  },
};

/// Look up a single phrase. Returns null if any axis is missing — every caller
/// should treat null as "skip this cue" rather than crash.
BreakCommentaryPhrase? phraseFor(
  CommentaryWindow window,
  CommentaryTone tone,
  CommentaryLayer layer,
) =>
    breakCommentaryPhrases[window]?[tone]?[layer];

/// Parses the persisted string from `UserSettings.breakCommentaryTone`
/// to the typed enum. Falls back to [CommentaryTone.coach] for unknown
/// values so a corrupt or future-version setting never crashes the timer.
CommentaryTone parseCommentaryTone(String? raw) {
  switch (raw) {
    case 'clinical':
      return CommentaryTone.clinical;
    case 'calm':
      return CommentaryTone.calm;
    case 'coach':
    default:
      return CommentaryTone.coach;
  }
}

/// String key used by the persistence layer.
String tonePersistKey(CommentaryTone tone) => switch (tone) {
      CommentaryTone.clinical => 'clinical',
      CommentaryTone.coach => 'coach',
      CommentaryTone.calm => 'calm',
    };
