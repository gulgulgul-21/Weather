import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/weather_data.dart';
import '../../weather/view_models/weather_view_model.dart';
import 'widgets/ios_home_widgets.dart';
import 'widgets/ios_lock_screen_widgets.dart';

enum _WidgetStudioTab { homeScreen, lockScreen }

enum _SkyPreset {
  live('Live', null, null),
  clear('Clear', 0, true),
  cloudy('Cloudy', 3, true),
  rain('Rain', 63, true),
  night('Night', 0, false),
  snow('Snow', 73, true);

  const _SkyPreset(this.label, this.wmoCode, this.isDay);

  final String label;
  final int? wmoCode;
  final bool? isDay;
}

/// Interactive iOS Widget Studio allowing users to inspect all 4 widget
/// formats (Small 2×2, Medium 4×2, Large 4×4, and Lock Screen accessories)
/// with real Open-Meteo data and sync them directly to iOS WidgetKit & Android.
class WidgetStudioScreen extends StatefulWidget {
  const WidgetStudioScreen({
    super.key,
    required this.viewModel,
  });

  final WeatherViewModel viewModel;

  @override
  State<WidgetStudioScreen> createState() => _WidgetStudioScreenState();
}

class _WidgetStudioScreenState extends State<WidgetStudioScreen> {
  _WidgetStudioTab _tab = _WidgetStudioTab.homeScreen;
  _SkyPreset _preset = _SkyPreset.live;

  WeatherReport? _resolvePreviewReport(WeatherReport? base) {
    if (base == null) return null;
    if (_preset == _SkyPreset.live) return base;
    return base.withSimulatedCondition(
      _preset.wmoCode!,
      isDay: _preset.isDay!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060912),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListenableBuilder(
              listenable: widget.viewModel,
              builder: (context, _) {
                final liveReport = widget.viewModel.activeReport;
                final previewReport = _resolvePreviewReport(liveReport);
                final syncInfo = widget.viewModel.lastWidgetSync;

                return Column(
                  children: [
                    // Minimal iOS Modal Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Widget Studio',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'iOS WidgetKit & Android Home Widgets',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Color(0x99FFFFFF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          CupertinoButton(
                            key: const Key('close_widget_studio_btn'),
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(34, 34),
                            onPressed: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                CupertinoIcons.xmark,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Segmented Control: Home Screen vs Lock Screen
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: SizedBox(
                        width: double.infinity,
                        child: CupertinoSlidingSegmentedControl<_WidgetStudioTab>(
                          backgroundColor: const Color(0xFF171C28),
                          thumbColor: const Color(0xFF2B3447),
                          groupValue: _tab,
                          onValueChanged: (value) {
                            if (value != null) setState(() => _tab = value);
                          },
                          children: const {
                            _WidgetStudioTab.homeScreen: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'Home Screen',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            _WidgetStudioTab.lockScreen: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'Lock Screen',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Sky Atmosphere Preview Pills
                    SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        itemCount: _SkyPreset.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final preset = _SkyPreset.values[index];
                          final selected = preset == _preset;
                          return GestureDetector(
                            onTap: () => setState(() => _preset = preset),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF171C28),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                preset.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.black
                                      : Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Scrollable Widget Gallery Canvas
                    Expanded(
                      child: previewReport == null
                          ? const Center(
                              child: CupertinoActivityIndicator(
                                color: Colors.white,
                                radius: 13,
                              ),
                            )
                          : SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_tab == _WidgetStudioTab.homeScreen)
                                    _buildHomeWidgetsGallery(previewReport)
                                  else
                                    _buildLockScreenGallery(previewReport),
                                  const SizedBox(height: 22),
                                  _SyncActionCard(
                                    cityName: liveReport!.city.name,
                                    isSyncing: widget.viewModel.isSyncingWidget,
                                    syncTime: syncInfo == null
                                        ? null
                                        : DateFormat('HH:mm:ss')
                                            .format(syncInfo.syncedAt),
                                    statusMessage: syncInfo?.message,
                                    onSync: widget.viewModel
                                        .syncCurrentCityToWidgets,
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeWidgetsGallery(WeatherReport report) {
    final unit = widget.viewModel.unit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _WidgetLabel(
          title: 'Small · 2×2',
          subtitle: 'Current temperature, condition & daily range',
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IosSmallWeatherWidget(report: report, unit: unit, size: 162),
            const SizedBox(width: 14),
            const Expanded(child: _MinimalAppIconGrid()),
          ],
        ),
        const SizedBox(height: 22),
        const _WidgetLabel(
          title: 'Medium · 4×2',
          subtitle: 'Current conditions with 6-hour forecast strip',
        ),
        const SizedBox(height: 10),
        IosMediumWeatherWidget(report: report, unit: unit),
        const SizedBox(height: 22),
        const _WidgetLabel(
          title: 'Large · 4×4',
          subtitle: 'Hourly outlook paired with 5-day temperature bars',
        ),
        const SizedBox(height: 10),
        IosLargeWeatherWidget(report: report, unit: unit),
      ],
    );
  }

  Widget _buildLockScreenGallery(WeatherReport report) {
    final unit = widget.viewModel.unit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _WidgetLabel(
          title: 'Lock Screen · Inline, Circular & Rectangular',
          subtitle: 'Minimalist translucent widgets for iOS Lock Screen & Android',
        ),
        const SizedBox(height: 12),
        IosLockScreenPreview(report: report, unit: unit),
      ],
    );
  }
}

class _WidgetLabel extends StatelessWidget {
  const _WidgetLabel({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12.5,
            color: Colors.white.withValues(alpha: 0.56),
          ),
        ),
      ],
    );
  }
}

/// Subtle iOS-style app icon placeholders next to the Small (2×2) widget
/// to provide authentic Home Screen scale context.
class _MinimalAppIconGrid extends StatelessWidget {
  const _MinimalAppIconGrid();

