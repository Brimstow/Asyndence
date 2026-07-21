import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/core/providers/connectivity_provider.dart';
import 'package:asyndence/features/ambient_sound/presentation/widgets/ambient_volume_rail.dart';
import 'package:asyndence/features/breathing/application/breathing_notifier.dart';
import 'package:asyndence/features/breathing/application/breathing_providers.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/breathing/domain/logic/whm_helpers.dart';
import 'package:asyndence/features/breathing/presentation/widgets/breathing_circle.dart';
import 'package:asyndence/features/breathing/presentation/widgets/breathing_controls.dart';
import 'package:asyndence/features/breathing/presentation/widgets/cycle_progress_indicator.dart';
import 'package:asyndence/features/breathing/presentation/widgets/pattern_selector.dart';
import 'package:asyndence/features/breathing/presentation/widgets/phase_flash_border.dart';
import 'package:asyndence/features/breathing/presentation/widgets/technique_attribution.dart';
import 'package:asyndence/features/breathing/presentation/widgets/whm_safety_dialog.dart';
import 'package:asyndence/core/providers/settings_exports.dart';

/// Full-page breathing exercise screen.
///
/// Shows pattern selector when idle, animated circle during exercise.
/// Keyboard shortcuts: Space = pause/resume, Escape = stop/back.
class BreathingPage extends ConsumerWidget {
  const BreathingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(breathingNotifierProvider);
    final notifier = ref.read(breathingNotifierProvider.notifier);
    final patterns = ref.watch(availableBreathingPatternsProvider);

    final settings = ref.watch(settingsNotifierProvider).valueOrNull;
    final breakDefaultType = BreathingPatternType.fromName(
      settings?.preferredBreathingPattern,
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): () {
          if (state.isActive) {
            notifier.pause();
          } else if (state.status == BreathingStatus.paused) {
            notifier.resume();
          }
        },
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (state.isActive || state.status == BreathingStatus.paused) {
            notifier.stop();
          } else {
            context.go('/');
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () {
                if (state.isActive || state.status == BreathingStatus.paused) {
                  notifier.stop();
                }
                context.go('/');
              },
            ),
            title: Text(
              'Breathing',
              style: AppTypography.headline.copyWith(
                color: AppColors.onBackground,
              ),
            ),
          ),
          body: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  child: _buildContent(
                      context, ref, state, notifier, patterns, breakDefaultType),
                ),
              ),
              // Ambient volume rails: voice (left) + ambient bed (right).
              // Only shown during an active or paused breathing exercise so
              // they don't clutter the idle pattern-selector view.
              if (state.isActive || state.status == BreathingStatus.paused) ...[
                const Positioned(
                  left: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AmbientVolumeRail(channel: AmbientChannel.voice),
                  ),
                ),
                const Positioned(
                  right: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: AmbientVolumeRail(channel: AmbientChannel.ambient),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    breathingState,
    BreathingNotifier notifier,
    List patterns,
    BreathingPatternType? breakDefaultType,
  ) {
    // Idle or completed: show pattern selector.
    if (breathingState.status == BreathingStatus.idle ||
        breathingState.status == BreathingStatus.completed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Choose a breathing technique',
            style: AppTypography.headline.copyWith(
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 32),
          PatternSelector(
            patterns: List.from(patterns),
            onSelect: (pattern) =>
                _startPattern(context, ref, pattern, notifier),
            onSetBreakDefault: (pattern) {
              ref
                  .read(settingsNotifierProvider.notifier)
                  .updatePreferredBreathingPattern(pattern.type.name);
            },
            breakDefaultType: breakDefaultType,
          ),
        ],
      );
    }

    final isWhm = isWhmPattern(breathingState);

    // Phase label: WHM-specific labels during active exercise.
    final String phaseLabel;
    if (breathingState.status == BreathingStatus.paused) {
      phaseLabel = 'Paused';
    } else if (isWhm) {
      phaseLabel = whmPhaseLabel(breathingState);
    } else {
      phaseLabel = breathingState.currentPhase.type.label;
    }

    // Active or paused: show breathing exercise.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Cycle / Round indicator
        CycleProgressIndicator(
          currentCycle: breathingState.currentCycle,
          totalCycles: breathingState.totalCycles,
          labelPrefix: isWhm ? 'Round' : 'Cycle',
        ),
        const SizedBox(height: 40),

        // Animated circle with flash border
        PhaseFlashBorder(
          status: breathingState.status,
          enabled: true,
          child: BreathingCircle(
            status: breathingState.status,
            phaseProgress: breathingState.phaseProgress,
            phaseLabel: phaseLabel,
            phaseRemainingSeconds: breathingState.phaseRemainingSeconds,
            isOpenEnded: breathingState.isOpenEndedPhase,
          ),
        ),
        const SizedBox(height: 16),

        // WHM breath counter (e.g. "Breath 5 of 30")
        if (isWhm) ...[
          Builder(builder: (_) {
            final breathNum = whmBreathNumber(breathingState);
            if (breathNum == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Breath $breathNum of ${whmTotalBreaths(breathingState.pattern)}',
                style: AppTypography.label.copyWith(
                  color: AppColors.breakPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }),
        ],

        // Pattern name
        Text(
          breathingState.pattern.name,
          style: AppTypography.label.copyWith(
            color: AppColors.onSurfaceDim,
          ),
        ),
        const SizedBox(height: 32),

        // Controls
        BreathingControls(
          status: breathingState.status,
          onPause: notifier.pause,
          onResume: notifier.resume,
          onSkipPhase: notifier.skipPhase,
          onStop: notifier.stop,
          skipLabel: breathingState.isOpenEndedPhase ? 'End Hold' : null,
        ),
        const SizedBox(height: 24),

        // Attribution
        TechniqueAttribution(
          patternName: breathingState.pattern.name,
          attribution: breathingState.pattern.attribution,
        ),
      ],
    );
  }

  /// Starts a breathing exercise, showing the WHM safety dialog first if needed.
  ///
  /// On cloud-only platforms (iOS / Android / web), warns the user via a
  /// SnackBar when offline so they understand spoken coaching won't play
  /// this session — only phase tones. Desktop users get Piper auto-degrade
  /// transparently and don't need a warning. See
  /// `docs/specs/voice-offline-strategy.md` § 4.4.
  Future<void> _startPattern(
    BuildContext context,
    WidgetRef ref,
    BreathingPattern pattern,
    BreathingNotifier notifier,
  ) async {
    if (pattern.type == BreathingPatternType.wimHofMethod) {
      final prefs = await SharedPreferences.getInstance();
      final acknowledged = prefs.getBool(kWhmSafetyAcknowledgedKey) ?? false;
      if (!acknowledged && context.mounted) {
        final accepted = await showWhmSafetyDialog(context);
        if (accepted != true) return;
        await prefs.setBool(kWhmSafetyAcknowledgedKey, true);
      }
    }
    if (context.mounted &&
        isCloudOnlyTtsPlatform &&
        !ref.read(isOnlineProvider)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Offline \u2014 phase tones only. Spoken coaching needs internet.',
          ),
          duration: Duration(seconds: 4),
        ),
      );
    }
    notifier.startExercise(pattern);
  }
}
