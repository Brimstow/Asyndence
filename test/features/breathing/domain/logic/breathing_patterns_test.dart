import 'package:flutter_test/flutter_test.dart';

import 'package:pulse/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_phase_type.dart';
import 'package:pulse/features/breathing/domain/logic/breathing_patterns.dart';

void main() {
  group('boxBreathing', () {
    test('has 4 phases of 4 seconds each', () {
      final pattern = boxBreathing();
      expect(pattern.phases.length, 4);
      for (final phase in pattern.phases) {
        expect(phase.durationSeconds, 4);
      }
    });

    test('phases are inhale, holdFull, exhale, holdEmpty', () {
      final pattern = boxBreathing();
      expect(pattern.phases[0].type, BreathingPhaseType.inhale);
      expect(pattern.phases[1].type, BreathingPhaseType.holdFull);
      expect(pattern.phases[2].type, BreathingPhaseType.exhale);
      expect(pattern.phases[3].type, BreathingPhaseType.holdEmpty);
    });

    test('cycleDurationSeconds is 16', () {
      expect(boxBreathing().cycleDurationSeconds, 16);
    });

    test('totalDurationSeconds is cycleDuration * cycles', () {
      expect(boxBreathing(cycles: 4).totalDurationSeconds, 64);
      expect(boxBreathing(cycles: 2).totalDurationSeconds, 32);
    });

    test('type is boxBreathing', () {
      expect(boxBreathing().type, BreathingPatternType.boxBreathing);
    });

    test('has attribution', () {
      expect(boxBreathing().attribution, isNotNull);
      expect(boxBreathing().attribution, isNotEmpty);
    });
  });

  group('breathing478', () {
    test('phases are 4-7-8-0', () {
      final pattern = breathing478();
      expect(pattern.phases[0].durationSeconds, 4);
      expect(pattern.phases[1].durationSeconds, 7);
      expect(pattern.phases[2].durationSeconds, 8);
      expect(pattern.phases[3].durationSeconds, 0);
    });

    test('holdEmpty is skippable', () {
      expect(breathing478().phases[3].isSkippable, isTrue);
    });

    test('cycleDurationSeconds is 19', () {
      expect(breathing478().cycleDurationSeconds, 19);
    });

    test('type is breathing478', () {
      expect(breathing478().type, BreathingPatternType.breathing478);
    });
  });

  group('resonanceBreathing', () {
    test('phases are 5-0-5-0', () {
      final pattern = resonanceBreathing();
      expect(pattern.phases[0].durationSeconds, 5);
      expect(pattern.phases[1].durationSeconds, 0);
      expect(pattern.phases[2].durationSeconds, 5);
      expect(pattern.phases[3].durationSeconds, 0);
    });

    test('both holds are skippable', () {
      final pattern = resonanceBreathing();
      expect(pattern.phases[1].isSkippable, isTrue);
      expect(pattern.phases[3].isSkippable, isTrue);
    });

    test('cycleDurationSeconds is 10', () {
      expect(resonanceBreathing().cycleDurationSeconds, 10);
    });

    test('default cycles is 6', () {
      expect(resonanceBreathing().defaultCycles, 6);
    });

    test('type is resonanceBreathing', () {
      expect(
          resonanceBreathing().type, BreathingPatternType.resonanceBreathing);
    });
  });

  group('nasalReduced', () {
    test('default phases are 3-0-6-0', () {
      final pattern = nasalReduced();
      expect(pattern.phases[0].durationSeconds, 3);
      expect(pattern.phases[1].durationSeconds, 0);
      expect(pattern.phases[2].durationSeconds, 6);
      expect(pattern.phases[3].durationSeconds, 0);
    });

    test('custom durations are respected', () {
      final pattern = nasalReduced(inhaleSec: 4, exhaleSec: 8, cycles: 3);
      expect(pattern.phases[0].durationSeconds, 4);
      expect(pattern.phases[2].durationSeconds, 8);
      expect(pattern.defaultCycles, 3);
    });

    test('cycleDurationSeconds is 9 by default', () {
      expect(nasalReduced().cycleDurationSeconds, 9);
    });

    test('type is nasalReduced', () {
      expect(nasalReduced().type, BreathingPatternType.nasalReduced);
    });
  });

  group('all patterns', () {
    test('every pattern has a non-empty name', () {
      for (final factory in [
        boxBreathing,
        breathing478,
        resonanceBreathing,
        nasalReduced
      ]) {
        expect(factory().name, isNotEmpty);
      }
    });

    test('every pattern has at least one non-zero-duration phase', () {
      for (final factory in [
        boxBreathing,
        breathing478,
        resonanceBreathing,
        nasalReduced
      ]) {
        final pattern = factory();
        expect(
          pattern.phases.any((p) => p.durationSeconds > 0),
          isTrue,
          reason: '${pattern.name} has no active phases',
        );
      }
    });
  });
}
