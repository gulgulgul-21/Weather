import 'package:flutter/foundation.dart';

import '../../../../data/repositories/weather_repository.dart';
import '../../../../data/services/city_storage_service.dart';
import '../../../../data/services/home_widget_service.dart';
import '../../../../data/services/location_service.dart';
import '../../../../domain/models/city_location.dart';
import '../../../../domain/models/temperature_unit.dart';
import '../../../../domain/models/weather_data.dart';

/// MVVM ViewModel owning saved cities, foreground-only GPS updates, live
/// Open-Meteo forecasts, search state, temperature units, and native widget sync.
class WeatherViewModel extends ChangeNotifier {
  WeatherViewModel({
    required this._weatherRepository,
    required this._cityStorageService,
    required this._homeWidgetService,
    LocationService? locationService,
  })  : _locationService = locationService ?? LocationService();

  final WeatherRepository _weatherRepository;
  final CityStorageService _cityStorageService;
  final HomeWidgetService _homeWidgetService;
  final LocationService _locationService;

  List<CityLocation> _cities = List<CityLocation>.from(
    CityLocation.defaultCities,
  );
  List<CityLocation> get cities => List.unmodifiable(_cities);

  int _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;

  CityLocation get activeCity =>
      _cities[_selectedIndex.clamp(0, _cities.length - 1)];

  TemperatureUnit _unit = TemperatureUnit.celsius;
  TemperatureUnit get unit => _unit;

  final Map<String, WeatherReport> _reports = {};
  final Set<String> _loadingCityIds = {};
  final Map<String, String> _errors = {};

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  bool _isUpdatingLocation = false;
  bool get isUpdatingLocation => _isUpdatingLocation;

  LocationSyncStatus _locationStatus = LocationSyncStatus.idle;
  LocationSyncStatus get locationStatus => _locationStatus;

  List<CityLocation> _searchResults = const [];
  List<CityLocation> get searchResults => List.unmodifiable(_searchResults);

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  String? _searchError;
  String? get searchError => _searchError;

  WidgetSyncResult? _lastWidgetSync;
  WidgetSyncResult? get lastWidgetSync => _lastWidgetSync;

  bool _isSyncingWidget = false;
  bool get isSyncingWidget => _isSyncingWidget;

  WeatherReport? reportFor(String cityId) => _reports[cityId];

  WeatherReport? get activeReport => _reports[activeCity.id];

  bool isLoadingCity(String cityId) => _loadingCityIds.contains(cityId);

  String? errorForCity(String cityId) => _errors[cityId];

  /// Loads saved preferences, performs a single low-power foreground GPS check,
  /// and fetches live weather for saved cities.
  Future<void> initialize() async {
    if (_isInitialized) return;

    _cities = await _cityStorageService.loadCities();
    _unit = await _cityStorageService.loadTemperatureUnit();
    _selectedIndex = 0;
    _isInitialized = true;
    notifyListeners();

    await _homeWidgetService.initialize();

    // Fetch current active city immediately so UI paints without waiting for GPS.
    await loadCityWeather(activeCity, syncWidgetIfActive: true);

    // Run one-shot foreground GPS check (throttled & low-power) + warm other cities.
    await Future.wait([
      refreshGpsLocationOnAppActive(force: false),
      ..._cities
          .where((c) => c.id != activeCity.id)
          .map((c) => loadCityWeather(c)),
    ]);
  }

  /// Called strictly when the app opens or resumes into the foreground.
  /// Never runs in the background; respects [LocationService] cooldown & 2 km gate.
  Future<void> refreshGpsLocationOnAppActive({bool force = false}) async {
    if (_isUpdatingLocation) return;

    _isUpdatingLocation = true;
    notifyListeners();

    try {
      final result = await _locationService.fetchForegroundLocation(
        force: force,
      );
      _locationStatus = result.status;

      final resolved = result.location;
      if (result.status == LocationSyncStatus.updated && resolved != null) {
        final updatedCities = _upsertPrimaryGpsCity(resolved);
        _cities = updatedCities;
        notifyListeners();
        await _cityStorageService.saveCities(_cities);

        // Fetch fresh weather only when coordinates changed significantly or forced.
        await loadCityWeather(
          resolved,
          forceRefresh: force || result.didMoveSignificantly,
          syncWidgetIfActive: _selectedIndex == 0,
        );
      } else if (force && resolved != null) {
        await loadCityWeather(
          resolved,
          forceRefresh: true,
          syncWidgetIfActive: _selectedIndex == 0,
        );
      }
    } finally {
      _isUpdatingLocation = false;
      notifyListeners();
    }
  }

