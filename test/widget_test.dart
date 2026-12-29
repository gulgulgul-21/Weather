import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skyline_weather/data/models/open_meteo_response.dart';
import 'package:skyline_weather/data/repositories/weather_repository.dart';
import 'package:skyline_weather/data/services/city_storage_service.dart';
import 'package:skyline_weather/data/services/home_widget_service.dart';
import 'package:skyline_weather/data/services/location_service.dart';
import 'package:skyline_weather/data/services/open_meteo_service.dart';
import 'package:skyline_weather/domain/models/city_location.dart';
import 'package:skyline_weather/main.dart';
import 'package:skyline_weather/ui/features/weather/view_models/weather_view_model.dart';

class _FakeOpenMeteoService extends OpenMeteoService {
  @override
  Future<OpenMeteoForecastResponse> fetchForecast({
    required double latitude,
    required double longitude,
  }) async {
    return OpenMeteoForecastResponse.fromJson({
      'timezone': 'Asia/Bangkok',
      'utc_offset_seconds': 25200,
      'current': {
        'time': '2026-12-29T10:30',
        'temperature_2m': 30.0,
        'relative_humidity_2m': 52,
        'apparent_temperature': 32.0,
        'is_day': 1,
        'precipitation': 0.0,
        'weather_code': 1,
        'cloud_cover': 18,
        'pressure_msl': 1016.0,
        'wind_speed_10m': 12.0,
        'wind_direction_10m': 90,
        'wind_gusts_10m': 21.0,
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
        'temperature_2m': [30.0, 31.0, 32.0, 33.0, 34.0, 32.0, 31.0],
        'precipitation_probability': [5, 10, 15, 25, 30, 15, 5],
        'weather_code': [1, 1, 2, 2, 3, 2, 1],
        'visibility': [16000.0, 16000.0, 15000.0, 14000.0, 14000.0, 15000.0, 16000.0],
        'uv_index': [6.0, 7.0, 8.0, 8.0, 6.0, 4.0, 2.0],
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
        'weather_code': [1, 2, 61, 2, 0],
        'temperature_2m_max': [34.0, 33.0, 31.0, 32.0, 34.0],
        'temperature_2m_min': [25.0, 24.0, 24.0, 25.0, 25.0],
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
        'uv_index_max': [8.0, 7.5, 6.0, 7.0, 8.5],
        'precipitation_probability_max': [30, 15, 65, 20, 5],
      },
    });
  }

  @override
  Future<OpenMeteoAirQualityResponse?> fetchAirQuality({
    required double latitude,
    required double longitude,
  }) async {
    return const OpenMeteoAirQualityResponse(
      usAqi: 42,
      pm25: 10.5,
      pm10: 15.2,
    );
  }

  @override
  Future<List<CityLocation>> searchCities(String query) async {
    return const [
      CityLocation(
        id: 'geo-london',
        name: 'London',
        country: 'United Kingdom',
        admin1: 'England',
        latitude: 51.5074,
        longitude: -0.1278,
      ),
    ];
  }
}

class _FakeLocationService extends LocationService {
  int callCount = 0;

  @override
  Future<LocationUpdateResult> fetchForegroundLocation({
    bool force = false,
    DateTime? now,
  }) async {
    callCount++;
    if (!force && callCount > 1) {
      return const LocationUpdateResult(
        status: LocationSyncStatus.throttled,
      );
    }
    return const LocationUpdateResult(
      status: LocationSyncStatus.updated,
      didMoveSignificantly: true,
      location: CityLocation(
        id: LocationService.currentLocationCityId,
        name: 'Phuket',
        country: 'Thailand',
        admin1: 'Phuket',
        latitude: 7.8804,
        longitude: 98.3923,
        isPrimary: true,
      ),
    );
  }
}

void main() {
  testWidgets(
      'updates GPS once on app launch, throttles automatic re-checks, and renders Weather UI + Widget Studio',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeLocation = _FakeLocationService();
    final viewModel = WeatherViewModel(
      weatherRepository: WeatherRepository(
        openMeteoService: _FakeOpenMeteoService(),
      ),
      cityStorageService: CityStorageService(),
      homeWidgetService: HomeWidgetService(),
      locationService: fakeLocation,
    );

    await viewModel.initialize();
    expect(fakeLocation.callCount, 1);
    expect(viewModel.activeCity.name, 'Phuket');
    expect(viewModel.activeCity.isPrimary, isTrue);

    // Automatic foreground resume within cooldown is throttled cleanly.
    await viewModel.refreshGpsLocationOnAppActive(force: false);
    expect(viewModel.locationStatus, LocationSyncStatus.throttled);

    await tester.pumpWidget(
      SkylineWeatherApp(
        viewModel: viewModel,
        animateBackground: false,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Main iOS Weather hero & cards show the GPS-detected primary city
    expect(find.text('Phuket'), findsOneWidget);
    expect(find.text('30°'), findsWidgets);
    expect(find.text('Mostly Clear'), findsOneWidget);
    expect(find.text('10-DAY FORECAST'), findsOneWidget);

    // 2. Open Widget Studio and inspect Home Screen + Lock Screen widgets
    await tester.tap(find.byKey(const Key('open_widget_studio_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Widget Studio'), findsOneWidget);
    expect(find.text('Small · 2×2'), findsOneWidget);
    expect(find.text('Medium · 4×2'), findsOneWidget);
    expect(find.text('Large · 4×4'), findsOneWidget);

    await tester.tap(find.text('Lock Screen'));
    await tester.pumpAndSettle();
    expect(
      find.text('Lock Screen · Inline, Circular & Rectangular'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('close_widget_studio_btn')));
    await tester.pumpAndSettle();

    // 3. Open City List, verify GPS button and °F unit toggle
    await tester.tap(find.byKey(const Key('open_city_list_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Weather'), findsOneWidget);
    expect(find.byKey(const Key('refresh_gps_btn')), findsOneWidget);
    expect(find.text('Chiang Mai'), findsOneWidget);
    expect(find.text('Tokyo'), findsOneWidget);

    await tester.tap(find.text('°F'));
    await tester.pumpAndSettle();

    // 30°C converts to 86°F
    expect(find.text('86°'), findsWidgets);
  });
}
