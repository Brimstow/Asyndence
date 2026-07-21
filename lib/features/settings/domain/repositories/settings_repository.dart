import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/core/utils/either.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';

/// Contract for persisting user settings.
abstract interface class SettingsRepository {
  Future<Either<Failure, UserSettings>> load();
  Future<Either<Failure, void>> save(UserSettings settings);
}
