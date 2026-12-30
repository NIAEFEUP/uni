import 'package:flutter_test/flutter_test.dart';
import 'package:uni/controller/parsers/parser_exams.dart';

import '../exam_test_helpers.dart';

void main() {
  test('reads every field of an exam', () {
    final exam = parseStudentExams(examsPage([examRow()])).single;

    expect(exam.id, '101_EN_2099-01-13T17:00:00.000');
    expect(exam.occurrId, '101');
    expect(exam.subject, 'Bases de Dados');
    expect(exam.examType, 'EN');
    expect(exam.start, DateTime(2099, 1, 13, 17));
    expect(exam.finish, DateTime(2099, 1, 13, 19));
    expect(exam.rooms, ['B104', 'B208']);
  });

  test('reads mini-tests and resits', () {
    final exams = parseStudentExams(
      examsPage([
        examRow(type: 'Mini-testes (1ºS)'),
        examRow(type: 'Recurso - Época Recurso (1ºS)'),
      ]),
    );

    expect(exams.map((e) => e.examType), ['MT', 'ER']);
  });

  test('accepts an exam without time or rooms', () {
    final exam = parseStudentExams(
      examsPage([examRow(start: '', end: '', rooms: '')]),
    ).single;

    expect(exam.start, DateTime(2099, 1, 13));
    expect(exam.finish, DateTime(2099, 1, 13));
    expect(exam.rooms, isEmpty);
  });

  test('returns nothing when SIGARRA says there are no exams', () {
    expect(parseStudentExams(noExamsPage), isEmpty);
  });

  test('fails on a page it does not know', () {
    expect(() => parseStudentExams(loginPage), throwsFormatException);
  });

  test('fails on a row it cannot read', () {
    expect(
      () => parseStudentExams(examsPage([examRow(start: 'soon')])),
      throwsFormatException,
    );
  });
}
