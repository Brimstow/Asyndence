import 'package:flutter_test/flutter_test.dart';
import 'package:asyndence/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_pattern_type.dart';
// We import the providers file to test the private-via-public mapping.
import 'package:asyndence/features/breathing/application/breathing_providers.dart';

// The provider tests require a ProviderContainer.
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  group('SelectedBreathingPatternType', () {
    test('defaults to boxBreathing', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final type = container.read(selectedBreathingPatternTypeProvider);
      expect(type, BreathingPatternType.boxBreathing);
    });

    test('select() updates the type', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(selectedBreathingPatternTypeProvider.notifier)
          .select(BreathingPatternType.breathing478);

      final type = container.read(selectedBreathingPatternTypeProvider);
      expect(type, BreathingPatternType.breathing478);
    });
  });

  group('selectedBreathingPattern', () {
    test('returns boxBreathing pattern by default', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final pattern = container.read(selectedBreathingPatternProvider);
      expect(pattern.type, BreathingPatternType.boxBreathing);
      expect(pattern.name, 'Box Breathing');
    });

    test('reflects type changes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(selectedBreathingPatternTypeProvider.notifier)
          .select(BreathingPatternType.resonanceBreathing);

      final pattern = container.read(selectedBreathingPatternProvider);
      expect(pattern.type, BreathingPatternType.resonanceBreathing);
      expect(pattern.name, 'Resonance Breathing');
    });

    test('maps all pattern types to correct patterns', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      for (final type in BreathingPatternType.values) {
        container
            .read(selectedBreathingPatternTypeProvider.notifier)
            .select(type);
        final pattern = container.read(selectedBreathingPatternProvider);
        expect(pattern, isA<BreathingPattern>());
        expect(pattern.phases, isNotEmpty);
      }
    });
  });

  group('isBreathingActive', () {
    test('is false by default (idle state)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final active = container.read(isBreathingActiveProvider);
      expect(active, isFalse);
    });
  });

  group('isBreathingInProgress', () {
    test('is false by default (idle state)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final inProgress = container.read(isBreathingInProgressProvider);
      expect(inProgress, isFalse);
    });
  });

  group('availableBreathingPatterns', () {
    test('returns 5 patterns in debug mode (includes WHM)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final patterns = container.read(availableBreathingPatternsProvider);
      expect(patterns.length, 5);
    });

    test('contains all standard pattern types', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final patterns = container.read(availableBreathingPatternsProvider);
      final types = patterns.map((p) => p.type).toSet();

      expect(types, contains(BreathingPatternType.boxBreathing));
      expect(types, contains(BreathingPatternType.breathing478));
      expect(types, contains(BreathingPatternType.resonanceBreathing));
      expect(types, contains(BreathingPatternType.nasalReduced));
    });

    test('does not contain custom pattern', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final patterns = container.read(availableBreathingPatternsProvider);
      final types = patterns.map((p) => p.type).toSet();
      expect(types, isNot(contains(BreathingPatternType.custom)));
    });
  });
}
