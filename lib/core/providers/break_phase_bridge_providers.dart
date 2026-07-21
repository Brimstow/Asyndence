import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/breathing/application/breathing_notifier.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

part 'break_phase_bridge_providers.g.dart';

/// Watches the [BreathingNotifier] and dispatches [phaseComplete] to the
/// [TimerNotifier] when a structured breathing exercise finishes.
///
/// Only active when the timer is in [TimerStatus.breakTime] with
/// [BreakPhase.breathing] — the structured break sub-phase where the
/// breathing exercise runs automatically.
///
/// Lives in core/providers/ to bridge timer and breathing features without
/// cross-feature imports (Gate 4 compliance).
///
/// Uses [Ref.listen] on [breathingNotifierProvider] so the side-effect
/// (calling [phaseComplete]) runs outside the build phase, which is
/// Riverpod's recommended pattern for provider-to-provider mutations.
@riverpod
void breakPhaseBridge(BreakPhaseBridgeRef ref) {
  // Keep subscribed to timer state so this provider rebuilds when it changes.
  final timerState = ref.watch(timerNotifierProvider);

  // Only bridge when timer is in structured breathing phase.
  if (timerState.status != TimerStatus.breakTime) return;
  if (timerState.breakPhase != BreakPhase.breathing) return;

  // Listen for breathing completion and advance timer to ramp-up.
  // ref.listen callbacks fire outside the build phase, so it's safe
  // to modify other providers here (Riverpod-idiomatic pattern).
  ref.listen(breathingNotifierProvider, (previous, next) {
    if (next.status == BreathingStatus.completed) {
      ref.read(timerNotifierProvider.notifier).phaseComplete();
    }
  });
}
