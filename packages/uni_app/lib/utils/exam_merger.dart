import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/exam.dart';

/// Joins the [exams] read from several SIGARRA pages into one list.
///
/// Finished exams are removed, a repeated exam keeps only its last entry, and
/// the result is sorted by start time. The acronyms are taken from
/// [courseUnits], and then from [acronyms], which maps the occurrence of a
/// course unit to its acronym.
List<Exam> mergeExams(
  Iterable<Exam> exams,
  List<CourseUnit> courseUnits, {
  Map<String, String> acronyms = const {},
}) {
  // Not by ID, because older versions of the app saved exams with other IDs.
  final uniqueExams = <(String, String, DateTime), Exam>{
    for (final exam in exams)
      if (!exam.hasEnded())
        (exam.occurrId, exam.examType, exam.start): _withAcronym(
          exam,
          _findAcronym(exam, courseUnits) ?? acronyms[exam.occurrId],
        ),
  };

  return uniqueExams.values.toList()
    ..sort((a, b) => a.start.compareTo(b.start));
}

/// Whether the acronym is known, instead of having the name in its place.
bool hasAcronym(Exam exam) => exam.subjectAcronym != exam.subject;

Exam _withAcronym(Exam exam, String? acronym) => Exam(
  exam.id,
  exam.start,
  exam.finish,
  acronym ?? exam.subjectAcronym,
  exam.subject,
  exam.rooms,
  exam.examType,
  exam.occurrId,
);

String? _findAcronym(Exam exam, List<CourseUnit> courseUnits) {
  // UCs from past years are saved with their code in place of the acronym.
  final ucsWithAcronym = courseUnits.where((uc) => uc.abbreviation != uc.code);

  for (final uc in ucsWithAcronym) {
    if (uc.occurrId.toString() == exam.occurrId) {
      return uc.abbreviation;
    }
  }

  // The saved occurrence of a retaken UC can be from another year.
  for (final uc in ucsWithAcronym) {
    if (uc.name == exam.subject) {
      return uc.abbreviation;
    }
  }

  return null;
}
