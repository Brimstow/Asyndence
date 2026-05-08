import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:pulse/core/constants/timer_defaults.dart';
import 'package:pulse/features/breathing/application/breathing_notifier.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_pattern_type.dart';
import 'package:pulse/features/breathing/domain/enums/breathing_status.dart';
import 'package:pulse/features/breathing/domain/logic/breathing_patterns.dart';
import 'package:pulse/features/timer/application/timer_session_providers.dart';
import 'package:pulse/features/timer/domain/entities/timer_session.dart';
import 'package:pulse/features/timer/domain/entities/timer_state.dart';
import 'package:pulse/features/timer/domain/enums/break_mode.dart';
import 'package:pulse/features/timer/domain/enums/break_phase.dart';
import 'package:pulse/features/timer/domain/enums/session_outcome.dart';
import 'package:pulse/features/timer/domain/enums/timer_event.dart';
import 'package:pulse/features/timer/domain/enums/timer_status.dart';
import 'package:pulse/features/timer/domain/logic/timer_reducer.dart';
import 'package:pulse/features/settings/application/settings_notifier.dart';

part 'timer_notifier.g.dart';

/// Riverpod Notifier that bridges the pure timer reducer to Flutter.
///
/// Responsibilities:
/// 1. Manage the periodic ticker using a wall-clock anchor to prevent drift
/// 2. Delegate all state-machine transitions to [timerReducer]
/// 3. Expose clean methods for the presentation layer
/// 4. Record durable [TimerSession] records as fire-and-forget side-effects
///
/// The notifier does NOT contain business logic — it's plumbing only.
/// Session recording never blocks or breaks the timer. All recording calls
/// are async fire-and-forget with try/catch guards.
@Riverpod(keepAlive: true)
class TimerNotifier extends _$TimerNotifier {
  Timer? _ticker;

  /// Wall-clock time when the current active phase started (or resumed).
  DateTime? _phaseStartedAt;

  /// Remaining seconds at the moment the current phase started (or resumed).
  int _phaseStartSeconds = 0;

  static const _prefKey = 'timer_state_v1';
  static const _uuid = Uuid();

  /// Tracks the currently active session being recorded.
  String? _currentSessionId;

  @override
  TimerState build() {
    // Keep idle state in sync with user settings as they load or change.
    ref.listen(settingsNotifierProvider, (prev, next) {
      final settings = next.valueOrNull;
      if (settings == null) return;

      if (state.status == TimerStatus.idle && state.completedSessions == 0) {
        final focusSeconds = settings.focusMinutes * 60;
        final breakSeconds = settings.breakMinutes * 60;

        // Avoid unnecessary updates.
        if (state.focusDurationSeconds == focusSeconds &&
            state.breakDurationSeconds == breakSeconds) {
          return;
        }

        state = state.copyWith(
          remainingSeconds: focusSeconds,
          focusDurationSeconds: focusSeconds,
          breakDurationSeconds: breakSeconds,
        );
      }
    });

    final loaded = _loadPersistedState();
    if (loaded != null) return loaded;

    // No persisted state — use user settings for initial duration.
    final settings = ref.read(settingsNotifierProvider).valueOrNull;
    return TimerState.initial(
      focusMinutes:
          settings?.focusMinutes ?? TimerDefaults.focusDurationMinutes,
      breakMinutes:
          settings?.breakMinutes ?? TimerDefaults.breakDurationMinutes,
    );
  }

  void start({int? focusMinutes, int? breakMinutes}) {
    final wasCompleted = state.status == TimerStatus.completed;

    if (state.status == TimerStatus.idle ||
        state.status == TimerStatus.completed) {
      // Snapshot settings into the timer state for the session.
      final settings = ref.read(settingsNotifierProvider).valueOrNull;
      final breakMode =
          settings?.breakMode == 'free' ? BreakMode.free : BreakMode.structured;

      state = TimerState.initial(
        focusMinutes: focusMinutes ??
            settings?.focusMinutes ??
            TimerDefaults.focusDurationMinutes,
        breakMinutes: breakMinutes ??
            settings?.breakMinutes ??
            TimerDefaults.breakDurationMinutes,
        breakMode: breakMode,
        windDownSeconds: settings?.windDownSeconds ?? 120,
        rampUpSeconds: settings?.rampUpSeconds ?? 60,
      );
    }

    // Record session: create new if no active session, continue if restarting
    // from completed (user is doing another cycle in the same sitting).
    if (_currentSessionId == null) {
      _createSession();
    } else if (wasCompleted) {
      // Session continues with another cycle — no action needed.
    }

    _dispatch(TimerEvent.start);
  }

  void pause() => _dispatch(TimerEvent.pause);

  void resume() => _dispatch(TimerEvent.resume);

  void skip() => _dispatch(TimerEvent.skip);

