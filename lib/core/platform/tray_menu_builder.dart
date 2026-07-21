import 'package:asyndence/core/platform/platform_service.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Builds context-sensitive tray menu items based on current timer status.
///
/// Pure function — no side effects, trivially testable.
List<PlatformMenuItem> buildTrayMenu({
  required TimerStatus status,
  required void Function() onStart,
  required void Function() onPause,
  required void Function() onResume,
  required void Function() onSkip,
  required void Function() onReset,
  required void Function() onSettings,
  required void Function() onQuit,
}) =>
    switch (status) {
      TimerStatus.idle => [
          PlatformMenuAction(label: 'Start', onTap: onStart),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
      TimerStatus.focusing => [
          PlatformMenuAction(label: 'Pause', onTap: onPause),
          PlatformMenuAction(label: 'Skip to Break', onTap: onSkip),
          PlatformMenuAction(label: 'Reset', onTap: onReset),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
      TimerStatus.paused => [
          PlatformMenuAction(label: 'Resume', onTap: onResume),
          PlatformMenuAction(label: 'Skip to Break', onTap: onSkip),
          PlatformMenuAction(label: 'Reset', onTap: onReset),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
      TimerStatus.windDown => [
          PlatformMenuAction(label: 'Pause', onTap: onPause),
          PlatformMenuAction(label: 'Skip to Breathing', onTap: onSkip),
          PlatformMenuAction(label: 'Reset', onTap: onReset),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
      TimerStatus.breakTime => [
          PlatformMenuAction(label: 'Pause', onTap: onPause),
          PlatformMenuAction(label: 'Skip Break', onTap: onSkip),
          PlatformMenuAction(label: 'Reset', onTap: onReset),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
      TimerStatus.rampUp => [
          PlatformMenuAction(label: 'Pause', onTap: onPause),
          PlatformMenuAction(label: 'Start Focus Now', onTap: onSkip),
          PlatformMenuAction(label: 'Reset', onTap: onReset),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
      TimerStatus.breakPaused => [
          PlatformMenuAction(label: 'Resume', onTap: onResume),
          PlatformMenuAction(label: 'Skip Break', onTap: onSkip),
          PlatformMenuAction(label: 'Reset', onTap: onReset),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
      TimerStatus.completed => [
          PlatformMenuAction(label: 'Start Next', onTap: onStart),
          PlatformMenuAction(label: 'Reset', onTap: onReset),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Settings', onTap: onSettings),
          const PlatformMenuSeparator(),
          PlatformMenuAction(label: 'Quit', onTap: onQuit),
        ],
    };
