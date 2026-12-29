/// Visual weather categories derived from WMO Weather interpretation codes.
enum WeatherKind {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  heavyRain,
  snow,
  thunderstorm,
}

/// Maps Open-Meteo WMO weather codes into iOS-style labels, SF Symbols,
/// visual theme keys, and ambient descriptions.
class WeatherCondition {
  const WeatherCondition({
    required this.wmoCode,
    required this.isDay,
    required this.kind,
    required this.label,
    required this.shortLabel,
    required this.sfSymbol,
    required this.themeKey,
    required this.emoji,
  });

  final int wmoCode;
  final bool isDay;
  final WeatherKind kind;
  final String label;
  final String shortLabel;

  /// Apple SF Symbol name consumed natively by SwiftUI WidgetKit.
  final String sfSymbol;

  /// Normalized theme key consumed by native iOS/Android widgets for background gradients.
  final String themeKey;

  /// Fallback glyph for minimal Android RemoteViews text widgets.
  final String emoji;

  factory WeatherCondition.fromWmo(int code, {required bool isDay}) {
    switch (code) {
      case 0:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.clear,
          label: isDay ? 'Clear' : 'Clear Night',
          shortLabel: 'Clear',
          sfSymbol: isDay ? 'sun.max.fill' : 'moon.stars.fill',
          themeKey: isDay ? 'clear_day' : 'clear_night',
          emoji: isDay ? '☀' : '☾',
        );
      case 1:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.clear,
          label: 'Mostly Clear',
          shortLabel: 'Mostly Clear',
          sfSymbol: isDay ? 'sun.max.fill' : 'moon.stars.fill',
          themeKey: isDay ? 'clear_day' : 'clear_night',
          emoji: isDay ? '🌤' : '☾',
        );
      case 2:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.partlyCloudy,
          label: 'Partly Cloudy',
          shortLabel: 'Partly Cloudy',
          sfSymbol: isDay ? 'cloud.sun.fill' : 'cloud.moon.fill',
          themeKey: isDay ? 'partly_cloudy_day' : 'cloudy_night',
          emoji: isDay ? '⛅' : '☁',
        );
      case 3:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.cloudy,
          label: 'Cloudy',
          shortLabel: 'Cloudy',
          sfSymbol: 'cloud.fill',
          themeKey: isDay ? 'cloudy_day' : 'cloudy_night',
          emoji: '☁',
        );
      case 45:
      case 48:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.fog,
          label: 'Foggy',
          shortLabel: 'Fog',
          sfSymbol: 'cloud.fog.fill',
          themeKey: isDay ? 'fog_day' : 'cloudy_night',
          emoji: '🌫',
        );
      case 51:
      case 53:
      case 55:
      case 56:
      case 57:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.drizzle,
          label: 'Light Drizzle',
          shortLabel: 'Drizzle',
          sfSymbol: 'cloud.drizzle.fill',
          themeKey: isDay ? 'rain_day' : 'rain_night',
          emoji: '🌦',
        );
      case 61:
      case 63:
      case 66:
      case 80:
      case 81:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.rain,
          label: 'Rain',
          shortLabel: 'Rain',
          sfSymbol: 'cloud.rain.fill',
          themeKey: isDay ? 'rain_day' : 'rain_night',
          emoji: '🌧',
        );
      case 65:
      case 67:
      case 82:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.heavyRain,
          label: 'Heavy Rain',
          shortLabel: 'Heavy Rain',
          sfSymbol: 'cloud.heavyrain.fill',
          themeKey: 'rain_night',
          emoji: '🌧',
        );
      case 71:
      case 73:
      case 75:
      case 77:
      case 85:
      case 86:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.snow,
          label: 'Snow',
          shortLabel: 'Snow',
          sfSymbol: 'cloud.snow.fill',
          themeKey: isDay ? 'snow_day' : 'snow_night',
          emoji: '❄',
        );
      case 95:
      case 96:
      case 99:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.thunderstorm,
          label: 'Thunderstorms',
          shortLabel: 'Storms',
          sfSymbol: 'cloud.bolt.rain.fill',
          themeKey: 'storm',
          emoji: '⛈',
        );
      default:
        return WeatherCondition(
          wmoCode: code,
          isDay: isDay,
          kind: WeatherKind.partlyCloudy,
          label: 'Fair',
          shortLabel: 'Fair',
          sfSymbol: isDay ? 'cloud.sun.fill' : 'cloud.moon.fill',
          themeKey: isDay ? 'clear_day' : 'clear_night',
          emoji: isDay ? '☀' : '☾',
        );
    }
  }
}
