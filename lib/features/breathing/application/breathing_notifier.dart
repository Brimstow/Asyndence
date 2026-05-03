import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:pulse/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:pulse/features/breathing/domain/entities/breathing_state.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_event.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_status.dart';
import 'package:pulse/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:pulse/features/breathing/domain/logic/breathing_reducer.dart';

part 'breathing_notifier.g.dart';

/// Riverpod Notifier that bridges the pure breathing reducer to Flutter.
///
/// Responsibilities:
/// 1. Manage the periodic ticker using a wall-clock anchor to prevent drift
/// 2. Delegate all state-machine transitions to [breathingReducer]
/// 3. Expose clean methods for the presentation layer
/// 4. Detect phase transitions for audio/visual cue side effects
///
/// The notifier does NOT contain business logic — it's plumbing only.
@Riverpod(keepAlive: true)
class BreathingNotifier extends _$BreathingNotifier {
  Timer? _ticker;

  /// Wall-clock time when the current tick sequence started (or resumed).
  DateTime? _tickStartedAt;

  /// Remaining seconds at the moment the tick sequence started (or resumed).
  int _tickStartSeconds = 0;

  @override
  BreathingState build() {
    ref.onDispose(_stopTicker);
    return BreathingState.initial(boxBreathing());
  }

  /// Starts a breathing exercise with the given [pattern] and optional [cycles].
  void startExercise(BreathingPattern pattern, {int? cycles}) {
    // Reset to idle with the new pattern first.
    state = BreathingState.initial(pattern, cycles: cycles);
    _dispatch(BreathingEvent.start);
  }

  void pause() => _dispatch(BreathingEvent.pause);

  void resume() => _dispatch(BreathingEvent.resume);

  void skipPhase() => _dispatch(BreathingEvent.skipPhase);

  void stop() => _dispatch(BreathingEvent.stop);

  // ---------------------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------------------

  void _dispatch(BreathingEvent event) {
    final previousStatus = state.status;
    final previousPhaseIndex = state.currentPhaseIndex;

    state = breathingReducer(state, event);

    _syncTicker(previousStatus, state.status);
    _maybeFirePhaseTransition(previousStatus, previousPhaseIndex);
  }

  /// Starts or stops the ticker based on whether the state became active.
  void _syncTicker(BreathingStatus previous, BreathingStatus current) {
    final wasActive = _isActiveStatus(previous);
    final isActive = _isActiveStatus(current);

    if (!wasActive && isActive) {
      _startTicker();
    } else if (wasActive && !isActive) {
      _stopTicker();
    }
  }

  void _startTicker() {
    _stopTicker();
    _tickStartedAt = DateTime.now();
    _tickStartSeconds = state.phaseRemainingSeconds;

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _tickStartedAt = null;
  }

  /// Wall-clock-anchored tick to prevent drift.
  void _onTick() {
    final anchor = _tickStartedAt;
    if (anchor == null) return;

    final elapsedSinceAnchor = DateTime.now().difference(anchor).inSeconds;
    final expectedRemaining =
        (_tickStartSeconds - elapsedSinceAnchor).clamp(0, _tickStartSeconds);

    if (expectedRemaining <= 0 ||
        expectedRemaining < state.phaseRemainingSeconds) {
      // Dispatch tick to the reducer — this handles phase advancement.
      final previousPhaseIndex = state.currentPhaseIndex;
      final previousStatus = state.status;

      state = breathingReducer(state, BreathingEvent.tick);

      // If phase changed, re-anchor the ticker.
      if (state.currentPhaseIndex != previousPhaseIndex || !state.isActive) {
        if (state.isActive) {
          _tickStartedAt = DateTime.now();
          _tickStartSeconds = state.phaseRemainingSeconds;
        } else {
          _stopTicker();
        }
      }

      _maybeFirePhaseTransition(previousStatus, previousPhaseIndex);
    } else {
      // Correct drift without dispatching through reducer.
      state = state.copyWith(phaseRemainingSeconds: expectedRemaining);
    }
  }

  /// Detects phase transitions for audio/visual cue side effects.
  ///
  /// This is fire-and-forget — never blocks the state machine.
  void _maybeFirePhaseTransition(
    BreathingStatus previousStatus,
    int previousPhaseIndex,
  ) {
    if (state.status == BreathingStatus.completed &&
        previousStatus != BreathingStatus.completed) {
      _firePhaseTransitionSideEffect(BreathingStatus.completed);
      return;
    }

    if (state.currentPhaseIndex != previousPhaseIndex && state.isActive) {
      _firePhaseTransitionSideEffect(state.status);
    }
  }

  /// Placeholder for audio/visual cue side effects on phase transitions.
  ///
  /// Phase 4 will inject an AudioCueService here via provider. For now this
  /// is a no-op hook that logs in debug mode.
  void _firePhaseTransitionSideEffect(BreathingStatus newStatus) {
    debugPrint('BreathingNotifier: phase transition → ${newStatus.name}');
  }

  static bool _isActiveStatus(BreathingStatus status) => switch (status) {
        BreathingStatus.inhaling ||
        BreathingStatus.holdingFull ||
        BreathingStatus.exhaling ||
        BreathingStatus.holdingEmpty =>
          true,
        _ => false,
      };
}
