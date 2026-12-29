package com.skyline.skyline_weather.widgets

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import com.skyline.skyline_weather.R
import es.antonborri.home_widget.HomeWidgetProvider

class SmallWeatherWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = WeatherWidgetSupport.parse(widgetData)
        val bgDrawable = WeatherWidgetSupport.backgroundDrawableFor(data.themeKey)

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_weather_small).apply {
                setInt(R.id.widget_small_root, "setBackgroundResource", bgDrawable)
                setTextViewText(R.id.widget_small_city, data.cityName)
                setTextViewText(R.id.widget_small_temp, "${data.temperature}°")
                setTextViewText(R.id.widget_small_icon, data.emoji)
                setTextViewText(R.id.widget_small_condition, data.shortCondition)
                setTextViewText(R.id.widget_small_hl, "H:${data.highTemp}°  L:${data.lowTemp}°")
                setOnClickPendingIntent(
                    R.id.widget_small_root,
                    WeatherWidgetSupport.launchAppPendingIntent(context, 101),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
