import '../../domain/models/city_location.dart';
import '../../domain/models/weather_condition.dart';
import '../../domain/models/weather_data.dart';

/// Raw Open-Meteo `/v1/forecast` API response DTO.
class OpenMeteoForecastResponse {
  const OpenMeteoForecastResponse({
    required this.timezone,
    required this.utcOffsetSeconds,
    required this.current,
    required this.hourly,
    required this.daily,
  });

  final String timezone;
  final int utcOffsetSeconds;
  final OpenMeteoCurrentDto current;
  final OpenMeteoHourlyDto hourly;
  final OpenMeteoDailyDto daily;

  factory OpenMeteoForecastResponse.fromJson(Map<String, dynamic> json) {
    return OpenMeteoForecastResponse(
      timezone: json['timezone'] as String? ?? 'UTC',
      utcOffsetSeconds: (json['utc_offset_seconds'] as num?)?.toInt() ?? 0,
      current: OpenMeteoCurrentDto.fromJson(
        json['current'] as Map<String, dynamic>,
      ),
      hourly: OpenMeteoHourlyDto.fromJson(
        json['hourly'] as Map<String, dynamic>,
      ),
      daily: OpenMeteoDailyDto.fromJson(
        json['daily'] as Map<String, dynamic>,
      ),
    );
  }

  /// Transforms the raw Open-Meteo response into a clean domain [WeatherReport].
  WeatherReport toDomain({
    required CityLocation city,
    AirQualityData? airQuality,
    DateTime? fetchedAt,
  }) {
    final observedAt = DateTime.tryParse(current.time) ?? DateTime.now();

    // Locate the current hour index in the hourly series so the 24-hour strip
    // begins right at "Now" and supplies current UV index & visibility.
    var startIndex = 0;
    for (var i = 0; i < hourly.times.length; i++) {
      final parsed = DateTime.tryParse(hourly.times[i]);
      if (parsed != null &&
          (parsed.year > observedAt.year ||
              parsed.month > observedAt.month ||
              parsed.day > observedAt.day ||
              (parsed.day == observedAt.day &&
                  parsed.hour >= observedAt.hour))) {
        startIndex = i;
        break;
      }
    }

    final currentUv = startIndex < hourly.uvIndices.length
        ? hourly.uvIndices[startIndex]
        : 0.0;
    final currentVisibility = startIndex < hourly.visibilities.length
        ? hourly.visibilities[startIndex]
        : 10000.0;

    final hourlyForecasts = <HourlyForecast>[];
    final maxHourly = (startIndex + 24).clamp(0, hourly.times.length);
    for (var i = startIndex; i < maxHourly; i++) {
      final time = DateTime.tryParse(hourly.times[i]) ?? observedAt;
      final isDay = i < hourly.isDayList.length ? hourly.isDayList[i] == 1 : true;
      final code = i < hourly.weatherCodes.length ? hourly.weatherCodes[i] : 0;
      hourlyForecasts.add(
        HourlyForecast(
          time: time,
          temperatureC: i < hourly.temperatures.length
              ? hourly.temperatures[i]
              : current.temperature2m,
          precipitationProbability: i < hourly.precipitationProbabilities.length
              ? hourly.precipitationProbabilities[i]
              : 0,
          condition: WeatherCondition.fromWmo(code, isDay: isDay),
          isDay: isDay,
          uvIndex: i < hourly.uvIndices.length ? hourly.uvIndices[i] : 0.0,
          visibilityMeters: i < hourly.visibilities.length
              ? hourly.visibilities[i]
              : 10000.0,
        ),
      );
    }

    final dailyForecasts = <DailyForecast>[];
    for (var i = 0; i < daily.times.length; i++) {
      final date = DateTime.tryParse(daily.times[i]) ?? observedAt;
      final code = i < daily.weatherCodes.length ? daily.weatherCodes[i] : 0;
      final sunrise = i < daily.sunrises.length
          ? (DateTime.tryParse(daily.sunrises[i]) ?? date)
          : date;
      final sunset = i < daily.sunsets.length
          ? (DateTime.tryParse(daily.sunsets[i]) ?? date)
          : date;

      dailyForecasts.add(
        DailyForecast(
          date: date,
          minTempC: i < daily.minTemps.length ? daily.minTemps[i] : current.temperature2m,
          maxTempC: i < daily.maxTemps.length ? daily.maxTemps[i] : current.temperature2m,
          condition: WeatherCondition.fromWmo(code, isDay: true),
          precipitationProbabilityMax:
              i < daily.precipitationProbabilitiesMax.length
                  ? daily.precipitationProbabilitiesMax[i]
                  : 0,
          uvIndexMax: i < daily.uvIndexMax.length ? daily.uvIndexMax[i] : 0.0,
          sunrise: sunrise,
          sunset: sunset,
        ),
      );
    }

    final currentIsDay = current.isDay == 1;
    final currentWeather = CurrentWeather(
      temperatureC: current.temperature2m,
      apparentTemperatureC: current.apparentTemperature,
      humidityPercent: current.relativeHumidity2m,
      precipitationMm: current.precipitation,
      cloudCoverPercent: current.cloudCover,
      pressureHpa: current.pressureMsl,
      windSpeedKmh: current.windSpeed10m,
      windDirectionDeg: current.windDirection10m,
      windGustsKmh: current.windGusts10m,
      uvIndex: currentUv,
      visibilityMeters: currentVisibility,
      isDay: currentIsDay,
      condition: WeatherCondition.fromWmo(
        current.weatherCode,
        isDay: currentIsDay,
      ),
      observedAt: observedAt,
    );

    return WeatherReport(
      city: city,
      timezone: timezone,
      utcOffsetSeconds: utcOffsetSeconds,
      current: currentWeather,
      hourly: hourlyForecasts,
      daily: dailyForecasts,
      fetchedAt: fetchedAt ?? DateTime.now(),
      airQuality: airQuality,
    );
  }
}

