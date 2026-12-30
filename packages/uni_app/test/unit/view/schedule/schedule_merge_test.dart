import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:uni/model/entities/app_locale.dart';
import 'package:uni/model/utils/time/week.dart';
import 'package:uni/view/academic_path/widgets/schedule_list_view.dart';
import 'package:uni/view/locale_notifier.dart';
import 'package:uni_ui/timeline/timeline.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  testWidgets('keeps today visible and marked when it is a weekend', (
    tester,
  ) async {
    final saturday = DateTime(2026, 12, 12);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localeProvider.overrideWith((ref) => LocaleNotifier(AppLocale.en)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: ScheduleListView(
              lectures: const [],
              now: saturday,
              currentWeek: Week(start: DateTime(2026, 12, 7)),
            ),
          ),
        ),
      ),
    );
    final timeline = tester.widget<Timeline>(find.byType(Timeline));
    expect(timeline.tabs.length, 11);
    expect(timeline.todayIndex, 5);
    expect(timeline.initialTab, isNot(timeline.todayIndex));
    expect(tester.takeException(), isNull);
  });

  testWidgets('timeline accepts additional days after a refresh', (
    tester,
  ) async {
    Widget buildTimeline(int count) => MaterialApp(
      home: Scaffold(
        body: Timeline(
          tabs: List.generate(count, (i) => Text('day $i')),
          content: List.generate(count, (i) => Text('content $i')),
          initialTab: 0,
          tabEnabled: List.filled(count, true),
          todayIndex: 0,
        ),
      ),
    );

    await tester.pumpWidget(buildTimeline(5));
    await tester.pump();
    await tester.pumpWidget(buildTimeline(7));
    await tester.pump();
    expect(find.text('day 6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
