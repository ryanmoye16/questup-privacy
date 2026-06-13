import 'package:flutter/material.dart';

/// Gold Coin Icon.
class GoldCoinIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;

  const GoldCoinIcon({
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
        painter: _GoldCoinPainter(
          primaryColor ?? const Color(0xFFFFD700),
        ),
      ),
    );
  }
}

class _GoldCoinPainter extends CustomPainter {
  final Color gold;

  _GoldCoinPainter(this.gold);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius * 1.1, glowPaint);

    final coinPaint = Paint()
      ..shader = LinearGradient(
        colors: [gold, gold.withValues(alpha: 0.7), gold],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, coinPaint);

    canvas.drawCircle(
      center,
      radius * 0.75,
      Paint()
        ..color = gold.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: gold.withValues(alpha: 0.8),
          fontSize: size.width * 0.4,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
