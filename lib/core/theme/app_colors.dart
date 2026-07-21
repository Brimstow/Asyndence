import 'package:flutter/material.dart';

/// Semantic color palette for Asyndence.
///
/// Named by purpose, not by hue. Focus and break phases get distinct colors.
abstract final class AppColors {
  // Focus phase — energetic, warm
  static const Color focusPrimary = Color(0xFFFF6B35);
  static const Color focusSurface = Color(0xFF1A1210);

  // Break phase — calming, cool
  static const Color breakPrimary = Color(0xFF4ECDC4);
  static const Color breakSurface = Color(0xFF0D1B1A);

  // Neutral
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceVariant = Color(0xFF2A2A2A);
  static const Color onBackground = Color(0xFFF5F5F5);
  static const Color onSurface = Color(0xFFE0E0E0);
  static const Color onSurfaceDim = Color(0xFF9E9E9E);

  // Semantic
  static const Color error = Color(0xFFCF6679);
  static const Color onError = Color(0xFF1E1E1E);
  static const Color warning = Color(0xFFFFB74D);

  // Breathing phases — teal family with luminosity shifts
  static const Color breathingInhale = Color(0xFF5EDDD4);
  static const Color breathingHold = Color(0xFF45B7AA);
  static const Color breathingExhale = Color(0xFF3EBDB4);
}
