import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/platform/platform_providers.dart';

/// Wrapper widget that activates platform sync on mount.
///
/// Place inside [ProviderScope] and above [MaterialApp.router] to ensure
/// the reactive bridge between timer state and native APIs is running.
class PlatformInitializer extends ConsumerWidget {
  const PlatformInitializer({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(platformSyncProvider);
    return child;
  }
}
