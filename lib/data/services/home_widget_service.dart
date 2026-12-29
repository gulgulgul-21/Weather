import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../../domain/models/temperature_unit.dart';
import '../../domain/models/weather_data.dart';
import '../../domain/models/widget_snapshot.dart';

/// Result metadata returned after syncing weather data to native widgets.
class WidgetSyncResult {
  const WidgetSyncResult({
    required this.syncedToNative,
    required this.snapshot,
    required this.syncedAt,
    this.message,
  });

  final bool syncedToNative;
  final WidgetWeatherSnapshot snapshot;
  final DateTime syncedAt;
  final String? message;
}

/// Bridges Flutter weather state to native iOS WidgetKit (App Groups)
/// and Android AppWidgetProviders (SharedPreferences) using `home_widget`.
class HomeWidgetService {
  HomeWidgetService({this.appGroupId = defaultAppGroupId});

  /// Must match the App Group capability configured on both the iOS Runner
  /// target and the WeatherWidgets extension target in Xcode.
  static const String defaultAppGroupId = 'group.com.skyline.weather';

  /// Unified JSON snapshot key read by iOS WidgetKit & Android providers.
  static const String snapshotKey = 'weather_snapshot_json';

  static const String _iosSmallWidget = 'SmallWeatherWidget';
  static const String _iosMediumWidget = 'MediumWeatherWidget';
  static const String _iosLargeWidget = 'LargeWeatherWidget';
  static const String _iosLockWidget = 'LockScreenWeatherWidget';

  static const String _androidPackage = 'com.skyline.skyline_weather';
  static const String _androidSmallProvider =
      '$_androidPackage.widgets.SmallWeatherWidgetProvider';
  static const String _androidMediumProvider =
      '$_androidPackage.widgets.MediumWeatherWidgetProvider';
  static const String _androidLargeProvider =
      '$_androidPackage.widgets.LargeWeatherWidgetProvider';
  static const String _androidLockProvider =
      '$_androidPackage.widgets.LockScreenWeatherWidgetProvider';

  final String appGroupId;
  bool _initialized = false;

  bool get _supportsNativeWidgets =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  Future<void> initialize() async {
    if (_initialized || !_supportsNativeWidgets) return;
    if (Platform.isIOS) {
      await HomeWidget.setAppGroupId(appGroupId);
    }
    _initialized = true;
  }

  /// Persists the formatted weather snapshot into shared native storage and
  /// asks iOS WidgetKit & Android AppWidgetManager to refresh all 4 widgets.
  Future<WidgetSyncResult> syncWeather({
    required WeatherReport report,
    required TemperatureUnit unit,
  }) async {
    final snapshot = WidgetWeatherSnapshot.fromReport(report, unit);
    final now = DateTime.now();

    if (!_supportsNativeWidgets) {
      return WidgetSyncResult(
        syncedToNative: false,
        snapshot: snapshot,
        syncedAt: now,
        message: 'Preview payload updated (native Home Screen sync runs on iOS & Android).',
      );
    }

    try {
      await initialize();

      // Store unified JSON plus flat convenience keys for lightweight Android RemoteViews.
      await Future.wait<void>([
        HomeWidget.saveWidgetData<String>(snapshotKey, snapshot.toJsonString()),
        HomeWidget.saveWidgetData<String>('city_name', snapshot.cityName),
        HomeWidget.saveWidgetData<int>('temperature', snapshot.temperature),
        HomeWidget.saveWidgetData<int>('high_temp', snapshot.highTemp),
        HomeWidget.saveWidgetData<int>('low_temp', snapshot.lowTemp),
        HomeWidget.saveWidgetData<String>('condition_label', snapshot.conditionLabel),
        HomeWidget.saveWidgetData<String>('short_condition', snapshot.shortCondition),
        HomeWidget.saveWidgetData<String>('sf_symbol', snapshot.sfSymbol),
        HomeWidget.saveWidgetData<String>('weather_emoji', snapshot.emoji),
        HomeWidget.saveWidgetData<String>('theme_key', snapshot.themeKey),
        HomeWidget.saveWidgetData<String>('unit_symbol', snapshot.unitSymbol),
        HomeWidget.saveWidgetData<int>('uv_index', snapshot.uvIndex),
        HomeWidget.saveWidgetData<int>('aqi', snapshot.aqi),
        HomeWidget.saveWidgetData<int>('humidity', snapshot.humidity),
      ]);

      await Future.wait<void>([
        HomeWidget.updateWidget(
          iOSName: _iosSmallWidget,
          qualifiedAndroidName: _androidSmallProvider,
        ),
        HomeWidget.updateWidget(
          iOSName: _iosMediumWidget,
          qualifiedAndroidName: _androidMediumProvider,
        ),
        HomeWidget.updateWidget(
          iOSName: _iosLargeWidget,
          qualifiedAndroidName: _androidLargeProvider,
        ),
        HomeWidget.updateWidget(
          iOSName: _iosLockWidget,
          qualifiedAndroidName: _androidLockProvider,
        ),
      ]);

      return WidgetSyncResult(
        syncedToNative: true,
        snapshot: snapshot,
        syncedAt: now,
        message: 'Synced ${snapshot.cityName} to all 4 Home & Lock Screen widgets.',
      );
    } catch (e) {
      return WidgetSyncResult(
        syncedToNative: false,
        snapshot: snapshot,
        syncedAt: now,
        message: 'Widget sync deferred: $e',
      );
    }
  }
}