class OpenMeteoCurrentDto {
  const OpenMeteoCurrentDto({
    required this.time,
    required this.temperature2m,
    required this.relativeHumidity2m,
    required this.apparentTemperature,
    required this.isDay,
    required this.precipitation,
    required this.weatherCode,
    required this.cloudCover,
    required this.pressureMsl,
    required this.windSpeed10m,
    required this.windDirection10m,
    required this.windGusts10m,
  });

  final String time;
  final double temperature2m;
  final int relativeHumidity2m;
  final double apparentTemperature;
  final int isDay;
  final double precipitation;
  final int weatherCode;
  final int cloudCover;
  final double pressureMsl;
  final double windSpeed10m;
  final int windDirection10m;
  final double windGusts10m;

  factory OpenMeteoCurrentDto.fromJson(Map<String, dynamic> json) {
    return OpenMeteoCurrentDto(
      time: json['time'] as String? ?? '',
      temperature2m: (json['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      relativeHumidity2m: (json['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      apparentTemperature:
          (json['apparent_temperature'] as num?)?.toDouble() ?? 0.0,
      isDay: (json['is_day'] as num?)?.toInt() ?? 1,
      precipitation: (json['precipitation'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (json['weather_code'] as num?)?.toInt() ?? 0,
      cloudCover: (json['cloud_cover'] as num?)?.toInt() ?? 0,
      pressureMsl: (json['pressure_msl'] as num?)?.toDouble() ?? 1013.0,
      windSpeed10m: (json['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      windDirection10m: (json['wind_direction_10m'] as num?)?.toInt() ?? 0,
      windGusts10m: (json['wind_gusts_10m'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class OpenMeteoHourlyDto {
  const OpenMeteoHourlyDto({
    required this.times,
    required this.temperatures,
    required this.precipitationProbabilities,
    required this.weatherCodes,
    required this.visibilities,
    required this.uvIndices,
    required this.isDayList,
  });

  final List<String> times;
  final List<double> temperatures;
  final List<int> precipitationProbabilities;
  final List<int> weatherCodes;
  final List<double> visibilities;
  final List<double> uvIndices;
  final List<int> isDayList;

  factory OpenMeteoHourlyDto.fromJson(Map<String, dynamic> json) {
    return OpenMeteoHourlyDto(
      times: _stringList(json['time']),
      temperatures: _doubleList(json['temperature_2m']),
      precipitationProbabilities: _intList(json['precipitation_probability']),
      weatherCodes: _intList(json['weather_code']),
      visibilities: _doubleList(json['visibility']),
      uvIndices: _doubleList(json['uv_index']),
      isDayList: _intList(json['is_day']),
    );
  }
}

class OpenMeteoDailyDto {
  const OpenMeteoDailyDto({
    required this.times,
    required this.weatherCodes,
    required this.maxTemps,
    required this.minTemps,
    required this.sunrises,
    required this.sunsets,
    required this.uvIndexMax,
    required this.precipitationProbabilitiesMax,
  });

  final List<String> times;
  final List<int> weatherCodes;
  final List<double> maxTemps;
  final List<double> minTemps;
  final List<String> sunrises;
  final List<String> sunsets;
  final List<double> uvIndexMax;
  final List<int> precipitationProbabilitiesMax;

  factory OpenMeteoDailyDto.fromJson(Map<String, dynamic> json) {
    return OpenMeteoDailyDto(
      times: _stringList(json['time']),
      weatherCodes: _intList(json['weather_code']),
      maxTemps: _doubleList(json['temperature_2m_max']),
      minTemps: _doubleList(json['temperature_2m_min']),
      sunrises: _stringList(json['sunrise']),
      sunsets: _stringList(json['sunset']),
      uvIndexMax: _doubleList(json['uv_index_max']),
      precipitationProbabilitiesMax:
          _intList(json['precipitation_probability_max']),
    );
  }
}

/// Raw Open-Meteo `/v1/air-quality` response DTO.
class OpenMeteoAirQualityResponse {
  const OpenMeteoAirQualityResponse({
    required this.usAqi,
    required this.pm25,
    required this.pm10,
  });

  final int usAqi;
  final double pm25;
  final double pm10;

  factory OpenMeteoAirQualityResponse.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>? ?? const {};
    return OpenMeteoAirQualityResponse(
      usAqi: (current['us_aqi'] as num?)?.toInt() ?? 0,
      pm25: (current['pm2_5'] as num?)?.toDouble() ?? 0.0,
      pm10: (current['pm10'] as num?)?.toDouble() ?? 0.0,
    );
  }

  AirQualityData toDomain() => AirQualityData(
        usAqi: usAqi,
        pm25: pm25,
        pm10: pm10,
      );
}

List<String> _stringList(Object? value) {
  if (value is! List<dynamic>) return const [];
  return value.map((e) => e?.toString() ?? '').toList();
}

List<double> _doubleList(Object? value) {
  if (value is! List<dynamic>) return const [];
  return value.map((e) => (e as num?)?.toDouble() ?? 0.0).toList();
}

List<int> _intList(Object? value) {
  if (value is! List<dynamic>) return const [];
  return value.map((e) => (e as num?)?.toInt() ?? 0).toList();
}
