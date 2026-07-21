import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/platform/ble_init_result.dart';
import 'package:asyndence/core/platform/ble_platform_initializer.dart';
import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';
import 'package:asyndence/features/biometric/domain/logic/intensity_classifier.dart';
import 'package:asyndence/features/biometric/presentation/widgets/biometric_session_list.dart';
import 'package:asyndence/features/biometric/presentation/widgets/biometric_sync_status.dart';
import 'package:asyndence/features/biometric/presentation/widgets/data_source_selector.dart';
import 'package:asyndence/features/biometric/presentation/widgets/device_connection_button.dart';
import 'package:asyndence/features/biometric/presentation/widgets/hrv_chart.dart';
import 'package:asyndence/features/biometric/presentation/widgets/intensity_zone_card.dart';
import 'package:asyndence/features/biometric/presentation/widgets/live_hrv_display.dart';

/// Biometric dashboard page for Bio-tier users.
///
/// Provides a production-ready interface for:
/// - BLE device connection and scanning
/// - Live HRV monitoring with chart and metrics
/// - Intensity zone classification
/// - Session history
/// - Sync status
class BiometricDashboardPage extends ConsumerWidget {
  const BiometricDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(
          title: const Text('Biometric Dashboard'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.go('/'),
          ),
        ),
        body: const SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- BLE Adapter Status ---
              _BleStatusBanner(),
              SizedBox(height: 16),

              // --- Data Source Selector ---
              DataSourceSelector(),
              SizedBox(height: 16),

              // --- Connection Controls ---
              DeviceConnectionButton(),
              SizedBox(height: 16),

              // --- Live HRV Chart ---
              _LiveHrvChartSection(),
              SizedBox(height: 16),

              // --- Live Metrics ---
              LiveHrvDisplay(),
              SizedBox(height: 16),

              // --- Intensity Zone ---
              _IntensityZoneSection(),
              SizedBox(height: 24),

              // --- Session History ---
              _SectionLabel(text: 'SESSION HISTORY'),
              SizedBox(height: 8),
              BiometricSessionList(),
              SizedBox(height: 16),

              // --- Sync Status ---
              BiometricSyncStatus(),
              SizedBox(height: 24),
            ],
          ),
        ),
      );
}

/// Banner showing BLE adapter availability.
class _BleStatusBanner extends ConsumerWidget {
  const _BleStatusBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bleResult = ref.watch(bleInitResultProvider);
    final connectionStatus = ref.watch(biometricConnectionStatusProvider);
    final deviceName = ref.watch(connectedDeviceNameProvider);

    if (bleResult == BleInitResult.ready &&
        connectionStatus == ConnectionStatus.disconnected) {
      return const SizedBox.shrink();
    }

    final (icon, message, color) = switch (bleResult) {
      BleInitResult.unsupported => (
          Icons.bluetooth_disabled,
          'Bluetooth not supported on this device',
          Colors.red,
        ),
      BleInitResult.adapterOff => (
          Icons.bluetooth_disabled,
          'Bluetooth is turned off',
          Colors.orange,
        ),
      BleInitResult.ready => (
          Icons.bluetooth_connected,
          deviceName != null
              ? 'Connected to $deviceName'
              : connectionStatus.label,
          Colors.green,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Section showing the HRV chart with accumulated readings.
class _LiveHrvChartSection extends ConsumerWidget {
  const _LiveHrvChartSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readings = ref.watch(hrvReadingBufferProvider);

    if (readings.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'Waiting for HRV data...',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return HrvChart(readings: readings, height: 200);
  }
}

/// Section showing intensity zone from buffered readings.
class _IntensityZoneSection extends ConsumerWidget {
  const _IntensityZoneSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readings = ref.watch(hrvReadingBufferProvider);

    if (readings.length < 3) {
      return const SizedBox.shrink();
    }

    final level = classifyIntensity(readings);
    return IntensityZoneCard(level: level);
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade500,
          letterSpacing: 2,
        ),
      );
}
