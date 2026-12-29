import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/temperature_unit.dart';
import '../../../../../domain/models/weather_data.dart';
import '../../../../core/theme/ios_weather_theme.dart';
import '../../../../core/widgets/glass_card.dart';

/// Responsive iOS Weather Bento Grid displaying Air Quality, UV Index,
/// Sunrise/Sunset arc, Wind compass, Feels Like, Humidity, Pressure gauge,
/// and Visibility.
class MetricsBentoGrid extends StatelessWidget {
  const MetricsBentoGrid({
    super.key,
    required this.report,
    required this.unit,
    required this.palette,
  });

  final WeatherReport report;
  final TemperatureUnit unit;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    final aqi = report.airQuality;

    return Column(
      children: [
        if (aqi != null) ...[
          _AirQualityCard(aqi: aqi, palette: palette),
          const SizedBox(height: 12),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 560 ? 3 : 2;
            const spacing = 12.0;
            final cards = <Widget>[
              _UvIndexCard(current: report.current, palette: palette),
              _SunArcCard(report: report, palette: palette),
              _WindCard(current: report.current, unit: unit, palette: palette),
              _FeelsLikeCard(
                current: report.current,
                unit: unit,
                palette: palette,
              ),
              _HumidityCard(
                current: report.current,
                unit: unit,
                palette: palette,
              ),
              _PressureCard(current: report.current, palette: palette),
              _VisibilityCard(
                current: report.current,
                unit: unit,
                palette: palette,
              ),
              _CloudCoverCard(current: report.current, palette: palette),
            ];

            final rows = <Widget>[];
            for (var i = 0; i < cards.length; i += crossAxisCount) {
              final rowChildren = <Widget>[];
              for (var j = 0; j < crossAxisCount; j++) {
                if (j > 0) rowChildren.add(const SizedBox(width: spacing));
                if (i + j < cards.length) {
                  rowChildren.add(
                    Expanded(
                      child: SizedBox(height: 168, child: cards[i + j]),
                    ),
                  );
                } else {
                  rowChildren.add(const Expanded(child: SizedBox.shrink()));
                }
              }
              rows.add(Row(children: rowChildren));
              if (i + crossAxisCount < cards.length) {
                rows.add(const SizedBox(height: spacing));
              }
            }
            return Column(children: rows);
          },
        ),
      ],
    );
  }
}

class _AirQualityCard extends StatelessWidget {
  const _AirQualityCard({required this.aqi, required this.palette});

  final AirQualityData aqi;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    final fraction = (aqi.usAqi / 300.0).clamp(0.0, 1.0);

    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.wind,
            label: 'Air Quality',
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${aqi.usAqi}',
                style: IosWeatherTheme.metricValueStyle.copyWith(fontSize: 28),
              ),
              const SizedBox(width: 8),
              Text(
                aqi.category,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Text(
                'PM2.5  ${aqi.pm25.toStringAsFixed(1)} µg/m³',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: 0.72),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(aqi.summary, style: IosWeatherTheme.metricCaptionStyle),
          const SizedBox(height: 12),
          _SpectrumBar(
            colors: WeatherPalette.aqiGradient,
            fraction: fraction,
          ),
        ],
      ),
    );
  }
}

class _UvIndexCard extends StatelessWidget {
  const _UvIndexCard({required this.current, required this.palette});

