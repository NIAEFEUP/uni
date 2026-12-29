package pt.up.fe.ni.uni.widgets

import android.annotation.SuppressLint
import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.DpSize
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.PreviewSizeMode
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.action.actionStartActivity
import android.content.Intent
import androidx.glance.action.clickable
import androidx.glance.background
import pt.up.fe.ni.uni.MainActivity
import pt.up.fe.ni.uni.R
import androidx.glance.layout.*
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
//import androidx.glance.unit.ColorProvider
import androidx.glance.color.ColorProvider
import androidx.glance.LocalContext
import androidx.glance.layout.Alignment
import androidx.glance.state.GlanceStateDefinition
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import androidx.glance.currentState
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import java.time.temporal.ChronoUnit
import java.util.Locale

internal object WidgetTheme {
    val Background = ColorProvider(day = Color(0xFFFFF5F3), night = Color(0xFF2F0A0C))
    val PrimaryText = ColorProvider(day = Color(0xFF000000), night = Color(0xFFFFFFFF))
    val SecondaryText = ColorProvider(day = Color(0xFF888888), night = Color(0xFFE5C8C7))
    val Accent = ColorProvider(day = Color(0xFF6B1B1B), night = Color(0xFFE5C8C7))
    val CardBackground = ColorProvider(day = Color(0xFFF2E9E7), night = Color(0xFF4E3636))

    fun getBadgeColor(typeClass: String?): Color {
        return when (typeClass?.uppercase()) {
            "T" -> Color(0xFFFBC11F)
            "TP" -> Color(0xFFD3944C)
            "P" -> Color(0xFFAB4D39)
            "PL" -> Color(0xFF769C87)
            "OT" -> Color(0xFF7CA5B8)
            "TC" -> Color(0xFFCDBEB1)
            "S" ->  Color(0xFF917C9B)
            else -> Color(0xFFFBC11F) // Default to "T" color
        }
    }
}

class ScheduleWidget : GlanceAppWidget() {
    override val stateDefinition: GlanceStateDefinition<*> = HomeWidgetGlanceStateDefinition()

    override val sizeMode: SizeMode = SizeMode.Responsive(
        setOf(
            DpSize(110.dp, 110.dp), // Small (2x2)
            DpSize(250.dp, 110.dp)  // Wide (4x2)
        )
    )

    override val previewSizeMode: PreviewSizeMode = SizeMode.Responsive(
        setOf(
            DpSize(110.dp, 110.dp), // Small (2x2)
            DpSize(250.dp, 110.dp)  // Wide (4x2)
        )
    )

    override suspend fun providePreview(context: Context, widgetCategory: Int) {
        val sampleLectures = listOf(
            mapOf(
                "acronym" to "C",
                "subject" to "Compiladores",
                "typeClass" to "TP",
                "room" to "B102",
                "startTime" to "2024-05-11 09:00:00.000",
                "endTime" to "2024-05-11 11:00:00.000"
            ),
            mapOf(
                "acronym" to "IA",
                "subject" to "Inteligencia Artificial",
                "typeClass" to "PL",
                "room" to "B203",
                "startTime" to "2024-05-11 11:30:00.000",
                "endTime" to "2024-05-11 13:30:00.000"
            )
        )

        provideContent {
            val size = androidx.glance.LocalSize.current
            if (size.width >= 200.dp) {
                ScheduleWideWidget().WideWidgetUI(sampleLectures)
            } else {
                val nextLecture = sampleLectures.firstOrNull()
                val acronym = nextLecture?.let { it["acronym"] as? String }
                val subject = nextLecture?.let { it["subject"] as? String }
                val typeClass = nextLecture?.let { it["typeClass"] as? String }
                val room = nextLecture?.let { it["room"] as? String }
                val startTimeStr = nextLecture?.let { it["startTime"] as? String }
                WidgetUI(acronym, subject, typeClass, room, startTimeStr)
            }
        }
    }

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<HomeWidgetGlanceState>()
            val lectures = upcomingLectures(state.preferences)