  /// Called by the break-phase bridge when a structured breathing
  /// exercise completes. Advances the timer to the ramp-up phase.
  void phaseComplete() => _dispatch(TimerEvent.phaseComplete);

  void reset() {
    // Finalize the active session before resetting state.
    if (_currentSessionId != null) {
      final outcome = state.status == TimerStatus.completed
          ? SessionOutcome.completed
          : SessionOutcome.abandoned;
      _finalizeSession(outcome);
    }

    _dispatch(TimerEvent.reset);
    _clearPersistedState();
  }

  void _dispatch(TimerEvent event) {
    final previousSessions = state.completedSessions;
    final previousStatus = state.status;
    state = timerReducer(state, event);
    _syncTicker(previousStatus, state.status);
    _handleSideEffects(previousStatus, state.status, event);
    _maybePersist(event);

    // Record cycle completion as a fire-and-forget side-effect.
    if (state.completedSessions > previousSessions &&
        _currentSessionId != null) {
      _updateSessionCycles(state.completedSessions);
    }
  }

  /// Persist on transitions that a user would want to survive a restart.
  /// Active countdown is intentionally NOT saved every second — on restore
  /// a paused/idle snapshot is enough. Ticks are ephemeral.
  void _maybePersist(TimerEvent event) {
    switch (event) {
      case TimerEvent.start:
      case TimerEvent.pause:
      case TimerEvent.resume:
      case TimerEvent.skip:
      case TimerEvent.phaseComplete:
        _persistState();
      case TimerEvent.reset:
        _clearPersistedState();
      case TimerEvent.tick:
        break;
    }
  }

  void _syncTicker(TimerStatus previous, TimerStatus current) {
    final wasActive = previous == TimerStatus.focusing ||
        previous == TimerStatus.breakTime ||
        previous == TimerStatus.windDown ||
        previous == TimerStatus.rampUp;
    final isActive = current == TimerStatus.focusing ||
        current == TimerStatus.breakTime ||
        current == TimerStatus.windDown ||
        current == TimerStatus.rampUp;

    if (!wasActive && isActive) {
      _startTicker();
    } else if (wasActive && !isActive) {
      _stopTicker();
    }
  }

  /// Side effects that must run after state transitions.
  ///
  /// These coordinate with the BreathingNotifier for structured breaks:
  /// - Auto-start breathing when wind-down completes
  /// - Pause/resume breathing when the timer pauses/resumes during breathing
  /// - Stop breathing on reset
  void _handleSideEffects(
    TimerStatus previousStatus,
    TimerStatus currentStatus,
    TimerEvent event,
  ) {
    // Wind-down → breathing: auto-start the breathing exercise.
    if (previousStatus == TimerStatus.windDown &&
        currentStatus == TimerStatus.breakTime &&
        state.breakPhase == BreakPhase.breathing) {
      _autoStartBreathing();
    }

    // Skip from wind-down → breathing: also auto-start.
    if (event == TimerEvent.skip && previousStatus == TimerStatus.windDown) {
      _autoStartBreathing();
    }

    // Pause during breathing: also pause the breathing exercise.
    if (currentStatus == TimerStatus.breakPaused &&
        state.breakPhase == BreakPhase.breathing) {
      _pauseBreathing();
    }

    // Resume from break-paused during breathing: also resume breathing.
    if (previousStatus == TimerStatus.breakPaused &&
        currentStatus == TimerStatus.breakTime &&
        state.breakPhase == BreakPhase.breathing) {
      _resumeBreathing();
    }

    // Skip during breathing: stop the breathing exercise.
    if (event == TimerEvent.skip &&
        previousStatus == TimerStatus.breakTime &&
        state.breakPhase != BreakPhase.breathing &&
        state.status == TimerStatus.rampUp) {
      _stopBreathing();
    }

    // Reset: stop any active breathing exercise.
    if (event == TimerEvent.reset) {
      _stopBreathing();
    }
  }

  /// Auto-start a breathing exercise based on user settings or recovery
  /// recommendation. Called when wind-down completes in structured break mode.
  ///
  /// Cycles are calculated using ceiling division so the breathing always
  /// completes its last full cycle (may exceed the target duration).
  void _autoStartBreathing() {
    final settings = ref.read(settingsNotifierProvider).valueOrNull;
    if (settings == null) return;

    // Determine the pattern: user preference or default to box breathing.
    var patternType = BreathingPatternType.fromName(
      settings.preferredBreathingPattern,
    );

    // WHM safety guard: don't auto-start without safety acknowledgment.
    if (patternType == BreathingPatternType.wimHofMethod) {
      patternType = BreathingPatternType.boxBreathing;
    }

    final pattern = patternForType(patternType);

    // Calculate cycles from target duration using ceiling division.
    // The breathing always completes its last full cycle.
    final targetSeconds = settings.structuredBreakMinutes * 60;
    final cycleDuration = pattern.cycleDurationSeconds;
    final cycles = (targetSeconds / cycleDuration).ceil().clamp(1, 999);

    ref.read(breathingNotifierProvider.notifier).startExercise(
          pattern,
          cycles: cycles,
        );
  }

