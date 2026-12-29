import 'dart:math' as math;

import 'city_location.dart';
import 'weather_condition.dart';

/// Current instantaneous weather observations.
class CurrentWeather {
  const CurrentWeather({
    required this.temperatureC,
    required this.apparentTemperatureC,
    required this.humidityPercent,
    required this.precipitationMm,
    required this.cloudCoverPercent,
    required this.pressureHpa,
    required this.windSpeedKmh,
    required this.windDirectionDeg,
    required this.windGustsKmh,
    required this.uvIndex,
    required this.visibilityMeters,
    required this.isDay,
    required this.condition,
    required this.observedAt,
  });

  final double temperatureC;
  final double apparentTemperatureC;
  final int humidityPercent;
  final double precipitationMm;
  final int cloudCoverPercent;
  final double pressureHpa;
  final double windSpeedKmh;
  final int windDirectionDeg;
  final double windGustsKmh;
  final double uvIndex;
  final double visibilityMeters;
  final bool isDay;
  final WeatherCondition condition;
  final DateTime observedAt;

  /// Approximate dew point in Celsius via the Magnus formula.
  double get dewPointC {
    final rh = humidityPercent.clamp(1, 100).toDouble();
    const a = 17.625;
    const b = 243.04;
    final gamma = math.log(rh / 100.0) + (a * temperatureC) / (b + temperatureC);
    return (b * gamma) / (a - gamma);
  }

  /// Cardinal compass direction for the current wind angle.
  String get windCompass {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((windDirectionDeg % 360) / 45.0).round() % 8;
    return directions[index];
  }

  String get uvCategory {
    if (uvIndex < 3) return 'Low';
    if (uvIndex < 6) return 'Moderate';
    if (uvIndex < 8) return 'High';
    if (uvIndex < 11) return 'Very High';
    return 'Extreme';
  }

  String get uvAdvice {
    if (uvIndex < 3) return 'Low for the rest of the day.';
    if (uvIndex < 6) return 'Moderate sun protection advised.';
    if (uvIndex < 8) return 'Use sun protection until 16:00.';
    return 'Avoid direct sun during midday.';
  }

  String get visibilityDescriptor {
    final km = visibilityMeters / 1000.0;
    if (km >= 16) return 'Perfectly clear view.';
    if (km >= 10) return 'Clear visibility.';
    if (km >= 5) return 'Light haze in the distance.';
    return 'Reduced visibility.';
  }

  String get feelsLikeNote {
    final diff = apparentTemperatureC - temperatureC;
    if (diff.abs() < 1.5) return 'Similar to the actual temperature.';
    if (diff > 0) return 'Humidity is making it feel warmer.';
    return 'Wind is making it feel cooler.';
  }
}

/// Hourly forecast entry for the 24-hour strip.
class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperatureC,
    required this.precipitationProbability,
    required this.condition,
    required this.isDay,
    required this.uvIndex,
    required this.visibilityMeters,
  });

  final DateTime time;
  final double temperatureC;
  final int precipitationProbability;
  final WeatherCondition condition;
  final bool isDay;
  final double uvIndex;
  final double visibilityMeters;
}

/// Daily forecast entry for the 10-day forecast card.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.minTempC,
    required this.maxTempC,
    required this.condition,
    required this.precipitationProbabilityMax,
    required this.uvIndexMax,
    required this.sunrise,
    required this.sunset,
  });

  final DateTime date;
  final double minTempC;
  final double maxTempC;
  final WeatherCondition condition;
  final int precipitationProbabilityMax;
  final double uvIndexMax;
  final DateTime sunrise;
  final DateTime sunset;
}

/// Current US Air Quality Index and particulate matter readings.
class AirQualityData {
  const AirQualityData({
    required this.usAqi,
    required this.pm25,
    required this.pm10,
  });

  final int usAqi;
  final double pm25;
  final double pm10;

  String get category {
    if (usAqi <= 50) return 'Good';
    if (usAqi <= 100) return 'Moderate';
    if (usAqi <= 150) return 'Sensitive';
    if (usAqi <= 200) return 'Unhealthy';
    if (usAqi <= 300) return 'Very Unhealthy';
    return 'Hazardous';
  }

  String get summary {
    if (usAqi <= 50) {
      return 'Air quality is clean with minimal health risk.';
    }
    if (usAqi <= 100) {
      return 'Air quality is acceptable for most outdoor activities.';
    }
    if (usAqi <= 150) {
      return 'Sensitive groups should reduce prolonged outdoor exertion.';
    }
    return 'Consider limiting extended outdoor activity today.';
  }
}

/// Complete domain forecast report for a single [CityLocation].
class WeatherReport {
  const WeatherReport({
    required this.city,
    required this.timezone,
    required this.utcOffsetSeconds,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    this.airQuality,
  });

  final CityLocation city;
  final String timezone;
  final int utcOffsetSeconds;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime fetchedAt;
  final AirQualityData? airQuality;

  DailyForecast get today => daily.first;

  double get todayHighC => daily.isNotEmpty ? daily.first.maxTempC : current.temperatureC;

  double get todayLowC => daily.isNotEmpty ? daily.first.minTempC : current.temperatureC;

  /// Generates an iOS-style concise single-line summary for the hourly card header.
  String get hourlySummaryCaption {
    if (hourly.length < 4) {
      return '${current.condition.label} conditions continuing today.';
    }
    final next12 = hourly.take(12).toList();
    final rainyHour = next12.where((h) => h.precipitationProbability >= 45).firstOrNull;
    if (rainyHour != null) {
      final hh = rainyHour.time.hour.toString().padLeft(2, '0');
      return '${rainyHour.condition.label} likely around $hh:00, with ${rainyHour.precipitationProbability}% chance of precipitation.';
    }
    final peakGusts = current.windGustsKmh.round();
    if (peakGusts >= 25) {
      return '${current.condition.label} conditions with wind gusts up to $peakGusts km/h.';
    }
    return '${current.condition.label} conditions will continue for the next several hours.';
  }

  /// Creates a visual variant of this report with a different weather condition
  /// (used in the Widget Studio to preview how widgets adapt across weather states).
  WeatherReport withSimulatedCondition(int wmoCode, {required bool isDay}) {
    final simCondition = WeatherCondition.fromWmo(wmoCode, isDay: isDay);
    return WeatherReport(
      city: city,
      timezone: timezone,
      utcOffsetSeconds: utcOffsetSeconds,
      current: CurrentWeather(
        temperatureC: current.temperatureC,
        apparentTemperatureC: current.apparentTemperatureC,
        humidityPercent: current.humidityPercent,
        precipitationMm: current.precipitationMm,
        cloudCoverPercent: current.cloudCoverPercent,
        pressureHpa: current.pressureHpa,
        windSpeedKmh: current.windSpeedKmh,
        windDirectionDeg: current.windDirectionDeg,
        windGustsKmh: current.windGustsKmh,
        uvIndex: isDay ? current.uvIndex : 0,
        visibilityMeters: current.visibilityMeters,
        isDay: isDay,
        condition: simCondition,
        observedAt: current.observedAt,
      ),
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt,
      airQuality: airQuality,
    );
  }
}
