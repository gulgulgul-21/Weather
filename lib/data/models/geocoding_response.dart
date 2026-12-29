import '../../domain/models/city_location.dart';

/// Raw Open-Meteo Geocoding API search response DTO.
class GeocodingSearchResponse {
  const GeocodingSearchResponse({required this.results});

  final List<CityLocation> results;

  factory GeocodingSearchResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['results'];
    if (rawList is! List<dynamic>) {
      return const GeocodingSearchResponse(results: []);
    }

    final cities = <CityLocation>[];
    for (final item in rawList) {
      if (item is! Map<String, dynamic>) continue;
      final id = item['id']?.toString() ??
          '${item['latitude']}_${item['longitude']}';
      final name = item['name'] as String?;
      final lat = (item['latitude'] as num?)?.toDouble();
      final lon = (item['longitude'] as num?)?.toDouble();
      if (name == null || lat == null || lon == null) continue;

      cities.add(
        CityLocation(
          id: 'geo-$id',
          name: name,
          country: item['country'] as String? ?? '',
          admin1: item['admin1'] as String?,
          latitude: lat,
          longitude: lon,
        ),
      );
    }

    return GeocodingSearchResponse(results: cities);
  }
}
