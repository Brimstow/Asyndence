import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/core/data/insforge/insforge_config.dart';
import 'package:asyndence/core/data/insforge/token_storage.dart';

/// A thin, generic REST client for the InsForge backend.
///
/// Handles JWT header injection, automatic token refresh on 401,
/// and maps HTTP errors to typed [Failure] values.
///
/// This client operates on raw JSON maps — it has no knowledge of
/// domain entities. Feature-specific repositories call this client
/// and handle deserialization.
class InsForgeClient {
  InsForgeClient({
    required InsForgeConfig config,
    required TokenStorage tokenStorage,
    required http.Client httpClient,
  })  : _config = config,
        _tokenStorage = tokenStorage,
        _httpClient = httpClient;

  final InsForgeConfig _config;
  final TokenStorage _tokenStorage;
  final http.Client _httpClient;

  static const _timeout = Duration(seconds: 15);

  // ─── Public API ────────────────────────────────────────────────────

  /// GET request to [path] with optional [queryParams].
  Future<Either<Failure, T>> get<T>(
    String path, {
    Map<String, String>? queryParams,
    T Function(Map<String, dynamic>)? fromJson,
  }) =>
      _request('GET', path, queryParams: queryParams, fromJson: fromJson);

  /// POST request to [path] with optional JSON [body].
  Future<Either<Failure, T>> post<T>(
    String path, {
    Map<String, dynamic>? body,
    T Function(Map<String, dynamic>)? fromJson,
  }) =>
      _request('POST', path, body: body, fromJson: fromJson);

  /// PATCH request to [path] with JSON [body].
  Future<Either<Failure, T>> patch<T>(
    String path, {
    Map<String, dynamic>? body,
    T Function(Map<String, dynamic>)? fromJson,
  }) =>
      _request('PATCH', path, body: body, fromJson: fromJson);

  /// DELETE request to [path].
  Future<Either<Failure, void>> delete(String path) async {
    final result = await _request<void>('DELETE', path);
    return result;
  }

  /// Upsert a record into [table] via PostgREST.
  ///
  /// Uses `Prefer: resolution=merge-duplicates` for idempotent inserts.
  Future<Either<Failure, T>> upsert<T>(
    String table,
    Map<String, dynamic> body, {
    T Function(Map<String, dynamic>)? fromJson,
  }) =>
      _request(
        'POST',
        '/api/database/records/$table',
        body: body,
        fromJson: fromJson,
        extraHeaders: {
          'Prefer': 'resolution=merge-duplicates',
        },
      );

  // ─── Internal ──────────────────────────────────────────────────────

  Future<Either<Failure, T>> _request<T>(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
    T Function(Map<String, dynamic>)? fromJson,
    Map<String, String>? extraHeaders,
    bool isRetry = false,
  }) async {
    try {
      final uri = _buildUri(path, queryParams);
      final headers = await _buildHeaders(extraHeaders);
      final request = http.Request(method, uri)..headers.addAll(headers);

      if (body != null) {
        request.body = jsonEncode(body);
      }

      final streamedResponse =
          await _httpClient.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      // 401: attempt token refresh once
      if (response.statusCode == 401 && !isRetry) {
        final refreshed = await _tryRefreshToken();
        if (refreshed) {
          return await _request(
            method,
            path,
            body: body,
            queryParams: queryParams,
            fromJson: fromJson,
            extraHeaders: extraHeaders,
            isRetry: true,
          );
        }
        return const Left(
          AuthFailure(reason: AuthFailureReason.tokenExpired),
        );
      }

      return _mapResponse<T>(response, fromJson);
    } on SocketException {
      return const Left(
        NetworkFailure(serverMessage: 'No internet connection'),
      );
    } on TimeoutException {
      return const Left(
        NetworkFailure(serverMessage: 'Request timed out'),
      );
    } on http.ClientException catch (e) {
      return Left(NetworkFailure(serverMessage: e.message));
    }
  }

  Either<Failure, T> _mapResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>)? fromJson,
  ) {
    final statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      if (null is T || response.body.isEmpty) {
        // For void/Null return type or empty body
        return Right(null as T);
      }
      final decoded = jsonDecode(response.body);
      if (fromJson != null && decoded is Map<String, dynamic>) {
        return Right(fromJson(decoded));
      }
      return Right(decoded as T);
    }

    final serverMessage = _extractErrorMessage(response);

    return switch (statusCode) {
      400 =>
        Left(NetworkFailure(statusCode: 400, serverMessage: serverMessage)),
      401 => const Left(AuthFailure(reason: AuthFailureReason.tokenExpired)),
      403 => Left(AuthFailure(
          reason: AuthFailureReason.unknown, detail: serverMessage)),
      409 =>
        Left(NetworkFailure(statusCode: 409, serverMessage: serverMessage)),
      422 =>
        Left(ValidationFailure('request', serverMessage ?? 'Invalid data')),
      429 => const Left(NetworkFailure(statusCode: 429)),
      _ => Left(
          NetworkFailure(statusCode: statusCode, serverMessage: serverMessage)),
    };
  }

  Future<bool> _tryRefreshToken() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) return false;

      final uri = _buildUri('/api/auth/sessions/current', null);
      final headers = await _buildHeaders(null);
      // Override with refresh token for this specific call
      headers['Authorization'] = 'Bearer $refreshToken';

      final request = http.Request('GET', uri)..headers.addAll(headers);
      final streamedResponse =
          await _httpClient.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final newAccessToken = data['access_token'] as String?;
        final newRefreshToken = data['refresh_token'] as String?;
        if (newAccessToken != null) {
          await _tokenStorage.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );
          return true;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Uri _buildUri(String path, Map<String, String>? queryParams) {
    final base = Uri.parse(_config.baseUrl);
    return base.replace(
      path: path.startsWith('/') ? path : '/$path',
      queryParameters: queryParams?.isNotEmpty == true ? queryParams : null,
    );
  }

  Future<Map<String, String>> _buildHeaders(
    Map<String, String>? extra,
  ) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'apikey': _config.apiKey,
    };

    final token = await _tokenStorage.getAccessToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    if (extra != null) {
      headers.addAll(extra);
    }

    return headers;
  }

  String? _extractErrorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return (decoded['message'] ?? decoded['error'] ?? decoded['detail'])
            as String?;
      }
    } catch (_) {
      // Body is not JSON
    }
    return response.body.isNotEmpty ? response.body : null;
  }
}
