import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/temperature_unit.dart';
import '../../../../../domain/models/weather_data.dart';
import '../../../../core/theme/ios_weather_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/weather_glyph.dart';

/// iOS signature 10-Day Forecast frosted glass card featuring proportional
/// multi-color temperature range bars and a live current-temperature indicator.
class DailyForecastCard extends StatelessWidget {
  const DailyForecastCard({
    super.key,
    required this.report,
    required this.unit,
    required this.palette,
  });

  final WeatherReport report;
  final TemperatureUnit unit;
  final WeatherPalette palette;

  @override
  Widget build(BuildContext context) {
    final days = report.daily.take(10).toList();
    if (days.isEmpty) return const SizedBox.shrink();

    var globalMin = days.first.minTempC;
    var globalMax = days.first.maxTempC;
    for (final day in days) {
      if (day.minTempC < globalMin) globalMin = day.minTempC;
      if (day.maxTempC > globalMax) globalMax = day.maxTempC;
    }
    final span = math.max(globalMax - globalMin, 1.0);

    return GlassCard(
      palette: palette,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const GlassSectionHeader(
            icon: CupertinoIcons.calendar,
            label: '10-Day Forecast',
          ),
          const GlassDivider(verticalPadding: 10),
          for (var i = 0; i < days.length; i++) ...[
            _DailyForecastRow(
              day: days[i],
              isToday: i == 0,
              unit: unit,
              globalMin: globalMin,
              span: span,
              currentTempC: i == 0 ? report.current.temperatureC : null,
            ),
            if (i < days.length - 1) const GlassDivider(verticalPadding: 8),
          ],
        ],
      ),
    );
  }
}

class _DailyForecastRow extends StatelessWidget {
  const _DailyForecastRow({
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
    final label = isToday ? 'Today' : DateFormat('EEE').format(day.date);
    final showPrecip = day.precipitationProbabilityMax >= 25;

    final startFrac = ((day.minTempC - globalMin) / span).clamp(0.0, 1.0);
    final endFrac = ((day.maxTempC - globalMin) / span).clamp(startFrac, 1.0);
    final currentFrac = currentTempC == null
        ? null
        : ((currentTempC! - globalMin) / span).clamp(startFrac, endFrac);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 17,
                fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                WeatherGlyph(condition: day.condition, size: 21),
                if (showPrecip)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      '${day.precipitationProbabilityMax}%',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: WeatherPalette.precipCyan,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 36,
            child: Text(
              unit.format(day.minTempC),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.56),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TemperatureRangeBar(
              startFraction: startFrac,
              endFraction: endFrac,
              currentFraction: currentFrac,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 36,
            child: Text(
              unit.format(day.maxTempC),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable iOS temperature spectrum capsule bar used in both the 10-Day card
/// and the Large (4x4) iOS Widget preview.
class TemperatureRangeBar extends StatelessWidget {
  const TemperatureRangeBar({
    super.key,
    required this.startFraction,
    required this.endFraction,
    this.currentFraction,
    this.height = 5.0,
  });

  final double startFraction;
  final double endFraction;
  final double? currentFraction;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final left = totalWidth * startFraction;
        final width = math.max(
          totalWidth * (endFraction - startFraction),
          height + 4.0,
        );
        final clampedLeft =
            left.clamp(0.0, math.max(0.0, totalWidth - width)).toDouble();

        return SizedBox(
          height: height + 4,
          child: Stack(
            alignment: Alignment.centerLeft,
            clipBehavior: Clip.none,
            children: [
              // Track background
              Container(
                height: height,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
              // Gradient range capsule clipped cleanly to the day's span
              Positioned(
                left: clampedLeft,
                width: width,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(height),
                  child: SizedBox(
                    height: height,
                    child: Stack(
                      children: [
                        Positioned(
                          left: -clampedLeft,
                          width: totalWidth,
                          top: 0,
                          bottom: 0,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: WeatherPalette.temperatureRangeGradient,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Live current-temperature marker dot on Today
              if (currentFraction != null)
                Positioned(
                  left: (totalWidth * currentFraction! - (height + 2) / 2)
                      .clamp(0.0, math.max(0.0, totalWidth - (height + 2)))
                      .toDouble(),
                  child: Container(
                    width: height + 2,
                    height: height + 2,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
