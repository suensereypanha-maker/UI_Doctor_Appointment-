import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A lightweight, reusable snowfall overlay that does not intercept gestures.
class SnowfallWidget extends StatefulWidget {
  const SnowfallWidget({super.key, this.flakeCount = 85, this.seed = 2024});

  final int flakeCount;
  final int seed;

  @override
  State<SnowfallWidget> createState() => _SnowfallWidgetState();
}

class _SnowfallWidgetState extends State<SnowfallWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Snowflake> _snowflakes;

  @override
  void initState() {
    super.initState();
    _snowflakes = _createSnowflakes(widget.flakeCount, widget.seed);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  List<_Snowflake> _createSnowflakes(int count, int seed) {
    final random = math.Random(seed);
    return List<_Snowflake>.generate(count, (_) {
      final sizeBand = random.nextDouble();
      final size = switch (sizeBand) {
        < 0.16 => 1.0 + random.nextDouble() * 1.4,
        < 0.48 => 1.8 + random.nextDouble() * 1.8,
        < 0.78 => 3.0 + random.nextDouble() * 2.6,
        < 0.94 => 5.2 + random.nextDouble() * 3.2,
        _ => 8.0 + random.nextDouble() * 4.5,
      };

      return _Snowflake(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        size: size,
        speed: 0.48 + random.nextDouble() * 0.76,
        drift: 0.004 + random.nextDouble() * 0.022,
        driftCycles: 0.7 + random.nextDouble() * 1.6,
        opacity: 0.18 + random.nextDouble() * 0.56,
        rotation: random.nextDouble() * math.pi * 2,
        rotationSpeed: (random.nextDouble() - 0.5) * 0.65,
        blur: sizeBand > 0.84 || random.nextDouble() < 0.10,
        crystal: sizeBand > 0.22,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SnowfallPainter(
            snowflakes: _snowflakes,
            animation: _controller,
          ),
          isComplex: true,
          willChange: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _Snowflake {
  const _Snowflake({
    required this.x,
    required this.phase,
    required this.size,
    required this.speed,
    required this.drift,
    required this.driftCycles,
    required this.opacity,
    required this.rotation,
    required this.rotationSpeed,
    required this.blur,
    required this.crystal,
  });

  final double x;
  final double phase;
  final double size;
  final double speed;
  final double drift;
  final double driftCycles;
  final double opacity;
  final double rotation;
  final double rotationSpeed;
  final bool blur;
  final bool crystal;
}

class _SnowfallPainter extends CustomPainter {
  _SnowfallPainter({
    required this.snowflakes,
    required Animation<double> animation,
  }) : animation = animation,
       super(repaint: animation);

  final List<_Snowflake> snowflakes;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final scale = (size.shortestSide / 420).clamp(0.72, 1.35);
    final twoPi = math.pi * 2;

    for (final flake in snowflakes) {
      final progress =
          ((animation.value * flake.speed + flake.phase) % 1.22) - 0.12;
      final y = progress * size.height;
      final sway = math.sin(
        (progress * flake.driftCycles * twoPi) + (flake.phase * twoPi),
      );
      final x = (flake.x + sway * flake.drift) * size.width;
      final radius = flake.size * scale;

      if (x < -radius * 3 ||
          x > size.width + radius * 3 ||
          y < -radius * 4 ||
          y > size.height + radius * 4) {
        continue;
      }

      final opacity =
          (flake.opacity * (0.90 + 0.10 * math.sin(progress * twoPi))).clamp(
            0.0,
            1.0,
          );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(flake.rotation + progress * flake.rotationSpeed * twoPi);

      if (flake.blur) {
        final glowPaint = Paint()
          ..color = Colors.white.withValues(alpha: opacity * 0.62)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.5);
        canvas.drawCircle(Offset.zero, radius * 0.85, glowPaint);
      }

      final fillPaint = Paint()
        ..color = Colors.white.withValues(
          alpha: opacity * (flake.blur ? 0.52 : 0.86),
        )
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset.zero,
        radius * (flake.crystal ? 0.20 : 0.72),
        fillPaint,
      );

      if (flake.crystal) {
        _drawCrystal(canvas, radius, opacity);
      }

      canvas.restore();
    }
  }

  void _drawCrystal(Canvas canvas, double radius, double opacity) {
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: opacity * 0.76)
      ..strokeWidth = math.max(0.55, radius * 0.12)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var arm = 0; arm < 6; arm++) {
      canvas.save();
      canvas.rotate(arm * math.pi / 3);
      canvas.drawLine(Offset.zero, Offset(0, -radius), stroke);

      final branchLength = radius * 0.28;
      for (final distance in [radius * 0.42, radius * 0.68]) {
        final branchY = -distance;
        canvas.drawLine(
          Offset(0, branchY),
          Offset(-branchLength, branchY + branchLength * 0.58),
          stroke,
        );
        canvas.drawLine(
          Offset(0, branchY),
          Offset(branchLength, branchY + branchLength * 0.58),
          stroke,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter oldDelegate) => false;
}
