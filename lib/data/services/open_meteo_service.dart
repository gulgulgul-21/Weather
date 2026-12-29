import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/city_location.dart';
import '../models/geocoding_response.dart';
import '../models/open_meteo_response.dart';

OpenMeteoForecastResponse _parseForecastResponse(String body) {
  final map = jsonDecode(body) as Map<String, dynamic>;
  return OpenMeteoForecastResponse.fromJson(map);
}

OpenMeteoAirQualityResponse _parseAirQualityResponse(String body) {
  final map = jsonDecode(body) as Map<String, dynamic>;
  return OpenMeteoAirQualityResponse.fromJson(map);
}

GeocodingSearchResponse _parseGeocodingResponse(String body) {
  final map = jsonDecode(body) as Map<String, dynamic>;
  return GeocodingSearchResponse.fromJson(map);
}

/// Stateless HTTP service communicating with the free Open-Meteo APIs:
/// - Forecast API (`api.open-meteo.com`)
/// - Air Quality API (`air-quality-api.open-meteo.com`)
/// - Geocoding API (`geocoding-api.open-meteo.com`)
class OpenMeteoService {
  OpenMeteoService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 12);

  Future<OpenMeteoForecastResponse> fetchForecast({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toStringAsFixed(4),
      'longitude': longitude.toStringAsFixed(4),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,'
          'precipitation,weather_code,cloud_cover,pressure_msl,'
          'wind_speed_10m,wind_direction_10m,wind_gusts_10m',
      'hourly':
          'temperature_2m,precipitation_probability,weather_code,'
          'visibility,uv_index,is_day',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'sunrise,sunset,uv_index_max,precipitation_probability_max',
      'timezone': 'auto',
      'forecast_days': '10',
    });

    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw OpenMeteoException(
        'Failed to fetch forecast (HTTP ${response.statusCode}).',
      );
    }

    return compute(_parseForecastResponse, response.body);
  }

  Future<OpenMeteoAirQualityResponse?> fetchAirQuality({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
      'latitude': latitude.toStringAsFixed(4),
      'longitude': longitude.toStringAsFixed(4),
      'current': 'us_aqi,pm2_5,pm10',
      'timezone': 'auto',
    });

    try {
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      return await compute(_parseAirQualityResponse, response.body);
    } catch (_) {
      // Air quality is supplementary; gracefully degrade if unavailable.
      return null;
    }
  }

  Future<List<CityLocation>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': trimmed,
      'count': '8',
      'language': 'en',
      'format': 'json',
    });

    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw OpenMeteoException(
        'City search failed (HTTP ${response.statusCode}).',
      );
    }

    final parsed = await compute(_parseGeocodingResponse, response.body);
    return parsed.results;
  }
}

class OpenMeteoException implements Exception {
  const OpenMeteoException(this.message);

  final String message;

  @override
  String toString() => 'OpenMeteoException: $message';
}
