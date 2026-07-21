import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:asyndence/features/recovery/domain/repositories/recovery_repository.dart';

part 'recovery_providers.g.dart';

/// Recovery repository — returns null when the AI recovery service
/// is not configured.
///
/// Override in ProviderScope (main.dart) when InsForge client is available.
@Riverpod(keepAlive: true)
RecoveryRepository? recoveryRepository(RecoveryRepositoryRef ref) => null;
