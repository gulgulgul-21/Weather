<p align="center">
  <img src="assets/icon/app_icon.png" width="112" alt="Weather App Icon" />
</p>

<h1 align="center">Weather</h1>

<p align="center">
  A modern, minimalist iOS-inspired weather app built with <strong>Flutter</strong>, powered by real-time <strong>Open-Meteo</strong> APIs (no API key required), featuring battery-conscious foreground-only GPS updates and native <strong>Home Screen &amp; Lock Screen Widgets</strong> for iOS and Android.
</p>

## Download Android APK (v1.0.0)

- **[Weather-v1.0.0-arm64-v8a.apk](https://github.com/gulgulgul-21/Weather/raw/main/releases/Weather-v1.0.0-arm64-v8a.apk)** (19 MB — Recommended for modern 64-bit Android phones)
- **[Weather-v1.0.0-armeabi-v7a.apk](https://github.com/gulgulgul-21/Weather/raw/main/releases/Weather-v1.0.0-armeabi-v7a.apk)** (16.6 MB — For older 32-bit Android phones)

---

## Highlights

- **Minimalist iOS Weather Design**: Dynamic day/night atmospheric sky gradients, collapsing hero temperature header, frosted-glass cards, 24-hour strip with rain probabilities, 10-day forecast with proportional multi-color temperature range bars, and a full Bento metrics grid (Air Quality / PM2.5, UV Index, Sunset/Sunrise solar arc, Wind compass, Feels Like, Humidity & dew point, Pressure gauge, Visibility, Cloud Cover).
- **Real-Time Weather (Zero API Keys)**: Powered by free [Open-Meteo](https://open-meteo.com/) Forecast, Air Quality, and global City Geocoding APIs.
- **Battery- & Data-Saving Foreground GPS**:
  - Automatically updates your current location **only when opening or returning to the app** (`WidgetsBindingObserver` on `AppLifecycleState.resumed`) — **zero background GPS tracking** (`When In Use` permission only).
  - Uses coarse low-power accuracy (`LocationAccuracy.low`) and checks the OS last-known fix first to avoid waking the GPS radio unnecessarily.
  - Built-in **15-minute cooldown** and **2 km movement threshold** so short trips or quick app switches skip redundant reverse-geocoding and weather API calls.
- **All 4 Native Widgets (iOS WidgetKit + Android AppWidgets)**:
  - **Small (2×2)** — City, current temperature, weather glyph, condition, High/Low.
  - **Medium (4×2)** — Current summary + 6-hour forecast strip.
  - **Large (4×4)** — Current summary + 6-hour strip + 5-day forecast with temperature range bars.
  - **Lock Screen** — iOS `accessoryInline`, `accessoryCircular` temperature gauge, `accessoryRectangular`, and Android translucent quick-glance/keyguard widget.
- **In-App Widget Studio**: Live interactive preview of Home Screen & Lock Screen widgets across weather atmospheres (`Live`, `Clear`, `Cloudy`, `Rain`, `Night`, `Snow`) with one-tap native widget sync.

---

## Getting Started

```bash
flutter pub get
flutter run
```

### Native Widget Setup
- **Android**: All 4 `HomeWidgetProvider` implementations and XML layouts are pre-registered in `android/app/src/main/AndroidManifest.xml` and work out of the box.
- **iOS (WidgetKit)**: Pre-built SwiftUI widgets and App Group entitlements (`group.com.skyline.weather`) live in `ios/WeatherWidgets/`. See [WIDGET_SETUP.md](WIDGET_SETUP.md) for the 3-step Xcode target setup.

---

## Verification

```bash
dart analyze --fatal-infos
flutter test
```
