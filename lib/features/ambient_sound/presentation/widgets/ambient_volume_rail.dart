import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/features/ambient_sound/application/ambient_notifier.dart';

/// Which mixer channel a [AmbientVolumeRail] controls.
enum AmbientChannel {
  /// Voice / TTS / cue channel (managed by `AudioCueService`, not the
  /// ambient engine — the rail just persists the slider value via the
  /// `AmbientNotifier`).
  voice,

  /// Looping ambient bed (managed by `AmbientAudioEngine`).
  ambient,
}

/// Slim vertical slider rail used as an overlay on the breathing screen.
///
/// Displays the channel icon at the bottom, then a vertical slider, then
/// a percentage label at the top. Tap on the icon to mute / unmute (the
/// slider value is preserved across mute toggles). Drag the slider to
/// adjust volume continuously.
///
/// Each instance is bound to a single channel via [channel]; the widget
/// reads the matching value from [AmbientNotifier] state and writes back
/// through the corresponding setter.
class AmbientVolumeRail extends ConsumerStatefulWidget {
  const AmbientVolumeRail({
    super.key,
    required this.channel,
  });

  final AmbientChannel channel;

  @override
  ConsumerState<AmbientVolumeRail> createState() => _AmbientVolumeRailState();
}

class _AmbientVolumeRailState extends ConsumerState<AmbientVolumeRail> {
  /// Last non-zero volume so tap-to-unmute restores the prior level.
  double _restoreVolume = 0.5;

  IconData get _icon => switch (widget.channel) {
        AmbientChannel.voice => Icons.record_voice_over,
        AmbientChannel.ambient => Icons.music_note,
      };

  IconData get _mutedIcon => switch (widget.channel) {
        AmbientChannel.voice => Icons.voice_over_off,
        AmbientChannel.ambient => Icons.music_off,
      };

  String get _label => switch (widget.channel) {
        AmbientChannel.voice => 'Voice',
        AmbientChannel.ambient => 'Ambient',
      };

  double _readValue() {
    final settings = ref.watch(ambientNotifierProvider).settings;
    return widget.channel == AmbientChannel.voice
        ? settings.voiceVolume
        : settings.ambientVolume;
  }

  Future<void> _write(double value) async {
    final notifier = ref.read(ambientNotifierProvider.notifier);
    if (widget.channel == AmbientChannel.voice) {
      await notifier.setVoiceVolume(value);
    } else {
      await notifier.setAmbientVolume(value);
    }
  }

  void _toggleMute(double current) {
    if (current > 0) {
      _restoreVolume = current;
      _write(0);
    } else {
      _write(_restoreVolume == 0 ? 0.5 : _restoreVolume);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = _readValue();
    final muted = value <= 0;

    return Semantics(
      label: '$_label volume',
      value: '${(value * 100).round()}%',
      slider: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Percentage readout
          Text(
            '${(value * 100).round()}%',
            style: const TextStyle(
              color: AppColors.onSurfaceDim,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          // Vertical slider — RotatedBox is the canonical Flutter idiom.
          SizedBox(
            height: 180,
            width: 40,
            child: RotatedBox(
              quarterTurns: -1,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 7,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 14,
                  ),
                  activeTrackColor: AppColors.breakPrimary,
                  inactiveTrackColor: AppColors.surfaceVariant,
                  thumbColor: AppColors.breakPrimary,
                  overlayColor: AppColors.breakPrimary.withValues(alpha: 0.2),
                ),
                child: Slider(
                  value: value.clamp(0.0, 1.0),
                  onChanged: _write,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Channel icon — tap to mute / unmute
          IconButton(
            icon: Icon(
              muted ? _mutedIcon : _icon,
              size: 20,
              color: muted ? AppColors.onSurfaceDim : AppColors.onSurface,
            ),
            tooltip: muted ? 'Unmute $_label' : 'Mute $_label',
            onPressed: () => _toggleMute(value),
          ),
        ],
      ),
    );
  }
}
