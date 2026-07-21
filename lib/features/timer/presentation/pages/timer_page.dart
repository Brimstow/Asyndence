import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/providers/app_providers.dart';
import 'package:asyndence/core/providers/auth_exports.dart';
import 'package:asyndence/core/providers/break_phase_bridge_providers.dart';
import 'package:asyndence/core/providers/ambient_phase_bridge_providers.dart';
import 'package:asyndence/core/providers/breathing_exports.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';
import 'package:asyndence/features/timer/presentation/widgets/break_breathing_prompt.dart';
import 'package:asyndence/features/timer/presentation/widgets/phase_indicator.dart';
import 'package:asyndence/features/timer/presentation/widgets/free_tier_stats.dart';
import 'package:asyndence/features/timer/presentation/widgets/ramp_up_overlay.dart';
import 'package:asyndence/features/timer/presentation/widgets/session_counter.dart';
import 'package:asyndence/features/timer/presentation/widgets/timer_controls.dart';
import 'package:asyndence/features/timer/presentation/widgets/timer_display.dart';
import 'package:asyndence/features/timer/presentation/widgets/wind_down_overlay.dart';

/// Main timer screen — composes all timer widgets.
///
/// ConsumerWidget that watches [timerNotifierProvider] and passes
/// data down to dumb child widgets.
class TimerPage extends ConsumerWidget {
  const TimerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerNotifierProvider);
    final notifier = ref.read(timerNotifierProvider.notifier);
    final settings = ref.watch(userSettingsProvider);

    // Read focus/break from settings
    final focusMinutes = settings.focusMinutes;
    final breakMinutes = settings.breakMinutes;

    // Total seconds for progress calculation
    final totalSeconds = switch (timerState.status) {
      TimerStatus.focusing ||
      TimerStatus.paused =>
        timerState.focusDurationSeconds,
      TimerStatus.windDown => timerState.windDownSeconds,
      TimerStatus.breakTime ||
      TimerStatus.breakPaused =>
        timerState.breakDurationSeconds,
      TimerStatus.rampUp => timerState.rampUpSeconds,
      _ => focusMinutes * 60, // idle/completed: show settings-based duration
    };

    // Remaining seconds: use settings-based value when idle so the display
    // always reflects the user's configured duration, not the hardcoded default.
    final displayRemaining = timerState.status == TimerStatus.idle
        ? focusMinutes * 60
        : timerState.remainingSeconds;

    void startWithSettings() =>
        notifier.start(focusMinutes: focusMinutes, breakMinutes: breakMinutes);

    // Structured breathing replaces the timer area with BreathingCircle.
    final isStructuredBreathing = timerState.status == TimerStatus.breakTime &&
        timerState.breakPhase == BreakPhase.breathing;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.space): () =>
            _handleSpacebar(timerState.status, notifier, startWithSettings),
        const SingleActivator(LogicalKeyboardKey.escape): notifier.reset,
        const SingleActivator(LogicalKeyboardKey.enter): () =>
            _handleEnter(timerState.status, startWithSettings),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  // Top nav bar with symmetric spacing
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 16,
                      left: 16,
                      right: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AuthStatusChip(),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(Icons.air_rounded),
                              tooltip: 'Breathing Exercises',
                              onPressed: () => context.go('/breathing'),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.history_rounded),
                              tooltip: 'Session History',
                              onPressed: () => context.go('/history'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.bar_chart_rounded),
                              tooltip: 'Analytics',
                              onPressed: () => context.go('/analytics'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.settings_rounded),
                              tooltip: 'Settings',
                              onPressed: () => context.go('/settings'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Main scrollable content
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            PhaseIndicator(status: timerState.status),
                            const SizedBox(height: 32),
                            // Timer area: switch between ring countdown and
                            // breathing circle with animated cross-fade.
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              switchInCurve: Curves.easeIn,
                              switchOutCurve: Curves.easeOut,
                              child: isStructuredBreathing
                                  ? const _BreathingView(
                                      key: ValueKey('breathing'),
                                    )
                                  : Column(
                                      key: const ValueKey('timer'),
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TimerDisplay(
                                          remainingSeconds: displayRemaining,
                                          totalSeconds: totalSeconds,
                                          status: timerState.status,
                                        ),
                                        const SizedBox(height: 40),
                                        TimerControls(
                                          status: timerState.status,
                                          onStart: startWithSettings,
                                          onPause: notifier.pause,
                                          onResume: notifier.resume,
                                          onSkip: notifier.skip,
                                          onReset: notifier.reset,
                                        ),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: 24),
                            const SessionCounter(),
                            const SizedBox(height: 16),
                            const FreeTierStats(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Legacy overlays (border glow, completed card, breathing prompt)
              const WindDownOverlay(),
              const RampUpOverlay(),
              const BreakBreathingPrompt(),
              // Bridge watcher: keeps break-phase bridge alive during structured breaks.
              // Invisible widget that dispatches phaseComplete when breathing finishes.
              Consumer(builder: (context, ref, _) {
                ref.watch(breakPhaseBridgeProvider);
                return const SizedBox.shrink();
              }),
              // Bridge watcher: keeps ambient-phase bridge alive so the
              // ambient layer reacts to TimerStatus / BreakPhase changes.
              Consumer(builder: (context, ref, _) {
                ref.watch(ambientPhaseBridgeProvider);
                return const SizedBox.shrink();
              }),
              // Debug-only biometric panel entry — bottom right
              if (kDebugMode)
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.biotech_outlined),
                    tooltip: 'Biometric debug',
                    onPressed: () => context.go('/biometric'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSpacebar(
    TimerStatus status,
    TimerNotifier notifier,
    VoidCallback startWithSettings,
  ) {
    switch (status) {
      case TimerStatus.idle:
      case TimerStatus.completed:
        startWithSettings();
      case TimerStatus.focusing:
      case TimerStatus.breakTime:
      case TimerStatus.windDown:
      case TimerStatus.rampUp:
        notifier.pause();
      case TimerStatus.paused:
      case TimerStatus.breakPaused:
        notifier.resume();
    }
  }

  void _handleEnter(TimerStatus status, VoidCallback startWithSettings) {
    switch (status) {
      case TimerStatus.idle:
      case TimerStatus.completed:
        startWithSettings();
      case _:
        break;
    }
  }
}

/// Inline breathing view shown during structured breathing phase.
///
/// Replaces the TimerDisplay+TimerControls area with a BreathingCircle
/// and breathing-specific controls. Placed inside the Column via
/// AnimatedSwitcher for smooth transitions.
class _BreathingView extends ConsumerWidget {
  const _BreathingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breathingState = ref.watch(breathingNotifierProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          breathingState.pattern.name,
          style: AppTypography.label.copyWith(
            color: AppColors.breakPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Cycle ${breathingState.currentCycle} of ${breathingState.totalCycles}',
          style: AppTypography.caption.copyWith(
            color: AppColors.onSurfaceDim,
          ),
        ),
        const SizedBox(height: 24),
        BreathingCircle(
          status: breathingState.status,
          phaseProgress: breathingState.phaseProgress,
          phaseLabel: breathingState.currentPhase.type.label,
          phaseRemainingSeconds: breathingState.phaseRemainingSeconds,
          isOpenEnded: breathingState.isOpenEndedPhase,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (breathingState.isActive)
              TextButton.icon(
                onPressed: () =>
                    ref.read(breathingNotifierProvider.notifier).pause(),
                icon: const Icon(Icons.pause_rounded, size: 18),
                label: const Text('Pause'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onSurfaceDim,
                ),
              )
            else if (breathingState.status.name == 'paused')
              TextButton.icon(
                onPressed: () =>
                    ref.read(breathingNotifierProvider.notifier).resume(),
                icon: const Icon(Icons.play_arrow_rounded, size: 18),
                label: const Text('Resume'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onSurfaceDim,
                ),
              ),
            const SizedBox(width: 16),
            TextButton.icon(
              onPressed: () => ref.read(timerNotifierProvider.notifier).skip(),
              icon: const Icon(Icons.skip_next_rounded, size: 18),
              label: const Text('Skip'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.onSurfaceDim,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
