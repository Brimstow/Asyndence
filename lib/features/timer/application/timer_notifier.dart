import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:asyndence/core/constants/timer_defaults.dart';
import 'package:asyndence/core/domain/entitlement/feature_flag.dart';
import 'package:asyndence/core/providers/breathing_exports.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/core/providers/settings_exports.dart';
import 'package:asyndence/features/timer/application/timer_session_providers.dart';
import 'package:asyndence/features/timer/domain/entities/timer_session.dart';
import 'package:asyndence/features/timer/domain/entities/timer_state.dart';
import 'package:asyndence/features/timer/domain/enums/break_mode.dart';
import 'package:asyndence/features/timer/domain/enums/break_phase.dart';
import 'package:asyndence/features/timer/domain/enums/session_outcome.dart';
import 'package:asyndence/features/timer/domain/enums/timer_event.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';
import 'package:asyndence/features/timer/domain/logic/timer_reducer.dart';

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

  // -------------------------------------------------------------------------
  // Break voice commentary state.
  //
  // Active timers and bookkeeping for the layered cue scheduler driven by
  // `lib/features/breathing/domain/logic/break_commentary_scheduler.dart`.
  // See `docs/specs/wind-down-ramp-up-voice-commentary.md` §4.8.
  // -------------------------------------------------------------------------
  final List<Timer> _commentaryTimers = [];
  List<ScheduledCue> _commentaryScheduledCues = const [];
  final Set<CommentaryLayer> _commentaryFiredLayers = {};
  CommentaryWindow? _commentaryWindow;
  CommentaryTone? _commentaryTone;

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
        windDownSeconds:
            settings?.windDownSeconds ?? TimerDefaults.windDownSeconds,
        rampUpSeconds: settings?.rampUpSeconds ?? TimerDefaults.rampUpSeconds,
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

    // ------------------------------------------------------------------
    // Break voice commentary lifecycle.
    // ------------------------------------------------------------------
    final wasWindDown = previousStatus == TimerStatus.windDown;
    final isWindDown = currentStatus == TimerStatus.windDown;
    final wasRampUp = previousStatus == TimerStatus.rampUp;
    final isRampUp = currentStatus == TimerStatus.rampUp;

    // Warm the TTS cache for break commentary the moment we enter focus.
    // The wind-down kickoff is a cache-miss + cold-network round-trip on
    // first run; preloading here gives the cache the entire focus block
    // (typically 25+ minutes) to finish, so wind-down opens with audio
    // already resident and the kickoff fires without the cold-start pause.
    if (currentStatus == TimerStatus.focusing &&
        previousStatus != TimerStatus.focusing) {
      _preloadBreakCommentary();
    }

    if (isWindDown && !wasWindDown) {
      // Resume from pause keeps the existing schedule; everything else is
      // a fresh entry into the wind-down phase.
      _startCommentary(
        BreakPhase.windDown,
        isResume: previousStatus == TimerStatus.paused,
      );
    } else if (!isWindDown && wasWindDown) {
      if (currentStatus == TimerStatus.paused) {
        _pauseCommentary();
      } else {
        _resetCommentary();
      }
    }

    if (isRampUp && !wasRampUp) {
      _startCommentary(
        BreakPhase.rampUp,
        isResume: previousStatus == TimerStatus.paused,
      );
    } else if (!isRampUp && wasRampUp) {
      if (currentStatus == TimerStatus.paused) {
        _pauseCommentary();
      } else {
        _resetCommentary();
      }
    }

    if (event == TimerEvent.reset) {
      _resetCommentary();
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

  // ---------------------------------------------------------------------------
  // Break voice commentary scheduling.
  //
  // Schedules layered Open / Settle / Hand-off cues during wind-down and
  // Re-anchor / Re-orient / Prime cues during ramp-up. Pure scheduling logic
  // lives in `break_commentary_scheduler.dart`; this section handles the
  // Timer plumbing, pause/resume re-anchoring, and TTS playback.
  // ---------------------------------------------------------------------------

  /// Start (or resume) the commentary schedule for [phase].
  ///
  /// When [isResume] is false, computes a fresh schedule from the configured
  /// window length and warms the TTS cache. When true, reuses the schedule
  /// captured on the original entry and only schedules layers that have not
  /// yet fired and whose fire-time has not already passed.
  void _startCommentary(BreakPhase phase, {required bool isResume}) {
    // Clear any in-flight timers from a previous (interrupted) run before we
    // (potentially) install fresh ones.
    for (final timer in _commentaryTimers) {
      timer.cancel();
    }
    _commentaryTimers.clear();

    final voiceService = ref.read(voiceGuidanceServiceProvider);

    final CommentaryWindow window;
    final CommentaryTone tone;

    if (isResume) {
      final w = _commentaryWindow;
      final t = _commentaryTone;
      if (w == null || t == null || _commentaryScheduledCues.isEmpty) {
        // Nothing was scheduled before pause — nothing to resume.
        return;
      }
      window = w;
      tone = t;
    } else {
      final settings = ref.read(settingsNotifierProvider).valueOrNull;
      if (settings == null) return;
      if (!settings.breakCommentaryEnabled) return;

      final canAccess = ref.read(canAccessProvider(FeatureFlag.voiceGuidance));
      if (!canAccess) return;
      if (voiceService == null) return;

      tone = parseCommentaryTone(settings.breakCommentaryTone);
      window = phase == BreakPhase.windDown
          ? CommentaryWindow.windDown
          : CommentaryWindow.rampUp;

      final fullWindowSeconds = window == CommentaryWindow.windDown
          ? state.windDownSeconds
          : state.rampUpSeconds;
      if (fullWindowSeconds <= 0) {
        _resetCommentary();
        return;
      }

      final aPhrase = phraseFor(window, tone, CommentaryLayer.a);
      final bPhrase = phraseFor(window, tone, CommentaryLayer.b);
      final cPhrase = phraseFor(window, tone, CommentaryLayer.c);
      if (aPhrase == null || bPhrase == null || cPhrase == null) {
        _resetCommentary();
        return;
      }

      _commentaryFiredLayers.clear();
      _commentaryWindow = window;
      _commentaryTone = tone;
      _commentaryScheduledCues = scheduleBreakCommentary(
        window: window,
        windowSeconds: fullWindowSeconds,
        aSec: aPhrase.estimatedSeconds,
        bSec: bPhrase.estimatedSeconds,
        cSec: cPhrase.estimatedSeconds,
      );

      // Warm the TTS cache before the first cue fires. Fire-and-forget.
      Future(() async {
        try {
          await voiceService.preloadPhrases([
            aPhrase.text,
            bPhrase.text,
            cPhrase.text,
          ]);
        } catch (e) {
          debugPrint('TimerNotifier: commentary preload error: $e');
        }
      });
    }

    if (voiceService == null) return;
    if (_commentaryScheduledCues.isEmpty) return;

    // Compute elapsed within the window so resumed schedules drop missed cues.
    final fullWindowSeconds = window == CommentaryWindow.windDown
        ? state.windDownSeconds
        : state.rampUpSeconds;
    final elapsedSeconds = fullWindowSeconds - state.remainingSeconds;

    // Pure helper computes which cues still need to fire and at what delay.
    // `delaySeconds == 0` produces a Timer that fires on the next event-loop
    // tick — the cold-open path for Layer A when the window first opens.
    final instructions = commentaryFireInstructions(
      schedule: _commentaryScheduledCues,
      elapsedSeconds: elapsedSeconds,
      alreadyFired: _commentaryFiredLayers,
    );

    // Mark already-passed slots fired so a later resume won't re-emit them.
    for (final cue in _commentaryScheduledCues) {
      if (_commentaryFiredLayers.contains(cue.layer)) continue;
      if (cue.fireAtSeconds - elapsedSeconds < 0) {
        _commentaryFiredLayers.add(cue.layer);
      }
    }

    for (final inst in instructions) {
      _commentaryTimers.add(
        Timer(Duration(seconds: inst.delaySeconds), () {
          _fireCommentaryCue(inst.layer, voiceService, window, tone);
        }),
      );
    }
  }

  /// Warm the TTS cache for every break-commentary phrase the upcoming
  /// break will use (wind-down × A/B/C + ramp-up × A/B/C, for the selected
  /// tone). Called on focus-phase entry so the network round-trip and
  /// edge-function cold-start happen during focus, never during the cue
  /// window itself. Idempotent: `preloadPhrases` skips already-cached keys.
  ///
  /// Provider reads are wrapped in try/catch so that a missing/unconfigured
  /// entitlement or voice-service provider (e.g. in unit tests that only
  /// override the timer repository) never crashes the focus dispatch path.
  void _preloadBreakCommentary() {
    try {
      final settings = ref.read(settingsNotifierProvider).valueOrNull;
      if (settings == null) return;
      if (!settings.breakCommentaryEnabled) return;

      final canAccess = ref.read(canAccessProvider(FeatureFlag.voiceGuidance));
      if (!canAccess) return;

      final voiceService = ref.read(voiceGuidanceServiceProvider);
      if (voiceService == null) return;

      final tone = parseCommentaryTone(settings.breakCommentaryTone);
      final phrases = <String>[];
      for (final window in CommentaryWindow.values) {
        for (final layer in CommentaryLayer.values) {
          final phrase = phraseFor(window, tone, layer);
          if (phrase != null) phrases.add(phrase.text);
        }
      }
      if (phrases.isEmpty) return;

      Future(() async {
        try {
          await voiceService.preloadPhrases(phrases);
        } catch (e) {
          debugPrint('TimerNotifier: focus-start commentary preload error: $e');
        }
      });
    } catch (e) {
      debugPrint('TimerNotifier: commentary preload skipped: $e');
    }
  }

  /// Cancel pending cue timers but keep the schedule and fired-layer set so
  /// resume can pick up where we left off.
  void _pauseCommentary() {
    for (final timer in _commentaryTimers) {
      timer.cancel();
    }
    _commentaryTimers.clear();
  }

  /// Cancel everything and clear the schedule. Called on natural phase
  /// completion, skip, and reset.
  void _resetCommentary() {
    for (final timer in _commentaryTimers) {
      timer.cancel();
    }
    _commentaryTimers.clear();
    _commentaryScheduledCues = const [];
    _commentaryFiredLayers.clear();
    _commentaryWindow = null;
    _commentaryTone = null;
  }

  /// Looks up the spoken text for [layer] and plays it via the existing TTS
  /// pipeline. Failures are logged but never thrown.
  void _fireCommentaryCue(
    CommentaryLayer layer,
    VoiceGuidanceService voiceService,
    CommentaryWindow window,
    CommentaryTone tone,
  ) {
    _commentaryFiredLayers.add(layer);
    final phrase = phraseFor(window, tone, layer);
    if (phrase == null) return;

    Future(() async {
      try {
        final bytes = await voiceService.fetchAudio(phrase.text);
        if (bytes == null) return;
        await ref.read(audioCueServiceProvider).playBytes(bytes);
      } catch (e) {
        debugPrint('TimerNotifier: commentary cue error: $e');
      }
    });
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
        windDownSeconds: (map['windDownSeconds'] as num?)?.toInt() ??
            TimerDefaults.windDownSeconds,
        rampUpSeconds: (map['rampUpSeconds'] as num?)?.toInt() ??
            TimerDefaults.rampUpSeconds,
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
