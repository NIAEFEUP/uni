import 'package:flutter_test/flutter_test.dart';
import 'package:uni/controller/parsers/parser_exams.dart';
import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/exam.dart';
import 'package:uni/utils/exam_merger.dart';

import '../controller/exam_test_helpers.dart';

void main() {
  List<Exam> examsFrom(List<String> rows) => parseStudentExams(examsPage(rows));

  test('returns the same exam once', () {
    final exams = mergeExams(examsFrom([examRow(), examRow()]), []);

    expect(exams, hasLength(1));
  });

  test('keeps two exams of the same type', () {
    final exams = mergeExams(
      examsFrom([examRow(), examRow(date: '2099-01-20')]),
      [],
    );

    expect(exams, hasLength(2));
  });

  test('removes finished exams', () {
    final exams = mergeExams(
      examsFrom([examRow(date: '2020-01-13'), examRow()]),
      [],
    );

    expect(exams.single.start.year, 2099);
  });

  test('keeps an exam without time until its day is over', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    final exams = mergeExams(
      examsFrom([
        for (final day in [yesterday, today])
          examRow(
            date: day.toIso8601String().substring(0, 10),
            start: '',
            end: '',
          ),
      ]),
      [],
    );

    expect(exams.map((e) => e.start), [today]);
  });

  test('takes the acronym by occurrence', () {
    final exams = mergeExams(examsFrom([examRow()]), [
      CourseUnit(abbreviation: 'BD', name: 'Other', occurrId: 101),
    ]);

    expect(exams.single.subjectAcronym, 'BD');
  });

  test('takes the acronym by name for a retaken UC', () {
    final exams = mergeExams(examsFrom([examRow()]), [
      CourseUnit(abbreviation: 'BD', name: 'Bases de Dados', occurrId: 999),
    ]);

    expect(exams.single.subjectAcronym, 'BD');
  });

  test('shows the name when the UC is unknown', () {
    final exams = mergeExams(examsFrom([examRow()]), []);

    expect(exams.single.subjectAcronym, 'Bases de Dados');
  });

  test('shows the name when the UC only has a code', () {
    final exams = mergeExams(examsFrom([examRow()]), [
      CourseUnit(
        abbreviation: 'L.EIC012',
        code: 'L.EIC012',
        name: 'Bases de Dados',
        occurrId: 101,
      ),
    ]);

    expect(exams.single.subjectAcronym, 'Bases de Dados');
  });

  test('sorts by start', () {
    final exams = mergeExams(
      examsFrom([
        examRow(date: '2099-01-20'),
        examRow(date: '2099-01-15'),
        examRow(),
      ]),
      [],
    );

    expect(exams.map((e) => e.start.day), [13, 15, 20]);
  });

  test('uses an acronym that is already known', () {
    final exams = mergeExams(
      examsFrom([examRow()]),
      [],
      acronyms: {'101': 'BD'},
    );

    expect(exams.single.subjectAcronym, 'BD');
  });

  test('keeps the acronym an exam already has', () {
    final named = mergeExams(
      examsFrom([examRow()]),
      [],
      acronyms: {'101': 'BD'},
    );

    expect(mergeExams(named, []).single.subjectAcronym, 'BD');
  });

  test('does not repeat an exam saved with an old ID', () {
    final exam = examsFrom([examRow()]).single;
    final old = Exam(
      '48123',
      exam.start,
      exam.finish,
      'BD',
      exam.subject,
      exam.rooms,
      exam.examType,
      exam.occurrId,
    );

    expect(mergeExams([old, exam], []).single.id, exam.id);
  });

  test('keeps the last one of a repeated exam', () {
    final exams = mergeExams(
      examsFrom([examRow(rooms: 'B104'), examRow(rooms: 'B208')]),
      [],
    );

    expect(exams.single.rooms, ['B208']);
  });
}
