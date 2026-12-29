# Weather — Native Home Screen & Lock Screen Widget Setup

All four requested widget families are implemented for both **iOS (SwiftUI WidgetKit)** and **Android (Kotlin AppWidgets)** and synchronized automatically from Flutter via `home_widget` (`HomeWidgetService`).

| Widget | iOS WidgetKit Kind & Families | Android Provider & Size |
|---|---|---|
| **Small (2×2)** | `SmallWeatherWidget` (`.systemSmall`) | `SmallWeatherWidgetProvider` (`2×2`) |
| **Medium (4×2)** | `MediumWeatherWidget` (`.systemMedium`) | `MediumWeatherWidgetProvider` (`4×2`) |
| **Large (4×4)** | `LargeWeatherWidget` (`.systemLarge`) | `LargeWeatherWidgetProvider` (`4×4`) |
| **Lock Screen** | `LockScreenWeatherWidget` (`.accessoryInline`, `.accessoryCircular`, `.accessoryRectangular`) | `LockScreenWeatherWidgetProvider` (`4×1`, `home_screen\|keyguard`) |

---

## Android (Ready Out of the Box)
Everything is already wired in `android/app/src/main/AndroidManifest.xml`, Kotlin providers under `android/app/src/main/kotlin/com/skyline/skyline_weather/widgets/`, and XML layouts/drawables under `android/app/src/main/res/`.

1. Run `flutter run` on an Android device or emulator.
2. Long-press the Home Screen (or Lock Screen on Android tablets/supported devices) → **Widgets** → **Weather**.
3. Place any of the 4 widgets; switching cities or tapping **Sync to Home & Lock Screen Widgets** inside the app updates them immediately.

---

## iOS (3-Step Xcode Target Attachment)
Because Xcode manages `.xcodeproj` target signing and extension build phases on macOS, all SwiftUI source files and App Group entitlements are ready under `ios/WeatherWidgets/`:

1. Open `ios/Runner.xcworkspace` in Xcode.
2. Choose **File → New → Target… → Widget Extension** (`Product Name: WeatherWidgets`, uncheck *Include Configuration App Intent* and *Include Live Activity*).
3. Replace the generated Swift files with the pre-built files in `ios/WeatherWidgets/`:
   - `WeatherWidgetData.swift`
   - `WeatherWidgetViews.swift`
   - `SkylineWeatherWidgets.swift`
4. Enable **Signing & Capabilities → + Capability → App Groups** on **both** `Runner` and `WeatherWidgets`, and select **`group.com.skyline.weather`** (matching `ios/Runner/Runner.entitlements`, `ios/WeatherWidgets/WeatherWidgets.entitlements`, and `HomeWidgetService.defaultAppGroupId`).
5. Run on iOS 17+ Simulator or physical iPhone and add **Skyline Weather** widgets to your Home Screen or Lock Screen!
