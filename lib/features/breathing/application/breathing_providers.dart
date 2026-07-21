import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/breathing/application/breathing_notifier.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:asyndence/core/providers/settings_exports.dart';

part 'breathing_providers.g.dart';

/// The currently selected breathing pattern type.
///
/// Defaults to [BreathingPatternType.boxBreathing]. Updated when the user
/// picks a different technique in the pattern selector UI.
@Riverpod(keepAlive: true)
class SelectedBreathingPatternType extends _$SelectedBreathingPatternType {
  @override
  BreathingPatternType build() => BreathingPatternType.boxBreathing;

  void select(BreathingPatternType type) {
    state = type;
  }
}

/// Builds the [BreathingPattern] for the currently selected type.
///
/// This is a derived provider — always reflects the latest selection.
@riverpod
BreathingPattern selectedBreathingPattern(SelectedBreathingPatternRef ref) {
  final type = ref.watch(selectedBreathingPatternTypeProvider);
  return patternForType(type);
}

/// Whether a breathing exercise is currently active (running, not paused).
@riverpod
bool isBreathingActive(IsBreathingActiveRef ref) {
  final state = ref.watch(breathingNotifierProvider);
  return state.isActive;
}

/// Whether a breathing exercise is in progress (active or paused).
@riverpod
bool isBreathingInProgress(IsBreathingInProgressRef ref) {
  final state = ref.watch(breathingNotifierProvider);
  return state.isActive || state.status == BreathingStatus.paused;
}

/// All available breathing patterns for display in the pattern selector.
///
/// Personal-use patterns (e.g. WHM) are included only when
/// [UserSettings.enablePersonalPatterns] is true or in debug builds.
@riverpod
List<BreathingPattern> availableBreathingPatterns(
  AvailableBreathingPatternsRef ref,
) {
  final patterns = [
    boxBreathing(),
    breathing478(),
    resonanceBreathing(),
    nasalReduced(),
  ];

  final settings = ref.watch(settingsNotifierProvider).valueOrNull;
  if (kDebugMode || (settings?.enablePersonalPatterns ?? false)) {
    patterns.add(wimHofMethod());
  }

  return patterns;
}
