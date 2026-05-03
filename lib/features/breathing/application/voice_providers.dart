import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:pulse/features/breathing/data/voice_guidance_service.dart';

part 'voice_providers.g.dart';

/// Provides the [VoiceGuidanceService] instance.
///
/// Returns null when TTS is not configured (e.g. no auth, no ElevenLabs key).
/// Must be overridden in ProviderScope (main.dart) when service is initialized.
@Riverpod(keepAlive: true)
VoiceGuidanceService? voiceGuidanceService(VoiceGuidanceServiceRef ref) => null;
