import '../../domain/models/city_location.dart';
import '../../domain/models/weather_data.dart';
import '../models/open_meteo_response.dart';
import '../services/open_meteo_service.dart';

/// Single source of truth for weather forecasts and city lookup, combining
/// Open-Meteo forecast and air quality endpoints with short-lived caching.
class WeatherRepository {
  WeatherRepository({required OpenMeteoService openMeteoService})
      : _service = openMeteoService;

  final OpenMeteoService _service;
  final Map<String, WeatherReport> _cache = {};

  static const Duration _cacheTtl = Duration(minutes: 10);

  WeatherReport? getCachedWeather(String cityId) => _cache[cityId];

  Future<WeatherReport> fetchWeather(
    CityLocation city, {
    bool forceRefresh = false,
  }) async {
    final cached = _cache[city.id];
    if (!forceRefresh &&
        cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl) {
      return cached;
    }

    final forecastFuture = _service.fetchForecast(
      latitude: city.latitude,
      longitude: city.longitude,
    );
    final airQualityFuture = _service.fetchAirQuality(
      latitude: city.latitude,
      longitude: city.longitude,
    );

    final results = await Future.wait<Object?>([
      forecastFuture,
      airQualityFuture,
    ]);

    final forecast = results[0]! as OpenMeteoForecastResponse;
    final airQuality = results[1] as OpenMeteoAirQualityResponse?;

    final report = forecast.toDomain(
      city: city,
      airQuality: airQuality?.toDomain(),
      fetchedAt: DateTime.now(),
    );
    _cache[city.id] = report;
    return report;
  }

  Future<List<CityLocation>> searchCities(String query) {
    return _service.searchCities(query);
  }
}
