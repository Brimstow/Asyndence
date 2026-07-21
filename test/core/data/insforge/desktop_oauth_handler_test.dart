import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/data/insforge/desktop_oauth_handler.dart';
import 'package:asyndence/core/data/insforge/insforge_config.dart';

void main() {
  group('OAuthTokens', () {
    test('stores access token and optional refresh token', () {
      const tokens = OAuthTokens(
        accessToken: 'access_123',
        refreshToken: 'refresh_456',
      );

      expect(tokens.accessToken, 'access_123');
      expect(tokens.refreshToken, 'refresh_456');
    });

    test('allows null refresh token', () {
      const tokens = OAuthTokens(accessToken: 'access_only');

      expect(tokens.accessToken, 'access_only');
      expect(tokens.refreshToken, isNull);
    });
  });

  group('DesktopOAuthHandler', () {
    test('constructs with InsForgeConfig', () {
      const config = InsForgeConfig(
        baseUrl: 'https://test.insforge.app',
        apiKey: 'ik_test_key',
      );

      // Should not throw
      final handler = DesktopOAuthHandler(config);
      expect(handler, isA<DesktopOAuthHandler>());
    });

    // Note: Full integration tests for authenticate() require network access
    // and browser launching, which are not suitable for unit tests.
    // The HTTP server + callback flow is tested via integration tests.
  });
}
