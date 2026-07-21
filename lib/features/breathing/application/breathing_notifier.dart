import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/features/breathing/application/audio_providers.dart';
import 'package:asyndence/features/breathing/application/voice_providers.dart';
import 'package:asyndence/features/breathing/data/services/audio_cue_service.dart';
import 'package:asyndence/features/breathing/data/voice_guidance_service.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_state.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_event.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_reducer.dart';
import 'package:asyndence/core/providers/settings_exports.dart';

part 'breathing_notifier.g.dart';

/// Spoken phrases for voice guidance, keyed by [BreathingStatus].
const _voicePhrases = <BreathingStatus, String>{
  BreathingStatus.inhaling: 'Breathe in',
  BreathingStatus.holdingFull: 'Hold',
  BreathingStatus.exhaling: 'Breathe out',
  BreathingStatus.holdingEmpty: 'Hold',
  BreathingStatus.completed: 'Well done',
};

/// Riverpod Notifier that bridges the pure breathing reducer to Flutter.
///
/// Responsibilities:
/// 1. Manage the periodic ticker using a wall-clock anchor to prevent drift
/// 2. Delegate all state-machine transitions to [breathingReducer]
/// 3. Expose clean methods for the presentation layer
/// 4. Fire audio cue and voice guidance side effects on phase transitions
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

    // Sync audio volume when settings change.
    ref.listen(settingsNotifierProvider, (_, settingsAsync) {
      final volume = settingsAsync.valueOrNull?.audioVolume ?? 0.7;
      _fireAndForget(() => _audioCue.setVolume(volume));
    });

    return BreathingState.initial(boxBreathing());
  }

  /// Starts a breathing exercise with the given [pattern] and optional [cycles].
  void startExercise(BreathingPattern pattern, {int? cycles}) {
    // Reset to idle with the new pattern first.
    state = BreathingState.initial(pattern, cycles: cycles);

    // Preload voice guidance phrases BEFORE starting so the cache is warm
    // by the time the first phase's voice guidance is requested.
    _maybePreloadVoicePhrases(pattern);

    _dispatch(BreathingEvent.start);

    // Play session start cue.
    if (_audioEnabled) {
      _fireAndForget(() => _audioCue.playSessionStart());
    }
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
    _tickStartSeconds =
        state.currentPhase.isOpenEnded ? 0 : state.phaseRemainingSeconds;

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _tickStartedAt = null;
  }

  /// Wall-clock-anchored tick to prevent drift.
  /// Open-ended phases use simple tick dispatch (no drift correction needed).
  void _onTick() {
    final anchor = _tickStartedAt;
    if (anchor == null) return;

    // Open-ended phase: simple tick dispatch, no drift correction.
    if (state.currentPhase.isOpenEnded) {
      final previousPhaseIndex = state.currentPhaseIndex;
      final previousStatus = state.status;
      state = breathingReducer(state, BreathingEvent.tick);
      _maybeFirePhaseTransition(previousStatus, previousPhaseIndex);
      return;
    }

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
          _tickStartSeconds =
              state.currentPhase.isOpenEnded ? 0 : state.phaseRemainingSeconds;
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

  // ---------------------------------------------------------------------------
  // Audio & voice side effects
  // ---------------------------------------------------------------------------

  /// Detects phase transitions and fires audio cue + voice guidance.
  ///
  /// All side effects are fire-and-forget — they never block the state machine.
  void _maybeFirePhaseTransition(
    BreathingStatus previousStatus,
    int previousPhaseIndex,
  ) {
    // Exercise completed.
    if (state.status == BreathingStatus.completed &&
        previousStatus != BreathingStatus.completed) {
      if (_audioEnabled) {
        _fireAndForget(() => _audioCue.playSessionComplete());
      }
      _maybePlayVoiceGuidance(BreathingStatus.completed);
      return;
    }

    // Phase changed while active.
    final phaseChanged = state.currentPhaseIndex != previousPhaseIndex;
    final startedFromIdle =
        previousStatus == BreathingStatus.idle && state.isActive;

    if ((phaseChanged || startedFromIdle) && state.isActive) {
      if (_audioEnabled && phaseChanged) {
        // Phase chime: skip on start-from-idle because session start chime
        // already played.
        _fireAndForget(
          () => _audioCue.playPhaseTransition(
            from: previousStatus,
            to: state.status,
          ),
        );
      }
      _maybePlayVoiceGuidance(state.status);
    }
  }

  /// Preloads voice guidance phrases for the exercise.
  void _maybePreloadVoicePhrases(BreathingPattern pattern) {
    final voiceService = _voiceService;
    if (voiceService == null) return;

    final phrases = _voicePhrases.values.toList();
    // Add pattern-specific intro phrase.
    phrases.insert(0, 'Begin ${pattern.name}');

    _fireAndForget(() => voiceService.preloadPhrases(phrases));
  }

  /// Fetches and plays a TTS voice guidance phrase for [status].
  ///
  /// Only plays when voice guidance is accessible (Bio tier) and the service
  /// is available. Graceful degradation: failures are logged, never thrown.
  void _maybePlayVoiceGuidance(BreathingStatus status) {
    final voiceService = _voiceService;
    if (voiceService == null) return;

    final phrase = _voicePhrases[status];
    if (phrase == null) return;

    debugPrint(
        'BreathingNotifier._maybePlayVoiceGuidance: status=$status, phrase="$phrase"');
    _fireAndForget(() async {
      final bytes = await voiceService.fetchAudio(phrase);
      debugPrint(
          'BreathingNotifier: fetchAudio("$phrase") returned ${bytes?.length ?? 0} bytes');
      if (bytes == null) return;
      await _audioCue.playBytes(bytes);
      debugPrint('BreathingNotifier: playBytes completed for "$phrase"');
    });
  }

  // ---------------------------------------------------------------------------
  // Provider accessors (lazy reads, never watched)
  // ---------------------------------------------------------------------------

  AudioCueService get _audioCue => ref.read(audioCueServiceProvider);

  VoiceGuidanceService? get _voiceService {
    final tier = ref.read(currentTierProvider);
    final canAccess = ref.read(canAccessProvider(FeatureFlag.voiceGuidance));
    debugPrint(
        'BreathingNotifier._voiceService: tier=$tier, canAccess=$canAccess');
    if (!canAccess) return null;
    final service = ref.read(voiceGuidanceServiceProvider);
    debugPrint('BreathingNotifier._voiceService: service=$service');
    return service;
  }

  bool get _audioEnabled {
    final settings = ref.read(settingsNotifierProvider).valueOrNull;
    return settings?.audioEnabled ?? true;
  }

  // ---------------------------------------------------------------------------
  // Utility
  // ---------------------------------------------------------------------------

  /// Fire-and-forget wrapper — never blocks, logs failures.
  void _fireAndForget(Future<void> Function() action) {
    Future(() async {
      try {
        await action();
      } catch (e) {
        debugPrint('BreathingNotifier: side-effect error: $e');
      }
    });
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
