package com.example.weather_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Đọc dữ liệu do Flutter lưu qua home_widget và vẽ widget.
 * Cả nhiệt độ °C và °F đều được lưu sẵn nên luôn hiển thị đồng thời.
 */
class WeatherWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.weather_widget).apply {
                setTextViewText(R.id.tv_city, widgetData.getString("city", "Thời tiết"))
                setTextViewText(R.id.tv_emoji, widgetData.getString("emoji", "🌤️"))
                setTextViewText(R.id.tv_temp_c, widgetData.getString("temp_c", "--°C"))
                setTextViewText(R.id.tv_temp_f, widgetData.getString("temp_f", "--°F"))
                setTextViewText(R.id.tv_desc, widgetData.getString("desc", "Mở ứng dụng để tải dữ liệu"))
                setTextViewText(R.id.tv_hilo, widgetData.getString("hilo", ""))

                val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
