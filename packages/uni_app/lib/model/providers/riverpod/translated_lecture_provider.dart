import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/providers/riverpod/current_unit_names_provider.dart';
import 'package:uni/model/providers/riverpod/lecture_provider.dart';

final translatedLectureProvider =
    AsyncNotifierProvider<TranslatedLectureNotifier, List<Lecture>?>(
      TranslatedLectureNotifier.new,
    );

class TranslatedLectureNotifier extends AsyncNotifier<List<Lecture>?> {
  @override
  Future<List<Lecture>?> build() async {
    final lectures = await ref.watch(lectureProvider.future);

    if (lectures == null) {
      return null;
    }

    final namesByOccurrId = await _loadNames();
    if (namesByOccurrId.isEmpty) {
      return lectures;
    }

    return lectures.map((l) => _translate(l, namesByOccurrId)).toList();
  }

  Future<Map<int, String>> _loadNames() async {
    try {
      return await ref.watch(currentUnitNamesProvider.future);
    } catch (err, st) {
      Logger().e('failure obtaining UC names', error: err, stackTrace: st);
      return {};
    }
  }

  /// Gets copy of the correctly translated lecture name
  Lecture _translate(Lecture lecture, Map<int, String> namesByOccurrId) {
    final name = namesByOccurrId[lecture.occurrId];
    return name == null ? lecture : lecture.copyWith(subject: name);
  }
}
