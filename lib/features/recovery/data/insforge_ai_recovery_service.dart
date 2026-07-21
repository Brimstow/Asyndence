import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;

import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';
import 'package:asyndence/core/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/features/recovery/domain/entities/biometric_snapshot.dart';
import 'package:asyndence/features/recovery/domain/entities/recovery_protocol.dart';
import 'package:asyndence/features/recovery/domain/enums/recovery_type.dart';
import 'package:asyndence/features/recovery/domain/repositories/recovery_repository.dart';

/// Calls the InsForge `ai-recovery` edge function to get a personalized
/// recovery protocol based on biometric data.
///
/// On failure, callers should fall back to [selectRecovery] heuristics.
class InsForgeAiRecoveryService implements RecoveryRepository {
  InsForgeAiRecoveryService({
    required InsForgeConfig config,
    required TokenStorage tokenStorage,
    required http.Client httpClient,
  })  : _config = config,
        _tokenStorage = tokenStorage,
        _httpClient = httpClient;

  final InsForgeConfig _config;
  final TokenStorage _tokenStorage;
  final http.Client _httpClient;

  static const _timeout = Duration(seconds: 20);

  @override
  Future<Either<Failure, AiRecoveryResult>> getPersonalizedRecovery({
    required BiometricSnapshot snapshot,
    required int hour,
    required int sessionCount,
  }) async {
    try {
      final token = await _tokenStorage.getAccessToken();
      if (token == null) {
        return const Left(
          AuthFailure(reason: AuthFailureReason.tokenExpired),
        );
      }

      // InsForge edge functions are exposed at `/functions/<slug>`, not
      // `/api/functions/<slug>`. The `/api/` prefix returns 404.
      final uri = Uri.parse('${_config.baseUrl}/functions/ai-recovery');
      final request = http.Request('POST', uri)
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'apikey': _config.apiKey,
        })
        ..body = jsonEncode({
          'avgRmssd': snapshot.avgRmssd,
          'hrvTrend': snapshot.hrvTrend,
          'sessionDurationMinutes': snapshot.sessionDurationMinutes,
          'hour': hour,
          'sessionCount': sessionCount,
        });

      final streamedResponse =
          await _httpClient.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 401) {
        return const Left(
          AuthFailure(reason: AuthFailureReason.tokenExpired),
        );
      }

      if (response.statusCode != 200) {
        return Left(NetworkFailure(
          statusCode: response.statusCode,
          serverMessage: _extractMessage(response.body),
        ));
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return Right(_parseResult(data));
    } on FormatException catch (e) {
      return Left(NetworkFailure(
        serverMessage: 'Invalid AI response: ${e.message}',
      ));
    } on Exception catch (e) {
      return Left(NetworkFailure(serverMessage: e.toString()));
    }
  }

  AiRecoveryResult _parseResult(Map<String, dynamic> data) {
    final type = _parseRecoveryType(data['type'] as String?);
    final pattern = _parseBreathingPattern(data['breathingPattern'] as String?);
    final cycles = data['breathingCycles'] as int?;
    final multiplier =
        (data['adaptiveBreakMultiplier'] as num?)?.toDouble() ?? 1.0;

    return AiRecoveryResult(
      protocol: RecoveryProtocol(
        type: type,
        title: (data['title'] as String?) ?? type.label,
        description: (data['description'] as String?) ??
            'AI-recommended recovery based on your biometrics.',
        durationSeconds: (data['durationSeconds'] as int?) ?? 180,
        breathingPattern: pattern,
        breathingCycles: cycles,
      ),
      adaptiveBreakMultiplier: multiplier.clamp(0.5, 2.0),
    );
  }

  RecoveryType _parseRecoveryType(String? value) => switch (value) {
        'fullBreathing' => RecoveryType.fullBreathing,
        'shortBreathwork' => RecoveryType.shortBreathwork,
        'microReset' => RecoveryType.microReset,
        _ => RecoveryType.shortBreathwork,
      };

  BreathingPatternType? _parseBreathingPattern(String? value) =>
      switch (value) {
        'boxBreathing' => BreathingPatternType.boxBreathing,
        'breathing478' => BreathingPatternType.breathing478,
        'resonanceBreathing' => BreathingPatternType.resonanceBreathing,
        _ => null,
      };

  String? _extractMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return (decoded['error'] ?? decoded['message']) as String?;
      }
    } catch (e) {
      debugPrint('Failed to extract error message: $e');
    }
    return body.isNotEmpty ? body : null;
  }
}
