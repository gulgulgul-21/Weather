import Foundation
import SwiftUI

/// App Group identifier shared between the Flutter Runner app and the
/// WeatherWidgets extension target.
enum SkylineWidgetConstants {
    static let appGroupId = "group.com.skyline.weather"
    static let snapshotKey = "weather_snapshot_json"
}

struct WidgetHourlySlot: Codable, Identifiable {
    let label: String
    let temp: Int
    let sfSymbol: String
    let emoji: String
    let precipProb: Int

    var id: String { "\(label)-\(temp)" }
}

struct WidgetDailySlot: Codable, Identifiable {
    let day: String
    let low: Int
    let high: Int
    let sfSymbol: String
    let emoji: String
    let precipProb: Int

    var id: String { "\(day)-\(low)-\(high)" }
}

struct WeatherWidgetSnapshot: Codable {
    let cityName: String
    let temperature: Int
    let highTemp: Int
    let lowTemp: Int
    let feelsLike: Int
    let conditionLabel: String
    let shortCondition: String
    let sfSymbol: String
    let emoji: String
    let themeKey: String
    let isDay: Bool
    let unitSymbol: String
    let uvIndex: Int
    let aqi: Int
    let humidity: Int
    let hourly: [WidgetHourlySlot]
    let daily: [WidgetDailySlot]
    let updatedAtIso: String

    static let placeholder = WeatherWidgetSnapshot(
        cityName: "Bangkok",
        temperature: 31,
        highTemp: 34,
        lowTemp: 25,
        feelsLike: 34,
        conditionLabel: "Mostly Clear",
        shortCondition: "Mostly Clear",
        sfSymbol: "sun.max.fill",
        emoji: "☀",
        themeKey: "clear_day",
        isDay: true,
        unitSymbol: "°C",
        uvIndex: 6,
        aqi: 48,
        humidity: 58,
        hourly: [
            WidgetHourlySlot(label: "Now", temp: 31, sfSymbol: "sun.max.fill", emoji: "☀", precipProb: 0),
            WidgetHourlySlot(label: "13", temp: 32, sfSymbol: "sun.max.fill", emoji: "☀", precipProb: 5),
            WidgetHourlySlot(label: "14", temp: 34, sfSymbol: "cloud.sun.fill", emoji: "⛅", precipProb: 10),
            WidgetHourlySlot(label: "15", temp: 33, sfSymbol: "cloud.sun.fill", emoji: "⛅", precipProb: 15),
            WidgetHourlySlot(label: "16", temp: 32, sfSymbol: "cloud.fill", emoji: "☁", precipProb: 20),
            WidgetHourlySlot(label: "17", temp: 30, sfSymbol: "cloud.sun.fill", emoji: "⛅", precipProb: 10),
        ],
        daily: [
            WidgetDailySlot(day: "Today", low: 25, high: 34, sfSymbol: "sun.max.fill", emoji: "☀", precipProb: 10),
            WidgetDailySlot(day: "Wed", low: 25, high: 33, sfSymbol: "cloud.sun.fill", emoji: "⛅", precipProb: 15),
            WidgetDailySlot(day: "Thu", low: 24, high: 32, sfSymbol: "cloud.rain.fill", emoji: "🌧", precipProb: 55),
            WidgetDailySlot(day: "Fri", low: 24, high: 31, sfSymbol: "cloud.sun.fill", emoji: "⛅", precipProb: 20),
            WidgetDailySlot(day: "Sat", low: 25, high: 33, sfSymbol: "sun.max.fill", emoji: "☀", precipProb: 5),
        ],
        updatedAtIso: ""
    )

    static func loadFromSharedDefaults() -> WeatherWidgetSnapshot {
        guard let defaults = UserDefaults(suiteName: SkylineWidgetConstants.appGroupId),
              let jsonString = defaults.string(forKey: SkylineWidgetConstants.snapshotKey),
              let data = jsonString.data(using: .utf8),
              let decoded = try? JSONDecoder().decode(WeatherWidgetSnapshot.self, from: data)
        else {
            return .placeholder
        }
        return decoded
    }
}

/// Maps normalized `themeKey` strings from Flutter into crisp iOS sky gradients.
enum WeatherWidgetPalette {
    static func skyGradient(for themeKey: String) -> LinearGradient {
        let colors: [Color]
        switch themeKey {
        case "clear_day":
            colors = [Color(hex: 0x1967C9), Color(hex: 0x348CE3), Color(hex: 0x62B0F2)]
        case "partly_cloudy_day":
            colors = [Color(hex: 0x376A9C), Color(hex: 0x5386B5), Color(hex: 0x80ACCF)]
        case "cloudy_day", "fog_day":
            colors = [Color(hex: 0x4F6275), Color(hex: 0x687B8F), Color(hex: 0x8799AB)]
        case "rain_day":
            colors = [Color(hex: 0x283C52), Color(hex: 0x3A526B), Color(hex: 0x546F88)]
        case "rain_night":
            colors = [Color(hex: 0x141E2E), Color(hex: 0x22324A), Color(hex: 0x334763)]
        case "storm":
            colors = [Color(hex: 0x14192B), Color(hex: 0x232C45), Color(hex: 0x354263)]
        case "snow_day":
            colors = [Color(hex: 0x5C7C96), Color(hex: 0x7E9DB5), Color(hex: 0xA9C3D6)]
        case "clear_night":
            colors = [Color(hex: 0x090F24), Color(hex: 0x142447), Color(hex: 0x233B6B)]
        default:
            colors = [Color(hex: 0x141B2D), Color(hex: 0x222E47), Color(hex: 0x344463)]
        }

        return LinearGradient(
            colors: colors,
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static let temperatureRangeGradient = LinearGradient(
        colors: [
            Color(hex: 0x5AC8FA),
            Color(hex: 0x5EDB90),
            Color(hex: 0xF6D54A),
            Color(hex: 0xFF9F2E),
            Color(hex: 0xFF6145),
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
}

private extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
