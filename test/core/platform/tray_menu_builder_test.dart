import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/platform_service.dart';
import 'package:asyndence/core/platform/tray_menu_builder.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

void main() {
  void noop() {}

  List<PlatformMenuItem> build(TimerStatus status) => buildTrayMenu(
    status: status,
    onStart: noop,
    onPause: noop,
    onResume: noop,
    onSkip: noop,
    onReset: noop,
    onSettings: noop,
    onQuit: noop,
  );

  List<String> labels(List<PlatformMenuItem> items) =>
      items.whereType<PlatformMenuAction>().map((a) => a.label).toList();

  int separatorCount(List<PlatformMenuItem> items) =>
      items.whereType<PlatformMenuSeparator>().length;

  group('buildTrayMenu', () {
    test('idle: Start, Settings, Quit', () {
      final items = build(TimerStatus.idle);
      expect(labels(items), ['Start', 'Settings', 'Quit']);
      expect(separatorCount(items), 2);
    });

    test('focusing: Pause, Skip to Break, Reset, Settings, Quit', () {
      final items = build(TimerStatus.focusing);
      expect(labels(items), [
        'Pause',
        'Skip to Break',
        'Reset',
        'Settings',
        'Quit',
      ]);
    });

    test('paused: Resume, Skip to Break, Reset, Settings, Quit', () {
      final items = build(TimerStatus.paused);
      expect(labels(items), [
        'Resume',
        'Skip to Break',
        'Reset',
        'Settings',
        'Quit',
      ]);
    });

    test('breakTime: Pause, Skip Break, Reset, Settings, Quit', () {
      final items = build(TimerStatus.breakTime);
      expect(labels(items), [
        'Pause',
        'Skip Break',
        'Reset',
        'Settings',
        'Quit',
      ]);
    });

    test('breakPaused: Resume, Skip Break, Reset, Settings, Quit', () {
      final items = build(TimerStatus.breakPaused);
      expect(labels(items), [
        'Resume',
        'Skip Break',
        'Reset',
        'Settings',
        'Quit',
      ]);
    });

    test('completed: Start Next, Reset, Settings, Quit', () {
      final items = build(TimerStatus.completed);
      expect(labels(items), ['Start Next', 'Reset', 'Settings', 'Quit']);
    });

    test('all menus end with Settings, separator, Quit', () {
      for (final status in TimerStatus.values) {
        final items = build(status);
        final actions = items.whereType<PlatformMenuAction>().toList();
        expect(actions.last.label, 'Quit');
        expect(actions[actions.length - 2].label, 'Settings');
      }
    });
  });
}
