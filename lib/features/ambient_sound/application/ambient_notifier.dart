import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/constants/ambient_defaults.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_providers.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_state.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';
import 'package:asyndence/features/ambient_sound/domain/repositories/ambient_settings_repository.dart';
import 'package:asyndence/features/ambient_sound/infrastructure/ambient_audio_engine.dart';

part 'ambient_notifier.g.dart';

/// Coordinator for the ambient audio channel.
///
/// Bridges the engine ([AmbientAudioEngine]) and persistence
/// ([AmbientSettingsRepository]) without leaking either into the UI.
/// All mutating methods are idempotent and persist on every successful
/// state change so the user's last-used choices survive restarts.
///
/// The notifier is `keepAlive` because the audio channel must outlive
/// any single screen — pausing during navigation would defeat the point.
@Riverpod(keepAlive: true)
class AmbientNotifier extends _$AmbientNotifier {
  // Cached at build() time so the dispose callback does not have to
  // touch the (already-disposed) container.
  AmbientAudioEngine? _cachedEngine;

  @override
  AmbientState build() {
    _cachedEngine = ref.read(ambientAudioEngineProvider);
    ref.onDispose(_disposeEngine);
    return AmbientState.initial();
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Loads persisted settings and initialises the engine. Idempotent.
  ///
  /// Safe to call from app boot. If either I/O fails the channel falls
  /// back to defaults / no-op behaviour rather than throwing — ambient is
  /// always optional.
  Future<void> initialize() async {
    if (state.isInitialized) return;

    final loaded = await _repository.load();
    final settings = loaded.getRight().getOrElse(
          AmbientSettings.defaults,
        );

    final initResult = await _engine.initialize();
    final initFailure = initResult.fold<Failure?>(
      (failure) => failure,
      (_) => null,
    );

    state = state.copyWith(
      settings: settings,
      isInitialized: initFailure == null,
      lastError: initFailure,
    );
  }

  // ---------------------------------------------------------------------------
  // Phase wiring (driven by TimerNotifier via ref.listen)
  // ---------------------------------------------------------------------------

  /// Reacts to a timer-phase change by crossfading to the track configured
  /// for that phase. Pass `null` to leave any active session.
  Future<void> onPhaseChanged(AmbientPhase? phase) async {
    state = state.copyWith(activePhase: phase);

    if (phase == null) {
      // Leaving the session — fade out gracefully.
      await endSession();
      return;
    }

    final desired = state.settings.trackFor(phase);
    await _crossfadeTo(desired);
  }

  // ---------------------------------------------------------------------------
  // Volume controls
  // ---------------------------------------------------------------------------

  Future<void> setVoiceVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    if (clamped == state.settings.voiceVolume) return;
    final next = state.settings.copyWith(voiceVolume: clamped);
    state = state.copyWith(settings: next);
    await _persist(next);
    // Voice volume is applied by the cue / TTS channel — not this engine.
  }

  Future<void> setAmbientVolume(double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    if (clamped == state.settings.ambientVolume) return;
    final next = state.settings.copyWith(ambientVolume: clamped);
    state = state.copyWith(settings: next);
    await _persist(next);
    if (state.settings.enabled) {
      await _engine.setVolume(clamped);
    }
  }

  // ---------------------------------------------------------------------------
  // Track / enable mutations
  // ---------------------------------------------------------------------------

  /// Sets the per-phase track preference. Rejects tracks that are not
  /// declared compatible with [phase] at the entity level.
  Future<void> setTrackForPhase(
    AmbientPhase phase,
    AmbientTrackId trackId,
  ) async {
    final next = state.settings.withTrackForPhase(phase, trackId);
    if (identical(next, state.settings)) return;

    state = state.copyWith(settings: next);
    await _persist(next);

    // If we're currently playing this phase, switch immediately.
    if (state.activePhase == phase && state.settings.enabled) {
      await _crossfadeTo(next.trackFor(phase));
    }
  }

  /// Master enable / disable. Disabling fades out the current track;
  /// re-enabling resumes the configured track for the active phase.
  Future<void> setEnabled(bool enabled) async {
    if (enabled == state.settings.enabled) return;
    final next = state.settings.copyWith(enabled: enabled);
    state = state.copyWith(settings: next);
    await _persist(next);

    if (!enabled) {
      await _engine.fadeOutAndStop(
        duration: const Duration(
          milliseconds: AmbientDefaults.crossfadeDurationMs,
        ),
      );
      state = state.copyWith(currentlyPlaying: AmbientTrackId.none);
      return;
    }

    final phase = state.activePhase;
    if (phase != null) {
      await _crossfadeTo(next.trackFor(phase));
    }
  }

  // ---------------------------------------------------------------------------
  // Pause / resume / end-of-session
  // ---------------------------------------------------------------------------

  Future<void> pauseAll() => _engine.pause();

  Future<void> resumeAll() => _engine.resume();

  /// Fades out at the configured session-end duration and clears the
  /// active phase. Does not mutate persisted settings.
  Future<void> endSession() async {
    await _engine.fadeOutAndStop(
      duration: const Duration(
        milliseconds: AmbientDefaults.sessionEndFadeMs,
      ),
    );
    state = state.copyWith(
      currentlyPlaying: AmbientTrackId.none,
      activePhase: null,
    );
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------

  Future<void> _crossfadeTo(AmbientTrackId target) async {
    if (target == state.currentlyPlaying) return;

    final result = await _engine.crossfadeTo(
      target,
      duration: const Duration(
        milliseconds: AmbientDefaults.crossfadeDurationMs,
      ),
      targetVolume: state.settings.ambientVolume,
    );

    result.match(
      (failure) {
        debugPrint('AmbientNotifier: crossfadeTo($target) failed: $failure');
        state = state.copyWith(lastError: failure);
      },
      (_) {
        state = state.copyWith(
          currentlyPlaying: target,
          lastError: null,
        );
      },
    );
  }

  Future<void> _persist(AmbientSettings settings) async {
    final result = await _repository.save(settings);
    result.match(
      (failure) {
        debugPrint('AmbientNotifier: persist failed: $failure');
        state = state.copyWith(lastError: failure);
      },
      (_) {},
    );
  }

  Future<void> _disposeEngine() async {
    final engine = _cachedEngine;
    if (engine == null) return;
    try {
      await engine.dispose();
    } on Object catch (e) {
      debugPrint('AmbientNotifier: engine dispose failed: $e');
    }
  }

  AmbientAudioEngine get _engine =>
      _cachedEngine ?? ref.read(ambientAudioEngineProvider);
  AmbientSettingsRepository get _repository =>
      ref.read(ambientSettingsRepositoryProvider);
}
