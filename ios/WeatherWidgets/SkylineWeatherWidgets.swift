import SwiftUI
import WidgetKit

struct WeatherTimelineEntry: TimelineEntry {
    let date: Date
    let snapshot: WeatherWidgetSnapshot
}

struct WeatherTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeatherTimelineEntry {
        WeatherTimelineEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (WeatherTimelineEntry) -> Void) {
        let snapshot = context.isPreview
            ? WeatherWidgetSnapshot.placeholder
            : WeatherWidgetSnapshot.loadFromSharedDefaults()
        completion(WeatherTimelineEntry(date: Date(), snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherTimelineEntry>) -> Void) {
        let snapshot = WeatherWidgetSnapshot.loadFromSharedDefaults()
        let entry = WeatherTimelineEntry(date: Date(), snapshot: snapshot)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct SmallWeatherWidget: Widget {
    let kind: String = "SmallWeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherTimelineProvider()) { entry in
            SmallWeatherWidgetView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("Current Weather")
        .description("Minimal current temperature, condition, and daily range.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

struct MediumWeatherWidget: Widget {
    let kind: String = "MediumWeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherTimelineProvider()) { entry in
            MediumWeatherWidgetView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("Hourly Forecast")
        .description("Current weather paired with the next 6 hours at a glance.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

struct LargeWeatherWidget: Widget {
    let kind: String = "LargeWeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherTimelineProvider()) { entry in
            LargeWeatherWidgetView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("Forecast Overview")
        .description("Hourly outlook and 5-day forecast with temperature range bars.")
        .supportedFamilies([.systemLarge])
        .contentMarginsDisabled()
    }
}

struct LockScreenWeatherWidget: Widget {
    let kind: String = "LockScreenWeatherWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherTimelineProvider()) { entry in
            LockScreenWeatherWidgetView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("Lock Screen Weather")
        .description("Clean minimalist temperature and condition on your Lock Screen.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

@main
struct SkylineWeatherWidgetBundle: WidgetBundle {
    var body: some Widget {
        SmallWeatherWidget()
        MediumWeatherWidget()
        LargeWeatherWidget()
        LockScreenWeatherWidget()
    }
}
