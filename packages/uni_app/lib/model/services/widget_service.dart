import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import 'package:uni/model/entities/lecture.dart';

class WidgetService {
  /// iOS
  static const iOSWidgetAppGroupId = 'group.pt.up.fe.ni.uni';
  static const iOSWidgetName = 'ScheduleWidget';

  /// Android
  static const androidPackagePrefix = 'pt.up.fe.ni.uni';
  static const androidWidgetName =
      '$androidPackagePrefix.receivers.ScheduleWidgetReceiver';
  static const androidWidgetWideName =
      '$androidPackagePrefix.receivers.ScheduleWidgetWideReceiver';

  static const _maxLectures = 20;

  /// Called in main.dart
  static Future<void> initialize() async {
    await HomeWidget.setAppGroupId(iOSWidgetAppGroupId);
  }

  /// Saves the next lectures for the native widgets and redraws them.
  static Future<void> updateScheduleWidget(List<Lecture> lectures) async {
    final now = DateTime.now();
    final upcomingLectures =
        lectures.where((lecture) => lecture.endTime.isAfter(now)).toList()
          ..sort((a, b) => a.compare(b));

    final jsonData = jsonEncode(
      upcomingLectures
          .take(_maxLectures)
          .map((lecture) => lecture.toJson())
          .toList(),
    );
    await HomeWidget.saveWidgetData('schedule_data', jsonData);

    await HomeWidget.updateWidget(
      iOSName: iOSWidgetName,
      qualifiedAndroidName: androidWidgetName,
    );

    await HomeWidget.updateWidget(
      iOSName: iOSWidgetName,
      qualifiedAndroidName: androidWidgetWideName,
    );
  }
}
