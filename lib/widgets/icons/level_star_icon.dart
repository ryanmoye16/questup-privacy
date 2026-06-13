import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Level Up Star Icon.
class LevelStarIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;

  const LevelStarIcon({
    super.key,
    this.size = 48,
    this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LevelStarPainter(
          primaryColor ?? const Color(0xFFFFD700),
        ),
      ),
    );
  }
}

class _LevelStarPainter extends CustomPainter {
  final Color gold;

  _LevelStarPainter(this.gold);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius * 1.1, glowPaint);

    final starPath = Path();
    for (int i = 0; i < 5; i++) {
      final outerAngle = (i * 72 - 90) * math.pi / 180;
      final innerAngle = ((i * 72) + 36 - 90) * math.pi / 180;

      final outerX = center.dx + math.cos(outerAngle) * radius;
      final outerY = center.dy + math.sin(outerAngle) * radius;
      final innerX = center.dx + math.cos(innerAngle) * radius * 0.4;
      final innerY = center.dy + math.sin(innerAngle) * radius * 0.4;

      if (i == 0) {
        starPath.moveTo(outerX, outerY);
      } else {
        starPath.lineTo(outerX, outerY);
      }
      starPath.lineTo(innerX, innerY);
    }
    starPath.close();

    final starPaint = Paint()
      ..shader = RadialGradient(
        colors: [gold, gold.withValues(alpha: 0.7)],
        center: Alignment.center,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(starPath, starPaint);

    canvas.drawCircle(
      center,
      radius * 0.2,
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
