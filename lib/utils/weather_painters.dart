import 'dart:math';
import 'package:flutter/material.dart';

class UVGaugePainter extends CustomPainter {
  final int uvIndex;

  UVGaugePainter(this.uvIndex);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2.2;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14, // π (180 degrees)
      3.14, // π (180 degrees)
      false,
      bgPaint,
    );

    // Gradient arc
    final colors = [
      const Color(0xFF4CAF50), // Green
      const Color(0xFFFFEB3B), // Yellow
      const Color(0xFFFF9800), // Orange
      const Color(0xFFE91E63), // Pink
      const Color(0xFF9C27B0), // Purple
    ];

    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      colors: colors,
      startAngle: 3.14,
      endAngle: 6.28,
    );

    final gradientPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      3.14,
      3.14 * (uvIndex / 12).clamp(0.0, 1.0),
      false,
      gradientPaint,
    );

    // Center value
    final textPainter = TextPainter(
      text: TextSpan(
        text: uvIndex.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height - 5),
    );
  }

  @override
  bool shouldRepaint(UVGaugePainter oldDelegate) => uvIndex != oldDelegate.uvIndex;
}

class HumidityGaugePainter extends CustomPainter {
  final int humidity;

  HumidityGaugePainter(this.humidity);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2.2;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14,
      3.14,
      false,
      bgPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..color = const Color(0xFF2196F3)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14,
      3.14 * (humidity / 100),
      false,
      progressPaint,
    );

    // Water drop icon
    final path = Path();
    final iconCenter = Offset(center.dx, center.dy - 15);
    path.moveTo(iconCenter.dx, iconCenter.dy - 8);
    path.quadraticBezierTo(
      iconCenter.dx + 6, iconCenter.dy - 2,
      iconCenter.dx + 6, iconCenter.dy + 4,
    );
    path.quadraticBezierTo(
      iconCenter.dx + 6, iconCenter.dy + 10,
      iconCenter.dx, iconCenter.dy + 10,
    );
    path.quadraticBezierTo(
      iconCenter.dx - 6, iconCenter.dy + 10,
      iconCenter.dx - 6, iconCenter.dy + 4,
    );
    path.quadraticBezierTo(
      iconCenter.dx - 6, iconCenter.dy - 2,
      iconCenter.dx, iconCenter.dy - 8,
    );

    final dropPaint = Paint()
      ..color = const Color(0xFF2196F3)
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, dropPaint);
  }

  @override
  bool shouldRepaint(HumidityGaugePainter oldDelegate) => humidity != oldDelegate.humidity;
}

class RealFeelGaugePainter extends CustomPainter {
  final int temperature;

  RealFeelGaugePainter(this.temperature);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2.2;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14,
      3.14,
      false,
      bgPaint,
    );

    // Gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      colors: [
        const Color(0xFF2196F3), // Blue (cold)
        const Color(0xFF4CAF50), // Green
        const Color(0xFFFFEB3B), // Yellow
        const Color(0xFFFF9800), // Orange (hot)
      ],
      startAngle: 3.14,
      endAngle: 6.28,
    );

    final tempNormalized = ((temperature + 10) / 50).clamp(0.0, 1.0);

    final gradientPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      3.14,
      3.14 * tempNormalized,
      false,
      gradientPaint,
    );

    // Needle
    final needleAngle = 3.14 + (3.14 * tempNormalized);
    final needleEnd = Offset(
      center.dx + radius * 0.8 * cos(needleAngle),
      center.dy + radius * 0.8 * sin(needleAngle),
    );

    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, needleEnd, needlePaint);

    // Center dot
    canvas.drawCircle(
      center,
      4,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(RealFeelGaugePainter oldDelegate) => temperature != oldDelegate.temperature;
}

class SunPathPainter extends CustomPainter {
  final double position;
  final bool isDaytime;

