import 'package:flutter/material.dart';
import 'dart:math' as math;

enum RainIntensity { light, moderate, heavy }

class RainAnimation extends StatefulWidget {
  final RainIntensity intensity;
  
  const RainAnimation({
    super.key,
    required this.intensity,
  });

  @override
  State<RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<RainAnimation> with TickerProviderStateMixin {
  late AnimationController _rainController;
  final List<Raindrop> _raindrops = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    
    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
    )..repeat();

    _initializeRaindrops();
  }

  void _initializeRaindrops() {
    final int dropCount = _getDropCount();
    
    for (int i = 0; i < dropCount; i++) {
      _raindrops.add(_createRandomRaindrop());
    }
  }

  int _getDropCount() {
    switch (widget.intensity) {
      case RainIntensity.light:
        return 80;
      case RainIntensity.moderate:
        return 150;
      case RainIntensity.heavy:
        return 250;
    }
  }

  Raindrop _createRandomRaindrop() {
    final layer = _random.nextInt(3); // 3 parallax layers
    final speed = _getSpeedForLayer(layer);
    
    return Raindrop(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      speed: speed,
      length: _getLengthForLayer(layer),
      opacity: _getOpacityForLayer(layer),
      layer: layer,
    );
  }

  double _getSpeedForLayer(int layer) {
    final baseSpeed = switch (widget.intensity) {
      RainIntensity.light => 0.008,
      RainIntensity.moderate => 0.015,
      RainIntensity.heavy => 0.025,
    };
    
    // Closer layers (higher number) move faster for parallax effect
    return baseSpeed * (1.0 + layer * 0.4);
  }

  double _getLengthForLayer(int layer) {
    final baseLength = switch (widget.intensity) {
      RainIntensity.light => 25.0,
      RainIntensity.moderate => 35.0,
      RainIntensity.heavy => 50.0,
    };
    
    // Closer layers have longer raindrops
    return baseLength * (1.0 + layer * 0.3);
  }

  double _getOpacityForLayer(int layer) {
    // Farther layers are more transparent
    return 0.2 + (layer * 0.3);
  }

  @override
  void dispose() {
    _rainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Grey-ish atmospheric background overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _getAtmosphericColors(),
            ),
          ),
        ),
        
        // Animated rain
        AnimatedBuilder(
          animation: _rainController,
          builder: (context, child) {
            // Update raindrop positions
            for (var drop in _raindrops) {
              drop.y += drop.speed;
              
              // Reset raindrop when it goes off screen
              if (drop.y > 1.0) {
                drop.y = -0.05;
                drop.x = _random.nextDouble();
              }
            }
            
            return CustomPaint(
              painter: RainPainter(
                raindrops: _raindrops,
                intensity: widget.intensity,
              ),
              size: Size.infinite,
            );
          },
        ),
        
        // Lightning effect overlay for heavy rain (occasional flashes)
        if (widget.intensity == RainIntensity.heavy)
          _LightningEffect(),
      ],
    );
  }

  List<Color> _getAtmosphericColors() {
    switch (widget.intensity) {
      case RainIntensity.light:
        return [
          const Color(0xFF455A64).withOpacity(0.3),
          const Color(0xFF607D8B).withOpacity(0.2),
        ];
      case RainIntensity.moderate:
        return [
          const Color(0xFF37474F).withOpacity(0.5),
          const Color(0xFF546E7A).withOpacity(0.4),
        ];
      case RainIntensity.heavy:
        return [
          const Color(0xFF263238).withOpacity(0.7),
          const Color(0xFF37474F).withOpacity(0.6),
        ];
    }
  }
}

class Raindrop {
  double x;
  double y;
  final double speed;
  final double length;
  final double opacity;
  final int layer;

  Raindrop({
    required this.x,
    required this.y,
    required this.speed,
    required this.length,
    required this.opacity,
    required this.layer,
  });
}

class RainPainter extends CustomPainter {
  final List<Raindrop> raindrops;
  final RainIntensity intensity;

  RainPainter({
    required this.raindrops,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Sort raindrops by layer (back to front)
    final sortedDrops = List<Raindrop>.from(raindrops)
      ..sort((a, b) => a.layer.compareTo(b.layer));

    for (var drop in sortedDrops) {
      final paint = Paint()
        ..color = Colors.white.withOpacity(drop.opacity)
        ..strokeWidth = 1.5 + (drop.layer * 0.5)
        ..strokeCap = StrokeCap.round;

      // Add slight blur for depth
      if (drop.layer == 0) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5);
      }

      final startX = drop.x * size.width;
      final startY = drop.y * size.height;
      
      // Raindrops fall at a slight angle
      final angle = -0.2;
      final endX = startX + (drop.length * math.sin(angle));
      final endY = startY + drop.length;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        paint,
      );

      // Add a subtle splash effect at the bottom for closer raindrops
      if (drop.layer == 2 && drop.y > 0.95) {
        _drawSplash(canvas, Offset(startX, startY), drop.opacity);
      }
    }
  }

  void _drawSplash(Canvas canvas, Offset position, double opacity) {
    final splashPaint = Paint()
      ..color = Colors.white.withOpacity(opacity * 0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(position, 2.0, splashPaint);
  }

  @override
  bool shouldRepaint(covariant RainPainter oldDelegate) => true;
}

class _LightningEffect extends StatefulWidget {
  const _LightningEffect();

  @override
  State<_LightningEffect> createState() => _LightningEffectState();
}

class _LightningEffectState extends State<_LightningEffect> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  bool _isFlashing = false;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        setState(() {
          _isFlashing = false;
        });
        _scheduleNextFlash();
      }
    });

    _scheduleNextFlash();
  }

  void _scheduleNextFlash() {
    // Random interval between 5-15 seconds
    final delay = Duration(seconds: 5 + _random.nextInt(10));
    Future.delayed(delay, () {
      if (mounted) {
        setState(() {
          _isFlashing = true;
        });
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isFlashing) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _opacityAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(_opacityAnimation.value),
                Colors.white.withOpacity(_opacityAnimation.value * 0.3),
              ],
            ),
          ),
        );
      },
    );
  }
}