  List<CityLocation> _upsertPrimaryGpsCity(CityLocation gpsCity) {
    final normalizedGps = gpsCity.copyWith(
      id: LocationService.currentLocationCityId,
      isPrimary: true,
    );

    final others = <CityLocation>[];
    for (final existing in _cities) {
      if (existing.id == LocationService.currentLocationCityId) continue;
      // Avoid duplicating a default city if the user is physically located in it.
      if (existing.isPrimary &&
          existing.name.toLowerCase() == normalizedGps.name.toLowerCase()) {
        continue;
      }
      others.add(existing.copyWith(isPrimary: false));
    }

    return [normalizedGps, ...others];
  }

  Future<void> loadCityWeather(
    CityLocation city, {
    bool forceRefresh = false,
    bool syncWidgetIfActive = false,
  }) async {
    _loadingCityIds.add(city.id);
    _errors.remove(city.id);
    notifyListeners();

    try {
      final report = await _weatherRepository.fetchWeather(
        city,
        forceRefresh: forceRefresh,
      );
      _reports[city.id] = report;
      if (syncWidgetIfActive || city.id == activeCity.id) {
        await _syncActiveWidget(report);
      }
    } catch (_) {
      _errors[city.id] = 'Unable to load weather right now. Pull to retry.';
    } finally {
      _loadingCityIds.remove(city.id);
      notifyListeners();
    }
  }

  Future<void> refreshActiveCity() async {
    if (activeCity.id == LocationService.currentLocationCityId ||
        activeCity.isPrimary) {
      await refreshGpsLocationOnAppActive(force: true);
    }
    await loadCityWeather(
      activeCity,
      forceRefresh: true,
      syncWidgetIfActive: true,
    );
  }

  Future<void> refreshAllCities() async {
    await Future.wait(
      _cities.map(
        (city) => loadCityWeather(
          city,
          forceRefresh: true,
          syncWidgetIfActive: city.id == activeCity.id,
        ),
      ),
    );
  }

  void selectCityIndex(int index) {
    if (index < 0 || index >= _cities.length || index == _selectedIndex) return;
    _selectedIndex = index;
    notifyListeners();

    final city = _cities[index];
    final existing = _reports[city.id];
    if (existing == null) {
      loadCityWeather(city, syncWidgetIfActive: true);
    } else {
      _syncActiveWidget(existing);
    }
  }

  Future<void> setTemperatureUnit(TemperatureUnit newUnit) async {
    if (_unit == newUnit) return;
    _unit = newUnit;
    notifyListeners();
    await _cityStorageService.saveTemperatureUnit(newUnit);

    final report = activeReport;
    if (report != null) {
      await _syncActiveWidget(report);
    }
  }

  Future<void> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      _searchResults = const [];
      _searchError = null;
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      _searchResults = await _weatherRepository.searchCities(trimmed);
    } catch (_) {
      _searchResults = const [];
      _searchError = 'Could not search cities. Check your internet connection.';
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = const [];
    _searchError = null;
    _isSearching = false;
    notifyListeners();
  }

  Future<int> addCity(CityLocation city) async {
    final existingIdx = _cities.indexWhere(
      (c) =>
          c.id == city.id ||
          (c.name.toLowerCase() == city.name.toLowerCase() &&
              c.country.toLowerCase() == city.country.toLowerCase()),
    );
    if (existingIdx != -1) {
      selectCityIndex(existingIdx);
      return existingIdx;
    }

    _cities = [..._cities, city];
    final newIndex = _cities.length - 1;
    _selectedIndex = newIndex;
    notifyListeners();

    await _cityStorageService.saveCities(_cities);
    await loadCityWeather(city, syncWidgetIfActive: true);
    return newIndex;
  }

  Future<void> removeCity(CityLocation city) async {
    if (_cities.length <= 1) return;
    final removeIdx = _cities.indexOf(city);
    if (removeIdx == -1) return;

    _cities = _cities.where((c) => c.id != city.id).toList();
    _reports.remove(city.id);
    _errors.remove(city.id);

    if (_selectedIndex >= _cities.length) {
      _selectedIndex = _cities.length - 1;
    }
    notifyListeners();

    await _cityStorageService.saveCities(_cities);
    final report = activeReport;
    if (report != null) {
      await _syncActiveWidget(report);
    }
  }

  /// Explicitly triggers a native widget sync (e.g., from the Widget Studio button).
  Future<WidgetSyncResult?> syncCurrentCityToWidgets() async {
    final report = activeReport;
    if (report == null) return null;
    return _syncActiveWidget(report);
  }

  Future<WidgetSyncResult> _syncActiveWidget(WeatherReport report) async {
    _isSyncingWidget = true;
    notifyListeners();

    try {
      final result = await _homeWidgetService.syncWeather(
        report: report,
        unit: _unit,
      );
      _lastWidgetSync = result;
      return result;
    } finally {
      _isSyncingWidget = false;
      notifyListeners();
    }
  }
}
