package com.skyline.skyline_weather.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.skyline.skyline_weather.R
import es.antonborri.home_widget.HomeWidgetProvider

class LargeWeatherWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = WeatherWidgetSupport.parse(widgetData)
        val bgDrawable = WeatherWidgetSupport.backgroundDrawableFor(data.themeKey)

        val hourTimeIds = intArrayOf(
            R.id.lg_hour_time_0, R.id.lg_hour_time_1, R.id.lg_hour_time_2,
            R.id.lg_hour_time_3, R.id.lg_hour_time_4, R.id.lg_hour_time_5,
        )
        val hourIconIds = intArrayOf(
            R.id.lg_hour_icon_0, R.id.lg_hour_icon_1, R.id.lg_hour_icon_2,
            R.id.lg_hour_icon_3, R.id.lg_hour_icon_4, R.id.lg_hour_icon_5,
        )
        val hourTempIds = intArrayOf(
            R.id.lg_hour_temp_0, R.id.lg_hour_temp_1, R.id.lg_hour_temp_2,
            R.id.lg_hour_temp_3, R.id.lg_hour_temp_4, R.id.lg_hour_temp_5,
        )

        val dayNameIds = intArrayOf(
            R.id.lg_day_name_0, R.id.lg_day_name_1, R.id.lg_day_name_2,
            R.id.lg_day_name_3, R.id.lg_day_name_4,
        )
        val dayIconIds = intArrayOf(
            R.id.lg_day_icon_0, R.id.lg_day_icon_1, R.id.lg_day_icon_2,
            R.id.lg_day_icon_3, R.id.lg_day_icon_4,
        )
        val dayLowIds = intArrayOf(
            R.id.lg_day_low_0, R.id.lg_day_low_1, R.id.lg_day_low_2,
            R.id.lg_day_low_3, R.id.lg_day_low_4,
        )
        val dayHighIds = intArrayOf(
            R.id.lg_day_high_0, R.id.lg_day_high_1, R.id.lg_day_high_2,
            R.id.lg_day_high_3, R.id.lg_day_high_4,
        )

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_weather_large).apply {
                setInt(R.id.widget_large_root, "setBackgroundResource", bgDrawable)
                setTextViewText(R.id.widget_lg_city, data.cityName)
                setTextViewText(R.id.widget_lg_temp, "${data.temperature}°")
                setTextViewText(R.id.widget_lg_icon, data.emoji)
                setTextViewText(R.id.widget_lg_condition, data.shortCondition)
                setTextViewText(R.id.widget_lg_hl, "H:${data.highTemp}°  L:${data.lowTemp}°")

                for (i in 0 until minOf(data.hourly.size, 6)) {
                    val slot = data.hourly[i]
                    setTextViewText(hourTimeIds[i], slot.label)
                    setTextViewText(hourIconIds[i], slot.emoji)
                    setTextViewText(hourTempIds[i], "${slot.temp}°")
                }

                for (i in 0 until minOf(data.daily.size, 5)) {
                    val day = data.daily[i]
                    setTextViewText(dayNameIds[i], day.day)
                    setTextViewText(dayIconIds[i], day.emoji)
                    setTextViewText(dayLowIds[i], "${day.low}°")
                    setTextViewText(dayHighIds[i], "${day.high}°")
                }

                setOnClickPendingIntent(
                    R.id.widget_large_root,
                    WeatherWidgetSupport.launchAppPendingIntent(context, 103),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
