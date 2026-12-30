package pt.up.fe.ni.uni.widgets

import android.content.SharedPreferences
import com.google.gson.Gson
import com.google.gson.reflect.TypeToken
import java.time.LocalDateTime

/**
 * How long before its end a lecture leaves the widget. Android can delay the redraw by
 * this much, so starting early means the next lecture is showing by the time it ends.
 */
internal const val HIDE_BEFORE_END_MINUTES = 10L

/** Reads the lectures saved by Flutter, leaving out the ones that ended or are about to. */
internal fun upcomingLectures(preferences: SharedPreferences): List<Map<String, Any>> {
    val json = preferences.getString("schedule_data", null) ?: return emptyList()

    val lectures = try {
        val type = object : TypeToken<List<Map<String, Any>>>() {}.type
        Gson().fromJson<List<Map<String, Any>>>(json, type)
    } catch (e: Exception) {
        emptyList()
    }

    val now = LocalDateTime.now()
    return lectures.filter { lectureHideTime(it)?.isAfter(now) ?: false }
}

internal fun lectureHideTime(lecture: Map<String, Any>): LocalDateTime? =
    ScheduleWidget().parseDateTime(lecture["endTime"] as? String)
        ?.minusMinutes(HIDE_BEFORE_END_MINUTES)
