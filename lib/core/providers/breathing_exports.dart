/// Re-exports breathing application/data/domain symbols used across features.
///
/// Other features (timer, settings, recovery, \u2026) should import from here
/// rather than reaching into `features/breathing/` directly, to comply with
/// feature-isolation enforcement (Gate 4).
///
/// Internal breathing-feature code keeps using its native imports \u2014 only
/// cross-feature consumers route through this barrel.
library;

export 'package:asyndence/core/domain/enums/breathing_pattern_type.dart';
export 'package:asyndence/features/breathing/application/audio_providers.dart';
export 'package:asyndence/features/breathing/application/breathing_notifier.dart';
export 'package:asyndence/features/breathing/application/voice_providers.dart';
export 'package:asyndence/features/breathing/data/break_commentary_phrases.dart';
export 'package:asyndence/features/breathing/data/voice_guidance_service.dart';
export 'package:asyndence/features/breathing/domain/enums/break_commentary_enums.dart';
export 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';
export 'package:asyndence/features/breathing/domain/logic/break_commentary_scheduler.dart';
export 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
export 'package:asyndence/features/breathing/presentation/widgets/breathing_circle.dart';
