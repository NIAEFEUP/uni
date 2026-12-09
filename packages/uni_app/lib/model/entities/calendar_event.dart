import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:objectbox/objectbox.dart';
import 'package:uni/generated/l10n/l10n.dart';
import 'package:uni/model/entities/app_locale.dart';
import 'package:uni/utils/date_time_formatter.dart';

part '../../generated/model/entities/calendar_event.g.dart';

@JsonSerializable()
@Entity()
class CalendarEvent {
  CalendarEvent({required this.name, this.startDate, this.endDate});
  factory CalendarEvent.fromJson(Map<String, dynamic> json) =>
      _$CalendarEventFromJson(json);
  String name;

  @JsonKey(name: 'start_date')
  DateTime? startDate;

  @JsonKey(name: 'end_date')
  DateTime? endDate;

  @Id()
  int? uniqueId;

  /// Formats the event's date range into a two-part list: [dateRange, year].
  /// Returns ['TBD', ''] when both startDate and endDate are null.
  List<String> getFormattedPeriod(BuildContext context, AppLocale locale) {
    if (startDate == null && endDate == null) {
      return [S.of(context).tbd, ''];
    }

    if (startDate == null && endDate != null) {
      final day = endDate!.day.toString();
      final month = endDate!.shortMonth(locale);
      return ['${S.of(context).until} $day $month', endDate!.year.toString()];
    }

    final period = <String>[];
    String timePeriod;

    final year = startDate!.year.toString();
    final month = startDate!.shortMonth(locale);
    final day = startDate!.day.toString();

    if (endDate == null || startDate == endDate) {
      timePeriod = '$day $month';
      period
        ..add(timePeriod)
        ..add(year);
      return period;
    }

    final dayEnd = endDate!.day.toString();
    final yearEnd = endDate!.year.toString();
    final monthEnd = endDate!.shortMonth(locale);

    if (year == yearEnd) {
      if (month == monthEnd) {
        timePeriod = '$day-$dayEnd $month'; // e.g., 1-5 fev
      } else {
        timePeriod = '$day $month - $dayEnd $monthEnd'; // e.g., 30 jan - 5 fev
      }
      period
        ..add(timePeriod)
        ..add(year);
    } else {
      timePeriod =
          '$day $month - $dayEnd $monthEnd'; // e.g., 30 jan 2023 - 5 fev 2024

      period
        ..add(timePeriod)
        ..add('$year - $yearEnd');
    }
    return period;
  }

  Map<String, dynamic> toJson() => _$CalendarEventToJson(this);
}
