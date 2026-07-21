import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/ambient_sound/domain/entities/ambient_settings.dart';
import 'package:asyndence/features/ambient_sound/domain/repositories/ambient_settings_repository.dart';

/// SharedPreferences-backed implementation of [AmbientSettingsRepository].
///
/// Persists [AmbientSettings] as a JSON blob under [_prefsId]. Corrupt or
/// unparseable records fall back to [AmbientSettings.defaults] — the user
/// never sees a hard error; we just lose their last-used overrides.
class SharedPreferencesAmbientRepository implements AmbientSettingsRepository {
  SharedPreferencesAmbientRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _prefsId = 'ambient.settings.v1';

  @override
  Future<Either<Failure, AmbientSettings>> load() async {
    try {
      final raw = _prefs.getString(_prefsId);
      if (raw == null) return Right(AmbientSettings.defaults());

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        debugPrint(
          'SharedPreferencesAmbientRepository: '
          'corrupt payload (not a JSON object), falling back to defaults',
        );
        return Right(AmbientSettings.defaults());
      }
      return Right(AmbientSettings.fromJson(decoded));
    } on FormatException catch (e) {
      debugPrint(
        'SharedPreferencesAmbientRepository: malformed JSON ($e), '
        'falling back to defaults',
      );
      return Right(AmbientSettings.defaults());
    } on Object catch (e) {
      // Includes type errors thrown during fromJson when an unknown enum
      // name was persisted by an older app version.
      debugPrint(
        'SharedPreferencesAmbientRepository: load failed ($e), '
        'falling back to defaults',
      );
      return Right(AmbientSettings.defaults());
    }
  }

  @override
  Future<Either<Failure, Unit>> save(AmbientSettings settings) async {
    try {
      final encoded = jsonEncode(settings.toJson());
      final ok = await _prefs.setString(_prefsId, encoded);
      if (!ok) {
        return const Left(StorageFailure('setString returned false'));
      }
      return const Right(unit);
    } on Object catch (e) {
      debugPrint('SharedPreferencesAmbientRepository: save failed: $e');
      return Left(StorageFailure('Failed to save ambient settings: $e'));
    }
  }
}
