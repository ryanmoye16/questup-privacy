import 'package:flutter/material.dart';

/// Checkmark Complete Icon.
class CheckCompleteIcon extends StatelessWidget {
  final double size;
  final Color? primaryColor;

  const CheckCompleteIcon({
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
        painter: _CheckCompletePainter(
          primaryColor ?? const Color(0xFF10B981),
        ),
      ),
    );
  }
}

class _CheckCompletePainter extends CustomPainter {
  final Color emerald;

  _CheckCompletePainter(this.emerald);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    final glowPaint = Paint()
      ..color = emerald.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * 1.1, glowPaint);

    canvas.drawCircle(center, radius, Paint()..color = emerald);

    final checkPath = Path();
    checkPath.moveTo(center.dx - radius * 0.35, center.dy);
    checkPath.lineTo(center.dx - radius * 0.05, center.dy + radius * 0.3);
    checkPath.lineTo(center.dx + radius * 0.4, center.dy - radius * 0.25);

    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
