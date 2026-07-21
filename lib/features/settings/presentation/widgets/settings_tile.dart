import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';

/// A labeled settings row with a trailing widget.
///
/// Dumb widget for consistent settings list appearance.
class SettingsTile extends StatelessWidget {
  const SettingsTile({super.key, required this.label, required this.trailing});

  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.body.copyWith(color: AppColors.onSurface),
        ),
        trailing,
      ],
    ),
  );
}
