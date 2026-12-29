/// Supported display temperature units.
enum TemperatureUnit {
  celsius,
  fahrenheit;

  String get symbol => this == TemperatureUnit.celsius ? '°C' : '°F';

  String get shortSymbol => '°';

  String get storageValue => name;

  static TemperatureUnit fromStorage(String? value) {
    return value == TemperatureUnit.fahrenheit.name
        ? TemperatureUnit.fahrenheit
        : TemperatureUnit.celsius;
  }

  /// Converts a Celsius temperature to the selected unit.
  double convert(double celsius) {
    if (this == TemperatureUnit.fahrenheit) {
      return (celsius * 9.0 / 5.0) + 32.0;
    }
    return celsius;
  }

  /// Formats a Celsius value as a rounded integer with degree symbol (e.g. `28°`).
  String format(double celsius) => '${convert(celsius).round()}°';

  /// Formats a wind speed stored in km/h to km/h (metric) or mph (imperial).
  String formatWindSpeed(double kmh) {
    if (this == TemperatureUnit.fahrenheit) {
      return '${(kmh * 0.621371).round()} mph';
    }
    return '${kmh.round()} km/h';
  }

  /// Formats visibility stored in meters to km or mi.
  String formatVisibility(double meters) {
    if (this == TemperatureUnit.fahrenheit) {
      final miles = meters / 1609.344;
      return '${miles >= 10 ? miles.round() : miles.toStringAsFixed(1)} mi';
    }
    final km = meters / 1000.0;
    return '${km >= 10 ? km.round() : km.toStringAsFixed(1)} km';
  }
}
