/// Re-exports auth application-layer symbols for cross-feature use.
///
/// Other features should import from here rather than directly from
/// `features/auth/` to comply with feature-isolation enforcement gates.
library;

export 'package:asyndence/features/auth/application/auth_notifier.dart';
export 'package:asyndence/features/auth/application/auth_providers.dart';
export 'package:asyndence/features/auth/presentation/widgets/auth_status_chip.dart';
