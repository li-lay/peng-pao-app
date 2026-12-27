import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/timer/pomodoro_phase.dart';

class ProgressArc extends StatelessWidget {
  const ProgressArc({
    required this.progress,
    required this.phase,
    required this.child,
    super.key,
  });

  final double progress;
  final PomodoroPhase phase;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = phase == PomodoroPhase.work
        ? colorScheme.primary
        : colorScheme.tertiary;
    return CustomPaint(
      painter: _ProgressArcPainter(
        progress: progress.clamp(0, 1).toDouble(),
        trackColor: colorScheme.surfaceContainerHighest,
        foregroundColor: foreground,
      ),
      child: Center(child: child),
    );
  }
}

class _ProgressArcPainter extends CustomPainter {
  const _ProgressArcPainter({
    required this.progress,
    required this.trackColor,
    required this.foregroundColor,
  });

  static const double _strokeWidth = 14;

  final double progress;
  final Color trackColor;
  final Color foregroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (math.min(size.width, size.height) - _strokeWidth) / 2;
    if (radius <= 0) return;

    final bounds = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: radius,
    );
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(bounds, -math.pi / 2, math.pi * 2, false, trackPaint);
    if (progress <= 0) return;
    final foregroundPaint = Paint()
      ..color = foregroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      bounds,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.foregroundColor != foregroundColor;
  }
}
