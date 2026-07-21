import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter/foundation.dart';

import 'package:asyndence/core/constants/timer_defaults.dart';
import 'package:asyndence/core/data/sync/sync_providers.dart';
import 'package:asyndence/core/data/sync/sync_status.dart';
import 'package:asyndence/core/domain/entitlement/product_tier.dart';
import 'package:asyndence/core/providers/entitlement_providers.dart';
import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/core/providers/auth_exports.dart';
import 'package:asyndence/core/providers/breathing_exports.dart';
import 'package:asyndence/core/providers/connectivity_provider.dart';
import 'package:asyndence/features/ambient_sound/presentation/widgets/ambient_settings_section.dart';
import 'package:asyndence/features/settings/application/settings_notifier.dart';
import 'package:asyndence/features/settings/domain/entities/user_settings.dart';
import 'package:asyndence/features/settings/presentation/widgets/duration_picker.dart';

/// Settings screen — allows configuring focus and break durations,
/// breathing preferences, and audio/visual cue settings.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/'),
        ),
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text(
            'Failed to load settings',
            style: AppTypography.body.copyWith(color: AppColors.error),
          ),
        ),
        data: (settings) => GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Timer Durations ---
                const _SectionHeader(label: 'TIMER DURATIONS'),
                const SizedBox(height: 24),
                DurationPicker(
                  label: 'Focus Duration',
                  value: settings.focusMinutes,
                  defaultValue: TimerDefaults.focusDurationMinutes,
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updateFocusMinutes(v),
                ),
                const SizedBox(height: 24),
                _BreakModeSelector(
                  value: settings.breakMode,
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updateBreakMode(v),
                ),
                const SizedBox(height: 24),
                if (settings.breakMode == 'free')
                  DurationPicker(
                    label: 'Break Duration',
                    value: settings.breakMinutes,
                    defaultValue: TimerDefaults.breakDurationMinutes,
                    onChanged: (v) => ref
                        .read(settingsNotifierProvider.notifier)
                        .updateBreakMinutes(v),
                  )
                else
                  _StructuredBreakConfig(settings: settings),

                const SizedBox(height: 48),

                // --- Breathing & Audio ---
                const _SectionHeader(label: 'BREATHING & AUDIO'),
                const SizedBox(height: 24),
                _ToggleRow(
                  label: 'Audio Cues',
                  value: settings.audioEnabled,
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updateAudioEnabled(v),
                ),
                const SizedBox(height: 16),
                _ToggleRow(
                  label: 'Visual Cues',
                  value: settings.visualCuesEnabled,
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updateVisualCuesEnabled(v),
                ),
                if (!settings.audioEnabled && !settings.visualCuesEnabled) ...[
                  const SizedBox(height: 8),
                  Text(
                    'All breathing cues are off. You won\'t receive guidance during sessions.',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _SliderRow(
                  label: 'Audio Volume',
                  value: settings.audioVolume,
                  min: 0.0,
                  max: 1.0,
                  divisions: 10,
                  valueLabel: '${(settings.audioVolume * 100).round()}%',
                  onChanged: settings.audioEnabled
                      ? (v) => ref
                          .read(settingsNotifierProvider.notifier)
                          .updateAudioVolume(v)
                      : null,
                ),
                const SizedBox(height: 24),
                _SettingsDropdown<String?>(
                  label: 'Preferred Pattern',
                  value: settings.preferredBreathingPattern,
                  items: [
                    (value: null, label: 'Auto-recommend'),
                    ...BreathingPatternType.values
                        .where((t) => t != BreathingPatternType.custom)
                        .map((t) => (value: t.name, label: t.displayName)),
                  ],
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updatePreferredBreathingPattern(v),
                ),
                const SizedBox(height: 24),
                _SliderRow(
                  label: 'Wind-Down Duration',
                  value: settings.windDownSeconds.toDouble(),
                  min: 0,
                  max: 300,
                  divisions: 10,
                  defaultValue: TimerDefaults.windDownSeconds.toDouble(),
                  valueLabel: settings.windDownSeconds == 0
                      ? 'Off'
                      : '${(settings.windDownSeconds / 60).round()} min',
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updateWindDownSeconds(v.round()),
                ),
                const SizedBox(height: 24),
                _SliderRow(
                  label: 'Ramp-Up Duration',
                  value: settings.rampUpSeconds.toDouble(),
                  min: 0,
                  max: 180,
                  divisions: 6,
                  defaultValue: TimerDefaults.rampUpSeconds.toDouble(),
                  valueLabel: settings.rampUpSeconds == 0
                      ? 'Off'
                      : '${(settings.rampUpSeconds / 60).round()} min',
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updateRampUpSeconds(v.round()),
                ),

                const SizedBox(height: 24),
                _ToggleRow(
                  label: 'Voice commentary during breaks',
                  value: settings.breakCommentaryEnabled,
                  onChanged: (v) => ref
                      .read(settingsNotifierProvider.notifier)
                      .updateBreakCommentaryEnabled(v),
                ),
                if (isCloudOnlyTtsPlatform) ...[
                  const SizedBox(height: 12),
                  const _CloudVoiceAdvisoryBanner(),
                ],
                if (settings.breakCommentaryEnabled) ...[
                  const SizedBox(height: 16),
                  _SettingsDropdown<String>(
                    label: 'Commentary tone',
                    value: settings.breakCommentaryTone,
                    items: const [
                      (value: 'coach', label: 'Coach (default)'),
                      (value: 'calm', label: 'Calm'),
                      (value: 'clinical', label: 'Clinical'),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref
                            .read(settingsNotifierProvider.notifier)
                            .updateBreakCommentaryTone(v);
                      }
                    },
                  ),
                ],

                const SizedBox(height: 48),

                // --- Ambient Sound ---
                const AmbientSettingsSection(),

                const SizedBox(height: 48),

                // --- Data & Sync ---
                const _SyncSection(),

                // --- Account ---
                const _SectionHeader(label: 'ACCOUNT'),
                const SizedBox(height: 24),
                const _AccountSection(),

                // --- Debug: Tier Override (debug builds only) ---
                if (kDebugMode) ...[
                  const SizedBox(height: 48),
                  const _DebugTierSection(),
                  const SizedBox(height: 24),
                  const _DebugPersonalPatternsToggle(),
                  const SizedBox(height: 24),
                  const _DebugTtsProviderDropdown(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.onSurfaceDim,
          letterSpacing: 2,
        ),
      );
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.body),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.focusPrimary,
          ),
        ],
      );
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.valueLabel,
    required this.onChanged,
    this.defaultValue,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String valueLabel;
  final ValueChanged<double>? onChanged;

  /// App preset default. When provided and [value] differs, a reset button is shown.
  final double? defaultValue;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTypography.body),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    valueLabel,
                    style: AppTypography.body.copyWith(
                      color: onChanged != null
                          ? AppColors.onSurface
                          : AppColors.onSurfaceDim,
                    ),
                  ),
                  if (defaultValue != null && value != defaultValue) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: onChanged != null
                          ? () => onChanged!(defaultValue!)
                          : null,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.focusPrimary,
                      ),
                      child: Text(
                        'Reset (${_formatDefaultSeconds(defaultValue!.round())})',
                        style: AppTypography.caption,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
            activeColor: AppColors.focusPrimary,
            inactiveColor: AppColors.surface,
          ),
        ],
      );

  static String _formatDefaultSeconds(int seconds) {
    if (seconds == 0) return 'Off';
    if (seconds < 60) return '${seconds}s';
    final min = seconds ~/ 60;
    final rem = seconds % 60;
    return rem == 0 ? '$min min' : '$min min ${rem}s';
  }
}

