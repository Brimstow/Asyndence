import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/features/timer/application/session_stats_providers.dart';

/// Displays the total persisted session count.
///
/// Reads from [totalSessionsProvider] so it stays in sync with
/// the stats shown in [FreeTierStats].
class SessionCounter extends ConsumerWidget {
  const SessionCounter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(totalSessionsProvider);

    return Text(
      total == 0
          ? 'No sessions yet'
          : '$total session${total == 1 ? '' : 's'} total',
      style: AppTypography.label.copyWith(color: AppColors.onSurfaceDim),
    );
  }
}
