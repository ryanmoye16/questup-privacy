import 'package:flutter/material.dart';

/// Pet Egg Icon.
class PetEggIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;

  const PetEggIcon({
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
        painter: _PetEggPainter(
          primaryColor ?? const Color(0xFFFFD700),
          secondaryColor ?? const Color(0xFF10B981),
        ),
      ),
    );
  }
}

class _PetEggPainter extends CustomPainter {
  final Color gold;
  final Color emerald;

  _PetEggPainter(this.gold, this.emerald);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radiusX = size.width * 0.35;
    final radiusY = size.height * 0.45;

    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: radiusX * 2.2, height: radiusY * 2.2),
      glowPaint,
    );

    final eggPaint = Paint()
      ..shader = LinearGradient(
        colors: [gold, gold.withValues(alpha: 0.8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCenter(center: center, width: radiusX * 2, height: radiusY * 2));
    canvas.drawOval(
      Rect.fromCenter(center: center, width: radiusX * 2, height: radiusY * 2),
      eggPaint,
    );

    final shinePath = Path();
    shinePath.addOval(
      Rect.fromCenter(
        center: Offset(center.dx - radiusX * 0.3, center.dy - radiusY * 0.3),
        width: radiusX * 0.4,
        height: radiusY * 0.3,
      ),
    );
    canvas.drawPath(shinePath, Paint()..color = Colors.white.withValues(alpha: 0.5));

    final eggSparklePaint = Paint()
      ..color = gold.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    final eggSparklePath = Path();
    eggSparklePath.moveTo(center.dx + radiusX * 0.5, center.dy - radiusY * 0.5 - 4);
    eggSparklePath.lineTo(center.dx + radiusX * 0.5 + 3, center.dy - radiusY * 0.5);
    eggSparklePath.lineTo(center.dx + radiusX * 0.5, center.dy - radiusY * 0.5 + 4);
    eggSparklePath.lineTo(center.dx + radiusX * 0.5 - 3, center.dy - radiusY * 0.5);
    eggSparklePath.close();

    canvas.drawPath(eggSparklePath, eggSparklePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
