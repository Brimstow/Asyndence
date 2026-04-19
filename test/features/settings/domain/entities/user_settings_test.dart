import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:pulse/features/settings/domain/entities/user_settings.dart';

void main() {
  group('UserSettings', () {
    test('default values match timer defaults', () {
      const settings = UserSettings();
      expect(settings.focusMinutes, 90);
      expect(settings.breakMinutes, 20);
    });

    test('custom values are preserved', () {
      const settings = UserSettings(focusMinutes: 45, breakMinutes: 10);
      expect(settings.focusMinutes, 45);
      expect(settings.breakMinutes, 10);
    });

    test('equality works', () {
      const a = UserSettings(focusMinutes: 90, breakMinutes: 20);
      const b = UserSettings();
      expect(a, b);
    });

    test('inequality works', () {
      const a = UserSettings(focusMinutes: 90, breakMinutes: 20);
      const b = UserSettings(focusMinutes: 45, breakMinutes: 20);
      expect(a, isNot(b));
    });

    test('copyWith preserves unchanged fields', () {
      const settings = UserSettings(focusMinutes: 60, breakMinutes: 15);
      final copied = settings.copyWith(focusMinutes: 90);
      expect(copied.focusMinutes, 90);
      expect(copied.breakMinutes, 15);
    });
  });

  group('JSON serialization', () {
    test('toJson produces expected keys', () {
      const settings = UserSettings(focusMinutes: 45, breakMinutes: 10);
      final json = settings.toJson();
      expect(json['focusMinutes'], 45);
      expect(json['breakMinutes'], 10);
    });

    test('fromJson roundtrip preserves values', () {
      const original = UserSettings(focusMinutes: 120, breakMinutes: 30);
      final jsonStr = jsonEncode(original.toJson());
      final decoded = UserSettings.fromJson(
        jsonDecode(jsonStr) as Map<String, dynamic>,
      );
      expect(decoded, original);
    });

    test('fromJson with defaults', () {
      final settings = UserSettings.fromJson(<String, dynamic>{});
      expect(settings.focusMinutes, 90);
      expect(settings.breakMinutes, 20);
    });
  });
}
