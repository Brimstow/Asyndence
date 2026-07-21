import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:asyndence/features/biometric/application/biometric_providers.dart';

/// Dropdown widget for selecting biometric data source.
///
/// Allows switching between:
/// - BLE devices (Bluetooth heart rate monitors)
/// - Health Platform (HealthKit/Health Connect)
/// - Mock device (for testing/development)
class DataSourceSelector extends ConsumerWidget {
  const DataSourceSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedSource = ref.watch(selectedDataSourceProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Source',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: selectedSource,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'ble',
                  child: Row(
                    children: [
                      Icon(Icons.bluetooth, size: 20),
                      SizedBox(width: 8),
                      Text('BLE Device'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'health',
                  child: Row(
                    children: [
                      Icon(Icons.health_and_safety, size: 20),
                      SizedBox(width: 8),
                      Text('Health Platform'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: 'mock',
                  child: Row(
                    children: [
                      Icon(Icons.developer_mode, size: 20),
                      SizedBox(width: 8),
                      Text('Mock Device (Testing)'),
                    ],
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(selectedDataSourceProvider.notifier).select(value);
                }
              },
            ),
            const SizedBox(height: 8),
            _buildSourceDescription(selectedSource),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceDescription(String source) {
    final (icon, text, color) = switch (source) {
      'ble' => (
        Icons.info_outline,
        'Connect to Bluetooth heart rate monitors for real-time HRV data.',
        Colors.blue,
      ),
      'health' => (
        Icons.info_outline,
        'Access heart rate data from HealthKit (iOS) or Health Connect (Android).',
        Colors.green,
      ),
      'mock' => (
        Icons.warning_amber,
        'Simulated data for testing. Not for production use.',
        Colors.orange,
      ),
      _ => (Icons.info_outline, '', Colors.grey),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ),
      ],
    );
  }
}

