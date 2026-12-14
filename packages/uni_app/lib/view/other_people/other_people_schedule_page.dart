import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/model/entities/course_units/course_unit_class.dart';
import 'package:uni/model/entities/course_units/sheet.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/providers/riverpod/default_consumer.dart';
import 'package:uni/model/providers/riverpod/other_people_lectures_provider.dart';
import 'package:uni/model/providers/riverpod/schedule_view_mode_provider.dart';
import 'package:uni/view/academic_path/widgets/schedule_page_shimmer.dart';
import 'package:uni/view/academic_path/widgets/schedule_page_view.dart';
import 'package:uni/view/widgets/pages_layouts/secondary/secondary.dart';
import 'package:uni_ui/common_widgets/empty_state_widget.dart';
import 'package:uni_ui/icons.dart';

class OtherPeopleSchedulePage extends ConsumerWidget {
  OtherPeopleSchedulePage({
    super.key,
    required this.person,
    this.viewMode = ScheduleViewMode.list,
    DateTime? now,
  }) : now = now ?? DateTime.now(),
       personName = nameOf(person);

  final Object person;
  final String personName;
  final ScheduleViewMode viewMode;
  final DateTime now;

  static String nameOf(Object person) => switch (person) {
    final Professor p => p.name,
    final CourseUnitStudent s => s.name,
    _ => throw ArgumentError('Expected a Professor or a Student'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: DefaultConsumer<List<Lecture>>(
        provider: otherPeopleLecturesProvider((person, null)),
        builder: (context, ref, lectures) {
          final startOfWeek = _getStartOfWeek(now, lectures);

          return SchedulePageView(
            lectures,
            startOfWeek: startOfWeek,
            now: now,
            viewMode: viewMode,
            showClassNumber: true,
            bottomPadding: 80,
          );
        },
        nullContentWidget: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              height: constraints.maxHeight,
              padding: const EdgeInsets.only(bottom: 80),
              child: Center(
                child: EmptyStateWidget(
                  imagePath: 'assets/images/school.png',
                  title: S.of(context).no_classes,
                  subtitle: S.of(context).no_classes_other,
                ),
              ),
            ),
          ),
        ),
        hasContent: (lectures) => lectures.isNotEmpty,
        mapper: (lectures) {
          final startOfWeek = _getStartOfWeek(now, lectures);
          final endOfNextWeek = startOfWeek.add(const Duration(days: 14));

          return lectures
              .where(
                (lecture) =>
                    lecture.startTime.isAfter(startOfWeek) &&
                    lecture.startTime.isBefore(endOfNextWeek),
              )
              .toList();
        },
        loadingWidget: ShimmerSchedulePage(viewMode: viewMode),
      ),
    );
  }

  DateTime _getStartOfWeek(DateTime now, List<Lecture> lectures) {
    final initialSunday = now.subtract(Duration(days: now.weekday % 7));
    final secondSunday = initialSunday.add(const Duration(days: 7));
    final hasLecturesThisWeek = lectures.any(
      (lecture) =>
          lecture.endTime.isAfter(now) &&
          lecture.startTime.isBefore(secondSunday),
    );
    return !hasLecturesThisWeek ? secondSunday : initialSunday;
  }
}

class OtherPeopleSchedulePageView extends ConsumerStatefulWidget {
  const OtherPeopleSchedulePageView(this.person, {super.key});

  final Object person;

  @override
  ConsumerState<OtherPeopleSchedulePageView> createState() =>
      _OtherPeopleSchedulePageViewState();
}

class _OtherPeopleSchedulePageViewState
    extends SecondaryPageViewState<OtherPeopleSchedulePageView> {
  ScheduleViewMode _viewMode = ScheduleViewMode.list;

  @override
  Future<void> onRefresh() async {
    ref.invalidate(otherPeopleLecturesProvider((widget.person, null)));
  }

  @override
  String? getTitle() => OtherPeopleSchedulePage.nameOf(widget.person);

  @override
  Widget? getFloatingActionButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        setState(() {
          _viewMode = _viewMode == ScheduleViewMode.list
              ? ScheduleViewMode.calendar
              : ScheduleViewMode.list;
        });
      },
      child: UniIcon(
        _viewMode == ScheduleViewMode.list ? UniIcons.calendar : UniIcons.list,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget getBody(BuildContext context) {
    return OtherPeopleSchedulePage(person: widget.person, viewMode: _viewMode);
  }
}
