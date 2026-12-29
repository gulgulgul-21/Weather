import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/temperature_unit.dart';
import '../../../../../domain/models/weather_data.dart';
import '../../../../core/theme/ios_weather_theme.dart';
import '../../../../core/widgets/weather_glyph.dart';
import '../../../weather/views/widgets/daily_forecast_card.dart';

/// Shared iOS Home Screen widget shell with authentic squircle radius,
/// live atmospheric gradient, crisp inner highlight border, and soft elevation.
class _IosWidgetShell extends StatelessWidget {
  const _IosWidgetShell({
    required this.palette,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(15),
  });

  final WeatherPalette palette;
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette.skyColors,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 0.85,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23.5),
        child: Stack(
          children: [
            // Subtle atmospheric top-right glow inside widget
            Positioned(
              top: -36,
              right: -28,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.accentGlow.withValues(alpha: 0.42),
                      palette.accentGlow.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// Small (2×2) iOS Weather Widget:
/// City name + current temperature + weather glyph + condition + H/L.
class IosSmallWeatherWidget extends StatelessWidget {
  const IosSmallWeatherWidget({
    super.key,
    required this.report,
    required this.unit,
    this.size = 162,
  });

  final WeatherReport report;
  final TemperatureUnit unit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.forCondition(report.current.condition);

    return _IosWidgetShell(
      palette: palette,
      width: size,
      height: size,
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  report.city.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.1,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              if (report.city.isPrimary)
                const Padding(
                  padding: EdgeInsets.only(left: 3),
                  child: Icon(
                    CupertinoIcons.location_fill,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            unit.format(report.current.temperatureC),
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w300,
              color: Colors.white,
              height: 1.0,
              letterSpacing: -2.0,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const Spacer(),
          WeatherGlyph(
            condition: report.current.condition,
            size: 17,
          ),
          const SizedBox(height: 2),
          Text(
            report.current.condition.shortLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            'H:${unit.format(report.todayHighC)}  L:${unit.format(report.todayLowC)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.88),
              height: 1.15,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Medium (4×2) iOS Weather Widget:
/// Top summary row + 6-hour horizontal forecast strip.
class IosMediumWeatherWidget extends StatelessWidget {
  const IosMediumWeatherWidget({
    super.key,
    required this.report,
    required this.unit,
  });

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.forCondition(report.current.condition);
    final hours = report.hourly.take(6).toList();

    return _IosWidgetShell(
      palette: palette,
      height: 172,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
      child: Column(
        children: [
          _WidgetHeaderRow(report: report, unit: unit),
          const Spacer(),
          _WidgetHourlyRow(hours: hours, unit: unit),
        ],
      ),
    );
  }
}

/// Large (4×4) iOS Weather Widget:
/// Top summary header + 6-hour strip + hairline divider + 5-day forecast with range bars.
class IosLargeWeatherWidget extends StatelessWidget {
  const IosLargeWeatherWidget({
    super.key,
    required this.report,
    required this.unit,
  });

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.forCondition(report.current.condition);
    final hours = report.hourly.take(6).toList();
    final days = report.daily.take(5).toList();

    var globalMin = days.isNotEmpty ? days.first.minTempC : 0.0;
    var globalMax = days.isNotEmpty ? days.first.maxTempC : 1.0;
    for (final day in days) {
      if (day.minTempC < globalMin) globalMin = day.minTempC;
      if (day.maxTempC > globalMax) globalMax = day.maxTempC;
    }
    final span = math.max(globalMax - globalMin, 1.0);

    return _IosWidgetShell(
      palette: palette,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        children: [
          _WidgetHeaderRow(report: report, unit: unit),
          const SizedBox(height: 14),
          _WidgetHourlyRow(hours: hours, unit: unit),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Container(
              height: 0.6,
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          for (var i = 0; i < days.length; i++) ...[
            _WidgetDailyRow(
              day: days[i],
              isToday: i == 0,
              unit: unit,
              globalMin: globalMin,
              span: span,
              currentTempC: i == 0 ? report.current.temperatureC : null,
            ),
            if (i < days.length - 1) const SizedBox(height: 9),
          ],
        ],
      ),
    );
  }
}

class _WidgetHeaderRow extends StatelessWidget {
  const _WidgetHeaderRow({
    required this.report,
    required this.unit,
  });

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      report.city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  if (report.city.isPrimary)
                    const Padding(
                      padding: EdgeInsets.only(left: 3),
                      child: Icon(
                        CupertinoIcons.location_fill,
                        size: 10.5,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
              Text(
                unit.format(report.current.temperatureC),
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                  height: 1.06,
                  letterSpacing: -1.6,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            WeatherGlyph(condition: report.current.condition, size: 19),
            const SizedBox(height: 3),
            Text(
              report.current.condition.shortLabel,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              'H:${unit.format(report.todayHighC)}  L:${unit.format(report.todayLowC)}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.88),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WidgetHourlyRow extends StatelessWidget {
  const _WidgetHourlyRow({
    required this.hours,
    required this.unit,
  });

  final List<HourlyForecast> hours;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < hours.length; i++)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  i == 0 ? 'Now' : DateFormat('HH').format(hours[i].time),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.82),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 6),
                WeatherGlyph(condition: hours[i].condition, size: 17),
                const SizedBox(height: 5),
                Text(
                  unit.format(hours[i].temperatureC),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WidgetDailyRow extends StatelessWidget {
  const _WidgetDailyRow({
    required this.day,
    required this.isToday,
    required this.unit,
    required this.globalMin,
    required this.span,
    this.currentTempC,
  });

  final DailyForecast day;
  final bool isToday;
  final TemperatureUnit unit;
  final double globalMin;
  final double span;
  final double? currentTempC;

  @override
  Widget build(BuildContext context) {
    final startFrac = ((day.minTempC - globalMin) / span).clamp(0.0, 1.0);
    final endFrac = ((day.maxTempC - globalMin) / span).clamp(startFrac, 1.0);
    final currentFrac = currentTempC == null
        ? null
        : ((currentTempC! - globalMin) / span).clamp(startFrac, endFrac);

    return Row(
      children: [
        SizedBox(
          width: 48,
          child: Text(
            isToday ? 'Today' : DateFormat('EEE').format(day.date),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(
          width: 26,
          child: Center(
            child: WeatherGlyph(condition: day.condition, size: 16),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 30,
          child: Text(
            unit.format(day.minTempC),
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.62),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TemperatureRangeBar(
            startFraction: startFrac,
            endFraction: endFrac,
            currentFraction: currentFrac,
            height: 4.0,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 30,
          child: Text(
            unit.format(day.maxTempC),
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
