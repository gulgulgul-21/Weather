package com.skyline.skyline_weather.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.skyline.skyline_weather.R
import es.antonborri.home_widget.HomeWidgetProvider

class MediumWeatherWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = WeatherWidgetSupport.parse(widgetData)
        val bgDrawable = WeatherWidgetSupport.backgroundDrawableFor(data.themeKey)

        val timeIds = intArrayOf(
            R.id.med_hour_time_0, R.id.med_hour_time_1, R.id.med_hour_time_2,
            R.id.med_hour_time_3, R.id.med_hour_time_4, R.id.med_hour_time_5,
        )
        val iconIds = intArrayOf(
            R.id.med_hour_icon_0, R.id.med_hour_icon_1, R.id.med_hour_icon_2,
            R.id.med_hour_icon_3, R.id.med_hour_icon_4, R.id.med_hour_icon_5,
        )
        val tempIds = intArrayOf(
            R.id.med_hour_temp_0, R.id.med_hour_temp_1, R.id.med_hour_temp_2,
            R.id.med_hour_temp_3, R.id.med_hour_temp_4, R.id.med_hour_temp_5,
        )

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_weather_medium).apply {
                setInt(R.id.widget_medium_root, "setBackgroundResource", bgDrawable)
                setTextViewText(R.id.widget_med_city, data.cityName)
                setTextViewText(R.id.widget_med_temp, "${data.temperature}°")
                setTextViewText(R.id.widget_med_icon, data.emoji)
                setTextViewText(R.id.widget_med_condition, data.shortCondition)
                setTextViewText(R.id.widget_med_hl, "H:${data.highTemp}°  L:${data.lowTemp}°")

                for (i in 0 until minOf(data.hourly.size, 6)) {
                    val slot = data.hourly[i]
                    setTextViewText(timeIds[i], slot.label)
                    setTextViewText(iconIds[i], slot.emoji)
                    setTextViewText(tempIds[i], "${slot.temp}°")
                }

                setOnClickPendingIntent(
                    R.id.widget_medium_root,
                    WeatherWidgetSupport.launchAppPendingIntent(context, 102),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
