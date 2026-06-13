import 'package:flutter/material.dart';

/// Boss Monster Icon.
class BossIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;

  const BossIcon({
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
        painter: _BossIconPainter(
          primaryColor ?? const Color(0xFFDC2626),
          secondaryColor ?? const Color(0xFFFFD700),
        ),
      ),
    );
  }
}

class _BossIconPainter extends CustomPainter {
  final Color red;
  final Color gold;

  _BossIconPainter(this.red, this.gold);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final glowPaint = Paint()
      ..color = red.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius * 1.2, glowPaint);

    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [red, red.withValues(alpha: 0.7)],
        center: Alignment.center,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bodyPaint);

    final hornPath = Path();
    hornPath.moveTo(center.dx - radius * 0.6, center.dy - radius * 0.3);
    hornPath.quadraticBezierTo(
      center.dx - radius * 0.9,
      center.dy - radius * 1.1,
      center.dx - radius * 0.3,
      center.dy - radius * 0.9,
    );
    hornPath.quadraticBezierTo(
      center.dx - radius * 0.5,
      center.dy - radius * 0.5,
      center.dx - radius * 0.6,
      center.dy - radius * 0.3,
    );
    canvas.drawPath(hornPath, Paint()..color = gold);

    final horn2Path = Path();
    horn2Path.moveTo(center.dx + radius * 0.6, center.dy - radius * 0.3);
    horn2Path.quadraticBezierTo(
      center.dx + radius * 0.9,
      center.dy - radius * 1.1,
      center.dx + radius * 0.3,
      center.dy - radius * 0.9,
    );
    horn2Path.quadraticBezierTo(
      center.dx + radius * 0.5,
      center.dy - radius * 0.5,
      center.dx + radius * 0.6,
      center.dy - radius * 0.3,
    );
    canvas.drawPath(horn2Path, Paint()..color = gold);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.35, center.dy - radius * 0.15),
        width: radius * 0.25,
        height: radius * 0.15,
      ),
      Paint()..color = gold,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + radius * 0.35, center.dy - radius * 0.15),
        width: radius * 0.25,
        height: radius * 0.15,
      ),
      Paint()..color = gold,
    );

    final mouthPath = Path();
    mouthPath.moveTo(center.dx - radius * 0.3, center.dy + radius * 0.25);
    mouthPath.quadraticBezierTo(
      center.dx,
      center.dy + radius * 0.5,
      center.dx + radius * 0.3,
      center.dy + radius * 0.25,
    );
    canvas.drawPath(
      mouthPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
