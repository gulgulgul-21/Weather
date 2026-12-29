import 'dart:math' as math;
import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../domain/models/temperature_unit.dart';
import '../../../../../domain/models/weather_data.dart';
import '../../../../core/theme/ios_weather_theme.dart';
import '../../../../core/widgets/weather_glyph.dart';

/// Authentic iOS Lock Screen showcase displaying all 3 WidgetKit Lock Screen
/// families:
/// 1. `accessoryInline` (above clock)
/// 2. `accessoryCircular` (temperature gauge ring & minimalist condition badge)
/// 3. `accessoryRectangular` (compact weather summary)
class IosLockScreenPreview extends StatelessWidget {
  const IosLockScreenPreview({
    super.key,
    required this.report,
    required this.unit,
  });

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final palette = WeatherPalette.forCondition(report.current.condition);
    final dateText = DateFormat('EEE, MMM d').format(report.current.observedAt);
    final clockText = DateFormat('HH:mm').format(report.current.observedAt);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.skyColors.first.withValues(alpha: 0.92),
            palette.skyColors[1].withValues(alpha: 0.88),
            const Color(0xFF0A0F1D),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 32,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        children: [
          // Dynamic Island pill
          Container(
            width: 92,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 24),

          // 1. Lock Screen Inline Widget (`accessoryInline`)
          LockScreenInlineWidget(
            dateLabel: dateText,
            report: report,
            unit: unit,
          ),
          const SizedBox(height: 4),

          // Signature iOS Lock Screen Clock
          Text(
            clockText,
            style: TextStyle(
              fontSize: 78,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.94),
              height: 1.0,
              letterSpacing: -2.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),

          // 2 & 3. Circular + Rectangular Lock Screen Widgets row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LockScreenCircularTempWidget(report: report, unit: unit),
              const SizedBox(width: 10),
              LockScreenCircularConditionWidget(report: report, unit: unit),
              const SizedBox(width: 10),
              Flexible(
                child: LockScreenRectangularWidget(report: report, unit: unit),
              ),
            ],
          ),

          const SizedBox(height: 54),

          // Subtle Lock Screen bottom action icons (Flashlight / Camera)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _lockCircleAction(CupertinoIcons.bolt_fill),
              Container(
                width: 110,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              _lockCircleAction(CupertinoIcons.camera_fill),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lockCircleAction(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 0.8,
        ),
      ),
      child: Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.88)),
    );
  }
}

/// iOS `accessoryInline` lock screen widget placed cleanly above the clock.
class LockScreenInlineWidget extends StatelessWidget {
  const LockScreenInlineWidget({
    super.key,
    required this.dateLabel,
    required this.report,
    required this.unit,
  });

  final String dateLabel;
  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            dateLabel,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.86),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '·',
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
          ),
          WeatherGlyph(
            condition: report.current.condition,
            size: 14,
            monochrome: true,
          ),
          const SizedBox(width: 4),
          Text(
            '${unit.format(report.current.temperatureC)} ${report.current.condition.shortLabel}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.92),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// iOS `accessoryCircular` temperature range gauge ring.
class LockScreenCircularTempWidget extends StatelessWidget {
  const LockScreenCircularTempWidget({
    super.key,
    required this.report,
    required this.unit,
  });

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final low = report.todayLowC;
    final high = report.todayHighC;
    final span = math.max(high - low, 1.0);
    final fraction = ((report.current.temperatureC - low) / span).clamp(0.0, 1.0);

    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: CustomPaint(
            painter: _LockGaugeRingPainter(fraction: fraction),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  unit.format(report.current.temperatureC),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.0,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '${unit.convert(low).round()} ${unit.convert(high).round()}',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.78),
                    height: 1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS `accessoryCircular` minimal condition icon + temperature widget.
class LockScreenCircularConditionWidget extends StatelessWidget {
  const LockScreenCircularConditionWidget({
    super.key,
    required this.report,
    required this.unit,
  });

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 0.8,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              WeatherGlyph(
                condition: report.current.condition,
                size: 18,
                monochrome: true,
              ),
              const SizedBox(height: 3),
              Text(
                unit.format(report.current.temperatureC),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.0,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// iOS `accessoryRectangular` minimalist summary widget for the Lock Screen.
class LockScreenRectangularWidget extends StatelessWidget {
  const LockScreenRectangularWidget({
    super.key,
    required this.report,
    required this.unit,
  });

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 64,
          constraints: const BoxConstraints(maxWidth: 176),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
              width: 0.7,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  WeatherGlyph(
                    condition: report.current.condition,
                    size: 11.5,
                    monochrome: true,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      report.city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${unit.format(report.current.temperatureC)} · ${report.current.condition.shortLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.15,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'H:${unit.format(report.todayHighC)}  L:${unit.format(report.todayLowC)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: Colors.white.withValues(alpha: 0.68),
                  height: 1.15,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockGaugeRingPainter extends CustomPainter {
  const _LockGaugeRingPainter({required this.fraction});

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4.5;
    const startAngle = 135 * math.pi / 180;
    const sweepAngle = 270 * math.pi / 180;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    final activePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * fraction,
      false,
      activePaint,
    );

    final dotAngle = startAngle + sweepAngle * fraction;
    final dotCenter = Offset(
      center.dx + math.cos(dotAngle) * radius,
      center.dy + math.sin(dotAngle) * radius,
    );
    canvas.drawCircle(dotCenter, 3.0, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _LockGaugeRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}
