import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/generated/l10n/l10n.dart';
import 'package:uni/model/entities/course_units/sheet.dart';
import 'package:uni/model/entities/lecture.dart';
import 'package:uni/model/providers/riverpod/default_consumer.dart';
import 'package:uni/model/providers/riverpod/professor_lectures_provider.dart';
import 'package:uni/model/providers/riverpod/schedule_view_mode_provider.dart';
import 'package:uni/view/academic_path/widgets/schedule_page_shimmer.dart';
import 'package:uni/view/academic_path/widgets/schedule_page_view.dart';
import 'package:uni/view/widgets/pages_layouts/secondary/secondary.dart';
import 'package:uni_ui/common_widgets/empty_state_widget.dart';
import 'package:uni_ui/icons.dart';

class ProfessorSchedulePage extends ConsumerWidget {
  ProfessorSchedulePage({
    super.key,
    required this.professor,
    this.viewMode = ScheduleViewMode.list,
    DateTime? now,
  }) : now = now ?? DateTime.now();

  final Professor professor;
  final ScheduleViewMode viewMode;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: DefaultConsumer<List<Lecture>>(
        provider: professorLecturesProvider((professor, null)),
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
                  subtitle: S.of(context).no_classes_this_week,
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

class ProfessorSchedulePageView extends ConsumerStatefulWidget {
  const ProfessorSchedulePageView(this.professor, {super.key});

  final Professor professor;

  @override
  ConsumerState<ProfessorSchedulePageView> createState() =>
      _ProfessorSchedulePageViewState();
}

class _ProfessorSchedulePageViewState
    extends SecondaryPageViewState<ProfessorSchedulePageView> {
  ScheduleViewMode _viewMode = ScheduleViewMode.list;

  @override
  Future<void> onRefresh() async {
    ref.invalidate(professorLecturesProvider((widget.professor, null)));
  }

  @override
  String? getTitle() => widget.professor.name;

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
    return ProfessorSchedulePage(
      professor: widget.professor,
      viewMode: _viewMode,
    );
  }
}
