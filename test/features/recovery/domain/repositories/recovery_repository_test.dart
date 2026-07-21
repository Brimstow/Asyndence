import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/recovery/domain/entities/recovery_protocol.dart';
import 'package:asyndence/features/recovery/domain/repositories/recovery_repository.dart';
import 'package:asyndence/features/recovery/domain/enums/recovery_type.dart';

void main() {
  group('AiRecoveryResult', () {
    test('wraps protocol and multiplier', () {
      const protocol = RecoveryProtocol(
        type: RecoveryType.fullBreathing,
        title: 'HRV Recovery',
        description: 'Your HRV is declining.',
        durationSeconds: 300,
        breathingPattern: BreathingPatternType.breathing478,
        breathingCycles: 5,
      );

      const result = AiRecoveryResult(
        protocol: protocol,
        adaptiveBreakMultiplier: 1.35,
      );

      expect(result.protocol.type, RecoveryType.fullBreathing);
      expect(result.protocol.title, 'HRV Recovery');
      expect(result.adaptiveBreakMultiplier, 1.35);
    });

    test('multiplier defaults work correctly', () {
      const protocol = RecoveryProtocol(
        type: RecoveryType.microReset,
        title: 'Quick',
        description: 'Quick reset',
        durationSeconds: 45,
      );

      const result = AiRecoveryResult(
        protocol: protocol,
        adaptiveBreakMultiplier: 1.0,
      );

      expect(result.adaptiveBreakMultiplier, 1.0);
      expect(result.protocol.breathingPattern, isNull);
      expect(result.protocol.breathingCycles, isNull);
    });
  });
}
