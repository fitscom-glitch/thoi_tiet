package com.example.weather_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * Widget thời tiết. Bố cục tự đổi theo kích thước người dùng kéo:
 * hẹp -> bản nhỏ; rộng -> bản đầy đủ, càng cao càng hiện thêm phần.
 * Đây cũng là widget cỡ vừa (giữ tên cũ để widget đã thêm vẫn dùng được).
 */
open class WeatherWidgetProvider : HomeWidgetProvider() {
    /** Kích thước (dp) dùng khi launcher không cho biết. */
    protected open val fallbackWidth = 340
    protected open val fallbackHeight = 180

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val data = parse(widgetData.getString("payload", null))
        appWidgetIds.forEach { id ->
            val options = appWidgetManager.getAppWidgetOptions(id)
            // Màn hình dọc: rộng = MIN_WIDTH, cao = MAX_HEIGHT.
            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                .takeIf { it > 0 } ?: fallbackWidth
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
                .takeIf { it > 0 } ?: fallbackHeight

            val views = if (width < 230) small(context, data) else wide(context, data, width, height)
            views.setOnClickPendingIntent(
                R.id.widget_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            )
            // Nút cập nhật ở góc: chạy hàm Dart nền, không mở app.
            views.setOnClickPendingIntent(
                R.id.btn_refresh,
                HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("weather://refresh"))
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId))
    }

    private fun parse(text: String?): JSONObject? =
        if (text == null) null else runCatching { JSONObject(text) }.getOrNull()

    private fun small(context: Context, data: JSONObject?): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_small)
        if (data == null) return views
        common(views, data)
        // Đang cập nhật hoặc báo lỗi: thay tạm dòng mô tả.
        data.optString("busy").takeIf { it.isNotEmpty() }?.let {
            views.setTextViewText(R.id.tv_desc, it)
        }
        views.setTextViewText(R.id.tv_hi, data.optString("hi"))
        views.setTextViewText(R.id.tv_lo, data.optString("lo"))
        return views
    }

    private fun wide(context: Context, data: JSONObject?, width: Int, height: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_wide)
        val showHours = height >= 142
        val showDetails = height >= 240
        // Phần trên cao khoảng 240dp, mỗi dòng ngày 24dp.
        val dayRows = ((height - 248) / 24).coerceIn(0, 5)

        views.setViewVisibility(R.id.box_hours, visible(showHours && data != null))
        views.setViewVisibility(R.id.box_details, visible(showDetails && data != null))
        views.setViewVisibility(R.id.box_days, visible(dayRows > 0 && data != null))
        // Widget hẹp (3 cột) không đủ chỗ cho cột mô tả bên phải.
        views.setViewVisibility(R.id.box_now, visible(width >= 300))
        if (data == null) return views

        common(views, data)
        views.setTextViewText(
            R.id.tv_updated,
            data.optString("busy").ifEmpty { data.optString("updated") }
        )
        views.setTextViewText(R.id.tv_feels, data.optString("feels"))
        views.setTextViewText(R.id.tv_hilo, data.optString("hilo"))

        val details = data.optJSONArray("details") ?: JSONArray()
        val labelIds = intArrayOf(
            R.id.tv_d0_label, R.id.tv_d1_label, R.id.tv_d2_label,
            R.id.tv_d3_label, R.id.tv_d4_label, R.id.tv_d5_label
        )
        val valueIds = intArrayOf(
            R.id.tv_d0_value, R.id.tv_d1_value, R.id.tv_d2_value,
            R.id.tv_d3_value, R.id.tv_d4_value, R.id.tv_d5_value
        )
        for (i in 0 until minOf(details.length(), labelIds.size)) {
            val item = details.getJSONObject(i)
            views.setTextViewText(labelIds[i], item.optString("label"))
            views.setTextViewText(valueIds[i], item.optString("value"))
        }

        views.removeAllViews(R.id.box_hours)
        val hours = data.optJSONArray("hours") ?: JSONArray()
        for (i in 0 until hours.length()) {
            val h = hours.getJSONObject(i)
            val row = RemoteViews(context.packageName, R.layout.widget_item_hour)
            row.setTextViewText(R.id.tv_h_time, h.optString("time"))
            row.setImageViewResource(R.id.iv_h_icon, icon(h.optString("icon")))
            row.setTextViewText(R.id.tv_h_c, h.optString("c"))
            row.setTextViewText(R.id.tv_h_f, h.optString("f"))
            views.addView(R.id.box_hours, row)
        }

        views.removeAllViews(R.id.box_days)
        val days = data.optJSONArray("days") ?: JSONArray()
        for (i in 0 until minOf(days.length(), dayRows)) {
            val d = days.getJSONObject(i)
            val row = RemoteViews(context.packageName, R.layout.widget_item_day)
            row.setTextViewText(R.id.tv_day, d.optString("day"))
            row.setImageViewResource(R.id.iv_day_icon, icon(d.optString("icon")))
            row.setTextViewText(R.id.tv_day_rain, d.optString("rain"))
            row.setTextViewText(R.id.tv_day_c, d.optString("c"))
            row.setTextViewText(R.id.tv_day_f, d.optString("f"))
            views.addView(R.id.box_days, row)
        }
        return views
    }

    private fun common(views: RemoteViews, data: JSONObject) {
        views.setInt(R.id.widget_root, "setBackgroundResource", background(data.optString("theme")))
        views.setTextViewText(R.id.tv_city, data.optString("city"))
        views.setImageViewResource(R.id.iv_icon, icon(data.optString("icon")))
        views.setTextViewText(R.id.tv_temp_c, data.optString("temp_c"))
        views.setTextViewText(R.id.tv_temp_f, data.optString("temp_f"))
        views.setTextViewText(R.id.tv_desc, data.optString("desc"))
    }

    private fun visible(show: Boolean) = if (show) View.VISIBLE else View.GONE

    private fun icon(key: String): Int = when (key) {
        "sun" -> R.drawable.ic_w_sun
        "moon" -> R.drawable.ic_w_moon
        "partly_day" -> R.drawable.ic_w_partly_day
        "partly_night" -> R.drawable.ic_w_partly_night
        "fog" -> R.drawable.ic_w_fog
        "drizzle" -> R.drawable.ic_w_drizzle
        "rain" -> R.drawable.ic_w_rain
        "snow" -> R.drawable.ic_w_snow
        "thunder" -> R.drawable.ic_w_thunder
        else -> R.drawable.ic_w_cloud
    }

    private fun background(theme: String): Int = when (theme) {
        "night" -> R.drawable.widget_bg_night
        "cloudy" -> R.drawable.widget_bg_cloudy
        "rain" -> R.drawable.widget_bg_rain
        "snow" -> R.drawable.widget_bg_snow
        "thunder" -> R.drawable.widget_bg_thunder
        else -> R.drawable.widget_bg_day
    }
}

/** Widget 2x2 trong danh sách widget. */
class WeatherWidgetSmall : WeatherWidgetProvider() {
    override val fallbackWidth = 170
    override val fallbackHeight = 170
}

/** Widget 4x4 trong danh sách widget. */
class WeatherWidgetLarge : WeatherWidgetProvider() {
    override val fallbackHeight = 380
}
