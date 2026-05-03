import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';
import 'package:pulse/features/breathing/application/breathing_notifier.dart';
import 'package:pulse/features/breathing/application/breathing_providers.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_status.dart';
import 'package:pulse/features/breathing/presentation/widgets/breathing_circle.dart';
import 'package:pulse/features/breathing/presentation/widgets/breathing_controls.dart';
import 'package:pulse/features/breathing/presentation/widgets/cycle_progress_indicator.dart';
import 'package:pulse/features/breathing/presentation/widgets/pattern_selector.dart';
import 'package:pulse/features/breathing/presentation/widgets/phase_flash_border.dart';
import 'package:pulse/features/breathing/presentation/widgets/technique_attribution.dart';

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
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: _buildContent(context, ref, state, notifier, patterns),
            ),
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
            onSelect: (pattern) => notifier.startExercise(pattern),
          ),
        ],
      );
    }

    // Active or paused: show breathing exercise.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Cycle indicator
        CycleProgressIndicator(
          currentCycle: breathingState.currentCycle,
          totalCycles: breathingState.totalCycles,
        ),
        const SizedBox(height: 40),

        // Animated circle with flash border
        PhaseFlashBorder(
          status: breathingState.status,
          enabled: true,
          child: BreathingCircle(
            status: breathingState.status,
            phaseProgress: breathingState.phaseProgress,
            phaseLabel: breathingState.status == BreathingStatus.paused
                ? 'Paused'
                : breathingState.currentPhase.type.label,
            phaseRemainingSeconds: breathingState.phaseRemainingSeconds,
          ),
        ),
        const SizedBox(height: 16),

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
}