/// Generic settings-row dropdown with overflow-safe layout.
///
/// Handles the repeated pattern: label + Flexible DropdownButton
/// with isExpanded, selectedItemBuilder truncation, and focus dismissal.
/// Replaces `_PatternDropdown`, `_CommentaryToneDropdown`, `_DebugTtsProviderDropdown`.
class _SettingsDropdown<T> extends StatelessWidget {
  const _SettingsDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<({T value, String label})> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.body),
          Flexible(
            child: DropdownButton<T>(
              value: value,
              dropdownColor: AppColors.surface,
              style: AppTypography.body,
              isExpanded: true,
              alignment: AlignmentDirectional.centerEnd,
              selectedItemBuilder: (_) => [
                for (final item in items)
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      item.label,
                      style: AppTypography.body,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                    ),
                  ),
              ],
              items: [
                for (final item in items)
                  DropdownMenuItem<T>(
                    value: item.value,
                    child: Text(item.label),
                  ),
              ],
              onChanged: onChanged,
            ),
          ),
        ],
      );
}

class _SyncSection extends ConsumerWidget {
  const _SyncSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuth = ref.watch(isAuthenticatedProvider);
    if (!isAuth) return const SizedBox.shrink();

    final status = ref.watch(currentSyncStatusProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(label: 'DATA & SYNC'),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _syncStateIcon(status.state),
                    const SizedBox(width: 8),
                    Text(
                      _syncStateLabel(status.state),
                      style: AppTypography.body,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (status.totalPending > 0)
                  Text(
                    'Pending: ${status.totalPending} items',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceDim,
                    ),
                  ),
                if (status.lastSyncTime != null)
                  Text(
                    'Last synced: ${_formatTimeAgo(status.lastSyncTime!)}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceDim,
                    ),
                  ),
              ],
            ),
            TextButton.icon(
              onPressed: status.isSyncing
                  ? null
                  : () => ref.refresh(triggerSyncProvider),
              icon: status.isSyncing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded, size: 18),
              label: Text(status.isSyncing ? 'Syncing...' : 'Sync Now'),
            ),
          ],
        ),
        const SizedBox(height: 48),
      ],
    );
  }

  static Widget _syncStateIcon(SyncState state) {
    final (icon, color) = switch (state) {
      SyncState.idle => (Icons.cloud_outlined, AppColors.onSurfaceDim),
      SyncState.syncing => (Icons.cloud_sync_outlined, Colors.blue),
      SyncState.completed => (Icons.cloud_done_outlined, Colors.green),
      SyncState.error => (Icons.cloud_off_outlined, AppColors.error),
    };
    return Icon(icon, size: 20, color: color);
  }

  static String _syncStateLabel(SyncState state) => switch (state) {
        SyncState.idle => 'Idle',
        SyncState.syncing => 'Syncing...',
        SyncState.completed => 'Up to date',
        SyncState.error => 'Sync failed',
      };

  static String _formatTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _AccountSection extends ConsumerWidget {
  const _AccountSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return OutlinedButton.icon(
        onPressed: () => context.go('/sign-in'),
        icon: const Icon(Icons.person_outline_rounded),
        label: const Text('Sign In'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.breakPrimary,
          side: const BorderSide(color: AppColors.breakPrimary),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.person_rounded,
                size: 20, color: AppColors.breakPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (user.displayName != null)
                    Text(user.displayName!, style: AppTypography.body),
                  Text(
                    user.email,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.onSurfaceDim,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: const Text('Sign Out'),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
        ),
      ],
    );
  }
}

