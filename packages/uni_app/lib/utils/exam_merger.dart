import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/exam.dart';

/// Joins the [exams] read from several SIGARRA pages into one list.
///
/// Repeated and finished exams are removed, the acronyms are taken from
/// [courseUnits], and the result is sorted by start time.
List<Exam> mergeExams(Iterable<Exam> exams, List<CourseUnit> courseUnits) {
  final examsById = <String, Exam>{
    for (final exam in exams)
      if (!exam.hasEnded()) exam.id: _withAcronym(exam, courseUnits),
  };

  return examsById.values.toList()..sort((a, b) => a.start.compareTo(b.start));
}

Exam _withAcronym(Exam exam, List<CourseUnit> courseUnits) => Exam(
  exam.id,
  exam.start,
  exam.finish,
  _findAcronym(exam, courseUnits) ?? exam.subject,
  exam.subject,
  exam.rooms,
  exam.examType,
  exam.occurrId,
);

String? _findAcronym(Exam exam, List<CourseUnit> courseUnits) {
  for (final uc in courseUnits) {
    if (uc.occurrId.toString() == exam.occurrId) {
      return uc.abbreviation;
    }
  }

  // The saved occurrence of a retaken UC can be from another year.
  for (final uc in courseUnits) {
    if (uc.name == exam.subject) {
      return uc.abbreviation;
    }
  }

  return null;
}
