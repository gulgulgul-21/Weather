/// Represents a saved or searched geographic city.
class CityLocation {
  const CityLocation({
    required this.id,
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.admin1,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final String? admin1;
  final bool isPrimary;

  String get subtitle {
    if (admin1 != null && admin1!.isNotEmpty && admin1 != name) {
      return '$admin1, $country';
    }
    return country;
  }

  CityLocation copyWith({
    String? id,
    String? name,
    String? country,
    double? latitude,
    double? longitude,
    String? admin1,
    bool? isPrimary,
  }) {
    return CityLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      admin1: admin1 ?? this.admin1,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  factory CityLocation.fromJson(Map<String, dynamic> json) {
    return CityLocation(
      id: json['id'] as String,
      name: json['name'] as String,
      country: json['country'] as String? ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      admin1: json['admin1'] as String?,
      isPrimary: json['isPrimary'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'admin1': admin1,
      'isPrimary': isPrimary,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CityLocation && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  /// Curated initial cities so the app opens immediately with rich live forecasts.
  static const List<CityLocation> defaultCities = [
    CityLocation(
      id: 'bangkok-th',
      name: 'Bangkok',
      country: 'Thailand',
      admin1: 'Bangkok',
      latitude: 13.7563,
      longitude: 100.5018,
      isPrimary: true,
    ),
    CityLocation(
      id: 'chiang-mai-th',
      name: 'Chiang Mai',
      country: 'Thailand',
      admin1: 'Chiang Mai',
      latitude: 18.7883,
      longitude: 98.9853,
    ),
    CityLocation(
      id: 'tokyo-jp',
      name: 'Tokyo',
      country: 'Japan',
      admin1: 'Tokyo',
      latitude: 35.6762,
      longitude: 139.6503,
    ),
    CityLocation(
      id: 'san-francisco-us',
      name: 'San Francisco',
      country: 'United States',
      admin1: 'California',
      latitude: 37.7749,
      longitude: -122.4194,
    ),
  ];
}