  SunPathPainter(this.position, this.isDaytime);

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Draw background arc
    final arcPaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(width * 0.05, height * 0.85);
    // Use cubic bezier for smoother, more natural arc
    path.cubicTo(
      width * 0.25, height * 0.85,  // Control point 1: horizontal start
      width * 0.75, height * 0.85,  // Control point 2: horizontal end
      width * 0.95, height * 0.85,  // End point
    );
    // Actually, let's create a proper parabolic arc
    path.reset();
    path.moveTo(width * 0.05, height * 0.85);
    path.cubicTo(
      width * 0.25, height * 0.1,   // Control point 1: rises smoothly
      width * 0.75, height * 0.1,   // Control point 2: descends smoothly
      width * 0.95, height * 0.85,  // End point
    );

    canvas.drawPath(path, arcPaint);

    // Calculate celestial body position on the curve based on current time
    final t = position; // Progress through the day/night (0 to 1)

    // Cubic bezier curve formula: B(t) = (1-t)³P0 + 3(1-t)²tP1 + 3(1-t)t²P2 + t³P3
    final p0 = Offset(width * 0.05, height * 0.85);
    final p1 = Offset(width * 0.25, height * 0.1);
    final p2 = Offset(width * 0.75, height * 0.1);
    final p3 = Offset(width * 0.95, height * 0.85);

    final bodyX = pow(1 - t, 3) * p0.dx + 
                  3 * pow(1 - t, 2) * t * p1.dx + 
                  3 * (1 - t) * pow(t, 2) * p2.dx + 
                  pow(t, 3) * p3.dx;
    final bodyY = pow(1 - t, 3) * p0.dy + 
                  3 * pow(1 - t, 2) * t * p1.dy + 
                  3 * (1 - t) * pow(t, 2) * p2.dy + 
                  pow(t, 3) * p3.dy;

    final bodyOffset = Offset(bodyX, bodyY);

    // Draw progress arc (sunrise to current position)
    final gradientPath = Path();
    gradientPath.moveTo(width * 0.05, height * 0.85);

    // Draw arc from start to sun position using multiple segments for smooth gradient
    for (double i = 0; i <= t; i += 0.01) {
      final x = pow(1 - i, 3) * p0.dx + 
                3 * pow(1 - i, 2) * i * p1.dx + 
                3 * (1 - i) * pow(i, 2) * p2.dx + 
                pow(i, 3) * p3.dx;
      final y = pow(1 - i, 3) * p0.dy + 
                3 * pow(1 - i, 2) * i * p1.dy + 
                3 * (1 - i) * pow(i, 2) * p2.dy + 
                pow(i, 3) * p3.dy;
      gradientPath.lineTo(x, y);
    }

    // Different colors for day and night
    final gradient = LinearGradient(
      colors: isDaytime
          ? [
              const Color(0xFFFFB74D), // Orange (sunrise)
              const Color(0xFFFFA726), // Amber (day)
            ]
          : [
              const Color(0xFF5E8FCC), // Dark blue (evening)
              const Color(0xFF9CB4CC), // Light blue (night)
            ],
    );

