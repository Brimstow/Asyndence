import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:asyndence/core/theme/app_colors.dart';
import 'package:asyndence/core/theme/app_typography.dart';
import 'package:asyndence/core/utils/time_format.dart';
import 'package:asyndence/features/timer/domain/enums/timer_status.dart';

/// Circular progress ring with MM:SS countdown at center.
///
/// Uses TweenAnimationBuilder for smooth progress interpolation.
/// Pulses opacity when paused.
class TimerDisplay extends StatelessWidget {
  const TimerDisplay({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.status,
  });

  final int remainingSeconds;
  final int totalSeconds;
  final TimerStatus status;

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds > 0 ? remainingSeconds / totalSeconds : 1.0;
    final color = _ringColor;
    final isPaused =
        status == TimerStatus.paused || status == TimerStatus.breakPaused;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: progress),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      builder: (context, animatedProgress, child) => _PauseWrapper(
        isPaused: isPaused,
        child: SizedBox(
          width: 280,
          height: 280,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background ring
              SizedBox.expand(
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: 1.0,
                    color: AppColors.surfaceVariant,
                    strokeWidth: 6,
                  ),
                ),
              ),
              // Progress ring
              SizedBox.expand(
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: animatedProgress,
                    color: color,
                    strokeWidth: 6,
                  ),
                ),
              ),
              // Time text
              child!,
            ],
          ),
        ),
      ),
      child: Text(
        formatMMSS(remainingSeconds),
        style: AppTypography.timerDisplay.copyWith(color: color),
      ),
    );
  }

  Color get _ringColor => switch (status) {
        TimerStatus.focusing || TimerStatus.paused => AppColors.focusPrimary,
        TimerStatus.windDown => AppColors.breakPrimary,
        TimerStatus.breakTime ||
        TimerStatus.breakPaused =>
          AppColors.breakPrimary,
        TimerStatus.rampUp => AppColors.focusPrimary,
        _ => AppColors.onSurfaceDim,
      };
}

/// Wraps child with a pulsing opacity animation when paused.
class _PauseWrapper extends StatefulWidget {
  const _PauseWrapper({required this.isPaused, required this.child});

  final bool isPaused;
  final Widget child;

  @override
  State<_PauseWrapper> createState() => _PauseWrapperState();
}

class _PauseWrapperState extends State<_PauseWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _opacity = Tween<double>(
      begin: 1.0,
      end: 0.4,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    if (widget.isPaused) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_PauseWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPaused && !oldWidget.isPaused) {
      _controller.repeat(reverse: true);
    } else if (!widget.isPaused && oldWidget.isPaused) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPaused) return widget.child;
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress || color != oldDelegate.color;
}
