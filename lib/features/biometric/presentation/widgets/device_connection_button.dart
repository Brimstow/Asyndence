import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';

/// Button widget for connecting/disconnecting biometric devices.
///
/// Displays current connection status and allows user to:
/// - Start scanning for BLE devices
/// - Connect to a selected device
/// - Disconnect from current device
class DeviceConnectionButton extends ConsumerWidget {
  const DeviceConnectionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionStatus = ref.watch(biometricConnectionStatusProvider);
    final scanResultsAsync = ref.watch(bleScanResultsProvider);
    final scanController = ref.read(bleScanControllerProvider.notifier);
    final connectionController = ref.read(
      biometricConnectionControllerProvider.notifier,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Connection status indicator
        _ConnectionStatusChip(status: connectionStatus),
        const SizedBox(height: 16),

        // Main action button
        _buildActionButton(
          context,
          connectionStatus,
          scanController,
          connectionController,
        ),

        // Scan results list (when scanning)
        scanResultsAsync.when(
          data: (results) {
            if (results.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _ScanResultsList(
                devices: results,
                onDeviceSelected: (deviceId) async {
                  await scanController.stopScan();
                  await connectionController.connectDevice(deviceId);
                },
              ),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (e, st) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    ConnectionStatus status,
    BleScanController scanController,
    BiometricConnectionController connectionController,
  ) {
    switch (status) {
      case ConnectionStatus.disconnected:
      case ConnectionStatus.error:
        return ElevatedButton.icon(
          onPressed: () => scanController.startScan(),
          icon: const Icon(Icons.bluetooth_searching),
          label: const Text('Scan for Devices'),
        );

      case ConnectionStatus.scanning:
        return ElevatedButton.icon(
          onPressed: () => scanController.stopScan(),
          icon: const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: const Text('Stop Scanning'),
        );

      case ConnectionStatus.connecting:
        return ElevatedButton.icon(
          onPressed: null,
          icon: const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: const Text('Connecting...'),
        );

      case ConnectionStatus.connected:
      case ConnectionStatus.streaming:
        return ElevatedButton.icon(
          onPressed: () => connectionController.disconnect(),
          icon: const Icon(Icons.bluetooth_disabled),
          label: const Text('Disconnect'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
        );
    }
  }
}

/// Chip displaying current connection status
class _ConnectionStatusChip extends StatelessWidget {
  final ConnectionStatus status;

  const _ConnectionStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (icon, label, color) = _getStatusInfo();

    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide(color: color),
    );
  }

  (IconData, String, Color) _getStatusInfo() {
    switch (status) {
      case ConnectionStatus.disconnected:
        return (Icons.bluetooth_disabled, 'Disconnected', Colors.grey);
      case ConnectionStatus.scanning:
        return (Icons.bluetooth_searching, 'Scanning...', Colors.blue);
      case ConnectionStatus.connecting:
        return (Icons.bluetooth_connected, 'Connecting...', Colors.orange);
      case ConnectionStatus.connected:
        return (Icons.bluetooth_connected, 'Connected', Colors.green);
      case ConnectionStatus.streaming:
        return (Icons.sensors, 'Streaming', Colors.green);
      case ConnectionStatus.error:
        return (Icons.error_outline, 'Error', Colors.red);
    }
  }
}

/// List of scanned BLE devices
class _ScanResultsList extends StatelessWidget {
  final List<ScanResult> devices;
  final void Function(String deviceId) onDeviceSelected;

  const _ScanResultsList({
    required this.devices,
    required this.onDeviceSelected,
  });

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(maxHeight: 200),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: devices.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final device = devices[index].device;
            final name = device.platformName.isEmpty
                ? 'Unknown Device'
                : device.platformName;
            final id = device.remoteId.toString();

            return ListTile(
              leading: const Icon(Icons.bluetooth),
              title: Text(name),
              subtitle: Text(id, style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onDeviceSelected(id),
            );
          },
        ),
      );
}
