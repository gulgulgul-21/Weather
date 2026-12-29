import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/temperature_unit.dart';
import '../../../../../domain/models/weather_data.dart';
import '../../../../core/theme/ios_weather_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/weather_glyph.dart';

/// iOS-style frosted Hourly Forecast card with a concise summary caption
/// and a horizontally scrollable 24-hour forecast strip.
class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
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
    final hours = report.hourly.take(24).toList();
    if (hours.isEmpty) return const SizedBox.shrink();

    return GlassCard(
      palette: palette,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            report.hourlySummaryCaption,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: Colors.white,
              height: 1.35,
            ),
          ),
          const GlassDivider(verticalPadding: 11),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: hours.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final slot = hours[index];
                final label =
                    index == 0 ? 'Now' : DateFormat('HH').format(slot.time);
                final showPrecip = slot.precipitationProbability >= 15;

                return SizedBox(
                  width: 56,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              index == 0 ? FontWeight.w600 : FontWeight.w500,
                          color: Colors.white,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      SizedBox(
                        height: 46,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            WeatherGlyph(
                              condition: slot.condition,
                              size: 22,
                            ),
                            if (showPrecip) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${slot.precipitationProbability}%',
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: WeatherPalette.precipCyan,
                                  height: 1.1,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        unit.format(slot.temperatureC),
                        maxLines: 1,
                        softWrap: false,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Optional compact section header alternative when rendered inside panels.
class HourlyHeaderBadge extends StatelessWidget {
  const HourlyHeaderBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return const GlassSectionHeader(
      icon: CupertinoIcons.clock,
      label: 'Hourly Forecast',
    );
  }
}