  void _pauseBreathing() {
    final breathing = ref.read(breathingNotifierProvider);
    if (breathing.isActive) {
      ref.read(breathingNotifierProvider.notifier).pause();
    }
  }

  void _resumeBreathing() {
    final breathing = ref.read(breathingNotifierProvider);
    if (breathing.status == BreathingStatus.paused) {
      ref.read(breathingNotifierProvider.notifier).resume();
    }
  }

  void _stopBreathing() {
    final breathing = ref.read(breathingNotifierProvider);
    if (breathing.isActive || breathing.status == BreathingStatus.paused) {
      ref.read(breathingNotifierProvider.notifier).stop();
    }
  }

  void _startTicker() {
    _stopTicker();
    // Record the wall-clock anchor for drift-free countdown.
    _phaseStartedAt = DateTime.now();
    _phaseStartSeconds = state.remainingSeconds;

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _phaseStartedAt = null;
  }

  /// Wall-clock-anchored tick handler.
  ///
  /// Computes remaining time from elapsed real time rather than decrementing
  /// by 1 each call. This eliminates accumulated drift over long sessions.
  void _onTick() {
    final anchor = _phaseStartedAt;
    if (anchor == null) return;

    final elapsed = DateTime.now().difference(anchor).inSeconds;
    final remaining =
        (_phaseStartSeconds - elapsed).clamp(0, _phaseStartSeconds);

    if (remaining <= 0) {
      // Phase complete — let the reducer handle the transition.
      _dispatch(TimerEvent.tick);
    } else {
      // Update displayed time directly; no state-machine transition needed.
      state = state.copyWith(remainingSeconds: remaining);
    }
  }

  // ---------------------------------------------------------------------------
  // Persistence helpers — synchronous SharedPreferences access.
  // SharedPreferences caches in memory after first load, so sync reads are safe.
  // ---------------------------------------------------------------------------

  void _persistState() {
    try {
      // Use a snapshot with paused status so on restore the user must
      // explicitly resume rather than the timer auto-starting.
      final snapshot = switch (state.status) {
        TimerStatus.focusing => state.copyWith(
            status: TimerStatus.paused,
            statusBeforePause: TimerStatus.focusing,
          ),
        TimerStatus.windDown => state.copyWith(
            status: TimerStatus.paused,
            statusBeforePause: TimerStatus.windDown,
          ),
        TimerStatus.breakTime => state.copyWith(
            status: TimerStatus.breakPaused,
            statusBeforePause: TimerStatus.breakTime,
          ),
        TimerStatus.rampUp => state.copyWith(
            status: TimerStatus.paused,
            statusBeforePause: TimerStatus.rampUp,
          ),
        _ => state,
      };

      final json = jsonEncode({
        'status': snapshot.status.name,
        'remainingSeconds': snapshot.remainingSeconds,
        'focusDurationSeconds': snapshot.focusDurationSeconds,
        'breakDurationSeconds': snapshot.breakDurationSeconds,
        'completedSessions': snapshot.completedSessions,
        'breakPhase': snapshot.breakPhase?.name,
        'breakMode': snapshot.breakMode.name,
        'windDownSeconds': snapshot.windDownSeconds,
        'rampUpSeconds': snapshot.rampUpSeconds,
        'statusBeforePause': snapshot.statusBeforePause?.name,
      });

      SharedPreferences.getInstance().then((prefs) {
        prefs.setString(_prefKey, json);
      });
    } catch (e) {
      debugPrint('TimerNotifier: failed to persist state: $e');
    }
  }

  TimerState? _loadPersistedState() {
    try {
      // SharedPreferences.getInstance() is async, but the in-memory cache is
      // available synchronously after the first call (which happens in main()).
      // We use maybeOf to avoid blocking build().
      final prefs = SharedPreferencesAsync();
      // Cannot await in build(); fall back to async load on next frame.
      _loadAsync(prefs);
      return null;
    } catch (e) {
      debugPrint('TimerNotifier: failed to load persisted state: $e');
      return null;
    }
  }

