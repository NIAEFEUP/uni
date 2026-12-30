import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uni_ui/cards/exam_card.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, String acronym) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 300,
              child: ExamCard(
                name: 'Algoritmos e Estruturas de Dados',
                acronym: acronym,
                rooms: const ['B221'],
                type: 'ER',
                startTime: '17:30',
              ),
            ),
          ),
        ),
      );

  testWidgets('a long title fits in the card and leaves room for the badge', (
    tester,
  ) async {
    await pumpCard(tester, 'Algoritmos e Estruturas de Dados');

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byType(Badge)).right,
      lessThanOrEqualTo(tester.getRect(find.byType(IconButton)).left),
    );
  });

  testWidgets('the badge stays next to a short title', (tester) async {
    await pumpCard(tester, 'AED');

    expect(
      tester.getRect(find.byType(Badge)).left -
          tester.getRect(find.text('AED')).right,
      8,
    );
  });
}
