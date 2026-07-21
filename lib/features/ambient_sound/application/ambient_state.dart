import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

part 'ambient_state.freezed.dart';

/// Runtime state of the ambient audio channel.
///
/// [settings] is the user-controlled persistent configuration.
/// [currentlyPlaying] reflects what the engine is actually playing right
/// now (may briefly differ from [settings] during a phase transition).
/// [activePhase] is `null` outside of an active timer session.
/// [lastError] surfaces non-fatal failures so the UI can display a
/// recoverable banner; the channel keeps running with degraded behaviour.
@freezed
abstract class AmbientState with _$AmbientState {
  const factory AmbientState({
    required AmbientSettings settings,
    required AmbientTrackId currentlyPlaying,
    required bool isInitialized,
    AmbientPhase? activePhase,
    Failure? lastError,
  }) = _AmbientState;

  const AmbientState._();

  /// Initial state used before [AmbientNotifier.initialize] resolves.
  /// Plays nothing, with default settings.
  factory AmbientState.initial() => AmbientState(
        settings: AmbientSettings.defaults(),
        currentlyPlaying: AmbientTrackId.none,
        isInitialized: false,
      );
}
