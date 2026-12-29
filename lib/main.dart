import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/repositories/weather_repository.dart';
import 'data/services/city_storage_service.dart';
import 'data/services/home_widget_service.dart';
import 'data/services/location_service.dart';
import 'data/services/open_meteo_service.dart';
import 'ui/core/theme/ios_weather_theme.dart';
import 'ui/features/weather/view_models/weather_view_model.dart';
import 'ui/features/weather/views/weather_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final viewModel = WeatherViewModel(
    weatherRepository: WeatherRepository(
      openMeteoService: OpenMeteoService(),
    ),
    cityStorageService: CityStorageService(),
    homeWidgetService: HomeWidgetService(),
    locationService: LocationService(),
  )..initialize();

  runApp(SkylineWeatherApp(viewModel: viewModel));
}

/// Root Flutter application widget with dependency-injected [WeatherViewModel].
class SkylineWeatherApp extends StatelessWidget {
  const SkylineWeatherApp({
    super.key,
    required this.viewModel,
    this.animateBackground = true,
  });

  final WeatherViewModel viewModel;
  final bool animateBackground;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather',
      debugShowCheckedModeBanner: false,
      theme: IosWeatherTheme.buildThemeData(),
      home: WeatherHomeScreen(
        viewModel: viewModel,
        animateBackground: animateBackground,
      ),
    );
  }
}
