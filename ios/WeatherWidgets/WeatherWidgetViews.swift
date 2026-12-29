import SwiftUI
import WidgetKit

// MARK: - Small (2x2)

struct SmallWeatherWidgetView: View {
    let snapshot: WeatherWidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 3) {
                Text(snapshot.cityName)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                Image(systemName: "location.fill")
                    .font(.system(size: 9.5, weight: .semibold))
            }
            .foregroundStyle(.white)

            Text("\(snapshot.temperature)°")
                .font(.system(size: 44, weight: .light))
                .monospacedDigit()
                .tracking(-1.5)
                .foregroundStyle(.white)

            Spacer(minLength: 4)

            Image(systemName: snapshot.sfSymbol)
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 16))
                .padding(.bottom, 1)

            Text(snapshot.shortCondition)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)

            Text("H:\(snapshot.highTemp)°  L:\(snapshot.lowTemp)°")
                .font(.system(size: 12, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.88))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(14)
        .containerBackground(for: .widget) {
            WeatherWidgetPalette.skyGradient(for: snapshot.themeKey)
        }
    }
}

// MARK: - Medium (4x2)

struct MediumWeatherWidgetView: View {
    let snapshot: WeatherWidgetSnapshot

    var body: some View {
        VStack(spacing: 10) {
            WidgetSummaryHeader(snapshot: snapshot)
            Spacer(minLength: 2)
            WidgetHourlyStrip(slots: Array(snapshot.hourly.prefix(6)))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .containerBackground(for: .widget) {
            WeatherWidgetPalette.skyGradient(for: snapshot.themeKey)
        }
    }
}

// MARK: - Large (4x4)

struct LargeWeatherWidgetView: View {
    let snapshot: WeatherWidgetSnapshot

    private var globalMin: Double {
        Double(snapshot.daily.prefix(5).map(\.low).min() ?? snapshot.lowTemp)
    }

    private var globalMax: Double {
        Double(snapshot.daily.prefix(5).map(\.high).max() ?? snapshot.highTemp)
    }

    var body: some View {
        VStack(spacing: 11) {
            WidgetSummaryHeader(snapshot: snapshot)
            WidgetHourlyStrip(slots: Array(snapshot.hourly.prefix(6)))

            Rectangle()
                .fill(.white.opacity(0.22))
                .frame(height: 0.6)

            VStack(spacing: 8) {
                ForEach(Array(snapshot.daily.prefix(5).enumerated()), id: \.offset) { index, day in
                    WidgetDailyRow(
                        day: day,
                        isToday: index == 0,
                        currentTemp: index == 0 ? snapshot.temperature : nil,
                        globalMin: globalMin,
                        globalMax: globalMax
                    )
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .containerBackground(for: .widget) {
            WeatherWidgetPalette.skyGradient(for: snapshot.themeKey)
        }
    }
}

// MARK: - Lock Screen (Inline, Circular, Rectangular)

struct LockScreenWeatherWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let snapshot: WeatherWidgetSnapshot

    var body: some View {
        switch family {
        case .accessoryInline:
            Label("\(snapshot.temperature)° \(snapshot.shortCondition)", systemImage: snapshot.sfSymbol)
                .containerBackground(.clear, for: .widget)

        case .accessoryCircular:
            let low = Double(snapshot.lowTemp)
            let high = max(Double(snapshot.highTemp), low + 1)
            let clampedCurrent = min(max(Double(snapshot.temperature), low), high)

            Gauge(value: clampedCurrent, in: low...high) {
                Image(systemName: snapshot.sfSymbol)
            } currentValueLabel: {
                Text("\(snapshot.temperature)°")
                    .font(.system(size: 18, weight: .semibold))
                    .monospacedDigit()
            } minimumValueLabel: {
                Text("\(snapshot.lowTemp)")
                    .font(.system(size: 8.5, weight: .medium))
            } maximumValueLabel: {
                Text("\(snapshot.highTemp)")
                    .font(.system(size: 8.5, weight: .medium))
            }
            .gaugeStyle(.accessoryCircular)
            .containerBackground(.clear, for: .widget)

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: snapshot.sfSymbol)
                        .font(.system(size: 11, weight: .semibold))
                    Text(snapshot.cityName)
                        .font(.system(size: 13, weight: .semibold))
                        .lineLimit(1)
                }
                Text("\(snapshot.temperature)° · \(snapshot.shortCondition)")
                    .font(.system(size: 13, weight: .medium))
                    .monospacedDigit()
                    .lineLimit(1)
                Text("H:\(snapshot.highTemp)°  L:\(snapshot.lowTemp)°")
                    .font(.system(size: 11.5, weight: .regular))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .containerBackground(.clear, for: .widget)

        default:
            SmallWeatherWidgetView(snapshot: snapshot)
        }
    }
}

// MARK: - Shared Subviews

private struct WidgetSummaryHeader: View {
    let snapshot: WeatherWidgetSnapshot

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 3) {
                    Text(snapshot.cityName)
                        .font(.system(size: 15, weight: .semibold))
                        .lineLimit(1)
                    Image(systemName: "location.fill")
                        .font(.system(size: 9.5, weight: .semibold))
                }
                Text("\(snapshot.temperature)°")
                    .font(.system(size: 38, weight: .light))
                    .monospacedDigit()
                    .tracking(-1.5)
            }
            .foregroundStyle(.white)

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Image(systemName: snapshot.sfSymbol)
                    .symbolRenderingMode(.multicolor)
                    .font(.system(size: 17))
                Text(snapshot.shortCondition)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                Text("H:\(snapshot.highTemp)°  L:\(snapshot.lowTemp)°")
                    .font(.system(size: 12, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.88))
            }
        }
    }
}

