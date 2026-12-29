import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/city_location.dart';
import '../../../../domain/models/temperature_unit.dart';
import '../../../../domain/models/weather_data.dart';
import '../../../core/theme/ios_weather_theme.dart';
import 'widgets/daily_forecast_card.dart';
import 'widgets/hourly_forecast_card.dart';
import 'widgets/metrics_bento_grid.dart';

/// Scrollable single-city weather view featuring a collapsing iOS-style
/// hero temperature header, pull-to-refresh, Hourly, 10-Day, and Bento cards.
class WeatherPageView extends StatelessWidget {
  const WeatherPageView({
    super.key,
    required this.city,
    required this.report,
    required this.isLoading,
    required this.error,
    required this.unit,
    required this.onRefresh,
    required this.onOpenWidgetStudio,
  });

  final CityLocation city;
  final WeatherReport? report;
  final bool isLoading;
  final String? error;
  final TemperatureUnit unit;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenWidgetStudio;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    if (report == null) {
      return _buildPlaceholderState(topPadding);
    }

    final currentReport = report!;
    final palette = WeatherPalette.forCondition(currentReport.current.condition);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        CupertinoSliverRefreshControl(
          onRefresh: onRefresh,
          builder: (
            context,
            refreshState,
            pulledExtent,
            refreshTriggerPullDistance,
            refreshIndicatorExtent,
          ) {
            final opacity =
                (pulledExtent / refreshTriggerPullDistance).clamp(0.0, 1.0);
            return Center(
              child: Opacity(
                opacity: opacity,
                child: const CupertinoActivityIndicator(
                  color: Colors.white,
                  radius: 11,
                ),
              ),
            );
          },
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _IosWeatherHeroHeaderDelegate(
            city: city,
            report: currentReport,
            unit: unit,
            palette: palette,
            topPadding: topPadding,
          ),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
                child: Column(
                  children: [
                    HourlyForecastCard(
                      report: currentReport,
                      unit: unit,
                      palette: palette,
                    ),
                    const SizedBox(height: 12),
                    DailyForecastCard(
                      report: currentReport,
                      unit: unit,
                      palette: palette,
                    ),
                    const SizedBox(height: 12),
                    MetricsBentoGrid(
                      report: currentReport,
                      unit: unit,
                      palette: palette,
                    ),
                    const SizedBox(height: 18),
                    _WidgetStudioBanner(
                      palette: palette,
                      onTap: onOpenWidgetStudio,
                    ),
                    const SizedBox(height: 20),
                    _AttributionFooter(report: currentReport),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderState(double topPadding) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding + 72, left: 24, right: 24),
      child: Column(
        children: [
          Text(city.name, style: IosWeatherTheme.heroCityStyle),
          const SizedBox(height: 12),
          if (error != null) ...[
            Text(
              error!,
              textAlign: TextAlign.center,
              style: IosWeatherTheme.metricCaptionStyle,
            ),
            const SizedBox(height: 20),
            CupertinoButton(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(24),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              onPressed: onRefresh,
              child: const Text(
                'Try Again',
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
          ] else ...[
            Text(
              '--°',
              style: IosWeatherTheme.heroTempStyle.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 16),
            if (isLoading)
              const CupertinoActivityIndicator(
                color: Colors.white,
                radius: 12,
              ),
          ],
        ],
      ),
    );
  }
}

/// Smoothly collapses the iOS Weather hero temperature block into a crisp
/// centered compact summary bar (`City` + `28° | Clear`) as the user scrolls.
class _IosWeatherHeroHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _IosWeatherHeroHeaderDelegate({
    required this.city,
    required this.report,
    required this.unit,
    required this.palette,
    required this.topPadding,
  });

  final CityLocation city;
  final WeatherReport report;
  final TemperatureUnit unit;
  final WeatherPalette palette;
  final double topPadding;

  @override
  double get minExtent => topPadding + 76;

  @override
  double get maxExtent => topPadding + 258;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = (maxExtent - minExtent).clamp(1.0, double.infinity);
    final t = (shrinkOffset / range).clamp(0.0, 1.0);
    final expandedOpacity = (1.0 - t * 1.85).clamp(0.0, 1.0);
    final compactOpacity = ((t - 0.55) / 0.45).clamp(0.0, 1.0);

    final tempText = unit.format(report.current.temperatureC);
    final highText = unit.format(report.todayHighC);
    final lowText = unit.format(report.todayLowC);
    final conditionLabel = report.current.condition.label;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Sky-tinted frosted backdrop when collapsed so scrolled cards stay clean
        if (compactOpacity > 0.01)
          Opacity(
            opacity: compactOpacity,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.skyColors.first.withValues(alpha: 0.84),
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.white.withValues(alpha: 0.14),
                        width: 0.6,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

        // Expanded iOS hero layout
        Positioned(
          top: topPadding + lerpDouble(26, 8, t)!,
          left: 16,
          right: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (city.isPrimary)
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Icon(
                        CupertinoIcons.location_fill,
                        size: lerpDouble(14, 11, t),
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  Flexible(
                    child: Text(
                      city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IosWeatherTheme.heroCityStyle.copyWith(
                        fontSize: lerpDouble(33, 21, t),
                      ),
                    ),
                  ),
                ],
              ),
              if (compactOpacity > 0.01)
                Opacity(
                  opacity: compactOpacity,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '$tempText  |  $conditionLabel',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xE0FFFFFF),
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              if (expandedOpacity > 0.01)
                Opacity(
                  opacity: expandedOpacity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 2),
                      Transform.translate(
                        offset: const Offset(10, 0),
                        child: Text(
                          tempText,
                          style: IosWeatherTheme.heroTempStyle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        conditionLabel,
                        style: IosWeatherTheme.heroConditionStyle,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'H:$highText   L:$lowText',
                        style: IosWeatherTheme.heroHighLowStyle,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(covariant _IosWeatherHeroHeaderDelegate oldDelegate) {
    return oldDelegate.report != report ||
        oldDelegate.unit != unit ||
        oldDelegate.city != city ||
        oldDelegate.topPadding != topPadding;
  }
}

class _WidgetStudioBanner extends StatelessWidget {
  const _WidgetStudioBanner({
    required this.palette,
    required this.onTap,
  });

  final WeatherPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: palette.cardSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.cardBorder, width: 0.85),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                CupertinoIcons.square_grid_2x2_fill,
                size: 19,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Home & Lock Screen Widgets',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Preview Small, Medium, Large & Lock Screen styles',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 17,
              color: Colors.white.withValues(alpha: 0.65),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttributionFooter extends StatelessWidget {
  const _AttributionFooter({required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final updated = DateFormat('HH:mm').format(report.fetchedAt);
    return Column(
      children: [
        Text(
          'Weather for ${report.city.name}',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.62),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Live data by Open-Meteo · Updated $updated',
          style: TextStyle(
            fontSize: 11.5,
            color: Colors.white.withValues(alpha: 0.48),
          ),
        ),
      ],
    );
  }
}
