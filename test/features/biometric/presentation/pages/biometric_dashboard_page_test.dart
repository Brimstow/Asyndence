import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/ble_init_result.dart';
import 'package:asyndence/core/platform/ble_platform_initializer.dart';
import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';
import 'package:asyndence/features/biometric/presentation/pages/biometric_dashboard_page.dart';

/// Minimal GoRouter stub so `context.go('/')` doesn't throw.
class _FakeNavigatorObserver extends NavigatorObserver {}

void main() {
  group('BiometricDashboardPage', () {
    Widget buildPage({
      BleInitResult bleResult = BleInitResult.ready,
      ConnectionStatus connectionStatus = ConnectionStatus.disconnected,
      String? deviceName,
    }) =>
        ProviderScope(
          overrides: [
            bleInitResultProvider.overrideWithValue(bleResult),
            biometricConnectionStatusProvider.overrideWith(
              () => _TestConnectionStatus(connectionStatus),
            ),
            connectedDeviceNameProvider.overrideWith(
              () => _TestDeviceName(deviceName),
            ),
          ],
          child: MaterialApp(
            home: const BiometricDashboardPage(),
            navigatorObservers: [_FakeNavigatorObserver()],
          ),
        );

    testWidgets('renders appbar with title', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pump();

      expect(find.text('Biometric Dashboard'), findsOneWidget);
    });

    testWidgets('shows back arrow in appbar', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pump();

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });

    testWidgets('shows BLE unsupported banner when unsupported',
        (tester) async {
      await tester.pumpWidget(buildPage(
        bleResult: BleInitResult.unsupported,
      ));
      await tester.pump();

      expect(
        find.text('Bluetooth not supported on this device'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.bluetooth_disabled), findsAtLeast(1));
    });

    testWidgets('shows BLE adapter off banner', (tester) async {
      await tester.pumpWidget(buildPage(
        bleResult: BleInitResult.adapterOff,
      ));
      await tester.pump();

      expect(find.text('Bluetooth is turned off'), findsOneWidget);
    });

    testWidgets('hides BLE banner when ready and disconnected', (tester) async {
      await tester.pumpWidget(buildPage(
        bleResult: BleInitResult.ready,
        connectionStatus: ConnectionStatus.disconnected,
      ));
      await tester.pump();

      // Banner should be SizedBox.shrink
      expect(
        find.text('Bluetooth not supported on this device'),
        findsNothing,
      );
      expect(find.text('Bluetooth is turned off'), findsNothing);
    });

    testWidgets('shows connected device name in banner', (tester) async {
      await tester.pumpWidget(buildPage(
        bleResult: BleInitResult.ready,
        connectionStatus: ConnectionStatus.connected,
        deviceName: 'Polar H10',
      ));
      await tester.pump();

      expect(find.text('Connected to Polar H10'), findsOneWidget);
    });

    testWidgets('shows session history label', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pump();

      expect(find.text('SESSION HISTORY'), findsOneWidget);
    });

    testWidgets('shows waiting message when no HRV data', (tester) async {
      await tester.pumpWidget(buildPage());
      await tester.pump();

      expect(find.text('Waiting for HRV data...'), findsOneWidget);
    });
  });
}

/// Test implementation for BiometricConnectionStatus provider.
class _TestConnectionStatus extends _$TestConnectionStatusBase {
  _TestConnectionStatus(this._initial);
  final ConnectionStatus _initial;

  @override
  ConnectionStatus build() => _initial;
}

/// Workaround: extend the generated notifier base
abstract class _$TestConnectionStatusBase extends BiometricConnectionStatus {
  // Provides the auto-generated interface
}

/// Test implementation for ConnectedDeviceName provider.
class _TestDeviceName extends _$TestDeviceNameBase {
  _TestDeviceName(this._initial);
  final String? _initial;

  @override
  String? build() => _initial;
}

abstract class _$TestDeviceNameBase extends ConnectedDeviceName {}
