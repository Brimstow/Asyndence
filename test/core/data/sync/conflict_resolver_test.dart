import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/data/sync/conflict_resolver.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';

void main() {
  const resolver = ConflictResolver();

  group('ConflictResolver - Settings LWW', () {
    test('remote wins when remote serverUpdatedAt is newer', () {
      final local = UserSettings(
        focusMinutes: 25,
        serverUpdatedAt: DateTime(2026, 5, 1, 10, 0),
      );
      final remote = UserSettings(
        focusMinutes: 30,
        serverUpdatedAt: DateTime(2026, 5, 1, 11, 0), // Newer
      );

      final result = resolver.resolveSettings(local: local, remote: remote);
      expect(result.focusMinutes, 30);
    });

    test('local wins when local serverUpdatedAt is newer', () {
      final local = UserSettings(
        focusMinutes: 25,
        serverUpdatedAt: DateTime(2026, 5, 1, 12, 0), // Newer
      );
      final remote = UserSettings(
        focusMinutes: 30,
        serverUpdatedAt: DateTime(2026, 5, 1, 11, 0),
      );

      final result = resolver.resolveSettings(local: local, remote: remote);
      expect(result.focusMinutes, 25);
    });

    test('local wins when remote has no serverUpdatedAt', () {
      final local = UserSettings(
        focusMinutes: 25,
        serverUpdatedAt: DateTime(2026, 5, 1, 10, 0),
      );
      const remote = UserSettings(
        focusMinutes: 30,
        serverUpdatedAt: null,
      );

      final result = resolver.resolveSettings(local: local, remote: remote);
      expect(result.focusMinutes, 25);
    });

    test('remote wins when local has no serverUpdatedAt', () {
      const local = UserSettings(
        focusMinutes: 25,
        serverUpdatedAt: null,
      );
      final remote = UserSettings(
        focusMinutes: 30,
        serverUpdatedAt: DateTime(2026, 5, 1, 10, 0),
      );

      final result = resolver.resolveSettings(local: local, remote: remote);
      expect(result.focusMinutes, 30);
    });

    test('local wins when both have same serverUpdatedAt', () {
      final timestamp = DateTime(2026, 5, 1, 10, 0);
      final local = UserSettings(
        focusMinutes: 25,
        serverUpdatedAt: timestamp,
      );
      final remote = UserSettings(
        focusMinutes: 30,
        serverUpdatedAt: timestamp,
      );

      final result = resolver.resolveSettings(local: local, remote: remote);
      expect(result.focusMinutes, 25); // Tie goes to local
    });

    test('local wins when both have null serverUpdatedAt', () {
      const local = UserSettings(focusMinutes: 25);
      const remote = UserSettings(focusMinutes: 30);

      final result = resolver.resolveSettings(local: local, remote: remote);
      expect(result.focusMinutes, 25); // No remote timestamp -> local wins
    });
  });

  group('ConflictResolver - shouldUpdateLocal', () {
    test('returns true when remote is newer', () {
      final result = resolver.shouldUpdateLocal(
        localServerUpdatedAt: DateTime(2026, 5, 1, 10, 0),
        remoteServerUpdatedAt: DateTime(2026, 5, 1, 11, 0),
      );
      expect(result, true);
    });

    test('returns false when local is newer', () {
      final result = resolver.shouldUpdateLocal(
        localServerUpdatedAt: DateTime(2026, 5, 1, 12, 0),
        remoteServerUpdatedAt: DateTime(2026, 5, 1, 11, 0),
      );
      expect(result, false);
    });

    test('returns true when local has no server timestamp', () {
      final result = resolver.shouldUpdateLocal(
        localServerUpdatedAt: null,
        remoteServerUpdatedAt: DateTime(2026, 5, 1, 10, 0),
      );
      expect(result, true);
    });

    test('returns false when remote has no server timestamp', () {
      final result = resolver.shouldUpdateLocal(
        localServerUpdatedAt: DateTime(2026, 5, 1, 10, 0),
        remoteServerUpdatedAt: null,
      );
      expect(result, false);
    });

    test('returns false when both are null', () {
      final result = resolver.shouldUpdateLocal(
        localServerUpdatedAt: null,
        remoteServerUpdatedAt: null,
      );
      expect(result, false);
    });

    test('returns false when timestamps are equal', () {
      final ts = DateTime(2026, 5, 1, 10, 0);
      final result = resolver.shouldUpdateLocal(
        localServerUpdatedAt: ts,
        remoteServerUpdatedAt: ts,
      );
      expect(result, false);
    });
  });
}
