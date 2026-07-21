import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/domain/failures/failure.dart';
import 'package:asyndence/core/domain/value_objects/duration_minutes.dart';

void main() {
  group('DurationMinutes.create', () {
    test('valid value returns Right', () {
      final result = DurationMinutes.create(90);
      expect(result.isRight(), true);
      result.fold((l) => fail('Expected Right'), (r) => expect(r.value, 90));
    });

    test('minimum bound (1) is valid', () {
      final result = DurationMinutes.create(1);
      expect(result.isRight(), true);
    });

    test('maximum bound (240) is valid', () {
      final result = DurationMinutes.create(240);
      expect(result.isRight(), true);
    });

    test('zero returns Left with ValidationFailure', () {
      final result = DurationMinutes.create(0);
      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<ValidationFailure>()),
        (r) => fail('Expected Left'),
      );
    });

    test('negative returns Left', () {
      final result = DurationMinutes.create(-5);
      expect(result.isLeft(), true);
    });

    test('above max (241) returns Left', () {
      final result = DurationMinutes.create(241);
      expect(result.isLeft(), true);
    });

    test('failure message contains field name', () {
      final result = DurationMinutes.create(0);
      result.fold(
        (l) => expect(l.userMessage, contains('Duration')),
        (r) => fail('Expected Left'),
      );
    });
  });
}
