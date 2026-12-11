import 'package:flutter/material.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/providers/riverpod/schedule_view_mode_provider.dart';
import 'package:uni/model/utils/time/week.dart';
import 'package:uni/view/academic_path/widgets/schedule_calendar_view.dart';
import 'package:uni/view/academic_path/widgets/schedule_list_view.dart';

class SchedulePageView extends StatelessWidget {
  SchedulePageView(
    this.lectures, {
    required this.now,
    required this.viewMode,
    required DateTime startOfWeek,
    this.showClassNumber = false,
    this.bottomPadding = 120,
    super.key,
  }) : currentWeek = Week(start: startOfWeek);

  final ScheduleViewMode viewMode;
  final DateTime now;
  final List<Lecture> lectures;
  final Week currentWeek;
  final bool showClassNumber;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return viewMode == ScheduleViewMode.list
        ? ScheduleListView(
            lectures: lectures,
            now: now,
            currentWeek: currentWeek,
            showClassNumber: showClassNumber,
          )
        : ScheduleCalendarView(
            lectures,
            startOfWeek: currentWeek.start,
            now: now,
            bottomPadding: bottomPadding,
          );
  }
}