  Future<void> _loadAsync(SharedPreferencesAsync prefs) async {
    try {
      final raw = await prefs.getString(_prefKey);
      if (raw == null) return;

      final map = jsonDecode(raw) as Map<String, dynamic>;
      final statusName = map['status'] as String?;
      final status = TimerStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => TimerStatus.idle,
      );

      // Don't restore idle or completed states — their durations should
      // always reflect the user's current settings, not stale persisted values.
      if (status == TimerStatus.idle || status == TimerStatus.completed) {
        return;
      }

      // Don't restore an actively-running state — treat it as paused.
      final (safeStatus, beforePause) = switch (status) {
        TimerStatus.focusing => (
            TimerStatus.paused,
            TimerStatus.focusing,
          ),
        TimerStatus.windDown => (
            TimerStatus.paused,
            TimerStatus.windDown,
          ),
        TimerStatus.breakTime => (
            TimerStatus.breakPaused,
            TimerStatus.breakTime,
          ),
        TimerStatus.rampUp => (
            TimerStatus.paused,
            TimerStatus.rampUp,
          ),
        _ => (status, null as TimerStatus?),
      };

      final breakPhaseName = map['breakPhase'] as String?;
      final breakPhase = breakPhaseName != null
          ? BreakPhase.values.firstWhere(
              (p) => p.name == breakPhaseName,
              orElse: () => BreakPhase.freeBreak,
            )
          : null;

      final breakModeName = map['breakMode'] as String? ?? 'structured';
      final breakMode = BreakMode.values.firstWhere(
        (m) => m.name == breakModeName,
        orElse: () => BreakMode.structured,
      );

      final restored = TimerState(
        status: safeStatus,
        remainingSeconds: (map['remainingSeconds'] as num).toInt(),
        focusDurationSeconds: (map['focusDurationSeconds'] as num).toInt(),
        breakDurationSeconds: (map['breakDurationSeconds'] as num).toInt(),
        completedSessions: (map['completedSessions'] as num).toInt(),
        breakPhase: breakPhase,
        breakMode: breakMode,
        windDownSeconds: (map['windDownSeconds'] as num?)?.toInt() ?? 120,
        rampUpSeconds: (map['rampUpSeconds'] as num?)?.toInt() ?? 60,
        statusBeforePause: beforePause,
      );

      // Only apply if we're still in the initial idle state (user hasn't acted).
      if (state.status == TimerStatus.idle &&
          state.completedSessions == 0 &&
          state.remainingSeconds == state.focusDurationSeconds) {
        state = restored;
      }
    } catch (e) {
      debugPrint('TimerNotifier: failed to restore persisted state: $e');
    }
  }

  void _clearPersistedState() {
    SharedPreferences.getInstance().then((prefs) => prefs.remove(_prefKey));
  }

  // ---------------------------------------------------------------------------
  // Session recording — fire-and-forget side-effects.
  // These never block the timer. Failures are logged but never thrown.
  // ---------------------------------------------------------------------------

  /// Create a new TimerSession when the user starts a fresh focus cycle.
  void _createSession() {
    final now = DateTime.now();
    final id = _uuid.v4();
    _currentSessionId = id;

    final session = TimerSession(
      id: id,
      startTime: now,
      focusDurationSeconds: state.focusDurationSeconds,
      breakDurationSeconds: state.breakDurationSeconds,
      completedCycles: 0,
      outcome: SessionOutcome.inProgress,
      createdAt: now,
      updatedAt: now,
    );

    _saveSessionAsync(session);
  }

  /// Update the cycle count on the active session.
  void _updateSessionCycles(int cycles) {
    final id = _currentSessionId;
    if (id == null) return;

    _updateSessionAsync(
        id,
        (session) => session.copyWith(
              completedCycles: cycles,
              updatedAt: DateTime.now(),
            ));
  }

  /// Finalize the active session with an outcome and end time.
  void _finalizeSession(SessionOutcome outcome) {
    final id = _currentSessionId;
    if (id == null) return;
    _currentSessionId = null;

    _updateSessionAsync(
        id,
        (session) => session.copyWith(
              endTime: DateTime.now(),
              outcome: outcome,
              completedCycles: state.completedSessions,
              updatedAt: DateTime.now(),
            ));

    // Refresh the session list so any watching UI updates.
    ref.invalidate(allTimerSessionsProvider);
  }

  /// Save a session to the repository. Fire-and-forget.
  void _saveSessionAsync(TimerSession session) {
    Future(() async {
      try {
        final repo = ref.read(timerSessionRepositoryProvider);
        await repo.save(session);
      } catch (e) {
        debugPrint('TimerNotifier: failed to save session: $e');
      }
    });
  }

  /// Load, transform, and re-save a session. Fire-and-forget.
  void _updateSessionAsync(
    String id,
    TimerSession Function(TimerSession) transform,
  ) {
    Future(() async {
      try {
        final repo = ref.read(timerSessionRepositoryProvider);
        final result = await repo.getById(id);
        final session = result.fold((_) => null, (s) => s);
        if (session == null) return;
        await repo.save(transform(session));
      } catch (e) {
        debugPrint('TimerNotifier: failed to update session $id: $e');
      }
    });
  }
}