private struct WidgetHourlyStrip: View {
    let slots: [WidgetHourlySlot]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(slots) { slot in
                VStack(spacing: 5) {
                    Text(slot.label)
                        .font(.system(size: 11, weight: slot.label == "Now" ? .semibold : .medium))
                        .foregroundStyle(.white.opacity(0.82))
                        .monospacedDigit()

                    Image(systemName: slot.sfSymbol)
                        .symbolRenderingMode(.multicolor)
                        .font(.system(size: 15))
                        .frame(height: 18)

                    Text("\(slot.temp)°")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct WidgetDailyRow: View {
    let day: WidgetDailySlot
    let isToday: Bool
    let currentTemp: Int?
    let globalMin: Double
    let globalMax: Double

    var body: some View {
        let span = max(globalMax - globalMin, 1.0)
        let startFrac = max(0, min(1, (Double(day.low) - globalMin) / span))
        let endFrac = max(startFrac, min(1, (Double(day.high) - globalMin) / span))

        HStack(spacing: 8) {
            Text(day.day)
                .font(.system(size: 13.5, weight: isToday ? .semibold : .medium))
                .foregroundStyle(.white)
                .frame(width: 44, alignment: .leading)

            Image(systemName: day.sfSymbol)
                .symbolRenderingMode(.multicolor)
                .font(.system(size: 14))
                .frame(width: 22)

            Text("\(day.low)°")
                .font(.system(size: 13, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.65))
                .frame(width: 28, alignment: .trailing)

            GeometryReader { geo in
                let total = geo.size.width
                let barX = total * startFrac
                let barW = max(total * (endFrac - startFrac), 8)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.black.opacity(0.22))
                        .frame(height: 4)

                    WeatherWidgetPalette.temperatureRangeGradient
                        .frame(width: total, height: 4)
                        .mask(
                            Capsule()
                                .frame(width: barW, height: 4)
                                .offset(x: barX - (total - barW) / 2)
                        )

                    if let current = currentTemp {
                        let curFrac = max(startFrac, min(endFrac, (Double(current) - globalMin) / span))
                        Circle()
                            .fill(.white)
                            .frame(width: 6, height: 6)
                            .offset(x: max(0, min(total - 6, total * curFrac - 3)))
                    }
                }
                .frame(height: geo.size.height)
            }
            .frame(height: 10)

            Text("\(day.high)°")
                .font(.system(size: 13, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(.white)
                .frame(width: 28, alignment: .trailing)
        }
    }
}
