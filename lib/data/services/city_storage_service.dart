import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/city_location.dart';
import '../../domain/models/temperature_unit.dart';

/// Persists saved city list and preferred temperature unit locally.
class CityStorageService {
  CityStorageService({this._preferences});

  static const String _citiesKey = 'skyline_saved_cities_v1';
  static const String _unitKey = 'skyline_temperature_unit_v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<List<CityLocation>> loadCities() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_citiesKey);
    if (raw == null || raw.isEmpty) {
      return List<CityLocation>.from(CityLocation.defaultCities);
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final cities = decoded
          .whereType<Map<String, dynamic>>()
          .map(CityLocation.fromJson)
          .toList();
      if (cities.isEmpty) {
        return List<CityLocation>.from(CityLocation.defaultCities);
      }
      return cities;
    } catch (_) {
      return List<CityLocation>.from(CityLocation.defaultCities);
    }
  }

  Future<void> saveCities(List<CityLocation> cities) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(cities.map((c) => c.toJson()).toList());
    await prefs.setString(_citiesKey, encoded);
  }

  Future<TemperatureUnit> loadTemperatureUnit() async {
    final prefs = await _getPrefs();
    return TemperatureUnit.fromStorage(prefs.getString(_unitKey));
  }

  Future<void> saveTemperatureUnit(TemperatureUnit unit) async {
    final prefs = await _getPrefs();
    await prefs.setString(_unitKey, unit.storageValue);
  }
}
