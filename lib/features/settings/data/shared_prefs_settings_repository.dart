import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';
import 'package:asyndence/features/settings/domain/repositories/settings_repository.dart';

/// SharedPreferences-backed implementation of [SettingsRepository].
///
/// Stores settings as a JSON string under a single key.
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'user_settings';

  @override
  Future<Either<Failure, UserSettings>> load() async {
    try {
      final raw = _prefs.getString(_key);
      if (raw == null) return const Right(UserSettings());
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return Right(UserSettings.fromJson(json));
    } on Exception catch (e) {
      return Left(StorageFailure('Failed to load settings: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> save(UserSettings settings) async {
    try {
      final json = jsonEncode(settings.toJson());
      await _prefs.setString(_key, json);
      return const Right(null);
    } on Exception catch (e) {
      return Left(StorageFailure('Failed to save settings: $e'));
    }
  }
}
