import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:uni/controller/fetchers/academics/schedule/schedule_fetcher.dart';
import 'package:uni/controller/fetchers/academics/schedule/schedule_fetcher_new_api.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/providers/riverpod/cached_async_notifier.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/model/services/widget_service.dart';
import 'package:uni/session/flows/base/session.dart';

final lectureProvider = AsyncNotifierProvider<LectureNotifier, List<Lecture>?>(
  LectureNotifier.new,
);

enum ScheduleStatus {
  /// The schedule has the lectures from all the faculties.
  complete,

  /// The schedule couldn't be updated, so the stored one is being shown.
  outdated,

  /// At least one faculty failed and there was no stored schedule with lectures
  /// from today onwards, so having no lectures to show doesn't mean that there
  /// are none.
  missingLectures,
}

/// The status of the schedule being shown, or null if there is none (e.g. while
/// it is loading).
final scheduleStatusProvider = Provider<ScheduleStatus?>((ref) {
  final lectures = ref.watch(lectureProvider);
  if (lectures.isLoading || lectures.hasError || lectures.value == null) {
    return null;
  }
  return ref.read(lectureProvider.notifier).status;
});

class LectureNotifier extends CachedAsyncNotifier<List<Lecture>> {
  @override
  Duration? get cacheDuration => const Duration(hours: 6);

  ScheduleStatus _status = ScheduleStatus.complete;

  /// Only meaningful when there is a schedule being shown, so widgets should use
  /// [scheduleStatusProvider] instead.
  ScheduleStatus get status => _status;

  @override
  bool get isRemoteDataComplete => _status == ScheduleStatus.complete;

  @override
  void onStateChanged(List<Lecture>? newState) {
    if (newState != null) {
      unawaited(WidgetService.updateScheduleWidget(newState));
    }
  }

  @override
  Future<List<Lecture>> loadFromStorage() async {
    final lectures = Database().lectures.toSet().toList();

    if (lectures.isEmpty) {
      unawaited(WidgetService.updateScheduleWidget(lectures));
    }

    return lectures;
  }

  @override
  Future<List<Lecture>?> loadFromRemote() async {
    // The status if this fails, in which case the stored schedule (if any) is the
    // one that is shown. It is only useful if not all of its lectures are over
    // (e.g. they are when a new semester starts).
    final storedLectures = await loadFromStorage();
    _status = _hasLecturesFromToday(storedLectures)
        ? ScheduleStatus.outdated
        : ScheduleStatus.missingLectures;

    final session = await ref.read(sessionProvider.future);

    if (session == null) {
      return null;
    }

    final result = await _getLectures(session);
    final lectures = result.lectures.toSet().toList();

    if (result.isIncomplete) {
      // The stored schedule has all the lectures published so far for the
      // academic year, so if it is still useful it is preferred over one that is
      // missing a faculty.
      return _status == ScheduleStatus.outdated ? storedLectures : lectures;
    }

    _status = ScheduleStatus.complete;

    try {
      await Database().saveLectures(lectures);
    } catch (err, st) {
      Logger().e(
        'Failed to save lectures to local database',
        error: err,
        stackTrace: st,
      );
    }

    return lectures;
  }

  // TODO: delete fallback fetcher code.
  Future<ScheduleResult> _getLectures(Session session) {
    return ScheduleFetcherNewApi().getLectures(session);
  }

  bool _hasLecturesFromToday(List<Lecture> lectures) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return lectures.any((lecture) => !lecture.startTime.isBefore(today));
  }
}