class _DebugTierSection extends ConsumerWidget {
  const _DebugTierSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTier = ref.watch(currentTierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(label: 'DEBUG: TIER OVERRIDE'),
        const SizedBox(height: 16),
        SegmentedButton<ProductTier>(
          segments: ProductTier.values
              .map((tier) => ButtonSegment<ProductTier>(
                    value: tier,
                    label: Text(tier.label),
                  ))
              .toList(),
          selected: {currentTier},
          onSelectionChanged: (selected) {
            ref.read(localEntitlementServiceProvider).setTier(selected.first);
            ref.invalidate(currentTierProvider);
          },
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.focusPrimary;
              }
              return AppColors.surface;
            }),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Active tier: ${currentTier.label}',
          style: AppTypography.caption.copyWith(
            color: AppColors.onSurfaceDim,
          ),
        ),
      ],
    );
  }
}

class _DebugPersonalPatternsToggle extends ConsumerWidget {
  const _DebugPersonalPatternsToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider).valueOrNull;
    final enabled = settings?.enablePersonalPatterns ?? false;

    return _ToggleRow(
      label: 'Personal Patterns (WHM)',
      value: enabled,
      onChanged: (value) => ref
          .read(settingsNotifierProvider.notifier)
          .updateEnablePersonalPatterns(value),
    );
  }
}

/// Debug: TTS provider selector.
class _DebugTtsProviderDropdown extends ConsumerWidget {
  const _DebugTtsProviderDropdown();

  static const _options = [
    (value: 'piper', label: 'Piper (local, free)'),
    (value: 'elevenlabs', label: 'ElevenLabs (direct, debug)'),
    (value: 'cartesia', label: 'Cartesia Sonic-3.5 (direct, debug)'),
    (value: 'cartesia-proxy', label: 'Cartesia (proxy, production)'),
    (value: 'kokoro', label: 'Kokoro 82M (on-device, stub)'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider).valueOrNull;
    final current = settings?.ttsProvider ?? 'piper';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(label: 'DEBUG: TTS ENGINE'),
        const SizedBox(height: 16),
        _SettingsDropdown<String>(
          label: 'Voice Provider',
          value: current,
          items: _options,
          onChanged: (v) {
            if (v != null) {
              ref.read(settingsNotifierProvider.notifier).updateTtsProvider(v);
            }
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Restart app to apply TTS engine change.',
          style: AppTypography.caption.copyWith(
            color: AppColors.onSurfaceDim,
          ),
        ),
      ],
    );
  }
}