  @override
  Widget build(BuildContext context) {
    final items = [
      (CupertinoIcons.calendar, 'Calendar', const Color(0xFF1D2434)),
      (CupertinoIcons.photo_fill, 'Photos', const Color(0xFF1D2434)),
      (CupertinoIcons.clock_fill, 'Clock', const Color(0xFF1D2434)),
      (CupertinoIcons.map_fill, 'Maps', const Color(0xFF1D2434)),
    ];

    return SizedBox(
      height: 162,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(child: _iconTile(items[0])),
              const SizedBox(width: 12),
              Expanded(child: _iconTile(items[1])),
            ],
          ),
          Row(
            children: [
              Expanded(child: _iconTile(items[2])),
              const SizedBox(width: 12),
              Expanded(child: _iconTile(items[3])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconTile((IconData, String, Color) item) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: item.$3,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 0.8,
            ),
          ),
          child: Icon(
            item.$1,
            size: 24,
            color: Colors.white.withValues(alpha: 0.45),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          item.$2,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.48),
          ),
        ),
      ],
    );
  }
}

class _SyncActionCard extends StatelessWidget {
  const _SyncActionCard({
    required this.cityName,
    required this.isSyncing,
    required this.onSync,
    this.syncTime,
    this.statusMessage,
  });

  final String cityName;
  final bool isSyncing;
  final String? syncTime;
  final String? statusMessage;
  final Future<void> Function() onSync;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131824),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                CupertinoIcons.arrow_2_circlepath,
                size: 16,
                color: Color(0xFF64D2FF),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Native Widget Sync · $cityName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            statusMessage ??
                'Push the latest Open-Meteo forecast to iOS WidgetKit & Android Home Screen widgets.',
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.white.withValues(alpha: 0.65),
              height: 1.35,
            ),
          ),
          if (syncTime != null) ...[
            const SizedBox(height: 6),
            Text(
              'Last synced at $syncTime',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.white.withValues(alpha: 0.45),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: const Color(0xFF0A84FF),
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.symmetric(vertical: 12),
              onPressed: isSyncing ? null : onSync,
              child: isSyncing
                  ? const CupertinoActivityIndicator(color: Colors.white)
                  : const Text(
                      'Sync to Home & Lock Screen Widgets',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
