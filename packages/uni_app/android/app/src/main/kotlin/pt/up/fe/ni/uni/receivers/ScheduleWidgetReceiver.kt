package pt.up.fe.ni.uni.receivers

import pt.up.fe.ni.uni.widgets.ScheduleWidget

class ScheduleWidgetReceiver : LectureWidgetReceiver<ScheduleWidget>() {
    override val glanceAppWidget = ScheduleWidget()
}