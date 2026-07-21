import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/ambient_sound/application/ambient_notifier.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

part 'ambient_phase_bridge_providers.g.dart';

/// Maps the timer's [TimerStatus] / [BreakPhase] tuple to an
/// [AmbientPhase] understood by the ambient layer.
///
/// Returns `null` when no ambient should play (idle, focus, paused,
/// completed, or free-break mode where the layer is disabled by spec).
AmbientPhase? mapTimerStateToAmbientPhase(
  TimerStatus status,
  BreakPhase? breakPhase,
) {
  switch (status) {
    case TimerStatus.windDown:
      return AmbientPhase.windDown;
    case TimerStatus.rampUp:
      return AmbientPhase.rampUp;
    case TimerStatus.breakTime:
      // Structured break: only the breathing sub-phase gets ambient sound.
      // Wind-down / ramp-up are surfaced by their own TimerStatus values
      // above, and freeBreak intentionally has no ambient bed.
      if (breakPhase == BreakPhase.breathing) return AmbientPhase.breathing;
      return null;
    case TimerStatus.idle:
    case TimerStatus.focusing:
    case TimerStatus.paused:
    case TimerStatus.breakPaused:
    case TimerStatus.completed:
      return null;
  }
}

/// Watches the [TimerNotifier] and forwards phase changes to the
/// [AmbientNotifier].
///
/// Lives in `core/providers/` to bridge the timer and ambient_sound
/// features without violating Gate 4 (feature isolation). Same pattern
/// as `breakPhaseBridgeProvider` for the breathing channel.
///
/// Side-effect via `ref.listen` so the dispatch happens outside the
/// build phase (Riverpod-idiomatic). The watch on [timerNotifierProvider]
/// keeps this provider alive as long as something is consuming it.
@riverpod
void ambientPhaseBridge(AmbientPhaseBridgeRef ref) {
  AmbientPhase? lastDispatched;

  ref.listen(timerNotifierProvider, (previous, next) {
    final prevPhase = previous == null
        ? null
        : mapTimerStateToAmbientPhase(previous.status, previous.breakPhase);
    final nextPhase = mapTimerStateToAmbientPhase(next.status, next.breakPhase);

    if (prevPhase == nextPhase) return;
    if (lastDispatched == nextPhase) return;
    lastDispatched = nextPhase;

    // Fire-and-forget — the ambient channel is best-effort and never
    // blocks the timer state machine.
    // ignore: discarded_futures
    ref.read(ambientNotifierProvider.notifier).onPhaseChanged(nextPhase);
  });
}
