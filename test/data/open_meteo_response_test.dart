import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:skyline_weather/data/models/geocoding_response.dart';
import 'package:skyline_weather/data/models/open_meteo_response.dart';
import 'package:skyline_weather/domain/models/city_location.dart';
import 'package:skyline_weather/domain/models/temperature_unit.dart';
import 'package:skyline_weather/domain/models/weather_condition.dart';
import 'package:skyline_weather/domain/models/widget_snapshot.dart';

void main() {
  group('OpenMeteoForecastResponse & WidgetWeatherSnapshot', () {
    test('parses forecast + air quality and serializes native widget payload', () {
      final forecastJson = <String, dynamic>{
        'timezone': 'Asia/Bangkok',
        'utc_offset_seconds': 25200,
        'current': {
          'time': '2026-12-29T10:45',
          'temperature_2m': 30.2,
          'relative_humidity_2m': 55,
          'apparent_temperature': 33.4,
          'is_day': 1,
          'precipitation': 0.0,
          'weather_code': 1,
          'cloud_cover': 22,
          'pressure_msl': 1015.4,
          'wind_speed_10m': 11.2,
          'wind_direction_10m': 135,
          'wind_gusts_10m': 20.5,
        },
        'hourly': {
          'time': [
            '2026-12-29T10:00',
            '2026-12-29T11:00',
            '2026-12-29T12:00',
            '2026-12-29T13:00',
            '2026-12-29T14:00',
            '2026-12-29T15:00',
            '2026-12-29T16:00',
          ],
          'temperature_2m': [30.2, 31.0, 32.1, 33.4, 33.8, 32.5, 31.2],
          'precipitation_probability': [5, 10, 15, 20, 45, 30, 10],
          'weather_code': [1, 1, 2, 2, 61, 2, 1],
          'visibility': [16000.0, 16000.0, 15000.0, 14000.0, 9000.0, 14000.0, 15000.0],
          'uv_index': [6.2, 7.8, 8.9, 8.2, 6.1, 3.8, 1.5],
          'is_day': [1, 1, 1, 1, 1, 1, 1],
        },
        'daily': {
          'time': [
            '2026-12-29',
            '2026-12-30',
            '2026-12-31',
            '2027-01-01',
            '2027-01-02',
          ],
          'weather_code': [1, 2, 61, 3, 0],
          'temperature_2m_max': [34.0, 33.2, 31.5, 32.0, 33.8],
          'temperature_2m_min': [25.0, 24.5, 24.0, 24.8, 25.2],
          'sunrise': [
            '2026-12-29T06:40',
            '2026-12-30T06:40',
            '2026-12-31T06:41',
            '2027-01-01T06:41',
            '2027-01-02T06:42',
          ],
          'sunset': [
            '2026-12-29T17:58',
            '2026-12-30T17:58',
            '2026-12-31T17:59',
            '2027-01-01T17:59',
            '2027-01-02T18:00',
          ],
          'uv_index_max': [8.9, 8.5, 6.0, 7.2, 9.1],
          'precipitation_probability_max': [45, 20, 70, 30, 5],
        },
      };

      final aqiJson = <String, dynamic>{
        'current': {
          'us_aqi': 68,
          'pm2_5': 20.4,
          'pm10': 25.1,
        },
      };

      final forecastDto = OpenMeteoForecastResponse.fromJson(forecastJson);
      final aqiDto = OpenMeteoAirQualityResponse.fromJson(aqiJson);
      final city = CityLocation.defaultCities.first;

      final report = forecastDto.toDomain(
        city: city,
        airQuality: aqiDto.toDomain(),
        fetchedAt: DateTime(2026, 12, 29, 10, 45),
      );

      expect(report.city.name, 'Bangkok');
      expect(report.current.temperatureC, closeTo(30.2, 0.01));
      expect(report.current.condition.label, 'Mostly Clear');
      expect(report.current.condition.sfSymbol, 'sun.max.fill');
      expect(report.current.windCompass, 'SE');
      expect(report.airQuality?.usAqi, 68);
      expect(report.airQuality?.category, 'Moderate');
      expect(report.hourly.length, 7);
      expect(report.daily.length, 5);

      final snapshot = WidgetWeatherSnapshot.fromReport(
        report,
        TemperatureUnit.celsius,
      );
      final decoded = jsonDecode(snapshot.toJsonString()) as Map<String, dynamic>;

      expect(decoded['cityName'], 'Bangkok');
      expect(decoded['temperature'], 30);
      expect(decoded['highTemp'], 34);
      expect(decoded['lowTemp'], 25);
      expect(decoded['sfSymbol'], 'sun.max.fill');
      expect(decoded['themeKey'], 'clear_day');
      expect((decoded['hourly'] as List<dynamic>).length, 6);
      expect((decoded['daily'] as List<dynamic>).length, 5);
    });

    test('parses Open-Meteo geocoding results cleanly', () {
      final response = GeocodingSearchResponse.fromJson({
        'results': [
          {
            'id': 1850147,
            'name': 'Tokyo',
            'latitude': 35.6895,
            'longitude': 139.69171,
            'country': 'Japan',
            'admin1': 'Tokyo',
          },
        ],
      });

      expect(response.results, hasLength(1));
      expect(response.results.first.name, 'Tokyo');
      expect(response.results.first.country, 'Japan');
      expect(response.results.first.subtitle, 'Japan');
    });
  });

  group('TemperatureUnit & WeatherCondition', () {
    test('converts Celsius to Fahrenheit accurately', () {
      expect(TemperatureUnit.celsius.format(0), '0°');
      expect(TemperatureUnit.fahrenheit.format(0), '32°');
      expect(TemperatureUnit.fahrenheit.format(30), '86°');
      expect(TemperatureUnit.celsius.formatWindSpeed(20), '20 km/h');
      expect(TemperatureUnit.fahrenheit.formatWindSpeed(16.09), '10 mph');
    });

    test('maps night clear and storm WMO codes to distinct iOS SF Symbols', () {
      final clearNight = WeatherCondition.fromWmo(0, isDay: false);
      expect(clearNight.sfSymbol, 'moon.stars.fill');
      expect(clearNight.themeKey, 'clear_night');

      final storm = WeatherCondition.fromWmo(95, isDay: true);
      expect(storm.sfSymbol, 'cloud.bolt.rain.fill');
      expect(storm.themeKey, 'storm');
      expect(storm.kind, WeatherKind.thunderstorm);
    });
  });
}
