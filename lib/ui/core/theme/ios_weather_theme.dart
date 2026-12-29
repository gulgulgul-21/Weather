import 'package:material_ui/material_ui.dart';

import '../../../domain/models/weather_condition.dart';

/// Dynamic atmospheric color palette inspired by modern iOS Weather.
class WeatherPalette {
  const WeatherPalette({
    required this.skyColors,
    required this.cardSurface,
    required this.cardBorder,
    required this.accentGlow,
    required this.isDarkSky,
  });

  final List<Color> skyColors;
  final Color cardSurface;
  final Color cardBorder;
  final Color accentGlow;
  final bool isDarkSky;

  static const Color precipCyan = Color(0xFF64D2FF);
  static const Color sunGold = Color(0xFFFFD60A);
  static const Color tempCool = Color(0xFF5AC8FA);
  static const Color tempMild = Color(0xFF63DA7C);
  static const Color tempWarm = Color(0xFFFFCC00);
  static const Color tempHot = Color(0xFFFF6B3D);

  static const List<Color> temperatureRangeGradient = [
    Color(0xFF5AC8FA),
    Color(0xFF5EDB90),
    Color(0xFFF6D54A),
    Color(0xFFFF9F2E),
    Color(0xFFFF6145),
  ];

  static const List<Color> aqiGradient = [
    Color(0xFF34C759),
    Color(0xFFFFD60A),
    Color(0xFFFF9F0A),
    Color(0xFFFF453A),
    Color(0xFFBF5AF2),
    Color(0xFF8E244D),
  ];

  static const List<Color> uvGradient = [
    Color(0xFF34C759),
    Color(0xFFFFD60A),
    Color(0xFFFF9F0A),
    Color(0xFFFF3B30),
    Color(0xFFAF52DE),
  ];

  static WeatherPalette forCondition(WeatherCondition condition) {
    return forThemeKey(condition.themeKey);
  }

  static WeatherPalette forThemeKey(String themeKey) {
    switch (themeKey) {
      case 'clear_day':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF1967C9),
            Color(0xFF348CE3),
            Color(0xFF62B0F2),
          ],
          cardSurface: Color(0x2E11488C),
          cardBorder: Color(0x28FFFFFF),
          accentGlow: Color(0x55FFF2B2),
          isDarkSky: false,
        );
      case 'partly_cloudy_day':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF376A9C),
            Color(0xFF5386B5),
            Color(0xFF80ACCF),
          ],
          cardSurface: Color(0x301B3C5C),
          cardBorder: Color(0x28FFFFFF),
          accentGlow: Color(0x40FFF5CC),
          isDarkSky: false,
        );
      case 'cloudy_day':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF4F6275),
            Color(0xFF687B8F),
            Color(0xFF8799AB),
          ],
          cardSurface: Color(0x3322303D),
          cardBorder: Color(0x26FFFFFF),
          accentGlow: Color(0x24FFFFFF),
          isDarkSky: false,
        );
      case 'fog_day':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF5D6E7C),
            Color(0xFF7B8C99),
            Color(0xFF9EADB8),
          ],
          cardSurface: Color(0x3327343E),
          cardBorder: Color(0x26FFFFFF),
          accentGlow: Color(0x28FFFFFF),
          isDarkSky: false,
        );
      case 'rain_day':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF283C52),
            Color(0xFF3A526B),
            Color(0xFF546F88),
          ],
          cardSurface: Color(0x3813202E),
          cardBorder: Color(0x22FFFFFF),
          accentGlow: Color(0x2685B8E0),
          isDarkSky: true,
        );
      case 'rain_night':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF141E2E),
            Color(0xFF22324A),
            Color(0xFF334763),
          ],
          cardSurface: Color(0x420B121D),
          cardBorder: Color(0x20FFFFFF),
          accentGlow: Color(0x246088B8),
          isDarkSky: true,
        );
      case 'snow_day':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF5C7C96),
            Color(0xFF7E9DB5),
            Color(0xFFA9C3D6),
          ],
          cardSurface: Color(0x3021384B),
          cardBorder: Color(0x30FFFFFF),
          accentGlow: Color(0x45FFFFFF),
          isDarkSky: false,
        );
      case 'snow_night':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF1C2B40),
            Color(0xFF2D435E),
            Color(0xFF456080),
          ],
          cardSurface: Color(0x3E101B29),
          cardBorder: Color(0x24FFFFFF),
          accentGlow: Color(0x30D8ECFF),
          isDarkSky: true,
        );
      case 'storm':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF14192B),
            Color(0xFF232C45),
            Color(0xFF354263),
          ],
          cardSurface: Color(0x440B0F1C),
          cardBorder: Color(0x20FFFFFF),
          accentGlow: Color(0x309DB8FF),
          isDarkSky: true,
        );
      case 'clear_night':
        return const WeatherPalette(
          skyColors: [
            Color(0xFF090F24),
            Color(0xFF142447),
            Color(0xFF233B6B),
          ],
          cardSurface: Color(0x44091124),
          cardBorder: Color(0x20FFFFFF),
          accentGlow: Color(0x30A8C7FF),
          isDarkSky: true,
        );
      case 'cloudy_night':
      default:
        return const WeatherPalette(
          skyColors: [
            Color(0xFF141B2D),
            Color(0xFF222E47),
            Color(0xFF344463),
          ],
          cardSurface: Color(0x420D1321),
          cardBorder: Color(0x20FFFFFF),
          accentGlow: Color(0x248EA8CC),
          isDarkSky: true,
        );
    }
  }
}

/// Shared minimalist iOS typography and theme configuration.
class IosWeatherTheme {
  const IosWeatherTheme._();

  static const List<Shadow> subtleTextShadow = [
    Shadow(
      color: Color(0x26000000),
      offset: Offset(0, 1),
      blurRadius: 8,
    ),
  ];

  static const TextStyle heroCityStyle = TextStyle(
    fontSize: 33,
    fontWeight: FontWeight.w400,
    color: Colors.white,
    letterSpacing: -0.4,
    height: 1.12,
    shadows: subtleTextShadow,
  );

  static const TextStyle heroTempStyle = TextStyle(
    fontSize: 94,
    fontWeight: FontWeight.w200,
    color: Colors.white,
    letterSpacing: -4.0,
    height: 1.0,
    fontFeatures: [FontFeature.tabularFigures()],
    shadows: subtleTextShadow,
  );

  static const TextStyle heroConditionStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: Color(0xEBFFFFFF),
    letterSpacing: -0.2,
    shadows: subtleTextShadow,
  );

  static const TextStyle heroHighLowStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: Colors.white,
    letterSpacing: -0.1,
    fontFeatures: [FontFeature.tabularFigures()],
    shadows: subtleTextShadow,
  );

  static const TextStyle sectionHeaderStyle = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    color: Color(0xA6FFFFFF),
    letterSpacing: 0.7,
  );

  static const TextStyle metricValueStyle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w400,
    color: Colors.white,
    letterSpacing: -0.6,
    height: 1.1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle metricCaptionStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: Color(0xCCFFFFFF),
    height: 1.32,
  );

  static ThemeData buildThemeData() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A1020),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF5AC8FA),
        secondary: Color(0xFFFFD60A),
        surface: Color(0xFF141B2D),
      ),
      fontFamilyFallback: const [
        '-apple-system',
        'SF Pro Display',
        'SF Pro Text',
        'Helvetica Neue',
        'Roboto',
      ],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.white.withValues(alpha: 0.06),
    );
  }
}
