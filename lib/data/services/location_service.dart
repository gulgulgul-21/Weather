import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/city_location.dart';

/// Status of the last foreground-only GPS lookup.
enum LocationSyncStatus {
  idle,
  updated,
  unchanged,
  throttled,
  permissionDenied,
  serviceDisabled,
  unavailable,
}

/// Result returned from a one-shot foreground GPS check.
class LocationUpdateResult {
  const LocationUpdateResult({
    required this.status,
    this.location,
    this.didMoveSignificantly = false,
  });

  final LocationSyncStatus status;
  final CityLocation? location;
  final bool didMoveSignificantly;
}

/// Battery- and data-conscious GPS location service:
/// - **Foreground-only, one-shot**: runs strictly when the app starts or
///   resumes into the foreground (never streams GPS or tracks in background).
/// - **Low-power accuracy**: requests coarse/city-level accuracy (~500m–3km),
///   avoiding high-drain satellite locks while remaining ideal for weather.
/// - **Cooldown + distance gate**: skips automatic re-checks within 15 minutes
///   and skips reverse-geocoding / weather re-fetches if moved less than 2 km.
class LocationService {
  LocationService({
    http.Client? httpClient,
    this.minAutoRefreshInterval = const Duration(minutes: 15),
    this.minSignificantDistanceMeters = 2000.0,
  }) : _httpClient = httpClient ?? http.Client();

  static const String currentLocationCityId = 'current-location';

  final http.Client _httpClient;
  final Duration minAutoRefreshInterval;
  final double minSignificantDistanceMeters;

  DateTime? _lastCheckAt;
  double? _lastLatitude;
  double? _lastLongitude;
  CityLocation? _lastResolvedCity;
  bool _permissionAskedThisSession = false;

  DateTime? get lastCheckAt => _lastCheckAt;

  /// Performs a single, low-power foreground location check.
  ///
  /// When [force] is `false` (automatic app launch / resume), respects the
  /// [minAutoRefreshInterval] cooldown and avoids re-prompting if permission
  /// was already denied in this session.
  Future<LocationUpdateResult> fetchForegroundLocation({
    bool force = false,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();

    if (!force &&
        _lastCheckAt != null &&
        timestamp.difference(_lastCheckAt!) < minAutoRefreshInterval) {
      return LocationUpdateResult(
        status: LocationSyncStatus.throttled,
        location: _lastResolvedCity,
      );
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _lastCheckAt = timestamp;
        return const LocationUpdateResult(
          status: LocationSyncStatus.serviceDisabled,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!force && _permissionAskedThisSession) {
          return const LocationUpdateResult(
            status: LocationSyncStatus.permissionDenied,
          );
        }
        _permissionAskedThisSession = true;
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _lastCheckAt = timestamp;
        return const LocationUpdateResult(
          status: LocationSyncStatus.permissionDenied,
        );
      }

      final position = await _acquireLowPowerPosition(timestamp);
      if (position == null) {
        _lastCheckAt = timestamp;
        return const LocationUpdateResult(
          status: LocationSyncStatus.unavailable,
        );
      }

      _lastCheckAt = timestamp;

      // Skip reverse geocoding & extra network requests when the user stayed
      // within 2 km of the previous fix.
      if (!force &&
          _lastLatitude != null &&
          _lastLongitude != null &&
          _lastResolvedCity != null) {
        final movedMeters = Geolocator.distanceBetween(
          _lastLatitude!,
          _lastLongitude!,
          position.latitude,
          position.longitude,
        );
        if (movedMeters < minSignificantDistanceMeters) {
          return LocationUpdateResult(
            status: LocationSyncStatus.unchanged,
            location: _lastResolvedCity,
            didMoveSignificantly: false,
          );
        }
      }

      _lastLatitude = position.latitude;
      _lastLongitude = position.longitude;

      final city = await _reverseGeocode(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      _lastResolvedCity = city;

      return LocationUpdateResult(
        status: LocationSyncStatus.updated,
        location: city,
        didMoveSignificantly: true,
      );
    } catch (_) {
      return const LocationUpdateResult(
        status: LocationSyncStatus.unavailable,
      );
    }
  }

  Future<Position?> _acquireLowPowerPosition(DateTime now) async {
    // 1. Reuse OS cached position if recent (< 15 min) to avoid waking GPS radio.
    if (!kIsWeb) {
      try {
        final lastKnown = await Geolocator.getLastKnownPosition();
        if (lastKnown != null &&
            now.difference(lastKnown.timestamp).abs() < minAutoRefreshInterval) {
          return lastKnown;
        }
      } catch (_) {
        // Fall through to one-shot low-power fix.
      }
    }

    // 2. Single-shot coarse/low-accuracy fix with a short timeout.
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 8),
      ),
    );
  }

  /// Resolves coordinates to a readable English city name via OpenStreetMap
  /// Nominatim (`zoom=10`), falling back cleanly to `My Location` if offline.
  Future<CityLocation> _reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': latitude.toStringAsFixed(4),
        'lon': longitude.toStringAsFixed(4),
        'zoom': '10',
        'accept-language': 'en',
      });

      final response = await _httpClient
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'WeatherFlutterApp/1.0',
            },
          )
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final address = json['address'] as Map<String, dynamic>? ?? const {};

        final resolvedName = _firstNonEmpty([
          address['city'] as String?,
          address['town'] as String?,
          address['municipality'] as String?,
          address['village'] as String?,
          address['state_district'] as String?,
          address['state'] as String?,
          json['name'] as String?,
        ]);

        final country = address['country'] as String? ?? '';
        final admin1 = address['state'] as String?;

        return CityLocation(
          id: currentLocationCityId,
          name: resolvedName ?? 'My Location',
          country: country,
          admin1: admin1,
          latitude: latitude,
          longitude: longitude,
          isPrimary: true,
        );
      }
    } catch (_) {
      // Gracefully fall back to generic current location label.
    }

    return CityLocation(
      id: currentLocationCityId,
      name: 'My Location',
      country: 'Current Location',
      latitude: latitude,
      longitude: longitude,
      isPrimary: true,
    );
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final value in candidates) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}
