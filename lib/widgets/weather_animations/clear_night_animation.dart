import 'package:flutter/material.dart';
import 'dart:math' as math;

class ClearNightAnimation extends StatefulWidget {
  final DateTime localTime;
  final String? sunset;

  const ClearNightAnimation({
    super.key,
    required this.localTime,
    this.sunset,
  });

  @override
  State<ClearNightAnimation> createState() => _ClearNightAnimationState();
}

class _ClearNightAnimationState extends State<ClearNightAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Star> _stars;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _generateStars();
  }

  void _generateStars() {
    final random = math.Random(42); // Fixed seed for consistent star positions
    final starCount = _calculateStarCount();
    
    _stars = List.generate(starCount, (index) {
      return Star(
        x: random.nextDouble(),
        y: random.nextDouble() * 0.7, // Keep stars in upper 70% of screen
        size: 1.0 + random.nextDouble() * 1.0, // 1-2px
        brightness: 0.3 + random.nextDouble() * 0.7,
        twinkleSpeed: 0.5 + random.nextDouble() * 1.5,
        twinkleOffset: random.nextDouble() * 2 * math.pi,
      );
    });
  }

  int _calculateStarCount() {
    final hour = widget.localTime.hour;
    
    // Calculate hours since sunset (approximate if sunset not provided)
    int sunsetHour = 18; // Default sunset time
    if (widget.sunset != null) {
      try {
        final parts = widget.sunset!.split(' ');
        final timeParts = parts[0].split(':');
        sunsetHour = int.parse(timeParts[0]);
        final isPM = parts.length > 1 && parts[1].toUpperCase() == 'PM';
        if (isPM && sunsetHour != 12) {
          sunsetHour += 12;
        } else if (!isPM && sunsetHour == 12) {
          sunsetHour = 0;
        }
      } catch (e) {
        // Use default if parsing fails
      }
    }

    // Calculate star density based on time of night
    // Sunset to 9PM: 2-8 stars (very few)
    // 9PM to midnight: 8-20 stars (moderate)
    // Midnight to 3AM: 25-30 stars (peak)
    // 3AM to sunrise: 20-8 stars (decreasing)
    
    if (hour >= sunsetHour && hour < 21) {
      // Early night - very few stars
      final divisor = (21 - sunsetHour);
      if (divisor == 0) return 2;
      final progress = (hour - sunsetHour) / divisor;
      return (2 + progress * 6).toInt(); // 2-8 stars
    } else if (hour >= 21 || hour < 0) {
      // Late evening to midnight - increasing stars
      final adjustedHour = hour >= 21 ? hour : hour + 24;
      final progress = (adjustedHour - 21) / 3; // 21 to 24 (midnight)
      return (8 + progress * 12).toInt(); // 8-20 stars
    } else if (hour >= 0 && hour < 3) {
      // Midnight to 3AM - peak stars
      return 25 + ((3 - hour) * 1.67).toInt(); // 25-30 stars
    } else if (hour >= 3 && hour < 6) {
      // 3AM to sunrise - decreasing stars
      final progress = (hour - 3) / 3;
      return (20 - progress * 12).toInt(); // 20-8 stars
    }
    
    return 3; // Default minimum
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: StarsPainter(
                  stars: _stars,
                  animationValue: _controller.value,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class Star {
  final double x; // 0-1 normalized position
  final double y; // 0-1 normalized position
  final double size;
  final double brightness;
  final double twinkleSpeed;
  final double twinkleOffset;

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.brightness,
    required this.twinkleSpeed,
    required this.twinkleOffset,
  });
}

class StarsPainter extends CustomPainter {
  final List<Star> stars;
  final double animationValue;

  StarsPainter({
    required this.stars,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      final position = Offset(
        star.x * size.width,
        star.y * size.height,
      );

      // Calculate twinkle effect
      final twinklePhase = (animationValue * star.twinkleSpeed + star.twinkleOffset) % (2 * math.pi);
      final twinkle = (math.sin(twinklePhase) + 1) / 2; // 0-1
      final currentBrightness = star.brightness * (0.3 + twinkle * 0.7);

      // Draw star dot (no glow)
      final starPaint = Paint()
        ..color = Colors.white.withOpacity(currentBrightness);
      canvas.drawCircle(position, star.size, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant StarsPainter oldDelegate) {
    return animationValue != oldDelegate.animationValue;
  }
}
