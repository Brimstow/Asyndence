import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/providers/break_prompt_providers.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/core/providers/recovery_bridge_providers.dart';
import 'package:asyndence/core/providers/settings_exports.dart';
import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Bottom-sheet card that prompts the user to start a breathing exercise
/// during their break period.
///
/// Self-managing visibility:
/// - Shows 2-3s after break starts
/// - Auto-collapses after 15s
/// - Tracks dismissals: 3+ = stop showing for rest of day
/// - Only shows for Pro+ (breathingExercises feature flag)
class BreakBreathingPrompt extends ConsumerStatefulWidget {
  const BreakBreathingPrompt({super.key});

  @override
  ConsumerState<BreakBreathingPrompt> createState() =>
      _BreakBreathingPromptState();
}

class _BreakBreathingPromptState extends ConsumerState<BreakBreathingPrompt> {
  bool _visible = false;
  Timer? _showTimer;
  Timer? _autoCollapseTimer;

  @override
  void dispose() {
    _showTimer?.cancel();
    _autoCollapseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(timerNotifierProvider);
    final canAccess =
        ref.watch(canAccessProvider(FeatureFlag.breathingExercises));
    final dismissCount = ref.watch(breakPromptDismissCountProvider);
    final recovery = ref.watch(recommendedRecoveryProvider);
    final isAi = ref.watch(isAiRecoveryProvider);
    final settings = ref.watch(settingsNotifierProvider).valueOrNull;

    final isBreak = timerState.status == TimerStatus.breakTime;

    // Gate: structured breaks handle breathing automatically — prompt only in free mode.
    if (settings?.breakMode != 'free') {
      _hide();
      return const SizedBox.shrink();
    }

    // Gate: not pro, 3+ dismissals, or no recovery recommendation
    if (!canAccess || dismissCount >= 3 || recovery == null) {
      _hide();
      return const SizedBox.shrink();
    }

    // Show with delay when break starts.
    if (isBreak && !_visible) {
      _scheduleShow();
    } else if (!isBreak) {
      _hide();
    }

    if (!_visible) return const SizedBox.shrink();

    return Positioned(
      bottom: 24,
      left: 32,
      right: 32,
      child: Card(
        color: AppColors.surface,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.breakPrimary.withValues(alpha: 0.3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      recovery.title,
                      style: AppTypography.label.copyWith(
                        color: AppColors.breakPrimary,
                      ),
                    ),
                  ),
                  if (isAi)
                    Text(
                      'AI',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.breakPrimary.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                recovery.description,
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  FilledButton(
                    onPressed: () => context.go('/breathing'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.breakPrimary,
                      foregroundColor: AppColors.background,
                    ),
                    child: const Text('Start Breathing'),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: _dismiss,
                    child: Text(
                      'Not now',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.onSurfaceDim,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _scheduleShow() {
    if (_showTimer != null) return;
    _showTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _visible = true);
        _autoCollapseTimer = Timer(const Duration(seconds: 15), () {
          if (mounted) _hide();
        });
      }
    });
  }

  void _hide() {
    _showTimer?.cancel();
    _showTimer = null;
    _autoCollapseTimer?.cancel();
    _autoCollapseTimer = null;
    if (_visible && mounted) {
      setState(() => _visible = false);
    }
  }

  void _dismiss() {
    ref.read(breakPromptDismissCountProvider.notifier).dismiss();
    _hide();
  }
}
