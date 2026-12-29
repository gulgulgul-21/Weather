import 'dart:convert';

import 'package:intl/intl.dart';

import 'temperature_unit.dart';
import 'weather_data.dart';

/// Compact hourly slot serialized for native iOS WidgetKit and Android AppWidgets.
class WidgetHourlyItem {
  const WidgetHourlyItem({
    required this.label,
    required this.temp,
    required this.sfSymbol,
    required this.emoji,
    required this.precipProb,
  });

  final String label;
  final int temp;
  final String sfSymbol;
  final String emoji;
  final int precipProb;

  Map<String, dynamic> toJson() => {
        'label': label,
        'temp': temp,
        'sfSymbol': sfSymbol,
        'emoji': emoji,
        'precipProb': precipProb,
      };
}

/// Compact daily row serialized for the Large (4x4) native widgets.
class WidgetDailyItem {
  const WidgetDailyItem({
    required this.day,
    required this.low,
    required this.high,
    required this.sfSymbol,
    required this.emoji,
    required this.precipProb,
  });

  final String day;
  final int low;
  final int high;
  final String sfSymbol;
  final String emoji;
  final int precipProb;

  Map<String, dynamic> toJson() => {
        'day': day,
        'low': low,
        'high': high,
        'sfSymbol': sfSymbol,
        'emoji': emoji,
        'precipProb': precipProb,
      };
}

/// Complete, pre-formatted weather payload pushed into native App Group / SharedPreferences
/// storage so iOS WidgetKit (Small, Medium, Large, Lock Screen) and Android AppWidgets
/// can render immediately with zero network overhead.
class WidgetWeatherSnapshot {
  const WidgetWeatherSnapshot({
    required this.cityName,
    required this.temperature,
    required this.highTemp,
    required this.lowTemp,
    required this.feelsLike,
    required this.conditionLabel,
    required this.shortCondition,
    required this.sfSymbol,
    required this.emoji,
    required this.themeKey,
    required this.isDay,
    required this.unitSymbol,
    required this.uvIndex,
    required this.aqi,
    required this.humidity,
    required this.hourly,
    required this.daily,
    required this.updatedAtIso,
  });

  final String cityName;
  final int temperature;
  final int highTemp;
  final int lowTemp;
  final int feelsLike;
  final String conditionLabel;
  final String shortCondition;
  final String sfSymbol;
  final String emoji;
  final String themeKey;
  final bool isDay;
  final String unitSymbol;
  final int uvIndex;
  final int aqi;
  final int humidity;
  final List<WidgetHourlyItem> hourly;
  final List<WidgetDailyItem> daily;
  final String updatedAtIso;

  factory WidgetWeatherSnapshot.fromReport(
    WeatherReport report,
    TemperatureUnit unit,
  ) {
    final hourlyItems = <WidgetHourlyItem>[];
    for (var i = 0; i < report.hourly.length && i < 6; i++) {
      final slot = report.hourly[i];
      hourlyItems.add(
        WidgetHourlyItem(
          label: i == 0 ? 'Now' : DateFormat('HH').format(slot.time),
          temp: unit.convert(slot.temperatureC).round(),
          sfSymbol: slot.condition.sfSymbol,
          emoji: slot.condition.emoji,
          precipProb: slot.precipitationProbability,
        ),
      );
    }

    final dailyItems = <WidgetDailyItem>[];
    for (var i = 0; i < report.daily.length && i < 5; i++) {
      final day = report.daily[i];
      dailyItems.add(
        WidgetDailyItem(
          day: i == 0 ? 'Today' : DateFormat('EEE').format(day.date),
          low: unit.convert(day.minTempC).round(),
          high: unit.convert(day.maxTempC).round(),
          sfSymbol: day.condition.sfSymbol,
          emoji: day.condition.emoji,
          precipProb: day.precipitationProbabilityMax,
        ),
      );
    }

    return WidgetWeatherSnapshot(
      cityName: report.city.name,
      temperature: unit.convert(report.current.temperatureC).round(),
      highTemp: unit.convert(report.todayHighC).round(),
      lowTemp: unit.convert(report.todayLowC).round(),
      feelsLike: unit.convert(report.current.apparentTemperatureC).round(),
      conditionLabel: report.current.condition.label,
      shortCondition: report.current.condition.shortLabel,
      sfSymbol: report.current.condition.sfSymbol,
      emoji: report.current.condition.emoji,
      themeKey: report.current.condition.themeKey,
      isDay: report.current.isDay,
      unitSymbol: unit.symbol,
      uvIndex: report.current.uvIndex.round(),
      aqi: report.airQuality?.usAqi ?? 0,
      humidity: report.current.humidityPercent,
      hourly: hourlyItems,
      daily: dailyItems,
      updatedAtIso: report.fetchedAt.toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() => {
        'cityName': cityName,
        'temperature': temperature,
        'highTemp': highTemp,
        'lowTemp': lowTemp,
        'feelsLike': feelsLike,
        'conditionLabel': conditionLabel,
        'shortCondition': shortCondition,
        'sfSymbol': sfSymbol,
        'emoji': emoji,
        'themeKey': themeKey,
        'isDay': isDay,
        'unitSymbol': unitSymbol,
        'uvIndex': uvIndex,
        'aqi': aqi,
        'humidity': humidity,
        'hourly': hourly.map((e) => e.toJson()).toList(),
        'daily': daily.map((e) => e.toJson()).toList(),
        'updatedAtIso': updatedAtIso,
      };

  String toJsonString() => jsonEncode(toJson());
}
