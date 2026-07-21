import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/utils/time_format.dart';

void main() {
  group('formatMMSS', () {
    test('0 seconds -> 00:00', () {
      expect(formatMMSS(0), '00:00');
    });

    test('1 second -> 00:01', () {
      expect(formatMMSS(1), '00:01');
    });

    test('59 seconds -> 00:59', () {
      expect(formatMMSS(59), '00:59');
    });

    test('60 seconds -> 01:00', () {
      expect(formatMMSS(60), '01:00');
    });

    test('90 seconds -> 01:30', () {
      expect(formatMMSS(90), '01:30');
    });

    test('3599 seconds -> 59:59', () {
      expect(formatMMSS(3599), '59:59');
    });

    test('5400 seconds (90 min) -> 90:00', () {
      expect(formatMMSS(5400), '90:00');
    });

    test('14400 seconds (240 min) -> 240:00', () {
      expect(formatMMSS(14400), '240:00');
    });
  });
}
