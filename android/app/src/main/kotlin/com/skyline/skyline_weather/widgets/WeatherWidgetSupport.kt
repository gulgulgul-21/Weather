package com.skyline.skyline_weather.widgets

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import com.skyline.skyline_weather.MainActivity
import com.skyline.skyline_weather.R
import org.json.JSONArray
import org.json.JSONObject

data class HourlySlotData(
    val label: String,
    val temp: Int,
    val emoji: String,
    val precipProb: Int,
)

data class DailySlotData(
    val day: String,
    val low: Int,
    val high: Int,
    val emoji: String,
    val precipProb: Int,
)

data class ParsedWidgetSnapshot(
    val cityName: String,
    val temperature: Int,
    val highTemp: Int,
    val lowTemp: Int,
    val shortCondition: String,
    val emoji: String,
    val themeKey: String,
    val hourly: List<HourlySlotData>,
    val daily: List<DailySlotData>,
)

object WeatherWidgetSupport {

    fun parse(prefs: SharedPreferences): ParsedWidgetSnapshot {
        val rawJson = prefs.getString("weather_snapshot_json", null)
        if (!rawJson.isNullOrBlank()) {
            try {
                val root = JSONObject(rawJson)
                return ParsedWidgetSnapshot(
                    cityName = root.optString("cityName", "Bangkok"),
                    temperature = root.optInt("temperature", 31),
                    highTemp = root.optInt("highTemp", 34),
                    lowTemp = root.optInt("lowTemp", 25),
                    shortCondition = root.optString("shortCondition", "Clear"),
                    emoji = root.optString("emoji", "☀"),
                    themeKey = root.optString("themeKey", "clear_day"),
                    hourly = parseHourly(root.optJSONArray("hourly")),
                    daily = parseDaily(root.optJSONArray("daily")),
                )
            } catch (_: Exception) {
                // Fall back to flat preference keys below.
            }
        }

        return ParsedWidgetSnapshot(
            cityName = prefs.getString("city_name", "Bangkok") ?: "Bangkok",
            temperature = prefs.getInt("temperature", 31),
            highTemp = prefs.getInt("high_temp", 34),
            lowTemp = prefs.getInt("low_temp", 25),
            shortCondition = prefs.getString("short_condition", "Clear") ?: "Clear",
            emoji = prefs.getString("weather_emoji", "☀") ?: "☀",
            themeKey = prefs.getString("theme_key", "clear_day") ?: "clear_day",
            hourly = defaultHourly(),
            daily = defaultDaily(),
        )
    }

    fun backgroundDrawableFor(themeKey: String): Int {
        return when (themeKey) {
            "clear_day" -> R.drawable.bg_widget_clear_day
            "partly_cloudy_day", "cloudy_day", "fog_day" -> R.drawable.bg_widget_cloudy
            "rain_day", "rain_night", "storm" -> R.drawable.bg_widget_rain
            "snow_day", "snow_night" -> R.drawable.bg_widget_snow
            else -> R.drawable.bg_widget_night
        }
    }

    fun launchAppPendingIntent(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun parseHourly(array: JSONArray?): List<HourlySlotData> {
        if (array == null || array.length() == 0) return defaultHourly()
        val list = mutableListOf<HourlySlotData>()
        for (i in 0 until minOf(array.length(), 6)) {
            val item = array.optJSONObject(i) ?: continue
            list.add(
                HourlySlotData(
                    label = item.optString("label", "--"),
                    temp = item.optInt("temp", 0),
                    emoji = item.optString("emoji", "☀"),
                    precipProb = item.optInt("precipProb", 0),
                )
            )
        }
        return if (list.isEmpty()) defaultHourly() else list
    }

    private fun parseDaily(array: JSONArray?): List<DailySlotData> {
        if (array == null || array.length() == 0) return defaultDaily()
        val list = mutableListOf<DailySlotData>()
        for (i in 0 until minOf(array.length(), 5)) {
            val item = array.optJSONObject(i) ?: continue
            list.add(
                DailySlotData(
                    day = item.optString("day", "--"),
                    low = item.optInt("low", 0),
                    high = item.optInt("high", 0),
                    emoji = item.optString("emoji", "☀"),
                    precipProb = item.optInt("precipProb", 0),
                )
            )
        }
        return if (list.isEmpty()) defaultDaily() else list
    }

    private fun defaultHourly(): List<HourlySlotData> = listOf(
        HourlySlotData("Now", 31, "☀", 0),
        HourlySlotData("13", 32, "☀", 5),
        HourlySlotData("14", 34, "⛅", 10),
        HourlySlotData("15", 33, "⛅", 15),
        HourlySlotData("16", 32, "☁", 20),
        HourlySlotData("17", 30, "⛅", 10),
    )

    private fun defaultDaily(): List<DailySlotData> = listOf(
        DailySlotData("Today", 25, 34, "☀", 10),
        DailySlotData("Wed", 25, 33, "⛅", 15),
        DailySlotData("Thu", 24, 32, "🌧", 55),
        DailySlotData("Fri", 24, 31, "⛅", 20),
        DailySlotData("Sat", 25, 33, "☀", 5),
    )
}
