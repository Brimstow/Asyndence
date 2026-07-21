import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/providers/biometric_bridge_providers.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/core/providers/recovery_bridge_providers.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';
import 'package:asyndence/features/recovery/domain/entities/recovery_protocol.dart';
import 'package:asyndence/features/recovery/domain/logic/recovery_selector.dart';
import 'package:asyndence/features/recovery/application/recovery_providers.dart';

part 'recovery_notifier.g.dart';

/// Orchestrates recovery recommendation logic:
///
/// 1. Check entitlement: Bio tier → AI path, Pro → heuristic path
/// 2. If Bio + has biometric snapshot → call AI service via InsForge
/// 3. If AI fails → fall back to heuristic [selectRecovery]
/// 4. Always returns a [RecoveryProtocol] (never null once loaded)
///
/// Also exposes [adaptiveBreakMultiplier] for D7.3 break timing.
@Riverpod(keepAlive: true)
class RecoveryNotifier extends _$RecoveryNotifier {
  @override
  AsyncValue<RecoveryResult> build() {
    // Trigger recomputation when session count or biometrics change.
    ref.watch(todaySessionCountProvider);
    ref.watch(currentBiometricSnapshotProvider);
    _computeRecovery();
    return const AsyncLoading();
  }

  Future<void> _computeRecovery() async {
    final canUseAi = ref.read(canAccessProvider(FeatureFlag.aiRecovery));
    final snapshot = ref.read(currentBiometricSnapshotProvider);
    final todayCount = ref.read(todaySessionCountProvider);
    final now = DateTime.now();

    // Bio tier + has biometric data → try AI
    if (canUseAi && snapshot != null) {
      final repo = ref.read(recoveryRepositoryProvider);
      if (repo != null) {
        final result = await repo.getPersonalizedRecovery(
          snapshot: snapshot,
          hour: now.hour,
          sessionCount: todayCount,
        );

        final recovered = result.fold(
          (failure) {
            debugPrint('AI recovery failed, falling back: $failure');
            return null;
          },
          (aiResult) => RecoveryResult(
            protocol: aiResult.protocol,
            adaptiveBreakMultiplier: aiResult.adaptiveBreakMultiplier,
            isAiGenerated: true,
          ),
        );

        if (recovered != null) {
          state = AsyncData(recovered);
          return;
        }
      }
    }

    // Heuristic fallback — works for all tiers
    final protocol = selectRecovery(
      hour: now.hour,
      sessionCount: todayCount,
      snapshot: snapshot,
    );

    state = AsyncData(RecoveryResult(
      protocol: protocol,
      adaptiveBreakMultiplier:
          snapshot != null ? _computeAdaptiveMultiplier(snapshot) : 1.0,
      isAiGenerated: false,
    ));
  }

  /// Refresh the recommendation (e.g. after a session completes).
  Future<void> refresh() async {
    state = const AsyncLoading();
    await _computeRecovery();
  }

  /// Compute break multiplier from biometric data when AI is unavailable.
  double _computeAdaptiveMultiplier(BiometricSnapshot snapshot) =>
      computeAdaptiveMultiplier(snapshot);
}

/// Pure function for adaptive break multiplier calculation.
///
/// Exported for direct testing.
double computeAdaptiveMultiplier(BiometricSnapshot snapshot) {
  final trend = snapshot.hrvTrend;

  // Crashed HRV → extend break significantly
  if (trend < -0.3) return 1.5;
  // Declining HRV → extend break moderately
  if (trend < -0.1) return 1.25;
  // Stable HRV → configured duration
  if (trend <= 0.1) return 1.0;
  // Rising HRV → suggest shorter break
  if (trend <= 0.3) return 0.85;
  // Strongly rising → shorter break
  return 0.75;
}

/// Wrapper combining protocol + adaptive timing + provenance.
class RecoveryResult {
  const RecoveryResult({
    required this.protocol,
    required this.adaptiveBreakMultiplier,
    required this.isAiGenerated,
  });

  final RecoveryProtocol protocol;
  final double adaptiveBreakMultiplier;
  final bool isAiGenerated;
}
