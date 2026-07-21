import 'package:asyndence/features/breathing/domain/enums/break_commentary_enums.dart';

/// Pure scheduling logic for wind-down and ramp-up voice commentary.
///
/// Given a window duration and the spoken durations of the three layers,
/// computes which layers fire and at what wall-clock offset (seconds since
/// the window started).
///
/// Algorithm and rationale: `docs/specs/wind-down-ramp-up-voice-commentary.md`
/// §4.8. No Flutter or Riverpod imports — fully testable in isolation.

/// Minimum silence between cues (Moraveji "You can't force calm" + Stanford
/// "Just Breathe"). Voice with silence between cues maps onto the breath;
/// without it, voice becomes a podcast.
const int kCommentaryMinGapSeconds = 4;

/// Layer C must finish at least this many seconds before the window ends so
/// it does not bleed into the next phase.
const int kCommentaryTailSeconds = 1;

/// A scheduled cue: which layer fires, and the offset from window start.
class ScheduledCue {
  const ScheduledCue({required this.layer, required this.fireAtSeconds});

  final CommentaryLayer layer;
  final int fireAtSeconds;

  @override
  bool operator ==(Object other) =>
      other is ScheduledCue &&
      other.layer == layer &&
      other.fireAtSeconds == fireAtSeconds;

  @override
  int get hashCode => Object.hash(layer, fireAtSeconds);

  @override
  String toString() => 'ScheduledCue($layer @${fireAtSeconds}s)';
}

/// Computes the cue schedule for a single window.
///
/// Returns an empty list if the window is too short to fit even a single
/// priority layer plus its tail — in that case voice is silent and only the
/// visual cue plays.
///
/// [windowSeconds] is the original (configured) window length, not the
/// remaining time after a pause/resume. Resume re-anchoring is the caller's
/// responsibility.
List<ScheduledCue> scheduleBreakCommentary({
  required CommentaryWindow window,
  required int windowSeconds,
  required int aSec,
  required int bSec,
  required int cSec,
}) {
  if (windowSeconds <= 0) return const [];

  final threeLayerMin = aSec +
      kCommentaryMinGapSeconds +
      bSec +
      kCommentaryMinGapSeconds +
      cSec +
      kCommentaryTailSeconds;
  final twoLayerMin =
      aSec + kCommentaryMinGapSeconds + cSec + kCommentaryTailSeconds;

  // Priority swap: wind-down keeps A (close-out is the cognitive payload —
  // Leroy attention residue, Brainjet State Shift). Ramp-up keeps C (Prime
  // is the activation moment that decays with elapsed time per JSCR sprint
  // study).
  final priorityLayer = window == CommentaryWindow.windDown
      ? CommentaryLayer.a
      : CommentaryLayer.c;
  final priorityLayerSec = priorityLayer == CommentaryLayer.a ? aSec : cSec;
  final oneLayerMin = priorityLayerSec + kCommentaryTailSeconds;

  if (windowSeconds >= threeLayerMin) {
    final cFire = windowSeconds - cSec - kCommentaryTailSeconds;
    final silenceWindow = cFire - aSec;
    // B sits in the middle of the silence between A's end and C's start.
    final bFire = aSec + ((silenceWindow - bSec) ~/ 2);
    return [
      const ScheduledCue(layer: CommentaryLayer.a, fireAtSeconds: 0),
      ScheduledCue(layer: CommentaryLayer.b, fireAtSeconds: bFire),
      ScheduledCue(layer: CommentaryLayer.c, fireAtSeconds: cFire),
    ];
  }

  if (windowSeconds >= twoLayerMin) {
    return [
      const ScheduledCue(layer: CommentaryLayer.a, fireAtSeconds: 0),
      ScheduledCue(
        layer: CommentaryLayer.c,
        fireAtSeconds: windowSeconds - cSec - kCommentaryTailSeconds,
      ),
    ];
  }

  if (windowSeconds >= oneLayerMin) {
    if (priorityLayer == CommentaryLayer.a) {
      return const [ScheduledCue(layer: CommentaryLayer.a, fireAtSeconds: 0)];
    }
    return [
      ScheduledCue(
        layer: CommentaryLayer.c,
        fireAtSeconds: windowSeconds - cSec - kCommentaryTailSeconds,
      ),
    ];
  }

  return const [];
}

/// A pending fire instruction: which layer to play and how many seconds from
/// *now* to wait. Used by the timer notifier to install `dart:async` Timers.
///
/// `delaySeconds == 0` means "fire on the next event-loop tick" — this is the
/// cold-open path when entering a fresh window and Layer A is scheduled at
/// `fireAtSeconds: 0`.
class CommentaryFireInstruction {
  const CommentaryFireInstruction({
    required this.layer,
    required this.delaySeconds,
  });

  final CommentaryLayer layer;
  final int delaySeconds;

  @override
  bool operator ==(Object other) =>
      other is CommentaryFireInstruction &&
      other.layer == layer &&
      other.delaySeconds == delaySeconds;

  @override
  int get hashCode => Object.hash(layer, delaySeconds);

  @override
  String toString() => 'CommentaryFireInstruction($layer +${delaySeconds}s)';
}

/// Maps a [schedule] (absolute fire-times in window-seconds) into the relative
/// delays used to arm timers, given the current [elapsedSeconds] inside the
/// window and the set of layers that have [alreadyFired].
///
/// Cues whose slot has already passed (`fireAtSeconds < elapsedSeconds`) and
/// cues already in [alreadyFired] are dropped. Returns the list in schedule
/// order so the caller can install timers without re-sorting.
///
/// This is the bridge between the pure scheduler and the impure Timer plumbing
/// in `TimerNotifier._startCommentary`. Extracting it lets us unit-test the
/// cold-open and resume-mid-window math without spinning up a Riverpod
/// container or real `dart:async` clock.
List<CommentaryFireInstruction> commentaryFireInstructions({
  required List<ScheduledCue> schedule,
  required int elapsedSeconds,
  Set<CommentaryLayer> alreadyFired = const {},
}) {
  if (schedule.isEmpty) return const [];
  final out = <CommentaryFireInstruction>[];
  for (final cue in schedule) {
    if (alreadyFired.contains(cue.layer)) continue;
    final delay = cue.fireAtSeconds - elapsedSeconds;
    if (delay < 0) continue; // missed window after pause/resume drift
    out.add(CommentaryFireInstruction(
      layer: cue.layer,
      delaySeconds: delay,
    ));
  }
  return out;
}
