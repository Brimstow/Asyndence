import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/breathing/data/break_commentary_phrases.dart';
import 'package:asyndence/features/breathing/domain/logic/break_commentary_scheduler.dart';

/// Pure unit tests for the wind-down / ramp-up commentary scheduler.
///
/// Source-of-truth for the algorithm:
/// `docs/specs/wind-down-ramp-up-voice-commentary.md` §4.8.
void main() {
  group('scheduleBreakCommentary', () {
    // Coach-tone defaults from the phrase library: a=7, b=5, c=4 (wind-down).
    // Layer A carries the "Now... let's wind down." kickoff motif, so its
    // estimatedSeconds is wider than B and C.
    const coachWindDownA = 7;
    const coachWindDownB = 5;
    const coachWindDownC = 4;
    // Coach-tone ramp-up: a=6, b=4, c=4. Layer A carries "Now... let's ramp up."
    const coachRampUpA = 6;
    const coachRampUpB = 4;
    const coachRampUpC = 4;

    // Computed thresholds (Coach wind-down):
    //   1-layer min = a + tail = 8
    //   2-layer min = a + gap + c + tail = 16
    //   3-layer min = a + gap + b + gap + c + tail = 25

    test('returns empty schedule for window of 0', () {
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 0,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, isEmpty);
    });

    test('returns empty when window is below 1-layer minimum', () {
      // Coach wind-down 1-layer min = 8 s. 7 s should silence.
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 7,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, isEmpty);
    });

    test('wind-down keeps Layer A when only 1 layer fits', () {
      // Window = 1-layer min exactly = 8 s.
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 8,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, [
        const ScheduledCue(layer: CommentaryLayer.a, fireAtSeconds: 0),
      ]);
    });

    test('ramp-up keeps Layer C when only 1 layer fits (priority swap)', () {
      // Coach ramp-up 1-layer min = c + tail = 5 s.
      // 2-layer min for ramp-up = a + gap + c + tail = 6+4+4+1 = 15.
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.rampUp,
        windowSeconds: 10,
        aSec: coachRampUpA,
        bSec: coachRampUpB,
        cSec: coachRampUpC,
      );
      // 10 < 15, so 1-layer.
      expect(cues, hasLength(1));
      expect(cues.single.layer, CommentaryLayer.c);
      expect(cues.single.fireAtSeconds, 10 - coachRampUpC - 1); // 5
    });

    test('returns A + C when 2 layers fit but not 3', () {
      // Coach wind-down: 2-layer min = 16, 3-layer min = 25. 20 s window.
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 20,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, [
        const ScheduledCue(layer: CommentaryLayer.a, fireAtSeconds: 0),
        const ScheduledCue(layer: CommentaryLayer.c, fireAtSeconds: 20 - 4 - 1),
      ]);
    });

    test('returns A + B + C with B at midpoint when 3 layers fit', () {
      // Coach wind-down at 30 s with a=7, b=5, c=4.
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 30,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      // C @ 30 - 4 - 1 = 25
      // silence between A's end (7) and C's start (25) is 18 s.
      // B sits at aSec + ((silence - bSec) ~/ 2) = 7 + ((18 - 5) ~/ 2) = 7 + 6 = 13.
      expect(cues, [
        const ScheduledCue(layer: CommentaryLayer.a, fireAtSeconds: 0),
        const ScheduledCue(layer: CommentaryLayer.b, fireAtSeconds: 13),
        const ScheduledCue(layer: CommentaryLayer.c, fireAtSeconds: 25),
      ]);
    });

    test('default Coach wind-down (120 s) fires all three with proper gaps',
        () {
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 120,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues.map((c) => c.layer).toList(), [
        CommentaryLayer.a,
        CommentaryLayer.b,
        CommentaryLayer.c,
      ]);

      // Verify gaps respect MIN_GAP (4 s) and TAIL (1 s).
      final aEnd = cues[0].fireAtSeconds + coachWindDownA;
      final bStart = cues[1].fireAtSeconds;
      final bEnd = bStart + coachWindDownB;
      final cStart = cues[2].fireAtSeconds;
      final cEnd = cStart + coachWindDownC;

      expect(bStart - aEnd, greaterThanOrEqualTo(kCommentaryMinGapSeconds));
      expect(cStart - bEnd, greaterThanOrEqualTo(kCommentaryMinGapSeconds));
      expect(120 - cEnd, greaterThanOrEqualTo(kCommentaryTailSeconds));
    });

    test('boundary: window = 3-layer min fires all three with zero slack', () {
      const w = 7 + 4 + 5 + 4 + 4 + 1; // 25
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: w,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, hasLength(3));
    });

    test('boundary: window = 3-layer min - 1 falls back to 2 layers', () {
      const w = 25 - 1;
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: w,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, hasLength(2));
      expect(cues.map((c) => c.layer).toList(),
          [CommentaryLayer.a, CommentaryLayer.c]);
    });

    test('boundary: window = 2-layer min - 1 falls back to 1 layer', () {
      const w = 16 - 1;
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: w,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, hasLength(1));
      expect(cues.single.layer, CommentaryLayer.a);
    });

    test('boundary: window = 1-layer min - 1 produces silent schedule', () {
      const w = 8 - 1;
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: w,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      expect(cues, isEmpty);
    });

    test('Clinical wind-down at default 120 s still fits 3 layers', () {
      // Clinical: a=9, b=7, c=8. 3-layer min = 9+4+7+4+8+1 = 33.
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 120,
        aSec: 9,
        bSec: 7,
        cSec: 8,
      );
      expect(cues, hasLength(3));
    });

    test('Clinical wind-down at 25 s drops to 2 layers', () {
      // 3-layer min = 33, 2-layer min = 9+4+8+1 = 22. 25 should be 2-layer.
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 25,
        aSec: 9,
        bSec: 7,
        cSec: 8,
      );
      expect(cues, hasLength(2));
      expect(cues.map((c) => c.layer).toList(),
          [CommentaryLayer.a, CommentaryLayer.c]);
    });

    test('C never bleeds into the next phase (>= 1s tail at boundary)', () {
      // Try a range of windows; verify cEnd <= W - TAIL always holds.
      for (final w in [16, 20, 30, 60, 120, 180, 300]) {
        final cues = scheduleBreakCommentary(
          window: CommentaryWindow.windDown,
          windowSeconds: w,
          aSec: coachWindDownA,
          bSec: coachWindDownB,
          cSec: coachWindDownC,
        );
        for (final cue in cues) {
          if (cue.layer == CommentaryLayer.c) {
            expect(cue.fireAtSeconds + coachWindDownC,
                lessThanOrEqualTo(w - kCommentaryTailSeconds),
                reason: 'C must end ≥ 1 s before W=$w');
          }
        }
      }
    });

    test('cues never overlap (each starts after previous ends + gap)', () {
      final cues = scheduleBreakCommentary(
        window: CommentaryWindow.windDown,
        windowSeconds: 60,
        aSec: coachWindDownA,
        bSec: coachWindDownB,
        cSec: coachWindDownC,
      );
      // Pair-wise verification that cue[i+1].start - (cue[i].start + cue[i].sec)
      // is >= MIN_GAP, regardless of layer ordering.
      const layerToSec = {
        CommentaryLayer.a: 7,
        CommentaryLayer.b: 5,
        CommentaryLayer.c: 4,
      };
      for (var i = 0; i < cues.length - 1; i++) {
        final prevEnd = cues[i].fireAtSeconds + layerToSec[cues[i].layer]!;
        final nextStart = cues[i + 1].fireAtSeconds;
        expect(nextStart - prevEnd,
            greaterThanOrEqualTo(kCommentaryMinGapSeconds));
      }
    });
  });

  group('commentaryFireInstructions', () {
    // Coach default 120 s wind-down schedule (a=7, b=5, c=4).
    // C @ 120 - 4 - 1 = 115; silence = 115 - 7 = 108; B @ 7 + ((108 - 5) ~/ 2) = 58.
    final defaultSchedule = scheduleBreakCommentary(
      window: CommentaryWindow.windDown,
      windowSeconds: 120,
      aSec: 7,
      bSec: 5,
      cSec: 4,
    );

    test('cold-open: fresh entry fires Layer A with delay 0', () {
      // elapsedSeconds = 0 means the window just opened. Layer A must fire
      // "now" — a Timer with Duration.zero fires on the next event-loop tick,
      // which is what the user perceives as the cold-open beat.
      final inst = commentaryFireInstructions(
        schedule: defaultSchedule,
        elapsedSeconds: 0,
      );
      expect(inst, hasLength(3));
      expect(inst[0].layer, CommentaryLayer.a);
      expect(inst[0].delaySeconds, 0);
      expect(inst[1].layer, CommentaryLayer.b);
      expect(inst[1].delaySeconds, 58);
      expect(inst[2].layer, CommentaryLayer.c);
      expect(inst[2].delaySeconds, 115);
    });

    test(
        'resume after A has fired: skips A, queues B and C with re-anchored delays',
        () {
      // User paused at t=10 s, resumes 30 s later. elapsedSeconds (in window
      // wall-clock) is still 10 because pause-time doesn't count toward the
      // window. A already played before the pause.
      final inst = commentaryFireInstructions(
        schedule: defaultSchedule,
        elapsedSeconds: 10,
        alreadyFired: const {CommentaryLayer.a},
      );
      expect(inst.map((i) => i.layer).toList(),
          [CommentaryLayer.b, CommentaryLayer.c]);
      expect(inst[0].delaySeconds, 58 - 10); // 48
      expect(inst[1].delaySeconds, 115 - 10); // 105
    });

    test('resume past B slot: drops B silently, only C remains', () {
      // User scrubbed back / window persistence kicked in past B. B's
      // fireAtSeconds is 58; if elapsed is 70 s, B is in the past and must
      // be silently skipped (not played late).
      final inst = commentaryFireInstructions(
        schedule: defaultSchedule,
        elapsedSeconds: 70,
        alreadyFired: const {CommentaryLayer.a},
      );
      expect(inst.map((i) => i.layer).toList(), [CommentaryLayer.c]);
      expect(inst.single.delaySeconds, 115 - 70); // 45
    });

    test('resume past every cue returns empty (silent rest of window)', () {
      final inst = commentaryFireInstructions(
        schedule: defaultSchedule,
        elapsedSeconds: 119,
        alreadyFired: const {
          CommentaryLayer.a,
          CommentaryLayer.b,
          CommentaryLayer.c,
        },
      );
      expect(inst, isEmpty);
    });

    test('empty schedule produces empty instructions regardless of elapsed',
        () {
      expect(
        commentaryFireInstructions(
          schedule: const [],
          elapsedSeconds: 0,
        ),
        isEmpty,
      );
      expect(
        commentaryFireInstructions(
          schedule: const [],
          elapsedSeconds: 50,
          alreadyFired: const {CommentaryLayer.a},
        ),
        isEmpty,
      );
    });

    test('ramp-up cold-open: 1-layer C window fires C with positive delay', () {
      // Coach ramp-up at 10 s with a=6, b=4, c=4. 1-layer survivor is C.
      // C @ 10 - 4 - 1 = 5. Cold-open elapsed=0 → delay=5.
      final schedule = scheduleBreakCommentary(
        window: CommentaryWindow.rampUp,
        windowSeconds: 10,
        aSec: 6,
        bSec: 4,
        cSec: 4,
      );
      final inst = commentaryFireInstructions(
        schedule: schedule,
        elapsedSeconds: 0,
      );
      expect(inst, hasLength(1));
      expect(inst.single.layer, CommentaryLayer.c);
      expect(inst.single.delaySeconds, 5);
    });
  });
}
