import 'package:flutter/material.dart';
import 'package:pulse/features/biometric/presentation/widgets/data_source_selector.dart';
import 'package:pulse/features/biometric/presentation/widgets/device_connection_button.dart';
import 'package:pulse/features/biometric/presentation/widgets/hrv_chart.dart';
import 'package:pulse/features/biometric/presentation/widgets/live_hrv_display.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulse/features/biometric/application/biometric_providers.dart';

/// Debug page for exploring live biometric data.
///
/// Only accessible in debug builds via the /biometric route.
/// Shows mock or real HRV readings with source labelling.
class BiometricDebugPage extends ConsumerWidget {
  const BiometricDebugPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readings = ref.watch(liveHrvReadingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Biometric — Debug')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DataSourceSelector(),
            const SizedBox(height: 16),
            const DeviceConnectionButton(),
            const SizedBox(height: 16),
            readings.when(
              data: (reading) => HrvChart(
                readings: [reading],
                height: 180,
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            const LiveHrvDisplay(),
          ],
        ),
      ),
    );
  }
}