            val size = androidx.glance.LocalSize.current
            if (size.width >= 200.dp) {
                ScheduleWideWidget().WideWidgetUI(lectures)
            } else {
                val nextLecture = lectures.firstOrNull()
                val acronym = nextLecture?.let { it["acronym"] as? String }
                val subject = nextLecture?.let { it["subject"] as? String }
                val typeClass = nextLecture?.let { it["typeClass"] as? String }
                val room = nextLecture?.let { it["room"] as? String }
                val startTimeStr = nextLecture?.let { it["startTime"] as? String }
                WidgetUI(acronym, subject, typeClass, room, startTimeStr)
            }
        }
    }

    @SuppressLint("RestrictedApi")
    @Composable
    fun WidgetUI(
        acronym: String?,
        subject: String?,
        typeClass: String?,
        room: String?,
        startTimeStr: String?
    ) {
        val badgeColor = WidgetTheme.getBadgeColor(typeClass)

        val context = LocalContext.current
        val displayTime = formatTime(startTimeStr)
        val displayDay = formatDay(startTimeStr)

        Box(
            modifier = GlanceModifier
                .fillMaxSize()
                .appWidgetBackground()
                .background(WidgetTheme.Background)
                .cornerRadius(R.dimen.widget_radius)
                .padding(12.dp)
                .clickable(actionStartActivity(Intent(context, MainActivity::class.java))),
            contentAlignment = Alignment.TopStart
        ) {
            if (acronym == null) {
                Box(modifier = GlanceModifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                    Text(text = "No upcoming classes", style = TextStyle(color = WidgetTheme.SecondaryText))
                }
            } else {
                Column(modifier = GlanceModifier.fillMaxSize()) {
                    // Top Row: Time and Badge
                    Row(
                        modifier = GlanceModifier.fillMaxWidth(),
                        horizontalAlignment = Alignment.Start,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = displayTime,
                            style = TextStyle(
                                fontSize = 20.sp,
                                fontWeight = FontWeight.Bold,
                                color = WidgetTheme.PrimaryText
                            )
                        )
                        Spacer(modifier = GlanceModifier.defaultWeight())
                        Box(
                            modifier = GlanceModifier
                                .background(badgeColor)
                                .cornerRadius(100.dp)
                                .padding(horizontal = 12.dp, vertical = 4.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = typeClass ?: "",
                                style = TextStyle(
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Medium,
                                    color = ColorProvider(Color.White, Color.White)
                                )
                            )
                        }
                    }

                    // The day takes the place of the gap, so nothing below moves
                    if (displayDay != null) {
                        Text(
                            text = displayDay,
                            style = TextStyle(
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Medium,
                                color = WidgetTheme.SecondaryText
                            ),
                            maxLines = 1
                        )
                    } else {
                        Spacer(modifier = GlanceModifier.height(16.dp))
                    }

                    // Middle Section: Course Acronym and Name
                    Text(
                        text = acronym,
                        style = TextStyle(
                            fontSize = 28.sp,
                            fontWeight = FontWeight.Bold,
                            color = WidgetTheme.PrimaryText
                        )
                    )
                    Text(
                        text = subject ?: "",
                        style = TextStyle(
                            fontSize = 15.sp,
                            color = WidgetTheme.SecondaryText
                        )
                    )

                    Spacer(modifier = GlanceModifier.defaultWeight())

                    // Bottom Section: Location
                    Row(
                        modifier = GlanceModifier.fillMaxWidth(),
                        horizontalAlignment = Alignment.End,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Box(
                            modifier = GlanceModifier
                                .size(30.dp)
                                .background(WidgetTheme.Accent)
                                .cornerRadius(16.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Image(
                                provider = ImageProvider(R.drawable.ic_pin),
                                contentDescription = "Location",
                                modifier = GlanceModifier.size(18.dp)
                            )
                        }
                        Spacer(modifier = GlanceModifier.width(8.dp))
                        Text(
                            text = room ?: "",
                            style = TextStyle(
                                fontSize = 18.sp,
                                fontWeight = FontWeight.Bold,
                                color = WidgetTheme.PrimaryText
                            )
                        )
                    }
                }
            }
        }
    }

    internal fun parseDateTime(dateTimeStr: String?): LocalDateTime? {
        if (dateTimeStr == null) return null
        return try {
            // Flutter's DateTime.toString() returns "YYYY-MM-DD HH:MM:SS.mmm"
            // LocalDateTime.parse expects ISO format "YYYY-MM-DDTHH:MM:SS"
            val cleanStr = dateTimeStr.replace(" ", "T")
            LocalDateTime.parse(cleanStr)
        } catch (e: Exception) {
            null
        }
    }

    /** The day of the lecture, or null if it is today. */
    internal fun formatDay(startTimeStr: String?): String? {
        val day = parseDateTime(startTimeStr)?.toLocalDate() ?: return null
        val daysAway = ChronoUnit.DAYS.between(LocalDate.now(), day)
        if (daysAway <= 0) return null

        // A week or more away, the weekday alone could be mistaken for this week's
        val pattern = if (daysAway < 7) "EEE" else "d MMM"
        return day.format(DateTimeFormatter.ofPattern(pattern, Locale.getDefault()))
    }

    internal fun formatTime(startTimeStr: String?): String {
        return try {
            if (startTimeStr != null) {
                val timePart = startTimeStr.split(" ")[1]
                val parts = timePart.split(":")
                val hour = parts[0].toInt().toString().padStart(2, '0')
                val minute = parts[1]
                "$hour:$minute"
            } else {
                "--:--"
            }
        } catch (e: Exception) {
            "--:--"
        }
    }
}
