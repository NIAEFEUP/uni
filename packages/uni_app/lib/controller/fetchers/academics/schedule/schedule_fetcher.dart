import 'package:uni/controller/fetchers/core/session_dependent_fetcher.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/utils/time/week.dart';
import 'package:uni/session/flows/base/session.dart';

/// Class for fetching the user's schedule.
abstract class ScheduleFetcher extends SessionDependentFetcher {
  // Returns the user's lectures.
  Future<ScheduleResult> getLectures(Session session, {int? lectiveYear});

  List<Week> getWeeks(DateTime now) {
    final week = Week(start: now);

    // In a 7-day period, there are at most 2 weeks. According to SIGARRA
    // convention, weeks start on Sundays.
    // Also, for `nextWeek`, we can't use `thisWeek.next()` because it could
    // return a week that doesn't intersect `week` (if `week` starts on a
    // Sunday).
    final thisWeek = week.endingOn(DateTime.sunday);
    final nextWeek = week.startingOn(DateTime.sunday);

    return thisWeek == nextWeek ? [thisWeek] : [thisWeek, nextWeek];
  }

  int getLectiveYear(DateTime date) {
    return date.month < 8 ? date.year - 1 : date.year;
  }

  /// Returns [Dates].
  List<Dates> getDates() {
    final date = DateTime.now();

    final weeks = getWeeks(date);
    final lectiveYear = getLectiveYear(date);

    return weeks.map((week) => Dates(week, lectiveYear)).toList();
  }
}

/// The lectures that were fetched and whether any faculty is missing from them.
class ScheduleResult {
  ScheduleResult(this.lectures, {this.isIncomplete = false});
  final List<Lecture> lectures;

  /// True when at least one faculty failed, so [lectures] may be missing some.
  final bool isIncomplete;
}

/// Stores the start and end dates of the week and the current lective year.
class Dates {
  Dates(this.week, this.lectiveYear);
  final Week week;
  final int lectiveYear;

  String _toSigarraDate(DateTime date) {
    return date.year.toString().padLeft(4, '0') +
        date.month.toString().padLeft(2, '0') +
        date.day.toString().padLeft(2, '0');
  }

  String get asSigarraWeekStart => _toSigarraDate(week.start);
  String get asSigarraWeekEnd =>
      _toSigarraDate(week.end.subtract(const Duration(days: 1)));
}
