import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:asyndence/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:asyndence/features/breathing/presentation/widgets/pattern_selector.dart';

void main() {
  group('PatternSelector', () {
    final patterns = [
      boxBreathing(),
      breathing478(),
      resonanceBreathing(),
    ];

    testWidgets('renders all pattern cards', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PatternSelector(
              patterns: patterns,
              onSelect: (_) {},
              onSetBreakDefault: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Box Breathing'), findsOneWidget);
      expect(find.text('4-7-8 Breathing'), findsOneWidget);
      expect(find.text('Resonance Breathing'), findsOneWidget);
    });

    testWidgets('calls onSelect when card tapped', (tester) async {
      BreathingPattern? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PatternSelector(
              patterns: patterns,
              onSelect: (p) => selected = p,
              onSetBreakDefault: (_) {},
            ),
          ),
        ),
      );

      await tester.tap(find.text('Box Breathing'));
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.type, BreathingPatternType.boxBreathing);
    });

    testWidgets('shows BREAK badge on default pattern', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PatternSelector(
              patterns: patterns,
              onSelect: (_) {},
              onSetBreakDefault: (_) {},
              breakDefaultType: BreathingPatternType.breathing478,
            ),
          ),
        ),
      );

      expect(find.text('BREAK'), findsOneWidget);
    });

    testWidgets('shows "Set as break default" for non-default', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PatternSelector(
              patterns: patterns,
              onSelect: (_) {},
              onSetBreakDefault: (_) {},
              breakDefaultType: BreathingPatternType.breathing478,
            ),
          ),
        ),
      );

      expect(find.text('Set as break default'), findsNWidgets(2));
    });

    testWidgets('calls onSetBreakDefault when link tapped', (tester) async {
      BreathingPattern? setDefault;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PatternSelector(
              patterns: patterns,
              onSelect: (_) {},
              onSetBreakDefault: (p) => setDefault = p,
              breakDefaultType: BreathingPatternType.breathing478,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Set as break default').first);
      await tester.pumpAndSettle();

      expect(setDefault, isNotNull);
      expect(setDefault!.type, BreathingPatternType.boxBreathing);
    });
  });
}