/// Segmented button to choose between structured and free break modes.
class _BreakModeSelector extends StatelessWidget {
  const _BreakModeSelector({
    required this.value,
    required this.onChanged,
  });
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Break Mode', style: AppTypography.body),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'structured',
                label: Text('Structured'),
                tooltip: 'Wind Down \u2192 Breathing \u2192 Ramp Up',
              ),
              ButtonSegment(
                value: 'free',
                label: Text('Free Break'),
                tooltip: 'Traditional countdown',
              ),
            ],
            selected: {value},
            onSelectionChanged: (selected) => onChanged(selected.first),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.focusPrimary;
                }
                return AppColors.surface;
              }),
            ),
          ),
        ],
      );
}

/// Interactive config for structured break duration.
///
/// Shows a DurationPicker for the target breathing duration (the breathing
/// IS the break), with validation that it's at least 1 cycle of the selected
/// pattern. Displays computed total (wind-down + breathing + ramp-up).
class _StructuredBreakConfig extends ConsumerWidget {
  const _StructuredBreakConfig({required this.settings});
  final UserSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final windDown = settings.windDownSeconds;
    final rampUp = settings.rampUpSeconds;

    // Resolve the selected breathing pattern.
    final patternType = BreathingPatternType.fromName(
      settings.preferredBreathingPattern,
    );

    final pattern = patternForType(patternType);
    final cycleDuration = pattern.cycleDurationSeconds;
    final targetSeconds = settings.structuredBreakMinutes * 60;

    // Ceiling division: breathing always completes its last full cycle.
    final cycles = (targetSeconds / cycleDuration).ceil().clamp(1, 999);
    final actualBreathingSeconds = cycles * cycleDuration;
    final totalSeconds = windDown + actualBreathingSeconds + rampUp;
    final totalMinutes = (totalSeconds / 60).ceil();

    // Validation: target must be >= 1 cycle.
    final minMinutes = (cycleDuration / 60).ceil();
    final isTooShort = targetSeconds < cycleDuration;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DurationPicker(
          label: 'Breathing Duration',
          value: settings.structuredBreakMinutes,
          min: minMinutes,
          defaultValue: TimerDefaults.breakDurationMinutes,
          onChanged: (v) => ref
              .read(settingsNotifierProvider.notifier)
              .updateStructuredBreakMinutes(v),
        ),
        const SizedBox(height: 8),
        if (isTooShort)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Duration too short for ${pattern.name}. '
              'Minimum is $minMinutes min for 1 cycle.',
              style: AppTypography.caption.copyWith(
                color: AppColors.warning,
              ),
            ),
          )
        else ...[
          Text(
            '${pattern.name}: $cycles cycles '
            '(${_formatSeconds(actualBreathingSeconds)})',
            style: AppTypography.caption.copyWith(
              color: AppColors.onSurfaceDim,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Wind-down: ${_formatSeconds(windDown)} + '
            '${pattern.name}: ${_formatSeconds(actualBreathingSeconds)} + '
            'Ramp-up: ${_formatSeconds(rampUp)} '
            '= ~$totalMinutes min total',
            style: AppTypography.caption.copyWith(
              color: AppColors.onSurfaceDim,
            ),
          ),
        ],
      ],
    );
  }

  static String _formatSeconds(int seconds) {
    if (seconds == 0) return 'off';
    if (seconds < 60) return '${seconds}s';
    final min = seconds ~/ 60;
    final rem = seconds % 60;
    return rem == 0 ? '$min min' : '$min min ${rem}s';
  }
}

/// Persistent advisory shown on iOS / Android / web explaining that
/// spoken coaching needs internet. See
/// `docs/specs/voice-offline-strategy.md` § 4.4.
class _CloudVoiceAdvisoryBanner extends StatelessWidget {
  const _CloudVoiceAdvisoryBanner();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.10),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.40)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.cloud_outlined,
              size: 18,
              color: AppColors.warning,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Voice coaching uses our cloud voice service. Without '
                "internet, you'll still hear breath cues \u2014 but no spoken "
                'guidance until on-device voice ships.',
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      );
}
