package com.skyline.skyline_weather.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.skyline.skyline_weather.R
import es.antonborri.home_widget.HomeWidgetProvider

class LockScreenWeatherWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = WeatherWidgetSupport.parse(widgetData)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_weather_lock).apply {
                setTextViewText(R.id.widget_lock_icon, data.emoji)
                setTextViewText(R.id.widget_lock_temp, "${data.temperature}°")
                setTextViewText(
                    R.id.widget_lock_title,
                    "${data.cityName} · ${data.shortCondition}",
                )
                setTextViewText(
                    R.id.widget_lock_range,
                    "H:${data.highTemp}°  L:${data.lowTemp}°",
                )
                setOnClickPendingIntent(
                    R.id.widget_lock_root,
                    WeatherWidgetSupport.launchAppPendingIntent(context, 104),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
