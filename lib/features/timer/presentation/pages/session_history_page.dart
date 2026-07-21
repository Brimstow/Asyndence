import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/session_history_notifier.dart';
import 'package:asyndence/features/timer/presentation/widgets/export_button.dart';
import 'package:asyndence/features/timer/presentation/widgets/session_card.dart';

/// Session history list page (Pro-gated via TierGate in router).
class SessionHistoryPage extends ConsumerWidget {
  const SessionHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(sessionHistoryNotifierProvider);
    final notifier = ref.read(sessionHistoryNotifierProvider.notifier);
    final sessions = historyState.sessions;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Session History'),
        actions: const [ExportButton()],
      ),
      body: Column(
        children: [
          // Date filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                for (final filter in DateFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_filterLabel(filter)),
                      selected: historyState.filter == filter,
                      onSelected: (_) => notifier.setFilter(filter),
                      selectedColor:
                          AppColors.focusPrimary.withValues(alpha: 0.2),
                      labelStyle: AppTypography.caption.copyWith(
                        color: historyState.filter == filter
                            ? AppColors.focusPrimary
                            : AppColors.onSurfaceDim,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Session list or empty state
          Expanded(
            child: sessions.isEmpty
                ? Center(
                    child: Text(
                      'No sessions recorded yet.\nStart a focus session to see your history here.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: AppColors.onSurfaceDim,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: sessions.length,
                    itemBuilder: (context, index) =>
                        SessionCard(session: sessions[index]),
                  ),
          ),

          // Clear history action
          if (sessions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton.icon(
                onPressed: () => _showClearHistoryDialog(context, ref),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Clear History'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _filterLabel(DateFilter filter) => switch (filter) {
        DateFilter.allTime => 'All time',
        DateFilter.thisWeek => 'This week',
        DateFilter.thisMonth => 'This month',
      };

  void _showClearHistoryDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text(
          'This will permanently delete all session records from local storage. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(sessionHistoryNotifierProvider.notifier).clearAll();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
