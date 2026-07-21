import 'package:fpdart/fpdart.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';

/// Contract for persisting [AmbientSettings].
///
/// Implementations are responsible for serialisation, storage, and recovery
/// from corrupt persisted data (typically by returning [AmbientSettings.defaults]).
/// All methods return [Either] — no exceptions escape the boundary.
abstract interface class AmbientSettingsRepository {
  /// Loads the persisted settings, returning [AmbientSettings.defaults] when
  /// no record exists. [Left] only when storage I/O itself fails.
  Future<Either<Failure, AmbientSettings>> load();

  /// Persists [settings], overwriting any previous record.
  Future<Either<Failure, Unit>> save(AmbientSettings settings);
}
