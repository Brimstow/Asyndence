import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_notifier.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_track_id.dart';
import 'package:asyndence/features/ambient_sound/domain/logic/track_catalog.dart';

/// Settings tile that lets the user pick which ambient track plays during
/// a given [AmbientPhase].
///
/// The dropdown is populated from [tracksForPhase] so only tracks declared
/// compatible with the phase appear (compile-time safety from the
/// `AmbientTrackId` enum). The "None" sentinel is always included so a
/// phase can be silenced without disabling the whole layer.
class AmbientTrackPickerTile extends ConsumerWidget {
  const AmbientTrackPickerTile({
    super.key,
    required this.phase,
    this.enabled = true,
  });

  final AmbientPhase phase;

  /// When false the dropdown is greyed out (master ambient toggle off).
  final bool enabled;

  AmbientTrackId _currentTrackId(WidgetRef ref) {
    final settings = ref.watch(ambientNotifierProvider).settings;
    return switch (phase) {
      AmbientPhase.windDown => settings.windDownTrack,
      AmbientPhase.breathing => settings.breathingTrack,
      AmbientPhase.rampUp => settings.rampUpTrack,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = _currentTrackId(ref);
    final tracks = tracksForPhase(phase);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            phase.displayName,
            style: AppTypography.body.copyWith(
              color: enabled ? AppColors.onSurface : AppColors.onSurfaceDim,
            ),
          ),
          Flexible(
            child: DropdownButton<AmbientTrackId>(
              value: current,
              dropdownColor: AppColors.surface,
              style: AppTypography.body,
              isExpanded: true,
              alignment: AlignmentDirectional.centerEnd,
              selectedItemBuilder: (_) => [
                for (final track in tracks)
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      track.displayName,
                      style: AppTypography.body.copyWith(
                        color: enabled
                            ? AppColors.onSurface
                            : AppColors.onSurfaceDim,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                    ),
                  ),
              ],
              items: [
                for (final track in tracks)
                  DropdownMenuItem<AmbientTrackId>(
                    value: track.id,
                    child: Text(track.displayName),
                  ),
              ],
              onChanged: enabled
                  ? (value) {
                      if (value == null) return;
                      ref
                          .read(ambientNotifierProvider.notifier)
                          .setTrackForPhase(phase, value);
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
