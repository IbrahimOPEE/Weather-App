import 'package:flutter/material.dart';
import 'dart:math' as math;

class SunnyAnimation extends StatefulWidget {
  const SunnyAnimation({super.key});

  @override
  State<SunnyAnimation> createState() => _SunnyAnimationState();
}

class _SunnyAnimationState extends State<SunnyAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -50,
      right: 20,
      child: Stack(
        children: [
          // Static rainbow halo (doesn't rotate)
          CustomPaint(
            size: const Size(250, 250),
            painter: RainbowHaloPainter(),
          ),
          // Rotating sun with rays
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.rotate(
                angle: _controller.value * 2 * math.pi,
                child: CustomPaint(
                  size: const Size(250, 250),
                  painter: SunPainter(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class RainbowHaloPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final sunRadius = size.width * 0.18;
    
    // Draw rainbow halo with VIBGYOR colors (colorful but faint)
    final haloRadius = sunRadius * 3.2;
    final haloPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 60
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
      ..shader = SweepGradient(
        colors: [
          const Color(0xFF9400D3).withOpacity(0.12), // Violet
          const Color(0xFF4B0082).withOpacity(0.13), // Indigo
          const Color(0xFF0000FF).withOpacity(0.14), // Blue
          const Color(0xFF00FF00).withOpacity(0.13), // Green
          const Color(0xFFFFFF00).withOpacity(0.14), // Yellow
          const Color(0xFFFF7F00).withOpacity(0.13), // Orange
          const Color(0xFFFF0000).withOpacity(0.12), // Red
          const Color(0xFF9400D3).withOpacity(0.12), // Back to Violet
        ],
      ).createShader(Rect.fromCircle(center: center, radius: haloRadius));
    canvas.drawCircle(center, haloRadius, haloPaint);
    
    // Draw circular rays (subtle arcs)
    for (int i = 0; i < 24; i++) {
      final angle = (i * 15) * math.pi / 180;
      final arcRadius = sunRadius * 2.6;
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFFFFFFFF).withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      
      final arcPath = Path();
      arcPath.addArc(
        Rect.fromCircle(center: center, radius: arcRadius),
        angle - 0.15,
        0.3,
      );
      canvas.drawPath(arcPath, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final sunRadius = size.width * 0.18;
    
    // Draw glowing sun layers (from outer to inner for proper blending)
    // Outer glow - very soft and large
    final outerGlowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50)
      ..color = const Color(0xFFFFFFFF).withOpacity(0.1);
    canvas.drawCircle(center, sunRadius * 2.5, outerGlowPaint);
    
    // Middle glow
    final middleGlowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30)
      ..color = const Color(0xFFFFFFFF).withOpacity(0.2);
    canvas.drawCircle(center, sunRadius * 1.8, middleGlowPaint);
    
    // Inner glow
    final innerGlowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
      ..color = const Color(0xFFFFFFFF).withOpacity(0.4);
    canvas.drawCircle(center, sunRadius * 1.3, innerGlowPaint);
    
    // Sun core with gradient that fades to transparent at edges
    final sunGradient = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFFFFF).withOpacity(0.9),
          const Color(0xFFFFFFFF).withOpacity(0.6),
          const Color(0xFFFFFFFF).withOpacity(0.0),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: sunRadius));
    canvas.drawCircle(center, sunRadius, sunGradient);
    
    // Draw sun rays (longer and more visible)
    final rayPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withOpacity(0.25)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    
    // Draw 12 rays
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30) * math.pi / 180;
      
      // Alternating ray lengths for visual interest
      final rayStartDistance = sunRadius + 12;
      final rayLength = (i % 2 == 0) ? 35.0 : 28.0;
      
      final startX = center.dx + rayStartDistance * math.cos(angle);
      final startY = center.dy + rayStartDistance * math.sin(angle);
      final endX = center.dx + (rayStartDistance + rayLength) * math.cos(angle);
      final endY = center.dy + (rayStartDistance + rayLength) * math.sin(angle);
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        rayPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
