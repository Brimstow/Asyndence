import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter/foundation.dart';

import 'package:pulse/core/data/sync/sync_providers.dart';
import 'package:pulse/core/data/sync/sync_status.dart';
import 'package:pulse/core/domain/entitlement/product_tier.dart';
import 'package:pulse/core/providers/entitlement_providers.dart';
import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';
import 'package:pulse/core/domain/enums/breathing_pattern_type.dart';
import 'package:pulse/core/providers/auth_exports.dart';
import 'package:pulse/features/settings/application/settings_notifier.dart';
import 'package:pulse/features/settings/presentation/widgets/duration_picker.dart';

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
        data: (settings) => SingleChildScrollView(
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
                onChanged: (v) => ref
                    .read(settingsNotifierProvider.notifier)
                    .updateFocusMinutes(v),
              ),
              const SizedBox(height: 24),
              DurationPicker(
                label: 'Break Duration',
                value: settings.breakMinutes,
                onChanged: (v) => ref
                    .read(settingsNotifierProvider.notifier)
                    .updateBreakMinutes(v),
              ),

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
              _PatternDropdown(
                value: settings.preferredBreathingPattern,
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
                valueLabel: settings.rampUpSeconds == 0
                    ? 'Off'
                    : '${(settings.rampUpSeconds / 60).round()} min',
                onChanged: (v) => ref
                    .read(settingsNotifierProvider.notifier)
                    .updateRampUpSeconds(v.round()),
              ),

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
              ],
            ],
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
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTypography.caption.copyWith(
        color: AppColors.onSurfaceDim,
        letterSpacing: 2,
      ),
    );
  }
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
  Widget build(BuildContext context) {
    return Row(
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
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String valueLabel;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTypography.body),
            Text(
              valueLabel,
              style: AppTypography.body.copyWith(
                color: onChanged != null
                    ? AppColors.onSurface
                    : AppColors.onSurfaceDim,
              ),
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
  }
}

class _PatternDropdown extends StatelessWidget {
  const _PatternDropdown({
    required this.value,
    required this.onChanged,
  });
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Preferred Pattern', style: AppTypography.body),
        DropdownButton<String?>(
          value: value,
          dropdownColor: AppColors.surface,
          style: AppTypography.body,
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('Auto-recommend'),
            ),
            ...BreathingPatternType.values
                .where((t) => t != BreathingPatternType.custom)
                .map((t) => DropdownMenuItem(
                      value: t.name,
                      child: Text(t.displayName),
                    )),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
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
            const Icon(Icons.person_rounded, size: 20, color: AppColors.breakPrimary),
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
            ref
                .read(localEntitlementServiceProvider)
                .setTier(selected.first);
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
