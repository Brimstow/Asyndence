import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/biometric/application/biometric_providers.dart';
import 'package:asyndence/features/biometric/domain/enums/connection_status.dart';
import 'package:asyndence/features/biometric/presentation/widgets/device_connection_button.dart';

// Test notifier for overriding connection status
class TestBiometricConnectionStatus extends BiometricConnectionStatus {
  TestBiometricConnectionStatus(this._status);

  final ConnectionStatus _status;

  @override
  ConnectionStatus build() => _status;
}

void main() {
  group('DeviceConnectionButton', () {
    testWidgets('displays disconnected status initially', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );

      // Assert
      expect(find.text('Disconnected'), findsOneWidget);
      expect(find.text('Scan for Devices'), findsOneWidget);
      expect(find.byIcon(Icons.bluetooth_searching), findsOneWidget);
    });

    testWidgets('displays scanning status when scanning', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () => TestBiometricConnectionStatus(ConnectionStatus.scanning),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );

      // Assert
      expect(find.text('Scanning...'), findsOneWidget);
      expect(find.text('Stop Scanning'), findsOneWidget);
    });

    testWidgets('displays connecting status when connecting', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () => TestBiometricConnectionStatus(ConnectionStatus.connecting),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );

      // Assert
      expect(find.text('Connecting...'), findsAtLeastNWidgets(1));
    });

    testWidgets('displays connected status when connected', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () => TestBiometricConnectionStatus(ConnectionStatus.connected),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );

      // Assert
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('Disconnect'), findsOneWidget);
      expect(find.byIcon(Icons.bluetooth_disabled), findsOneWidget);
    });

    testWidgets('displays streaming status when streaming', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () => TestBiometricConnectionStatus(ConnectionStatus.streaming),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );

      // Assert
      expect(find.text('Streaming'), findsOneWidget);
      expect(find.text('Disconnect'), findsOneWidget);
    });

    testWidgets('displays error status when error occurs', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () => TestBiometricConnectionStatus(ConnectionStatus.error),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );

      // Assert
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Scan for Devices'), findsOneWidget);
    });

    testWidgets('status chip shows correct color for each state', (
      WidgetTester tester,
    ) async {
      // Test disconnected (grey)
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('disconnected-scope'),
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () =>
                  TestBiometricConnectionStatus(ConnectionStatus.disconnected),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Chip), findsOneWidget);
      final chip = tester.widget<Chip>(find.byType(Chip));
      expect(chip.side?.color, Colors.grey);

      // Test connected (green)
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('connected-scope'),
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () => TestBiometricConnectionStatus(ConnectionStatus.connected),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final connectedChip = tester.widget<Chip>(find.byType(Chip));
      expect(connectedChip.side?.color, Colors.green);
    });

    testWidgets('button is disabled when connecting', (
      WidgetTester tester,
    ) async {
      // Arrange & Act
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            biometricConnectionStatusProvider.overrideWith(
              () => TestBiometricConnectionStatus(ConnectionStatus.connecting),
            ),
          ],
          child: const MaterialApp(
            home: Scaffold(body: DeviceConnectionButton()),
          ),
        ),
      );

      // Assert
      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);
    });
  });
}

