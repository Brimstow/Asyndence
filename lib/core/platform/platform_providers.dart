import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'package:asyndence/core/platform/dynamic_icon_renderer.dart';
import 'package:asyndence/core/platform/icon_render_spec.dart';
import 'package:asyndence/core/platform/noop_platform_service.dart';
import 'package:asyndence/core/platform/platform_service.dart';
import 'package:asyndence/core/platform/timer_title_formatter.dart';
import 'package:asyndence/core/platform/tray_menu_builder.dart';
import 'package:asyndence/features/timer/application/timer_notifier.dart';
import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';
import 'package:asyndence/routing/app_router.dart';

/// Platform service singleton.
///
/// Overridden in `main()` with the initialized [PlatformService] instance.
/// Defaults to [NoopPlatformService] as a safe fallback.
final platformServiceProvider = Provider<PlatformService>(
  (ref) => NoopPlatformService(),
);

/// Reactive bridge between timer state and native platform APIs.
///
/// Read once (via [PlatformInitializer]) to activate the sync listeners.
/// Updates window title, tray tooltip, taskbar progress, and dynamic icon
/// every tick. Rebuilds the tray menu only when the timer status changes.
final platformSyncProvider = Provider<void>((ref) {
  final service = ref.read(platformServiceProvider);
  final initialState = ref.read(timerNotifierProvider);

  // Track last icon spec to skip redundant renders
  IconRenderSpec? lastIconSpec;

  // Set initial state immediately
  service.updateWindowTitle(formatWindowTitle(initialState));
  service.updateTrayTooltip(formatWindowTitle(initialState));
  _syncTaskbarProgress(service, initialState);
  _syncTrayMenu(service, ref, initialState.status);
  _syncDynamicIcon(service, initialState, lastIconSpec, (spec) {
    lastIconSpec = spec;
  });

  // Reactive sync on every state change
  ref.listen(timerNotifierProvider, (prev, next) {
    // Title, tooltip, and progress update every tick
    service.updateWindowTitle(formatWindowTitle(next));
    service.updateTrayTooltip(formatWindowTitle(next));
    _syncTaskbarProgress(service, next);

    // Menu only rebuilds when status changes (not every second)
    if (prev?.status != next.status) {
      _syncTrayMenu(service, ref, next.status);
    }

    // Dynamic icon — skip render if spec unchanged
    _syncDynamicIcon(service, next, lastIconSpec, (spec) {
      lastIconSpec = spec;
    });
  });
});

void _syncTaskbarProgress(PlatformService service, TimerState state) {
  switch (state.status) {
    case TimerStatus.idle:
    case TimerStatus.completed:
      service.clearTaskbarProgress();
    case TimerStatus.focusing:
    case TimerStatus.paused:
      final total = state.focusDurationSeconds;
      final progress = total > 0 ? state.remainingSeconds / total : 0.0;
      service.updateTaskbarProgress(
        progress: progress,
        isPaused: state.status == TimerStatus.paused,
      );
    case TimerStatus.windDown:
    case TimerStatus.breakTime:
    case TimerStatus.breakPaused:
      final total = state.breakDurationSeconds;
      final progress = total > 0 ? state.remainingSeconds / total : 0.0;
      service.updateTaskbarProgress(
        progress: progress,
        isPaused: state.status == TimerStatus.breakPaused,
      );
    case TimerStatus.rampUp:
      final total = state.rampUpSeconds;
      final progress = total > 0 ? state.remainingSeconds / total : 0.0;
      service.updateTaskbarProgress(
        progress: progress,
        isPaused: false,
      );
  }
}

void _syncTrayMenu(PlatformService service, Ref ref, TimerStatus status) {
  final notifier = ref.read(timerNotifierProvider.notifier);
  service.updateTrayMenu(
    buildTrayMenu(
      status: status,
      onStart: notifier.start,
      onPause: notifier.pause,
      onResume: notifier.resume,
      onSkip: notifier.skip,
      onReset: notifier.reset,
      onSettings: () {
        appRouter.go('/settings');
        windowManager.show();
        windowManager.focus();
      },
      onQuit: () => exit(0),
    ),
  );
}

/// Syncs the dynamic taskbar/dock icon with the current timer state.
///
/// Skips rendering if the new [IconRenderSpec] matches [lastSpec].
/// Calls [onSpecChanged] to update the caller's tracking variable.
void _syncDynamicIcon(
  PlatformService service,
  TimerState state,
  IconRenderSpec? lastSpec,
  void Function(IconRenderSpec?) onSpecChanged,
) {
  final spec = buildIconSpec(state);

  // Skip if spec hasn't changed (e.g. paused → same progress each tick)
  if (spec == lastSpec) return;

  onSpecChanged(spec);

  if (spec == null) {
    service.clearDynamicIcon();
  } else {
    renderIconPng(spec).then((pngBytes) => service.updateDynamicIcon(pngBytes));
  }
}
