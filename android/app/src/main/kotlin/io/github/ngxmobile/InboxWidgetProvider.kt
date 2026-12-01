package io.github.ngxmobile

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Date

/**
 * Home screen widget: number of documents in the inbox and buttons for
 * scanning and uploading. The values are written by the Flutter side
 * (lib/services/inbox_widget.dart) after syncs; the widget never contacts
 * the server. Taps open the app through the same ngxmobile:// links as the
 * app shortcuts, so the app lock still applies.
 */
class InboxWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, build(context, widgetData))
        }
    }

    private fun build(context: Context, data: SharedPreferences): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_inbox)
        val count = data.getInt("inbox_count", -1)
        val hidden = data.getBoolean("hidden", false)
        val profile = data.getString("profile", null)
        val updated = data.getLong("updated", 0L)

        views.setTextViewText(
            R.id.widget_count,
            when {
                count < 0 -> "–"
                hidden -> "•••"
                else -> count.toString()
            },
        )
        val subtitle = when {
            count < 0 -> context.getString(R.string.widget_not_signed_in)
            hidden -> context.getString(R.string.widget_hidden)
            updated > 0 -> listOfNotNull(
                profile,
                context.getString(R.string.widget_updated, DateFormat.getTimeFormat(context).format(Date(updated))),
            ).joinToString("\n")
            else -> profile ?: ""
        }
        views.setTextViewText(R.id.widget_subtitle, subtitle)
        views.setViewVisibility(R.id.widget_subtitle, if (subtitle.isEmpty()) View.GONE else View.VISIBLE)

        views.setOnClickPendingIntent(R.id.widget_header, open(context, 1, "ngxmobile://app/documents?inbox=1"))
        views.setOnClickPendingIntent(R.id.widget_scan, open(context, 2, "ngxmobile://app/upload?scan=1"))
        views.setOnClickPendingIntent(R.id.widget_upload, open(context, 3, "ngxmobile://app/upload"))
        return views
    }

    private fun open(context: Context, requestCode: Int, link: String): PendingIntent {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(link), context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}
