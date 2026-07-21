import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:asyndence/core/constants/ambient_defaults.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

part 'ambient_track.freezed.dart';

/// A resolved ambient track ready for playback.
///
/// Combines the immutable enum metadata ([AmbientTrackId]) with a
/// fully-qualified asset path, so infrastructure code does not need to
/// recompute the path. Created via [AmbientTrack.fromId].
@freezed
abstract class AmbientTrack with _$AmbientTrack {
  const factory AmbientTrack({
    required AmbientTrackId id,
    required String displayName,
    required String assetPath,
    required List<AmbientPhase> compatiblePhases,
    required String attribution,
  }) = _AmbientTrack;

  const AmbientTrack._();

  /// Resolves an [AmbientTrackId] into a playable [AmbientTrack] with the
  /// asset path computed from [AmbientDefaults.assetBasePath].
  ///
  /// For [AmbientTrackId.none] the asset path is empty; callers must check
  /// [isSilent] before attempting to load it.
  factory AmbientTrack.fromId(AmbientTrackId id) => AmbientTrack(
        id: id,
        displayName: id.displayName,
        assetPath: id.isNone
            ? ''
            : '${AmbientDefaults.assetBasePath}${id.assetFilename}',
        compatiblePhases: id.compatiblePhases,
        attribution: id.attribution,
      );

  /// True when this track represents "no ambient sound".
  bool get isSilent => id.isNone;

  /// Whether this track is allowed to play in [phase].
  bool isCompatibleWith(AmbientPhase phase) => compatiblePhases.contains(phase);
}
