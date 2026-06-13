import 'package:flutter/material.dart';

/// Streak Fire Icon.
class StreakFireIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;

  const StreakFireIcon({
    super.key,
    this.size = 48,
    this.primaryColor,
    this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StreakFirePainter(
          primaryColor ?? const Color(0xFFEF8354),
          secondaryColor ?? const Color(0xFFFFD700),
        ),
      ),
    );
  }
}

class _StreakFirePainter extends CustomPainter {
  final Color fire;
  final Color gold;

  _StreakFirePainter(this.fire, this.gold);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.6);
    final radius = size.width * 0.35;

    final glowPaint = Paint()
      ..color = fire.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * 1.2, glowPaint);

    final outerPath = Path();
    outerPath.moveTo(center.dx, center.dy - radius * 1.3);
    outerPath.quadraticBezierTo(
      center.dx + radius * 0.8,
      center.dy - radius * 0.5,
      center.dx + radius * 0.6,
      center.dy + radius * 0.2,
    );
    outerPath.quadraticBezierTo(
      center.dx + radius * 0.4,
      center.dy + radius * 0.6,
      center.dx,
      center.dy + radius * 0.5,
    );
    outerPath.quadraticBezierTo(
      center.dx - radius * 0.4,
      center.dy + radius * 0.6,
      center.dx - radius * 0.6,
      center.dy + radius * 0.2,
    );
    outerPath.quadraticBezierTo(
      center.dx - radius * 0.8,
      center.dy - radius * 0.5,
      center.dx,
      center.dy - radius * 1.3,
    );

    final outerPaint = Paint()
      ..shader = LinearGradient(
        colors: [fire, gold],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.2));
    canvas.drawPath(outerPath, outerPaint);

    final innerPath = Path();
    innerPath.moveTo(center.dx, center.dy - radius * 0.9);
    innerPath.quadraticBezierTo(
      center.dx + radius * 0.4,
      center.dy - radius * 0.2,
      center.dx + radius * 0.3,
      center.dy + radius * 0.1,
    );
    innerPath.quadraticBezierTo(
      center.dx + radius * 0.15,
      center.dy + radius * 0.35,
      center.dx,
      center.dy + radius * 0.3,
    );
    innerPath.quadraticBezierTo(
      center.dx - radius * 0.15,
      center.dy + radius * 0.35,
      center.dx - radius * 0.3,
      center.dy + radius * 0.1,
    );
    innerPath.quadraticBezierTo(
      center.dx - radius * 0.4,
      center.dy - radius * 0.2,
      center.dx,
      center.dy - radius * 0.9,
    );

    canvas.drawPath(innerPath, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
