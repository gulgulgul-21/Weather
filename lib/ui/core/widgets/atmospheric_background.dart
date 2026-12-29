import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/weather_condition.dart';
import '../theme/ios_weather_theme.dart';

/// Minimalist atmospheric sky canvas that adapts its gradient and subtle
/// ambient sky texture (sun glow, soft clouds, stars, rain, snow) to the
/// active [WeatherCondition].
class AtmosphericBackground extends StatefulWidget {
  const AtmosphericBackground({
    super.key,
    required this.condition,
    this.animate = true,
  });

  final WeatherCondition condition;
  final bool animate;

  @override
  State<AtmosphericBackground> createState() => _AtmosphericBackgroundState();
}

class _AtmosphericBackgroundState extends State<AtmosphericBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AtmosphericBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.forCondition(widget.condition);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette.skyColors,
          stops: const [0.0, 0.52, 1.0],
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _SkyAtmospherePainter(
              condition: widget.condition,
              palette: palette,
              progress: _controller.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _SkyAtmospherePainter extends CustomPainter {
  const _SkyAtmospherePainter({
    required this.condition,
    required this.palette,
    required this.progress,
  });

  final WeatherCondition condition;
  final WeatherPalette palette;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle luminous upper glow
    final glowCenter = condition.isDay
        ? Offset(size.width * 0.82, size.height * 0.12)
        : Offset(size.width * 0.78, size.height * 0.14);
    final glowRadius = size.shortestSide * (condition.isDay ? 0.68 : 0.45);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.accentGlow,
          palette.accentGlow.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));
    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    // 2. Night stars on clear or partly cloudy night
    if (!condition.isDay &&
        (condition.kind == WeatherKind.clear ||
            condition.kind == WeatherKind.partlyCloudy)) {
      _paintStars(canvas, size);
    }

    // 3. Soft minimalist clouds on cloudy / foggy / partly cloudy skies
    if (condition.kind == WeatherKind.partlyCloudy ||
        condition.kind == WeatherKind.cloudy ||
        condition.kind == WeatherKind.fog) {
      _paintSoftClouds(canvas, size);
    }

    // 4. Delicate diagonal rain streaks
    if (condition.kind == WeatherKind.drizzle ||
        condition.kind == WeatherKind.rain ||
        condition.kind == WeatherKind.heavyRain ||
        condition.kind == WeatherKind.thunderstorm) {
      _paintRain(canvas, size);
    }

    // 5. Gentle snow motes
    if (condition.kind == WeatherKind.snow) {
      _paintSnow(canvas, size);
    }
  }

  void _paintStars(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final count = condition.kind == WeatherKind.clear ? 44 : 22;
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.55;
      final radius = 0.7 + rng.nextDouble() * 1.15;
      final phase = rng.nextDouble() * math.pi * 2;
      final twinkle = 0.45 + 0.55 * math.sin(progress * math.pi * 4 + phase);
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: (0.18 + 0.52 * twinkle).clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  void _paintSoftClouds(Canvas canvas, Size size) {
    final drift = math.sin(progress * math.pi * 2) * 18.0;
    final opacity = condition.kind == WeatherKind.partlyCloudy ? 0.11 : 0.16;
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.22 + drift, size.height * 0.18),
        width: size.width * 0.72,
        height: 110,
      ),
      cloudPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.78 - drift * 0.7, size.height * 0.30),
        width: size.width * 0.68,
        height: 96,
      ),
      cloudPaint,
    );
  }

  void _paintRain(Canvas canvas, Size size) {
    final rng = math.Random(108);
    final isHeavy = condition.kind == WeatherKind.heavyRain ||
        condition.kind == WeatherKind.thunderstorm;
    final dropCount = isHeavy ? 54 : 30;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: isHeavy ? 0.18 : 0.13)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < dropCount; i++) {
      final startX = rng.nextDouble() * size.width;
      final offset = rng.nextDouble();
      final speed = isHeavy ? 4.0 : 2.6;
      final yNorm = (offset + progress * speed) % 1.0;
      final y = yNorm * size.height;
      final length = 16.0 + rng.nextDouble() * 14.0;
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX - 4.0, y + length),
        paint,
      );
    }
  }

  void _paintSnow(Canvas canvas, Size size) {
    final rng = math.Random(77);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.42);
    for (var i = 0; i < 38; i++) {
      final baseX = rng.nextDouble() * size.width;
      final offset = rng.nextDouble();
      final yNorm = (offset + progress * 1.4) % 1.0;
      final sway = math.sin((progress * 2 + offset) * math.pi * 2) * 10.0;
      final radius = 1.4 + rng.nextDouble() * 1.8;
      canvas.drawCircle(
        Offset(baseX + sway, yNorm * size.height),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SkyAtmospherePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.condition.themeKey != condition.themeKey ||
        oldDelegate.condition.kind != condition.kind;
  }
}
