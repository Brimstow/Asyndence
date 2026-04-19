import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';
import 'package:pulse/features/settings/application/settings_notifier.dart';
import 'package:pulse/features/settings/presentation/widgets/duration_picker.dart';

/// Settings screen — allows configuring focus and break durations.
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
        data: (settings) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TIMER DURATIONS',
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurfaceDim,
                  letterSpacing: 2,
                ),
              ),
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
            ],
          ),
        ),
      ),
    );
  }
}
