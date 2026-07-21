import 'package:asyndence/features/ambient_sound/domain/entities/ambient_track.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';

/// Pure functions for navigating the ambient track catalog.
///
/// All operations are side-effect free and depend only on enum metadata.

/// Returns every track that may be selected for [phase], including the
/// [AmbientTrackId.none] sentinel.
///
/// Used by the per-phase track-picker dropdown in Settings to populate
/// its options list — guarantees the user can never select an
/// incompatible (track × phase) combination.
List<AmbientTrack> tracksForPhase(AmbientPhase phase) => AmbientTrackId.values
    .where((id) => id.compatiblePhases.contains(phase))
    .map(AmbientTrack.fromId)
    .toList(growable: false);

/// Returns every non-silent track in the catalog. Useful for asset
/// preloading and the attribution screen.
List<AmbientTrack> allPlayableTracks() => AmbientTrackId.values
    .where((id) => !id.isNone)
    .map(AmbientTrack.fromId)
    .toList(growable: false);
