import 'package:flutter/material.dart';

/// Custom Quest Icon — a golden shield with an emerald gem.
class QuestIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;
  final Color? accentColor;

  const QuestIcon({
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
        label: 'Quest icon',
        child: CustomPaint(
          painter: _QuestIconPainter(
            primaryColor ?? const Color(0xFFFFD700),
            accentColor ?? const Color(0xFF10B981),
          ),
        ),
      ),
    );
  }
}

class _QuestIconPainter extends CustomPainter {
  final Color gold;
  final Color emerald;

  _QuestIconPainter(this.gold, this.emerald);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.45;

    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * 0.9, glowPaint);

    final shieldPath = Path();
    final shieldWidth = radius * 1.6;
    final shieldHeight = radius * 1.8;

    shieldPath.moveTo(center.dx, center.dy - shieldHeight * 0.5);
    shieldPath.lineTo(center.dx + shieldWidth * 0.5, center.dy - shieldHeight * 0.2);
    shieldPath.lineTo(center.dx + shieldWidth * 0.5, center.dy + shieldHeight * 0.2);
    shieldPath.lineTo(center.dx, center.dy + shieldHeight * 0.6);
    shieldPath.lineTo(center.dx - shieldWidth * 0.5, center.dy + shieldHeight * 0.2);
    shieldPath.lineTo(center.dx - shieldWidth * 0.5, center.dy - shieldHeight * 0.2);
    shieldPath.close();

    final shieldPaint = Paint()
      ..shader = LinearGradient(
        colors: [gold, gold.withValues(alpha: 0.7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(shieldPath, shieldPaint);

    final borderPaint = Paint()
      ..color = gold.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(shieldPath, borderPaint);

    final gemPaint = Paint()
      ..color = emerald
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.25, gemPaint);

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6);
    canvas.drawCircle(
      Offset(center.dx - radius * 0.08, center.dy - radius * 0.08),
      radius * 0.08,
      highlightPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
