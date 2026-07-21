import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_notifier.dart';
import 'package:asyndence/features/ambient_sound/domain/enums/ambient_phase.dart';
import 'package:asyndence/features/ambient_sound/presentation/widgets/ambient_track_picker_tile.dart';

/// Composite section mounted inside the global [SettingsPage].
///
/// Layout:
/// 1. Section header: "AMBIENT SOUND".
/// 2. Master enable toggle.
/// 3. Per-phase track picker tiles (wind-down / breathing / ramp-up).
/// 4. Voice + ambient volume sliders mirroring the breathing-screen rails
///    so the values can also be tuned outside an active session.
///
/// All mutations are persisted automatically by [AmbientNotifier].
class AmbientSettingsSection extends ConsumerWidget {
  const AmbientSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(ambientNotifierProvider).settings;
    final notifier = ref.read(ambientNotifierProvider.notifier);
    final enabled = settings.enabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'AMBIENT SOUND',
          style: AppTypography.caption.copyWith(
            color: AppColors.onSurfaceDim,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 24),

        // Master enable toggle
        _ToggleRow(
          label: 'Ambient layer',
          value: enabled,
          onChanged: notifier.setEnabled,
        ),

        if (!enabled) ...[
          const SizedBox(height: 8),
          Text(
            'Phases will run silently between voice cues.',
            style: AppTypography.caption.copyWith(
              color: AppColors.onSurfaceDim,
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Per-phase track pickers
        AmbientTrackPickerTile(
          phase: AmbientPhase.windDown,
          enabled: enabled,
        ),
        AmbientTrackPickerTile(
          phase: AmbientPhase.breathing,
          enabled: enabled,
        ),
        AmbientTrackPickerTile(
          phase: AmbientPhase.rampUp,
          enabled: enabled,
        ),

        const SizedBox(height: 16),

        // Voice volume slider
        _LabeledSlider(
          label: 'Voice volume',
          icon: Icons.record_voice_over,
          value: settings.voiceVolume,
          onChanged: notifier.setVoiceVolume,
        ),
        const SizedBox(height: 16),

        // Ambient volume slider (greyed when master is off)
        _LabeledSlider(
          label: 'Ambient volume',
          icon: Icons.music_note,
          value: settings.ambientVolume,
          onChanged: enabled ? notifier.setAmbientVolume : null,
        ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.body.copyWith(color: AppColors.onSurface),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.breakPrimary,
          ),
        ],
      );
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final disabled = onChanged == null;
    final color = disabled ? AppColors.onSurfaceDim : AppColors.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(label, style: AppTypography.body.copyWith(color: color)),
            const Spacer(),
            Text(
              '${(value * 100).round()}%',
              style: AppTypography.caption.copyWith(color: color),
            ),
          ],
        ),
        Slider(
          value: value.clamp(0.0, 1.0),
          onChanged: onChanged,
          activeColor: AppColors.breakPrimary,
          inactiveColor: AppColors.surface,
        ),
      ],
    );
  }
}
