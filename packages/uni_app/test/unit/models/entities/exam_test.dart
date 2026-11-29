import 'package:flutter_test/flutter_test.dart';
import 'package:uni/model/entities/exam.dart';

void main() {
  test('Exam.toString() prints the start month and weekday, not closures', () {
    final exam = Exam(
      '1',
      DateTime(2024, 6, 15, 10),
      DateTime(2024, 6, 15, 12),
      'PROG',
      'Programação',
      ['B1'],
      'EN',
      '1',
    );

    final text = exam.toString();

    expect(text, isNot(contains('Closure')));
    expect(text, contains('2024 - 6 - 15'));
  });
}
