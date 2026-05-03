import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:pulse/features/breathing/application/breathing_notifier.dart';
import 'package:pulse/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_status.dart';
import 'package:pulse/features/breathing/domain/logic/breathing_patterns.dart';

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
  return _patternForType(type);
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
@riverpod
List<BreathingPattern> availableBreathingPatterns(
  AvailableBreathingPatternsRef ref,
) =>
    [
      boxBreathing(),
      breathing478(),
      resonanceBreathing(),
      nasalReduced(),
    ];

/// Maps a [BreathingPatternType] to its concrete [BreathingPattern].
BreathingPattern _patternForType(BreathingPatternType type) => switch (type) {
      BreathingPatternType.boxBreathing => boxBreathing(),
      BreathingPatternType.breathing478 => breathing478(),
      BreathingPatternType.resonanceBreathing => resonanceBreathing(),
      BreathingPatternType.nasalReduced => nasalReduced(),
      BreathingPatternType.custom => boxBreathing(), // fallback for custom
    };
