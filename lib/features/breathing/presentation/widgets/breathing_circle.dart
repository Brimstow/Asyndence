import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/features/breathing/domain/enums/breathing_status.dart';

/// Animated breathing circle that expands/contracts with the breathing phases.
///
/// Dumb widget: receives all state via constructor. No provider access.
/// Uses [CustomPainter] + [AnimationController] for 60fps rendering.
/// Wrapped in [RepaintBoundary] for paint isolation.
class BreathingCircle extends StatefulWidget {
  const BreathingCircle({
    super.key,
    required this.status,
    required this.phaseProgress,
    required this.phaseLabel,
    required this.phaseRemainingSeconds,
    this.isOpenEnded = false,
  });

  final BreathingStatus status;

  /// 0.0 = phase just started, 1.0 = phase complete.
  final double phaseProgress;
  final String phaseLabel;
  final int phaseRemainingSeconds;

  /// When true the phase is open-ended (e.g. WHM retention).
  /// Displays elapsed time as M:SS instead of a countdown integer.
  final bool isOpenEnded;

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final scale = _scaleForStatus(widget.status, widget.phaseProgress);
            final color = _colorForStatus(widget.status);
            final glowSigma = _glowSigma(widget.phaseProgress);

            return SizedBox(
              width: 280,
              height: 280,
              child: CustomPaint(
                painter: _BreathingCirclePainter(
                  scale: scale,
                  color: color,
                  glowSigma: glowSigma,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.phaseLabel,
                        style: const TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 18,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.isOpenEnded
                            ? _formatElapsed(widget.phaseRemainingSeconds)
                            : '${widget.phaseRemainingSeconds}',
                        style: const TextStyle(
                          color: AppColors.onBackground,
                          fontSize: 48,
                          fontWeight: FontWeight.w200,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

  /// Circle scale: 0.6 at rest, expands to 1.0 on inhale, contracts on exhale.
  double _scaleForStatus(BreathingStatus status, double progress) =>
      switch (status) {
        BreathingStatus.inhaling => 0.6 + (0.4 * progress),
        BreathingStatus.holdingFull => 1.0,
        BreathingStatus.exhaling => 1.0 - (0.4 * progress),
        BreathingStatus.holdingEmpty => 0.6,
        BreathingStatus.paused => 0.8,
        _ => 0.6,
      };

  Color _colorForStatus(BreathingStatus status) => switch (status) {
        BreathingStatus.inhaling => AppColors.breathingInhale,
        BreathingStatus.holdingFull ||
        BreathingStatus.holdingEmpty =>
          AppColors.breathingHold,
        BreathingStatus.exhaling => AppColors.breathingExhale,
        _ => AppColors.breakPrimary,
      };

  /// Glow sigma pulses gently between 2 and 6.
  double _glowSigma(double progress) =>
      2.0 + (4.0 * math.sin(progress * math.pi));

  /// Formats seconds as M:SS for open-ended elapsed display.
  static String _formatElapsed(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class _BreathingCirclePainter extends CustomPainter {
  _BreathingCirclePainter({
    required this.scale,
    required this.color,
    required this.glowSigma,
  });

  final double scale;
  final Color color;
  final double glowSigma;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;
    final radius = maxRadius * scale;

    // Glow layer
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowSigma);
    canvas.drawCircle(center, radius, glowPaint);

    // Main circle
    final mainPaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.85, mainPaint);

    // Inner glow ring
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius * 0.85, ringPaint);
  }

  @override
  bool shouldRepaint(_BreathingCirclePainter oldDelegate) =>
      scale != oldDelegate.scale ||
      color != oldDelegate.color ||
      glowSigma != oldDelegate.glowSigma;
}
