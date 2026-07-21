import 'package:flutter/material.dart';

/// Typography scale for Asyndence.
///
/// Timer display is the visual focal point — large, high-contrast.
abstract final class AppTypography {
  static const TextStyle timerDisplay = TextStyle(
    fontSize: 72,
    fontWeight: FontWeight.w200,
    letterSpacing: 4,
    height: 1.0,
  );

  static const TextStyle timerDisplaySmall = TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.w300,
    letterSpacing: 2,
    height: 1.0,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.3,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.8,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
  );
}
