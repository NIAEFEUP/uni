package pt.up.fe.ni.uni.receivers

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import androidx.glance.appwidget.GlanceAppWidget
import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver
import es.antonborri.home_widget.HomeWidgetPlugin
import pt.up.fe.ni.uni.widgets.HIDE_BEFORE_END_MINUTES
import pt.up.fe.ni.uni.widgets.lectureHideTime
import pt.up.fe.ni.uni.widgets.upcomingLectures
import java.time.LocalDate
import java.time.ZoneId

/**
 * Redraws the widget when a lecture is about to end, the day changes or the device clock
 * changes, so it doesn't keep showing old information until the app is opened.
 */
abstract class LectureWidgetReceiver<T : GlanceAppWidget> : HomeWidgetGlanceWidgetReceiver<T>() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_REDRAW,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED -> {
                val manager = AppWidgetManager.getInstance(context)
                val ids = manager.getAppWidgetIds(ComponentName(context, javaClass))
                if (ids.isNotEmpty()) {
                    onUpdate(context, manager, ids)
                }
            }
            else -> super.onReceive(context, intent)
        }
    }

    // Also called when Flutter saves new lectures and after the device restarts
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        super.onUpdate(context, appWidgetManager, appWidgetIds)
        if (appWidgetIds.isNotEmpty()) {
            scheduleNextRedraw(context)
        }
    }

    // Called when the last widget of this type is removed
    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        alarmManager(context).cancel(redrawIntent(context))
    }

    private fun scheduleNextRedraw(context: Context) {
        val nextHide = upcomingLectures(HomeWidgetPlugin.getData(context))
            .mapNotNull { lectureHideTime(it) }
            .minOrNull()

        if (nextHide == null) {
            alarmManager(context).cancel(redrawIntent(context))
            return
        }

        // At midnight, tomorrow's lectures become today's and stop showing the day
        val nextRedraw = minOf(nextHide, LocalDate.now().plusDays(1).atStartOfDay())

        // Replaces the previous alarm. It is inexact, because exact alarms need a
        // permission from the user, and doesn't wake the device just to redraw.
        alarmManager(context).setWindow(
            AlarmManager.RTC,
            nextRedraw.atZone(ZoneId.systemDefault()).toInstant().toEpochMilli(),
            ALARM_WINDOW_MILLIS,
            redrawIntent(context)
        )
    }

    private fun alarmManager(context: Context) =
        context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private fun redrawIntent(context: Context): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, javaClass).setAction(ACTION_REDRAW),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    private companion object {
        const val ACTION_REDRAW = "pt.up.fe.ni.uni.action.REDRAW_WIDGET"

        // 10 minutes is also the shortest window Android allows for inexact alarms
        const val ALARM_WINDOW_MILLIS = HIDE_BEFORE_END_MINUTES * 60 * 1000L
    }
}
