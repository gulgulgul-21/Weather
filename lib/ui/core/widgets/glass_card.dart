import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/ios_weather_theme.dart';

/// Modern translucent iOS frosted-glass card with subtle hairline border.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.blurSigma = 18,
  });

  final WeatherPalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: palette.cardSurface,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: palette.cardBorder,
              width: 0.85,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Crisp iOS Weather uppercase section header with a subtle icon.
class GlassSectionHeader extends StatelessWidget {
  const GlassSectionHeader({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 13.5,
          color: const Color(0xA6FFFFFF),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IosWeatherTheme.sectionHeaderStyle,
          ),
        ),
      ],
    );
  }
}

/// Thin translucent horizontal hairline matching iOS Weather separators.
class GlassDivider extends StatelessWidget {
  const GlassDivider({super.key, this.verticalPadding = 10});

  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Container(
        height: 0.6,
        color: Colors.white.withValues(alpha: 0.16),
      ),
    );
  }
}
