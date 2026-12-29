import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/city_location.dart';
import '../../../../domain/models/temperature_unit.dart';
import '../../../../domain/models/weather_condition.dart';
import '../../../../domain/models/weather_data.dart';
import '../../../core/theme/ios_weather_theme.dart';
import '../view_models/weather_view_model.dart';

/// iOS Weather City Manager screen:
/// - Minimal black backdrop with large `Weather` header and `°C / °F` toggle
/// - Live Open-Meteo Geocoding search bar
/// - Saved city cards rendered with each city's live sky gradient and swipe-to-delete
class CityListScreen extends StatefulWidget {
  const CityListScreen({
    super.key,
    required this.viewModel,
  });

  final WeatherViewModel viewModel;

  @override
  State<CityListScreen> createState() => _CityListScreenState();
}

class _CityListScreenState extends State<CityListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      widget.viewModel.clearSearch();
      setState(() {});
      return;
    }
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 350), () {
      widget.viewModel.searchCities(value);
    });
  }

  Future<void> _handleSelectSearchCity(CityLocation city) async {
    final index = await widget.viewModel.addCity(city);
    widget.viewModel.clearSearch();
    _searchController.clear();
    if (mounted) {
      Navigator.of(context).pop(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListenableBuilder(
              listenable: widget.viewModel,
              builder: (context, _) {
                final isSearchingActive =
                    _searchController.text.trim().length >= 2;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Weather',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Semantics(
                            button: true,
                            label: 'Update current GPS location',
                            child: CupertinoButton(
                              key: const Key('refresh_gps_btn'),
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(34, 34),
                              onPressed: widget.viewModel.isUpdatingLocation
                                  ? null
                                  : () async {
                                      await widget.viewModel
                                          .refreshGpsLocationOnAppActive(
                                        force: true,
                                      );
                                      if (!context.mounted) return;
                                      widget.viewModel.selectCityIndex(0);
                                      Navigator.of(context).pop(0);
                                    },
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: widget.viewModel.isUpdatingLocation
                                    ? const CupertinoActivityIndicator(
                                        color: Colors.white,
                                        radius: 8,
                                      )
                                    : const Icon(
                                        CupertinoIcons.location_fill,
                                        size: 15,
                                        color: Color(0xFF64D2FF),
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _UnitTogglePill(
                            unit: widget.viewModel.unit,
                            onChanged: widget.viewModel.setTemperatureUnit,
                          ),
                          const SizedBox(width: 8),
                          CupertinoButton(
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                      child: CupertinoSearchTextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        placeholder: 'Search for a city or airport',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                        placeholderStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 16,
                        ),
                        backgroundColor: const Color(0xFF1C1C1E),
                        itemColor: Colors.white.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                      ),
                    ),
                    Expanded(
                      child: isSearchingActive
                          ? _buildSearchResults()
                          : _buildSavedCitiesList(),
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

  Widget _buildSearchResults() {
    if (widget.viewModel.isSearching) {
      return const Center(
        child: CupertinoActivityIndicator(color: Colors.white, radius: 13),
      );
    }
    if (widget.viewModel.searchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.viewModel.searchError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 15,
            ),
          ),
        ),
      );
    }
    final results = widget.viewModel.searchResults;
    if (results.isEmpty) {
      return Center(
        child: Text(
          'No matching cities found.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 15,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      itemCount: results.length,
      separatorBuilder: (_, _) => Divider(
        height: 1,
        color: Colors.white.withValues(alpha: 0.1),
      ),
      itemBuilder: (context, index) {
        final city = results[index];
        return InkWell(
          onTap: () => _handleSelectSearchCity(city),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        city.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      if (city.subtitle.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            city.subtitle,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  CupertinoIcons.plus_circle_fill,
                  size: 22,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSavedCitiesList() {
    final cities = widget.viewModel.cities;
    final canDelete = cities.length > 1;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
      physics: const BouncingScrollPhysics(),
      itemCount: cities.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final city = cities[index];
        final report = widget.viewModel.reportFor(city.id);

        final card = _CityPreviewCard(
          city: city,
          report: report,
          unit: widget.viewModel.unit,
          isSelected: index == widget.viewModel.selectedIndex,
          onTap: () {
            widget.viewModel.selectCityIndex(index);
            Navigator.of(context).pop(index);
          },
        );

        if (!canDelete) return card;

        return Dismissible(
          key: ValueKey('city-${city.id}'),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => widget.viewModel.removeCity(city),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 22),
            decoration: BoxDecoration(
              color: const Color(0xFFFF3B30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              CupertinoIcons.trash_fill,
              color: Colors.white,
              size: 24,
            ),
          ),
          child: card,
        );
      },
    );
  }
}

class _CityPreviewCard extends StatelessWidget {
  const _CityPreviewCard({
    required this.city,
    required this.report,
    required this.unit,
    required this.isSelected,
    required this.onTap,
  });

  final CityLocation city;
  final WeatherReport? report;
  final TemperatureUnit unit;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final condition = report?.current.condition ??
        WeatherCondition.fromWmo(1, isDay: true);
    final palette = WeatherPalette.forCondition(condition);

    final localTime = report == null
        ? city.country
        : DateFormat('HH:mm').format(report!.current.observedAt);
    final tempText =
        report == null ? '--°' : unit.format(report!.current.temperatureC);
    final highLow = report == null
        ? ''
        : 'H:${unit.format(report!.todayHighC)}  L:${unit.format(report!.todayLowC)}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 112,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.skyColors,
          ),
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.14),
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          city.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      if (city.isPrimary)
                        const Padding(
                          padding: EdgeInsets.only(left: 5),
                          child: Icon(
                            CupertinoIcons.location_fill,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    localTime,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.78),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    report?.current.condition.label ?? 'Loading...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tempText,
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w300,
                    color: Colors.white,
                    height: 1.0,
                    letterSpacing: -1.5,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const Spacer(),
                Text(
                  highLow,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitTogglePill extends StatelessWidget {
  const _UnitTogglePill({
    required this.unit,
    required this.onChanged,
  });

  final TemperatureUnit unit;
  final ValueChanged<TemperatureUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildButton(TemperatureUnit.celsius, '°C'),
          _buildButton(TemperatureUnit.fahrenheit, '°F'),
        ],
      ),
    );
  }

  Widget _buildButton(TemperatureUnit value, String label) {
    final active = unit == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? Colors.white.withValues(alpha: 0.22) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? Colors.white : Colors.white.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}
