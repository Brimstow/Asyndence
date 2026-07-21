import 'dart:async';
import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

import 'package:asyndence/core/data/insforge/insforge_config.dart';

/// Result of a successful OAuth callback.
class OAuthTokens {
  const OAuthTokens({required this.accessToken, this.refreshToken});

  final String accessToken;
  final String? refreshToken;
}

/// Handles desktop OAuth by spinning up a local HTTP server
/// and opening the browser for InsForge OAuth flow.
///
/// Flow:
/// 1. Bind a local server on a random port (127.0.0.1)
/// 2. Open browser to InsForge OAuth endpoint
/// 3. InsForge authenticates user, redirects back to localhost callback
/// 4. Extract tokens from callback, shut down server
class DesktopOAuthHandler {
  DesktopOAuthHandler(this._config);

  final InsForgeConfig _config;

  static const _callbackTimeout = Duration(seconds: 60);

  /// Authenticate via [provider] (e.g., 'google', 'github').
  ///
  /// Opens the user's default browser. Returns tokens on success.
  /// Throws [TimeoutException] if user doesn't complete within 60s.
  /// Throws [Exception] on server binding failure.
  Future<OAuthTokens> authenticate(String provider) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    final callbackUrl = 'http://localhost:$port/callback';

    try {
      // Open browser to InsForge OAuth
      final oauthUrl = Uri.parse(
        '${_config.baseUrl}/api/auth/oauth/$provider'
        '?redirectTo=${Uri.encodeComponent(callbackUrl)}',
      );

      final launched =
          await launchUrl(oauthUrl, mode: LaunchMode.externalApplication);
      if (!launched) {
        throw Exception('Failed to open browser for authentication');
      }

      // Wait for callback with timeout
      final tokens = await _waitForCallback(server).timeout(_callbackTimeout);
      return tokens;
    } finally {
      await server.close(force: true);
    }
  }

  Future<OAuthTokens> _waitForCallback(HttpServer server) async {
    final completer = Completer<OAuthTokens>();

    server.listen((request) async {
      if (request.uri.path == '/callback') {
        final params = request.uri.queryParameters;
        final accessToken = params['access_token'];
        final refreshToken = params['refresh_token'];

        if (accessToken != null) {
          // Tokens in query params — direct redirect
          _sendSuccessResponse(request);
          completer.complete(OAuthTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          ));
        } else {
          // Tokens might be in URL fragment (#access_token=...).
          // Fragments are not sent to servers, so serve JS that re-posts them.
          _sendFragmentExtractorResponse(request, request.uri.toString());
        }
      } else if (request.uri.path == '/callback/tokens') {
        // Second request from JS fragment extractor
        final params = request.uri.queryParameters;
        final accessToken = params['access_token'];
        final refreshToken = params['refresh_token'];

        if (accessToken != null) {
          _sendSuccessResponse(request);
          completer.complete(OAuthTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          ));
        } else {
          _sendErrorResponse(request, 'No tokens received');
          completer.completeError(
            Exception('OAuth callback received without tokens'),
          );
        }
      }
    });

    return completer.future;
  }

  void _sendSuccessResponse(HttpRequest request) {
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.html
      ..write('''
<!DOCTYPE html>
<html>
<body style="font-family: system-ui; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; background: #1a1a2e; color: #e0e0e0;">
  <div style="text-align: center;">
    <h1>Authentication Successful</h1>
    <p>You can close this tab and return to Asyndence.</p>
  </div>
</body>
</html>
''')
      ..close();
  }

  void _sendFragmentExtractorResponse(HttpRequest request, String url) {
    final port = request.connectionInfo?.localPort ?? 0;
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.html
      ..write('''
<!DOCTYPE html>
<html>
<body style="font-family: system-ui; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; background: #1a1a2e; color: #e0e0e0;">
  <p>Completing authentication...</p>
  <script>
    const hash = window.location.hash.substring(1);
    if (hash) {
      window.location.href = "http://localhost:$port/callback/tokens?" + hash;
    }
  </script>
</body>
</html>
''')
      ..close();
  }

  void _sendErrorResponse(HttpRequest request, String message) {
    request.response
      ..statusCode = HttpStatus.badRequest
      ..headers.contentType = ContentType.html
      ..write('''
<!DOCTYPE html>
<html>
<body style="font-family: system-ui; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; background: #1a1a2e; color: #e0e0e0;">
  <div style="text-align: center;">
    <h1>Authentication Failed</h1>
    <p>$message</p>
    <p>Please close this tab and try again in Asyndence.</p>
  </div>
</body>
</html>
''')
      ..close();
  }
}
