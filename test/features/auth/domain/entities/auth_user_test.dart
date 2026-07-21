import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/features/auth/domain/entities/auth_user.dart';

void main() {
  group('AuthUser', () {
    test('creates with all required fields', () {
      final user = AuthUser(
        id: 'user-123',
        email: 'test@example.com',
        createdAt: DateTime(2024, 6, 15),
      );

      expect(user.id, 'user-123');
      expect(user.email, 'test@example.com');
      expect(user.displayName, isNull);
      expect(user.createdAt, DateTime(2024, 6, 15));
    });

    test('creates with optional displayName', () {
      final user = AuthUser(
        id: 'user-456',
        email: 'alice@example.com',
        displayName: 'Alice',
        createdAt: DateTime(2024, 1, 1),
      );

      expect(user.displayName, 'Alice');
    });

    test('serializes to and from JSON', () {
      final user = AuthUser(
        id: 'user-789',
        email: 'bob@example.com',
        displayName: 'Bob',
        createdAt: DateTime.utc(2024, 3, 10, 12, 0),
      );

      final json = user.toJson();
      final restored = AuthUser.fromJson(json);

      expect(restored.id, user.id);
      expect(restored.email, user.email);
      expect(restored.displayName, user.displayName);
      expect(restored.createdAt, user.createdAt);
    });

    test('supports equality via Freezed', () {
      final user1 = AuthUser(
        id: 'same-id',
        email: 'same@example.com',
        createdAt: DateTime(2024, 1, 1),
      );
      final user2 = AuthUser(
        id: 'same-id',
        email: 'same@example.com',
        createdAt: DateTime(2024, 1, 1),
      );
      final user3 = AuthUser(
        id: 'different-id',
        email: 'other@example.com',
        createdAt: DateTime(2024, 1, 1),
      );

      expect(user1, equals(user2));
      expect(user1, isNot(equals(user3)));
    });

    test('copyWith creates modified copy', () {
      final user = AuthUser(
        id: 'user-1',
        email: 'original@example.com',
        createdAt: DateTime(2024, 1, 1),
      );

      final updated = user.copyWith(displayName: 'New Name');

      expect(updated.id, user.id);
      expect(updated.email, user.email);
      expect(updated.displayName, 'New Name');
    });
  });
}
