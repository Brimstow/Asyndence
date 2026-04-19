import 'package:flutter/material.dart';

import 'package:pulse/core/theme/app_colors.dart';
import 'package:pulse/core/theme/app_typography.dart';

/// Displays the current session count.
///
/// Dumb widget — receives count via constructor, no providers.
class SessionCounter extends StatelessWidget {
  const SessionCounter({super.key, required this.completedSessions});

  final int completedSessions;

  @override
  Widget build(BuildContext context) => Text(
    completedSessions == 0 ? 'No sessions yet' : 'Session $completedSessions',
    style: AppTypography.label.copyWith(color: AppColors.onSurfaceDim),
  );
}