  final CurrentWeather current;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    final uvFraction = (current.uvIndex / 11.0).clamp(0.0, 1.0);

    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.sun_max_fill,
            label: 'UV Index',
          ),
          const SizedBox(height: 8),
          Text(
            '${current.uvIndex.round()}',
            style: IosWeatherTheme.metricValueStyle,
          ),
          Text(
            current.uvCategory,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          _SpectrumBar(
            colors: WeatherPalette.uvGradient,
            fraction: uvFraction,
          ),
          const SizedBox(height: 8),
          Text(
            current.uvAdvice,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: IosWeatherTheme.metricCaptionStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SunArcCard extends StatelessWidget {
  const _SunArcCard({required this.report, required this.palette});

  final WeatherReport report;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    final today = report.today;
    final now = report.current.observedAt;
    final isAfterSunrise = now.isAfter(today.sunrise);
    final isBeforeSunset = now.isBefore(today.sunset);
    final showSunsetPrimary = isAfterSunrise && isBeforeSunset;

    final primaryLabel = showSunsetPrimary ? 'Sunset' : 'Sunrise';
    final primaryTime = showSunsetPrimary ? today.sunset : today.sunrise;
    final secondaryLabel = showSunsetPrimary
        ? 'Sunrise: ${DateFormat('HH:mm').format(today.sunrise)}'
        : 'Sunset: ${DateFormat('HH:mm').format(today.sunset)}';

    final dayMinutes = today.sunset.difference(today.sunrise).inMinutes;
    final elapsed = now.difference(today.sunrise).inMinutes;
    final progress = dayMinutes > 0
        ? (elapsed / dayMinutes).clamp(-0.15, 1.15)
        : 0.5;

    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassSectionHeader(
            icon: showSunsetPrimary
                ? CupertinoIcons.sunset_fill
                : CupertinoIcons.sunrise_fill,
            label: primaryLabel,
          ),
          const SizedBox(height: 6),
          Text(
            DateFormat('HH:mm').format(primaryTime),
            style: IosWeatherTheme.metricValueStyle,
          ),
          const SizedBox(height: 6),
          Expanded(
            child: CustomPaint(
              painter: _SolarArcPainter(progress: progress),
              size: Size.infinite,
            ),
          ),
          Text(
            secondaryLabel,
            style: IosWeatherTheme.metricCaptionStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _WindCard extends StatelessWidget {
  const _WindCard({
    required this.current,
    required this.unit,
    required this.palette,
  });

  final CurrentWeather current;
  final TemperatureUnit unit;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.wind,
            label: 'Wind',
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 84,
                height: 84,
                child: CustomPaint(
                  painter: _WindCompassPainter(
                    directionDeg: current.windDirectionDeg.toDouble(),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          unit == TemperatureUnit.fahrenheit
                              ? '${(current.windSpeedKmh * 0.621371).round()}'
                              : '${current.windSpeedKmh.round()}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1.0,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          unit == TemperatureUnit.fahrenheit ? 'mph' : 'km/h',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            '${current.windCompass} · Gusts ${unit.formatWindSpeed(current.windGustsKmh)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IosWeatherTheme.metricCaptionStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _FeelsLikeCard extends StatelessWidget {
  const _FeelsLikeCard({
    required this.current,
    required this.unit,
    required this.palette,
  });

  final CurrentWeather current;
  final TemperatureUnit unit;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.thermometer,
            label: 'Feels Like',
          ),
          const SizedBox(height: 8),
          Text(
            unit.format(current.apparentTemperatureC),
            style: IosWeatherTheme.metricValueStyle,
          ),
          const Spacer(),
          Text(
            current.feelsLikeNote,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: IosWeatherTheme.metricCaptionStyle.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _HumidityCard extends StatelessWidget {
  const _HumidityCard({
    required this.current,
    required this.unit,
    required this.palette,
  });

  final CurrentWeather current;
  final TemperatureUnit unit;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.drop_fill,
            label: 'Humidity',
          ),
          const SizedBox(height: 8),
          Text(
            '${current.humidityPercent}%',
            style: IosWeatherTheme.metricValueStyle,
          ),
          const Spacer(),
          Text(
            'The dew point is ${unit.format(current.dewPointC)} right now.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: IosWeatherTheme.metricCaptionStyle.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _PressureCard extends StatelessWidget {
  const _PressureCard({required this.current, required this.palette});

  final CurrentWeather current;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    final normalized = ((current.pressureHpa - 960.0) / 90.0).clamp(0.0, 1.0);

    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.gauge,
            label: 'Pressure',
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 96,
                height: 84,
                child: CustomPaint(
                  painter: _PressureGaugePainter(fraction: normalized),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${current.pressureHpa.round()}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              height: 1.05,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            'hPa',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Low',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.white.withValues(alpha: 0.65),
                ),
              ),
              Text(
                'High',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.white.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VisibilityCard extends StatelessWidget {
  const _VisibilityCard({
    required this.current,
    required this.unit,
    required this.palette,
  });

  final CurrentWeather current;
  final TemperatureUnit unit;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.eye_fill,
            label: 'Visibility',
          ),
          const SizedBox(height: 8),
          Text(
            unit.formatVisibility(current.visibilityMeters),
            style: IosWeatherTheme.metricValueStyle,
          ),
          const Spacer(),
          Text(
            current.visibilityDescriptor,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: IosWeatherTheme.metricCaptionStyle.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _CloudCoverCard extends StatelessWidget {
  const _CloudCoverCard({required this.current, required this.palette});

  final CurrentWeather current;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    final precipNote = current.precipitationMm > 0
        ? '${current.precipitationMm.toStringAsFixed(1)} mm rainfall right now.'
        : 'No measurable rainfall at the moment.';

    return GlassCard(
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.cloud_fill,
            label: 'Cloud Cover',
          ),
          const SizedBox(height: 8),
          Text(
            '${current.cloudCoverPercent}%',
            style: IosWeatherTheme.metricValueStyle,
          ),
          const Spacer(),
          Text(
            precipNote,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: IosWeatherTheme.metricCaptionStyle.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _SpectrumBar extends StatelessWidget {
  const _SpectrumBar({
    required this.colors,
    required this.fraction,
  });

  final List<Color> colors;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const dotSize = 8.0;
        final left = (width * fraction - dotSize / 2)
            .clamp(0.0, math.max(0.0, width - dotSize))
            .toDouble();

        return SizedBox(
          height: 10,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 4.5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: LinearGradient(colors: colors),
                ),
              ),
              Positioned(
                left: left,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SolarArcPainter extends CustomPainter {
  const _SolarArcPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.62;

    // Horizon hairline
    final horizonPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(size.width, horizonY),
      horizonPaint,
    );

    // Sinusoidal day/night solar curve
    final path = Path();
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * size.width;
      final y = horizonY - math.sin((t * 1.4 - 0.2) * math.pi) * (size.height * 0.42);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, arcPaint);

    // Current sun dot along curve
    final clampedT = ((progress + 0.2) / 1.4).clamp(0.05, 0.95);
    final sunX = clampedT * size.width;
    final sunY =
        horizonY - math.sin((clampedT * 1.4 - 0.2) * math.pi) * (size.height * 0.42);

    canvas.drawCircle(
      Offset(sunX, sunY),
      7.5,
      Paint()..color = WeatherPalette.sunGold.withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      Offset(sunX, sunY),
      4.0,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _SolarArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _WindCompassPainter extends CustomPainter {
  const _WindCompassPainter({required this.directionDeg});

  final double directionDeg;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    // Subtle tick ring
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.0;

    for (var i = 0; i < 36; i++) {
      final angle = (i * 10) * math.pi / 180;
      final isMajor = i % 9 == 0;
      final inner = radius - (isMajor ? 6 : 3.5);
      final p1 = Offset(
        center.dx + math.cos(angle) * inner,
        center.dy + math.sin(angle) * inner,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );
      tickPaint.color =
          Colors.white.withValues(alpha: isMajor ? 0.65 : 0.22);
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Wind direction indicator dot on the rim
    final rad = (directionDeg - 90) * math.pi / 180;
    final tip = Offset(
      center.dx + math.cos(rad) * (radius - 2),
      center.dy + math.sin(rad) * (radius - 2),
    );
    canvas.drawCircle(tip, 3.6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _WindCompassPainter oldDelegate) =>
      oldDelegate.directionDeg != directionDeg;
}

class _PressureGaugePainter extends CustomPainter {
  const _PressureGaugePainter({required this.fraction});

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    final radius = math.min(size.width, size.height) * 0.44;
    const startAngle = 140 * math.pi / 180;
    const sweepAngle = 260 * math.pi / 180;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    final activePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * fraction,
      false,
      activePaint,
    );

    final angle = startAngle + sweepAngle * fraction;
    final dot = Offset(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );
    canvas.drawCircle(dot, 4.2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _PressureGaugePainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}
