import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';

/// Theme factory for Asyndence.
///
/// Dark theme is primary — optimized for long focus sessions.
abstract final class AppTheme {
  static ThemeData dark() => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.focusPrimary,
      secondary: AppColors.breakPrimary,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: AppColors.background,
      onSecondary: AppColors.background,
      onSurface: AppColors.onSurface,
      onError: AppColors.onError,
    ),
    textTheme: TextTheme(
      displayLarge: AppTypography.timerDisplay.copyWith(
        color: AppColors.onBackground,
      ),
      displayMedium: AppTypography.timerDisplaySmall.copyWith(
        color: AppColors.onBackground,
      ),
      headlineMedium: AppTypography.headline.copyWith(
        color: AppColors.onBackground,
      ),
      bodyLarge: AppTypography.body.copyWith(color: AppColors.onSurface),
      labelLarge: AppTypography.label.copyWith(color: AppColors.onSurfaceDim),
      bodySmall: AppTypography.caption.copyWith(color: AppColors.onSurfaceDim),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.onSurface),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        textStyle: AppTypography.label,
      ),
    ),
  );

  static ThemeData light() => ThemeData(
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.focusPrimary),
  );
}
