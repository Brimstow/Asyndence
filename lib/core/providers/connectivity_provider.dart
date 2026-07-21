import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reactive "is online" stream wrapping `connectivity_plus`.
///
/// Emits `true` when at least one transport is up (wifi / cellular /
/// ethernet / vpn / bluetooth / other), `false` when every reported
/// transport is [ConnectivityResult.none].
///
/// **What this is:** a hint based on transport availability.
///
/// **What this is *not*:** a reachability guarantee. A captive portal,
/// DNS outage, or backend 5xx will still report `true` here. Real API
/// failures must still be handled at the call site (warn-level log +
/// degraded UI). See `.agents/error-handling.md` Table 11.
///
/// The first emitted value is seeded from
/// [Connectivity.checkConnectivity] so consumers don't wait for the first
/// transport flip after app start.
///
/// See `docs/specs/voice-offline-strategy.md` § 4.2.
final connectivityStreamProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  final initial = await connectivity.checkConnectivity();
  yield initial.any((r) => r != ConnectivityResult.none);
  yield* connectivity.onConnectivityChanged.map(
    (results) => results.any((r) => r != ConnectivityResult.none),
  );
});

/// Synchronous "is currently online" snapshot.
///
/// Watch this from widgets and providers that need a `bool` instead of an
/// `AsyncValue`. Optimistically defaults to `true` before the first event
/// arrives so we don't flash offline UI during startup.
///
/// Tests override [connectivityStreamProvider] (e.g. with
/// `Stream.value(false)`) to drive this synchronously.
final isOnlineProvider = Provider<bool>((ref) {
  final async = ref.watch(connectivityStreamProvider);
  return async.valueOrNull ?? true;
});

/// True on platforms where the app cannot ship an on-device TTS engine
/// today — iOS / Android / web. On those platforms, voice coaching is
/// cloud-only and offline = phase tones + on-screen text only.
///
/// On Windows / macOS / Linux we bundle Piper, so offline still gets
/// spoken coaching (via auto-degrade in `voice_providers.dart`).
///
/// Lives here in `core/providers/` so the settings feature and breathing
/// feature can share one source of truth without crossing each other's
/// module boundary (`.agents/modular-design.md` — features stay
/// isolated; only `core` is shared).
///
/// See `docs/specs/voice-offline-strategy.md` §§ 4.3–4.4.
bool get isCloudOnlyTtsPlatform {
  if (kIsWeb) return true;
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
    case TargetPlatform.android:
    case TargetPlatform.fuchsia:
      return true;
    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
      return false;
  }
}
