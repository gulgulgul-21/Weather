import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/weather_condition.dart';
import '../../../core/widgets/atmospheric_background.dart';
import '../../widgets_studio/views/widget_studio_screen.dart';
import '../view_models/weather_view_model.dart';
import 'city_list_screen.dart';
import 'weather_page_view.dart';

/// Main Weather shell hosting the dynamic sky background, horizontal city
/// `PageView`, and translucent iOS bottom navigation bar.
class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({
    super.key,
    required this.viewModel,
    this.animateBackground = true,
  });

  final WeatherViewModel viewModel;
  final bool animateBackground;

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen>
    with WidgetsBindingObserver {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController(
      initialPage: widget.viewModel.selectedIndex,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Foreground-only low-power GPS refresh (throttled to 15 min & 2 km delta).
      widget.viewModel.refreshGpsLocationOnAppActive(force: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openCityList() async {
    final selectedIndex = await Navigator.of(context).push<int>(
      CupertinoPageRoute<int>(
        fullscreenDialog: true,
        builder: (_) => CityListScreen(viewModel: widget.viewModel),
      ),
    );
    if (!mounted) return;
    final target = selectedIndex ?? widget.viewModel.selectedIndex;
    if (_pageController.hasClients &&
        target >= 0 &&
        target < widget.viewModel.cities.length) {
      _pageController.jumpToPage(target);
    }
  }

  Future<void> _openWidgetStudio() async {
    await Navigator.of(context).push<void>(
      CupertinoPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => WidgetStudioScreen(viewModel: widget.viewModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final cities = widget.viewModel.cities;
        final activeCondition = widget.viewModel.activeReport?.current.condition ??
            WeatherCondition.fromWmo(1, isDay: true);

        return Scaffold(
          backgroundColor: const Color(0xFF0A1020),
          body: Stack(
            children: [
              Positioned.fill(
                child: AtmosphericBackground(
                  condition: activeCondition,
                  animate: widget.animateBackground,
                ),
              ),
              PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: cities.length,
                onPageChanged: widget.viewModel.selectCityIndex,
                itemBuilder: (context, index) {
                  final city = cities[index];
                  return WeatherPageView(
                    key: ValueKey('weather-page-${city.id}'),
                    city: city,
                    report: widget.viewModel.reportFor(city.id),
                    isLoading: widget.viewModel.isLoadingCity(city.id),
                    error: widget.viewModel.errorForCity(city.id),
                    unit: widget.viewModel.unit,
                    onRefresh: () {
                      if (index == 0 && city.isPrimary) {
                        return widget.viewModel.refreshActiveCity();
                      }
                      return widget.viewModel.loadCityWeather(
                        city,
                        forceRefresh: true,
                        syncWidgetIfActive: true,
                      );
                    },
                    onOpenWidgetStudio: _openWidgetStudio,
                  );
                },
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _IosWeatherBottomBar(
                  cityCount: cities.length,
                  selectedIndex: widget.viewModel.selectedIndex,
                  firstCityIsPrimary: cities.isNotEmpty && cities.first.isPrimary,
                  onTapDot: (idx) {
                    widget.viewModel.selectCityIndex(idx);
                    if (_pageController.hasClients) {
                      _pageController.animateToPage(
                        idx,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  onOpenWidgetStudio: _openWidgetStudio,
                  onOpenCityList: _openCityList,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _IosWeatherBottomBar extends StatelessWidget {
  const _IosWeatherBottomBar({
    required this.cityCount,
    required this.selectedIndex,
    required this.firstCityIsPrimary,
    required this.onTapDot,
    required this.onOpenWidgetStudio,
    required this.onOpenCityList,
  });

  final int cityCount;
  final int selectedIndex;
  final bool firstCityIsPrimary;
  final ValueChanged<int> onTapDot;
  final VoidCallback onOpenWidgetStudio;
  final VoidCallback onOpenCityList;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: EdgeInsets.fromLTRB(18, 10, 18, 10 + bottomInset),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.22),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.14),
                width: 0.6,
              ),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Open Widget Studio',
                    child: CupertinoButton(
                      key: const Key('open_widget_studio_btn'),
                      padding: const EdgeInsets.all(6),
                      minimumSize: const Size(38, 38),
                      onPressed: onOpenWidgetStudio,
                      child: const Icon(
                        CupertinoIcons.square_grid_2x2,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < cityCount; i++)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onTapDot(i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 8,
                              ),
                              child: i == 0 && firstCityIsPrimary
                                  ? Icon(
                                      CupertinoIcons.location_fill,
                                      size: 11,
                                      color: i == selectedIndex
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.4),
                                    )
                                  : AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      width: i == selectedIndex ? 7.5 : 6.5,
                                      height: i == selectedIndex ? 7.5 : 6.5,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: i == selectedIndex
                                            ? Colors.white
                                            : Colors.white
                                                .withValues(alpha: 0.38),
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Open City List',
                    child: CupertinoButton(
                      key: const Key('open_city_list_btn'),
                      padding: const EdgeInsets.all(6),
                      minimumSize: const Size(38, 38),
                      onPressed: onOpenCityList,
                      child: const Icon(
                        CupertinoIcons.list_bullet,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
