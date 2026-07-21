import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/core/data/insforge/insforge_config.dart';

void main() {
  group('InsForgeConfig', () {
    test('fromEnvironment creates config with default URL', () {
      final config = InsForgeConfig.fromEnvironment();
      expect(config.baseUrl, contains('insforge.app'));
    });

    test('isConfigured returns false when apiKey is empty', () {
      const config = InsForgeConfig(baseUrl: 'https://test.app', apiKey: '');
      expect(config.isConfigured, isFalse);
    });

    test('isConfigured returns true when apiKey is provided', () {
      const config =
          InsForgeConfig(baseUrl: 'https://test.app', apiKey: 'ik_test123');
      expect(config.isConfigured, isTrue);
    });

    test('stores baseUrl and apiKey correctly', () {
      const config =
          InsForgeConfig(baseUrl: 'https://my.app', apiKey: 'ik_abc');
      expect(config.baseUrl, 'https://my.app');
      expect(config.apiKey, 'ik_abc');
    });
  });
}
