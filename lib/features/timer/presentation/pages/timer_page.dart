import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pulse/core/providers/app_providers.dart';
import 'package:pulse/core/providers/auth_exports.dart';
import 'package:pulse/features/timer/application/timer_notifier.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';
import 'package:pulse/features/timer/presentation/widgets/break_breathing_prompt.dart';
import 'package:pulse/features/timer/presentation/widgets/phase_indicator.dart';
import 'package:pulse/features/timer/presentation/widgets/free_tier_stats.dart';
import 'package:pulse/features/timer/presentation/widgets/ramp_up_overlay.dart';
import 'package:pulse/features/timer/presentation/widgets/session_counter.dart';
import 'package:pulse/features/timer/presentation/widgets/timer_controls.dart';
import 'package:pulse/features/timer/presentation/widgets/timer_display.dart';
import 'package:pulse/features/timer/presentation/widgets/wind_down_overlay.dart';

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
      TimerStatus.breakTime ||
      TimerStatus.breakPaused =>
        timerState.breakDurationSeconds,
      _ => timerState.focusDurationSeconds,
    };

    void startWithSettings() =>
        notifier.start(focusMinutes: focusMinutes, breakMinutes: breakMinutes);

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
              Center(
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
                      TimerDisplay(
                        remainingSeconds: timerState.remainingSeconds,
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
                      const SizedBox(height: 24),
                      SessionCounter(
                        completedSessions: timerState.completedSessions,
                      ),
                      const SizedBox(height: 16),
                      const FreeTierStats(),
                    ],
                  ),
                ),
              ),
              // Self-managing overlays
              const WindDownOverlay(),
              const BreakBreathingPrompt(),
              const RampUpOverlay(),
              // Navigation — top right
              Positioned(
                top: 16,
                right: 16,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AuthStatusChip(),
                    const SizedBox(width: 4),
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
              ),
              // Breathing — top left
              Positioned(
                top: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.air_rounded),
                  tooltip: 'Breathing Exercises',
                  onPressed: () => context.go('/breathing'),
                ),
              ),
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
