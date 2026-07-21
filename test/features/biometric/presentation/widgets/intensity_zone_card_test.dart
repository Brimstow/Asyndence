import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/biometric/domain/enums/intensity_level.dart';
import 'package:asyndence/features/biometric/presentation/widgets/intensity_zone_card.dart';

void main() {
  group('IntensityZoneCard', () {
    for (final level in IntensityLevel.values) {
      testWidgets('displays correct label for ${level.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: IntensityZoneCard(level: level))),
        );

        expect(find.text(level.label), findsOneWidget);
      });

      testWidgets('displays description for ${level.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: IntensityZoneCard(level: level))),
        );

        expect(find.text(level.description), findsOneWidget);
      });
    }
  });
}
