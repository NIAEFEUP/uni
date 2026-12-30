import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:uni/controller/fetchers/academics/exam_fetcher.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/model/entities/exam.dart';
import 'package:uni/model/providers/riverpod/cached_async_notifier.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:uni/utils/exam_merger.dart';

final examProvider = AsyncNotifierProvider<ExamNotifier, List<Exam>?>(
  ExamNotifier.new,
);

class ExamNotifier extends CachedAsyncNotifier<List<Exam>> {
  /// The last exams shown to this user.
  ///
  /// After a logout, [state] still has the exams of the previous user.
  List<Exam> _shown = [];

  @override
  Duration? get cacheDuration => const Duration(days: 1);

  @override
  Future<List<Exam>?> build() {
    _shown = [];
    return super.build();
  }

  @override
  void onStateChanged(List<Exam>? newState) => _shown = newState ?? [];

  @override
  Future<List<Exam>> loadFromStorage() async {
    return Database().exams;
  }

  @protected
  Future<void> saveToStorage(List<Exam> exams) => Database().saveExams(exams);

  @override
  Future<List<Exam>?> loadFromRemote() async {
    final currentRef = ref;
    final session = await currentRef.read(sessionProvider.future);
    if (session == null) {
      return null;
    }

    final fetched = await ExamFetcher().fetchExams(session);
    if (!currentRef.mounted) {
      return null;
    }

    final saved = _shown;
    final exams = mergeExams(
      [
        // A page that failed could have any of the saved exams, so all are kept.
        if (!fetched.complete) ...saved,
        ...fetched.exams,
      ],
      currentRef.read(profileProvider).value?.courseUnits ?? [],
      acronyms: {
        for (final exam in saved.where(hasAcronym))
          exam.occurrId: exam.subjectAcronym,
      },
    );
    await saveToStorage(exams);

    if (!exams.every(hasAcronym)) {
      unawaited(_fillInAcronyms(session));
    }
    return exams;
  }

  /// Replaces the names shown in place of the acronyms, in the background.
  Future<void> _fillInAcronyms(Session session) async {
    final currentRef = ref;
    try {
      // Lets the exams be shown first.
      await Future<void>.delayed(Duration.zero);
      if (!currentRef.mounted) {
        return;
      }

      var profile = currentRef.read(profileProvider).value;
      if (profile == null || profile.courseUnits.isEmpty) {
        profile = await currentRef.read(profileProvider.future);
      }
      if (!currentRef.mounted) {
        return;
      }

      final courseUnits = profile?.courseUnits ?? [];
      final missing = mergeExams(
        _shown,
        courseUnits,
      ).whereNot(hasAcronym).map((exam) => exam.occurrId).toSet();
      final acronyms = await ExamFetcher().fetchAcronyms(missing, session);

      if (!currentRef.mounted) {
        return;
      }

      final exams = mergeExams(_shown, courseUnits, acronyms: acronyms);
      if (const ListEquality<Exam>().equals(exams, _shown)) {
        return;
      }
      await saveToStorage(exams);
      updateState(exams);
    } catch (err, st) {
      Logger().w('Failed to fill in acronyms', error: err, stackTrace: st);
    }
  }
}
