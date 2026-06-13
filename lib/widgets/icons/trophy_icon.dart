import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Achievement Trophy Icon.
class TrophyIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? accentColor;

  const TrophyIcon({
    super.key,
    this.size = 48,
    this.primaryColor,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Semantics(
        label: 'Achievement trophy',
        child: CustomPaint(
          painter: _TrophyIconPainter(
            primaryColor ?? const Color(0xFFFFD700),
            accentColor ?? const Color(0xFF6B46C1),
          ),
        ),
      ),
    );
  }
}

class _TrophyIconPainter extends CustomPainter {
  final Color gold;
  final Color purple;

  _TrophyIconPainter(this.gold, this.purple);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius * 1.2, glowPaint);

    final cupPath = Path();
    cupPath.moveTo(center.dx - radius * 0.5, center.dy - radius * 0.3);
    cupPath.quadraticBezierTo(
      center.dx - radius * 0.6,
      center.dy + radius * 0.3,
      center.dx,
      center.dy + radius * 0.5,
    );
    cupPath.quadraticBezierTo(
      center.dx + radius * 0.6,
      center.dy + radius * 0.3,
      center.dx + radius * 0.5,
      center.dy - radius * 0.3,
    );
    cupPath.close();

    final cupPaint = Paint()
      ..shader = LinearGradient(
        colors: [gold, gold.withValues(alpha: 0.8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(cupPath, cupPaint);

    final handlePaint = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.55, center.dy - radius * 0.1),
        width: radius * 0.35,
        height: radius * 0.4,
      ),
      math.pi * 0.5,
      math.pi,
      false,
      handlePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx + radius * 0.55, center.dy - radius * 0.1),
        width: radius * 0.35,
        height: radius * 0.4,
      ),
      -math.pi * 0.5,
      math.pi,
      false,
      handlePaint,
    );

    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.55),
        width: radius * 0.5,
        height: radius * 0.15,
      ),
      Paint()..color = gold,
    );

    _drawStar(canvas, center, radius * 0.2);
  }

  void _drawStar(Canvas canvas, Offset center, double size) {
    final starPath = Path();
    for (int i = 0; i < 5; i++) {
      final angle = (i * 144 - 90) * math.pi / 180;
      final x = center.dx + math.cos(angle) * size;
      final y = center.dy + math.sin(angle) * size;
      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, Paint()..color = purple);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
