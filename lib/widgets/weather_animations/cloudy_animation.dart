import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/background_colors.dart';

/// Multi-layered daytime cloud animation with parallax.
///
/// Layer speed ratios relative to `baseSpeed`:
/// - Layer 1 (frontmost): 1.5x
/// - Layer 2 (middle): 1.0x
/// - Layer 3 (background): 0.5x
///
/// The animation activates only during daytime hours determined using
/// `localTime`, `sunrise`, and `sunset` via `BackgroundColors.isNighttime`.
class CloudyAnimation extends StatefulWidget {
  final DateTime? localTime;
  final String? sunrise;
  final String? sunset;
  final String condition;

  const CloudyAnimation({
    super.key,
    required this.localTime,
    required this.sunrise,
    required this.sunset,
    required this.condition,
  });

  @override
  State<CloudyAnimation> createState() => _CloudyAnimationState();
}

class _CloudyAnimationState extends State<CloudyAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final math.Random _random = math.Random(7);

  final List<_CloudSprite> _pool = [];
  List<ui.Image> _cloudImages = [];
  bool _assetsLoaded = false;
  Size? _lastSize;
  int _lastTickMs = 0;

  double _rand(double max) => _random.nextDouble() * max;
  double _clampY(double h, int layer) {
    switch (layer) {
      case 1:
        return h * (0.30 + _random.nextDouble() * 0.28);
      case 2:
        return h * (0.18 + _random.nextDouble() * 0.27);
      default:
        return h * (0.08 + _random.nextDouble() * 0.27);
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(_tick)
     ..repeat();
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    final List<String> names = List.generate(10, (i) => 'assets/clouds/day/${i + 1}.png');
    final futures = names.map(_loadImage).toList();
    _cloudImages = await Future.wait(futures);
    setState(() {
      _assetsLoaded = true;
    });
  }

  Future<ui.Image> _loadImage(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(const Rect.fromLTWH(0, 0, 1, 1), Paint()..color = Colors.transparent);
      final picture = recorder.endRecording();
      return await picture.toImage(1, 1);
    }
  }

  bool get _isDaytimeActive {
    final isNight = BackgroundColors.isNighttime(
      widget.localTime,
      sunrise: widget.sunrise,
      sunset: widget.sunset,
    );
    if (isNight) return false;
    final c = widget.condition.toLowerCase();
    return c.contains('cloud') || c.contains('overcast') || c.contains('partly') || c.contains('fog') || c.contains('mist');
  }

  void _ensurePool(Size size) {
    if (!_assetsLoaded) return;
    if (_pool.isNotEmpty) return;

    double baseSpeedPx = size.width / 18; // pixels per second

    void addLayer(int layer, int count, double scaleMin, double scaleMax, double yMin, double yMax) {
      for (int i = 0; i < count; i++) {
        final img = _cloudImages[_random.nextInt(_cloudImages.length)];
        final scale = scaleMin + _random.nextDouble() * (scaleMax - scaleMin);
        final speedRatio = switch (layer) { 1 => 1.5, 2 => 1.0, _ => 0.5 };
        final speed = baseSpeedPx * speedRatio;
        final y = yMin + _random.nextDouble() * (yMax - yMin);
        final x = _random.nextDouble() * size.width;
        _pool.add(_CloudSprite(img, x, y, scale, speed, layer));
      }
    }

    final w = size.width;
    final h = size.height;

    addLayer(3, (w / 140).round() + 3, 0.55, 0.8, h * 0.08, h * 0.35);
    addLayer(2, (w / 120).round() + 3, 0.75, 1.0, h * 0.18, h * 0.45);
    addLayer(1, (w / 100).round() + 3, 1.05, 1.35, h * 0.30, h * 0.58);
  }

  void _tick() {
    if (!mounted) return;
    final nowMs = _controller.lastElapsedDuration?.inMilliseconds ?? 0;
    final dt = ((nowMs - _lastTickMs) / 1000.0);
    _lastTickMs = nowMs;

    if (_lastSize != null && dt > 0) {
      final width = _lastSize!.width;
      for (final s in _pool) {
        s.x -= s.speed * dt;
        final imgW = s.image.width.toDouble() * s.scale;
        if (s.x + imgW < -8) {
          s.x = width + _rand(width * 0.25);
          s.y = _clampY(_lastSize!.height, s.layer);
        }
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isDaytimeActive) return const SizedBox.shrink();
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          _lastSize = size;
          _ensurePool(size);
          return RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _CloudPainter(
                    sprites: _pool,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _CloudSprite {
  ui.Image image;
  double x;
  double y;
  double scale;
  double speed; // logical units per second
  int layer;

  _CloudSprite(this.image, this.x, this.y, this.scale, this.speed, this.layer);
}

class _CloudPainter extends CustomPainter {
  final List<_CloudSprite> sprites;
  _CloudPainter({required this.sprites});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.low;

    final sorted = List<_CloudSprite>.from(sprites)
      ..sort((a, b) => a.layer.compareTo(b.layer));

    for (final s in sorted) {
      final imgW = s.image.width.toDouble() * s.scale;
      final imgH = s.image.height.toDouble() * s.scale;

      final rect = Rect.fromLTWH(s.x, s.y, imgW, imgH);
      canvas.drawImageRect(
        s.image,
        Rect.fromLTWH(0, 0, s.image.width.toDouble(), s.image.height.toDouble()),
        rect,
        paint..color = Colors.white.withOpacity(_opacityForLayer(s.layer)),
      );
    }
  }

  double _opacityForLayer(int layer) {
    return switch (layer) { 1 => 0.95, 2 => 0.85, _ => 0.75 };
  }

  double _clampY(double h, int layer) {
    switch (layer) {
      case 1:
        return h * (0.30 + _randDouble() * 0.28);
      case 2:
        return h * (0.18 + _randDouble() * 0.27);
      default:
        return h * (0.08 + _randDouble() * 0.27);
    }
  }

  double _rand(double max) => _randDouble() * max;
  double _randDouble() => (math.Random().nextDouble());

  @override
  bool shouldRepaint(covariant _CloudPainter oldDelegate) {
    return true;
  }
}