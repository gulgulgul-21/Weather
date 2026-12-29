import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/weather_condition.dart';
import '../theme/ios_weather_theme.dart';

/// Renders clean, multicolor iOS SF-Symbol-inspired weather icons using
/// layered Cupertino glyphs with realistic sun, moon, cloud, and rain accents.
class WeatherGlyph extends StatelessWidget {
  const WeatherGlyph({
    super.key,
    required this.condition,
    this.size = 24,
    this.monochrome = false,
  });

  final WeatherCondition condition;
  final double size;
  final bool monochrome;

  @override
  Widget build(BuildContext context) {
    if (monochrome) {
      return Icon(
        _primaryIcon,
        size: size,
        color: Colors.white,
      );
    }

    switch (condition.kind) {
      case WeatherKind.clear:
        if (condition.isDay) {
          return Icon(
            CupertinoIcons.sun_max_fill,
            size: size,
            color: WeatherPalette.sunGold,
            shadows: const [
              Shadow(color: Color(0x66FFD60A), blurRadius: 10),
            ],
          );
        }
        return Icon(
          CupertinoIcons.moon_stars_fill,
          size: size,
          color: const Color(0xFFE6EEFF),
          shadows: const [
            Shadow(color: Color(0x55B3D1FF), blurRadius: 8),
          ],
        );

      case WeatherKind.partlyCloudy:
        return SizedBox(
          width: size * 1.12,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                top: -size * 0.08,
                right: 0,
                child: Icon(
                  condition.isDay
                      ? CupertinoIcons.sun_max_fill
                      : CupertinoIcons.moon_fill,
                  size: size * 0.62,
                  color: condition.isDay
                      ? WeatherPalette.sunGold
                      : const Color(0xFFD9E6FF),
                ),
              ),
              Positioned(
                bottom: -size * 0.02,
                left: 0,
                child: Icon(
                  CupertinoIcons.cloud_fill,
                  size: size * 0.86,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );

      case WeatherKind.cloudy:
        return Icon(
          CupertinoIcons.cloud_fill,
          size: size,
          color: const Color(0xF0FFFFFF),
        );

      case WeatherKind.fog:
        return Icon(
          CupertinoIcons.cloud_fog_fill,
          size: size,
          color: const Color(0xE0E5EEF5),
        );

      case WeatherKind.drizzle:
        return _CloudWithAccent(
          size: size,
          accentIcon: CupertinoIcons.cloud_drizzle_fill,
          accentColor: WeatherPalette.precipCyan,
        );

      case WeatherKind.rain:
        return _CloudWithAccent(
          size: size,
          accentIcon: CupertinoIcons.cloud_rain_fill,
          accentColor: WeatherPalette.precipCyan,
        );

      case WeatherKind.heavyRain:
        return _CloudWithAccent(
          size: size,
          accentIcon: CupertinoIcons.cloud_heavyrain_fill,
          accentColor: const Color(0xFF4CC3FF),
        );

      case WeatherKind.snow:
        return _CloudWithAccent(
          size: size,
          accentIcon: CupertinoIcons.cloud_snow_fill,
          accentColor: const Color(0xFFD8F3FF),
        );

      case WeatherKind.thunderstorm:
        return _CloudWithAccent(
          size: size,
          accentIcon: CupertinoIcons.cloud_bolt_rain_fill,
          accentColor: WeatherPalette.sunGold,
        );
    }
  }

  IconData get _primaryIcon {
    switch (condition.kind) {
      case WeatherKind.clear:
        return condition.isDay
            ? CupertinoIcons.sun_max_fill
            : CupertinoIcons.moon_stars_fill;
      case WeatherKind.partlyCloudy:
        return condition.isDay
            ? CupertinoIcons.cloud_sun_fill
            : CupertinoIcons.cloud_moon_fill;
      case WeatherKind.cloudy:
        return CupertinoIcons.cloud_fill;
      case WeatherKind.fog:
        return CupertinoIcons.cloud_fog_fill;
      case WeatherKind.drizzle:
        return CupertinoIcons.cloud_drizzle_fill;
      case WeatherKind.rain:
        return CupertinoIcons.cloud_rain_fill;
      case WeatherKind.heavyRain:
        return CupertinoIcons.cloud_heavyrain_fill;
      case WeatherKind.snow:
        return CupertinoIcons.cloud_snow_fill;
      case WeatherKind.thunderstorm:
        return CupertinoIcons.cloud_bolt_rain_fill;
    }
  }
}

class _CloudWithAccent extends StatelessWidget {
  const _CloudWithAccent({
    required this.size,
    required this.accentIcon,
    required this.accentColor,
  });

  final double size;
  final IconData accentIcon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.05,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            accentIcon,
            size: size,
            color: accentColor,
          ),
          Positioned(
            top: 0,
            child: Icon(
              CupertinoIcons.cloud_fill,
              size: size * 0.78,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
