import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Custom Quest Icon - Magical golden shield with emerald gem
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
      child: CustomPaint(
        painter: _QuestIconPainter(
          primaryColor ?? const Color(0xFFFFD700),
          accentColor ?? const Color(0xFF10B981),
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

    // Outer glow
    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * 0.9, glowPaint);

    // Shield shape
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

    // Shield gradient fill
    final shieldPaint = Paint()
      ..shader = LinearGradient(
        colors: [gold, gold.withValues(alpha: 0.7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(shieldPath, shieldPaint);

    // Shield border
    final borderPaint = Paint()
      ..color = gold.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(shieldPath, borderPaint);

    // Center gem
    final gemPaint = Paint()
      ..color = emerald
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.25, gemPaint);

    // Gem highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6);
    canvas.drawCircle(
      Offset(center.dx - radius * 0.08, center.dy - radius * 0.08),
      radius * 0.08,
      highlightPaint,
    );

    // Sparkles
    _drawSparkle(canvas, Offset(center.dx - radius * 0.7, center.dy - radius * 0.7), 3);
    _drawSparkle(canvas, Offset(center.dx + radius * 0.7, center.dy - radius * 0.6), 4);
    _drawSparkle(canvas, Offset(center.dx + radius * 0.5, center.dy + radius * 0.5), 3);
  }

  void _drawSparkle(Canvas canvas, Offset pos, double size) {
    final sparklePaint = Paint()..color = gold;
    canvas.drawLine(
      Offset(pos.dx - size, pos.dy),
      Offset(pos.dx + size, pos.dy),
      sparklePaint..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(pos.dx, pos.dy - size),
      Offset(pos.dx, pos.dy + size),
      sparklePaint..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Achievement Trophy Icon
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
      child: CustomPaint(
        painter: _TrophyIconPainter(
          primaryColor ?? const Color(0xFFFFD700),
          accentColor ?? const Color(0xFF6B46C1),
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

    // Glow
    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius * 1.2, glowPaint);

    // Cup body
    final cupPath = Path();
    cupPath.moveTo(center.dx - radius * 0.5, center.dy - radius * 0.3);
    cupPath.quadraticBezierTo(
      center.dx - radius * 0.6, center.dy + radius * 0.3,
      center.dx, center.dy + radius * 0.5,
    );
    cupPath.quadraticBezierTo(
      center.dx + radius * 0.6, center.dy + radius * 0.3,
      center.dx + radius * 0.5, center.dy - radius * 0.3,
    );
    cupPath.close();

    final cupPaint = Paint()
      ..shader = LinearGradient(
        colors: [gold, gold.withValues(alpha: 0.8)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(cupPath, cupPaint);

    // Left handle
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

    // Right handle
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

    // Base
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.55),
        width: radius * 0.5,
        height: radius * 0.15,
      ),
      Paint()..color = gold,
    );

    // Star on cup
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

/// Streak Fire Icon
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

    // Glow
    final glowPaint = Paint()
      ..color = fire.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * 1.2, glowPaint);

    // Outer flame
    final outerPath = Path();
    outerPath.moveTo(center.dx, center.dy - radius * 1.3);
    outerPath.quadraticBezierTo(
      center.dx + radius * 0.8, center.dy - radius * 0.5,
      center.dx + radius * 0.6, center.dy + radius * 0.2,
    );
    outerPath.quadraticBezierTo(
      center.dx + radius * 0.4, center.dy + radius * 0.6,
      center.dx, center.dy + radius * 0.5,
    );
    outerPath.quadraticBezierTo(
      center.dx - radius * 0.4, center.dy + radius * 0.6,
      center.dx - radius * 0.6, center.dy + radius * 0.2,
    );
    outerPath.quadraticBezierTo(
      center.dx - radius * 0.8, center.dy - radius * 0.5,
      center.dx, center.dy - radius * 1.3,
    );

    final outerPaint = Paint()
      ..shader = LinearGradient(
        colors: [fire, gold],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.2));
    canvas.drawPath(outerPath, outerPaint);

    // Inner flame (gold core)
    final innerPath = Path();
    innerPath.moveTo(center.dx, center.dy - radius * 0.9);
    innerPath.quadraticBezierTo(
      center.dx + radius * 0.4, center.dy - radius * 0.2,
      center.dx + radius * 0.3, center.dy + radius * 0.1,
    );
    innerPath.quadraticBezierTo(
      center.dx + radius * 0.15, center.dy + radius * 0.35,
      center.dx, center.dy + radius * 0.3,
    );
    innerPath.quadraticBezierTo(
      center.dx - radius * 0.15, center.dy + radius * 0.35,
      center.dx - radius * 0.3, center.dy + radius * 0.1,
    );
    innerPath.quadraticBezierTo(
      center.dx - radius * 0.4, center.dy - radius * 0.2,
      center.dx, center.dy - radius * 0.9,
    );

    canvas.drawPath(innerPath, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Level Up Star Icon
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

    // Glow
    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius * 1.1, glowPaint);

    // Star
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

    // Center circle
    canvas.drawCircle(center, radius * 0.2, Paint()..color = Colors.white.withValues(alpha: 0.8));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Gold Coin Icon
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

    // Outer ring glow
    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius * 1.1, glowPaint);

    // Coin body
    final coinPaint = Paint()
      ..shader = LinearGradient(
        colors: [gold, gold.withValues(alpha: 0.7), gold],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, coinPaint);

    // Inner ring
    canvas.drawCircle(
      center,
      radius * 0.75,
      Paint()
        ..color = gold.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Dollar symbol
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

/// Pet Egg Icon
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

    // Glow
    final glowPaint = Paint()
      ..color = gold.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: radiusX * 2.2, height: radiusY * 2.2),
      glowPaint,
    );

    // Egg shape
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

    // Shine
    final shinePath = Path();
    shinePath.addOval(
      Rect.fromCenter(
        center: Offset(center.dx - radiusX * 0.3, center.dy - radiusY * 0.3),
        width: radiusX * 0.4,
        height: radiusY * 0.3,
      ),
    );
    canvas.drawPath(shinePath, Paint()..color = Colors.white.withValues(alpha: 0.5));

    // Sparkle
    _drawSparkle(canvas, Offset(center.dx + radiusX * 0.5, center.dy - radiusY * 0.5), 4);
  }

  void _drawSparkle(Canvas canvas, Offset pos, double size) {
    final paint = Paint()..color = gold;
    canvas.drawLine(
      Offset(pos.dx - size, pos.dy),
      Offset(pos.dx + size, pos.dy),
      paint..strokeWidth = 1.5,
    );
    canvas.drawLine(
      Offset(pos.dx, pos.dy - size),
      Offset(pos.dx, pos.dy + size),
      paint..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Boss Monster Icon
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

    // Glow
    final glowPaint = Paint()
      ..color = red.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius * 1.2, glowPaint);

    // Body
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        colors: [red, red.withValues(alpha: 0.7)],
        center: Alignment.center,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bodyPaint);

    // Horns
    final hornPath = Path();
    hornPath.moveTo(center.dx - radius * 0.6, center.dy - radius * 0.3);
    hornPath.quadraticBezierTo(
      center.dx - radius * 0.9, center.dy - radius * 1.1,
      center.dx - radius * 0.3, center.dy - radius * 0.9,
    );
    hornPath.quadraticBezierTo(
      center.dx - radius * 0.5, center.dy - radius * 0.5,
      center.dx - radius * 0.6, center.dy - radius * 0.3,
    );
    canvas.drawPath(hornPath, Paint()..color = gold);

    final horn2Path = Path();
    horn2Path.moveTo(center.dx + radius * 0.6, center.dy - radius * 0.3);
    horn2Path.quadraticBezierTo(
      center.dx + radius * 0.9, center.dy - radius * 1.1,
      center.dx + radius * 0.3, center.dy - radius * 0.9,
    );
    horn2Path.quadraticBezierTo(
      center.dx + radius * 0.5, center.dy - radius * 0.5,
      center.dx + radius * 0.6, center.dy - radius * 0.3,
    );
    canvas.drawPath(horn2Path, Paint()..color = gold);

    // Eyes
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

    // Mouth
    final mouthPath = Path();
    mouthPath.moveTo(center.dx - radius * 0.3, center.dy + radius * 0.25);
    mouthPath.quadraticBezierTo(
      center.dx, center.dy + radius * 0.5,
      center.dx + radius * 0.3, center.dy + radius * 0.25,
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

/// Checkmark Complete Icon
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

    // Glow
    final glowPaint = Paint()
      ..color = emerald.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * 1.1, glowPaint);

    // Circle
    canvas.drawCircle(center, radius, Paint()..color = emerald);

    // Checkmark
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