import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';
import 'package:asyndence/features/recovery/domain/entities/recovery_protocol.dart';

/// Interface for fetching AI-personalized recovery recommendations.
///
/// Implementations call the InsForge AI Gateway with biometric data
/// and return a [RecoveryProtocol] along with an adaptive break multiplier.
abstract class RecoveryRepository {
  /// Fetches an AI-personalized recovery protocol based on [snapshot].
  ///
  /// Returns [AiRecoveryResult] containing the protocol and an adaptive
  /// break multiplier (1.0 = no change, >1.0 = extend, <1.0 = shorten).
  ///
  /// Returns [Left(Failure)] on network errors, auth failures, or
  /// unparseable AI responses.
  Future<Either<Failure, AiRecoveryResult>> getPersonalizedRecovery({
    required BiometricSnapshot snapshot,
    required int hour,
    required int sessionCount,
  });
}

/// Result from the AI recovery service.
///
/// Wraps a [RecoveryProtocol] with an adaptive break multiplier that
/// suggests how to adjust the configured break duration.
class AiRecoveryResult {
  const AiRecoveryResult({
    required this.protocol,
    required this.adaptiveBreakMultiplier,
  });

  final RecoveryProtocol protocol;

  /// Break duration multiplier: 1.0 = no change, 1.5 = extend 50%, etc.
  /// Clamped to [0.5, 2.0].
  final double adaptiveBreakMultiplier;
}
