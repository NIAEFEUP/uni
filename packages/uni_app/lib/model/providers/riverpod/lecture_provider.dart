import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:uni/controller/fetchers/academics/schedule/schedule_fetcher.dart';
import 'package:uni/controller/fetchers/academics/schedule/schedule_fetcher_new_api.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/providers/riverpod/cached_async_notifier.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/session/flows/base/session.dart';

final lectureProvider = AsyncNotifierProvider<LectureNotifier, List<Lecture>?>(
  LectureNotifier.new,
);

class LectureNotifier extends CachedAsyncNotifier<List<Lecture>> {
  @override
  Duration? get cacheDuration => const Duration(hours: 6);

  bool _isRemoteDataComplete = true;

  @override
  bool get isRemoteDataComplete => _isRemoteDataComplete;

  @override
  Future<List<Lecture>> loadFromStorage() async {
    return Database().lectures.toSet().toList();
  }

  @override
  Future<List<Lecture>?> loadFromRemote() async {
    final session = await ref.read(sessionProvider.future);

    if (session == null) {
      return null;
    }

    final result = await _getLectures(session);
    final lectures = result.lectures.toSet().toList();
    _isRemoteDataComplete = !result.isIncomplete;

    if (result.isIncomplete) {
      // The stored schedule has all the lectures published so far for the
      // academic year, so it is preferred over one that is missing a faculty,
      // unless all of its lectures are over (e.g. when a new semester starts).
      final storedLectures = await loadFromStorage();
      return _hasLecturesFromToday(storedLectures) ? storedLectures : lectures;
    }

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