    final gradientPaint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, width, height))
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(gradientPath, gradientPaint);

    if (isDaytime) {
      // Sun - Classic glowing circle
      
      // Outer glow layers
      canvas.drawCircle(
        bodyOffset,
        18,
        Paint()
          ..color = const Color(0xFFFFD700).withOpacity(0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawCircle(
        bodyOffset,
        13,
        Paint()
          ..color = const Color(0xFFFFB74D).withOpacity(0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );

      // Sun gradient circle
      final sunGradient = RadialGradient(
        colors: [
          const Color(0xFFFFFAF0), // Bright white center
          const Color(0xFFFFEB3B), // Bright yellow
          const Color(0xFFFFB74D), // Amber
        ],
        stops: const [0.0, 0.6, 1.0],
      );
      
      canvas.drawCircle(
        bodyOffset,
        8,
        Paint()..shader = sunGradient.createShader(
          Rect.fromCircle(center: bodyOffset, radius: 8),
        ),
      );
    } else {
      // Moon - Crescent shape, smaller and cooler colored
      
      // Soft blue glow (smaller than sun)
      canvas.drawCircle(
        bodyOffset,
        14,
        Paint()
          ..color = const Color(0xFFE3F2FD).withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );

      // Main moon body (smaller)
      final moonGradient = RadialGradient(
        center: const Alignment(-0.2, -0.2),
        colors: [
          const Color(0xFFFAFBFC), // Bright white
          const Color(0xFFE8EEF4), // Light gray-blue
          const Color(0xFFCDD9E5), // Darker gray edge
        ],
        stops: const [0.0, 0.5, 1.0],
      );
      
      canvas.drawCircle(
        bodyOffset,
        6.5,
        Paint()..shader = moonGradient.createShader(
          Rect.fromCircle(center: bodyOffset, radius: 6.5),
        ),
      );

      // Crescent shadow (dark overlay on the right to create crescent)
      final crescentGradient = RadialGradient(
        center: const Alignment(0.4, 0.1),
        radius: 0.85,
        colors: [
          const Color(0xFF1A2332).withOpacity(0.8),
          const Color(0xFF1A2332).withOpacity(0.6),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      );
      
      canvas.drawCircle(
        bodyOffset.translate(2.5, 0),
        6,
        Paint()..shader = crescentGradient.createShader(
          Rect.fromCircle(center: bodyOffset.translate(2.5, 0), radius: 6),
        ),
      );

      // Moon craters (visible on lit side)
      final craterPaint = Paint()
        ..color = const Color(0xFFCDD9E5).withOpacity(0.5)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(bodyOffset.translate(-2.5, -1), 1.2, craterPaint);
      canvas.drawCircle(bodyOffset.translate(-1.5, 1.8), 0.9, craterPaint);
      canvas.drawCircle(bodyOffset.translate(-3, 1), 0.7, craterPaint);

      // Stars around moon (small)
      final starPaint = Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(bodyOffset.translate(-12, -8), 0.8, starPaint);
      canvas.drawCircle(bodyOffset.translate(10, -6), 1, starPaint);
      canvas.drawCircle(bodyOffset.translate(-8, 10), 0.7, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SunPathPainter oldDelegate) =>
      position != oldDelegate.position || isDaytime != oldDelegate.isDaytime;
}

class PressureGaugePainter extends CustomPainter {
  final int pressure;

  PressureGaugePainter(this.pressure);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2.2;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14,
      3.14,
      false,
      bgPaint,
    );

    // Progress arc (normalized pressure 980-1040)
    final pressureNormalized = ((pressure - 980) / 60).clamp(0.0, 1.0);

    final progressPaint = Paint()
      ..color = const Color(0xFF2196F3)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14,
      3.14 * pressureNormalized,
      false,
      progressPaint,
    );

    // Down arrow
    final arrowCenter = Offset(center.dx, center.dy - 15);
    final arrowPath = Path();
    arrowPath.moveTo(arrowCenter.dx, arrowCenter.dy + 8);
    arrowPath.lineTo(arrowCenter.dx - 5, arrowCenter.dy);
    arrowPath.lineTo(arrowCenter.dx - 2, arrowCenter.dy);
    arrowPath.lineTo(arrowCenter.dx - 2, arrowCenter.dy - 8);
    arrowPath.lineTo(arrowCenter.dx + 2, arrowCenter.dy - 8);
    arrowPath.lineTo(arrowCenter.dx + 2, arrowCenter.dy);
    arrowPath.lineTo(arrowCenter.dx + 5, arrowCenter.dy);
    arrowPath.close();

    final arrowPaint = Paint()
      ..color = const Color(0xFF2196F3)
      ..style = PaintingStyle.fill;

    canvas.drawPath(arrowPath, arrowPaint);

    // "mbar" text
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'mbar',
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx + radius - 20, center.dy - 5),
    );
  }

  @override
  bool shouldRepaint(PressureGaugePainter oldDelegate) => pressure != oldDelegate.pressure;
}
