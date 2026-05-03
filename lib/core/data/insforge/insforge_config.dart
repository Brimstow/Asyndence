/// Configuration for connecting to the InsForge backend.
///
/// Values are injected at build time via `--dart-define`:
/// ```
/// flutter run --dart-define=INSFORGE_URL=https://... --dart-define=INSFORGE_API_KEY=ik_...
/// ```
class InsForgeConfig {
  const InsForgeConfig({required this.baseUrl, required this.apiKey});

  /// Reads configuration from compile-time environment variables.
  factory InsForgeConfig.fromEnvironment() => const InsForgeConfig(
        baseUrl: String.fromEnvironment(
          'INSFORGE_URL',
          defaultValue: 'https://vm45sc7k.us-west.insforge.app',
        ),
        apiKey: String.fromEnvironment('INSFORGE_API_KEY'),
      );

  /// The InsForge project base URL (e.g., `https://appkey.region.insforge.app`).
  final String baseUrl;

  /// The project API key (public, used for RLS-gated requests).
  final String apiKey;

  /// Whether the API key has been provided (client can make requests).
  bool get isConfigured => apiKey.isNotEmpty;
}
