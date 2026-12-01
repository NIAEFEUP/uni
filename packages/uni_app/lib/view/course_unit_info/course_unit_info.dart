
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/controller/fetchers/academics/course_units/course_units_info_fetcher.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/model/entities/course_units/course_unit.dart';
import 'package:uni/model/entities/exam.dart';
import 'package:uni/model/providers/riverpod/course_units_info_provider.dart';
import 'package:uni/model/providers/riverpod/exam_provider.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/view/academic_path/widgets/schedule_page_shimmer.dart';
import 'package:uni/view/course_unit_info/widgets/course_unit_classes.dart';
import 'package:uni/view/course_unit_info/widgets/course_unit_classes_shimmer.dart';
import 'package:uni/view/course_unit_info/widgets/course_unit_files.dart';
import 'package:uni/view/course_unit_info/widgets/course_unit_files_shimmer.dart';
import 'package:uni/view/course_unit_info/widgets/course_unit_lectures.dart';
import 'package:uni/view/course_unit_info/widgets/course_unit_sheet.dart';
import 'package:uni/view/course_unit_info/widgets/course_unit_sheet_shimmer.dart';
import 'package:uni/view/widgets/pages_layouts/secondary/secondary.dart';
import 'package:uni_ui/common_widgets/empty_state_widget.dart';
import 'package:uni_ui/icons.dart';
import 'package:uni_ui/tabs/tab_icon.dart';
import 'package:url_launcher/url_launcher.dart';

class CourseUnitDetailPageView extends ConsumerStatefulWidget {
  const CourseUnitDetailPageView(this.courseUnit, {super.key});

  final CourseUnit courseUnit;

  @override
  ConsumerState<CourseUnitDetailPageView> createState() {
    return CourseUnitDetailPageViewState();
  }
}

class CourseUnitDetailPageViewState
    extends SecondaryPageViewState<CourseUnitDetailPageView>
    with SingleTickerProviderStateMixin {
  List<Exam> courseUnitExams = [];

  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(vsync: this, length: 4);
    tabController.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (tabController.index == 1) {
      loadClasses(force: false);
    } else if (tabController.index == 2) {
      loadLectures(force: false);
    }
  }

  Future<void> loadInfo({required bool force}) async {
    final session = await ref.read(sessionProvider.future);
    if (session == null) {
      return;
    }

    final occurrId = widget.courseUnit.occurrId;
    if (occurrId != null) {
      try {
        final occurs = await CourseUnitsInfoFetcher().fetchCourseUnitOccurences(
          session,
          occurrId,
        );
        widget.courseUnit.occurences = occurs;
      } catch (_) {}
    }

    final courseUnitsProvider = ref.read(courseUnitsInfoProvider.notifier);

    final courseUnitSheet =
        courseUnitsProvider.courseUnitsSheets[widget.courseUnit];
    if (courseUnitSheet == null || force) {
      await courseUnitsProvider.fetchCourseUnitSheet(widget.courseUnit);
    }

    final courseUnitFiles =
        courseUnitsProvider.courseUnitsFiles[widget.courseUnit];
    if (courseUnitFiles == null || force) {
      await courseUnitsProvider.fetchCourseUnitFiles(widget.courseUnit);
    }

    final courseUnitStatistics =
        courseUnitsProvider.courseUnitsStatistics[widget.courseUnit];
    if (courseUnitStatistics == null || force) {
      await courseUnitsProvider.fetchCourseUnitStatistics(widget.courseUnit);
    }
  }

  Future<void> loadClasses({required bool force}) async {
    final courseUnitsProvider = ref.read(courseUnitsInfoProvider.notifier);

    final courseUnitClasses =
        courseUnitsProvider.courseUnitsClasses[widget.courseUnit];
    if (courseUnitClasses == null || force) {
      await courseUnitsProvider.fetchCourseUnitClasses(widget.courseUnit);
    }

    final courseUnitClassProfessors =
        courseUnitsProvider.courseUnitsClassProfessors[widget.courseUnit];
    if (courseUnitClassProfessors == null || force) {
      await courseUnitsProvider.fetchClassProfessors(widget.courseUnit);
    }
  }

  Future<void> loadLectures({required bool force}) async {
    final courseUnitsProvider = ref.read(courseUnitsInfoProvider.notifier);

    final courseUnitLectures =
        courseUnitsProvider.courseUnitsLectures[widget.courseUnit];
    if (courseUnitLectures == null || force) {
      await courseUnitsProvider.fetchCourseUnitLectures(widget.courseUnit);
    }
  }

  @override
  Future<void> onRefresh() async {
    await loadInfo(force: true);
    if (tabController.index == 1) {
      await loadClasses(force: true);
    } else if (tabController.index == 2) {
      await loadLectures(force: true);
    }
  }

  @override
  Future<void> onLoad(BuildContext context) async {
    await loadInfo(force: false);
  }

  @override
  Widget? getHeader(BuildContext context) {
    return TabBar(
      controller: tabController,
      indicatorColor: Theme.of(context).colorScheme.onSecondary,
      splashFactory: NoSplash.splashFactory,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      dividerHeight: 0,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      tabs: [
        TabIcon(icon: UniIcons.notebook, text: S.of(context).course_info),
        TabIcon(icon: UniIcons.classes, text: S.of(context).course_class),
        TabIcon(icon: UniIcons.lecture, text: S.of(context).lectures),
        TabIcon(icon: UniIcons.files, text: S.of(context).files),
      ],
    );
  }

  @override
  Widget getBody(BuildContext context) {
    return TabBarView(
      controller: tabController,
      children: [
        _courseUnitSheetView(context),
        _courseUnitClassesView(context),
        _courseUnitLecturesView(context),
        _courseUnitFilesView(context),
      ],
    );
  }

  Widget _courseUnitSheetView(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final sheet = ref
            .watch(courseUnitsInfoProvider.notifier)
            .courseUnitsSheets[widget.courseUnit];

        final statistics = ref
            .watch(courseUnitsInfoProvider.notifier)
            .courseUnitsStatistics[widget.courseUnit];

        final exams = ref.watch(examProvider);

        final courseExams = exams.maybeWhen(
          data: (list) => list!
              .where(
                (exam) =>
                    exam.occurrId == widget.courseUnit.occurrId.toString(),
              )
              .toList(),
          orElse: () => <Exam>[],
        );

        if (sheet == null) {
          return const ShimmerCourseSheet();
        }

        final hasNoInfo =
            sheet.professors.isEmpty &&
            sheet.content == 'null' &&
            sheet.evaluation == 'null' &&
            sheet.frequency == 'null' &&
            sheet.books.isEmpty;

        if (hasNoInfo) {
          return LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Container(
                height: constraints.maxHeight,
                padding: const EdgeInsets.only(bottom: 120),
                child: Center(
                  child: EmptyStateWidget(
                    imagePath: 'assets/images/course_info.png',
                    title: S.of(context).no_info,
                    subtitle: S.of(context).no_course_unit_info,
                  ),
                ),
              ),
            ),
          );
        }

        return CourseUnitSheetView(sheet, courseExams, statistics);
      },
    );
  }

  Widget _courseUnitFilesView(BuildContext context) {
    final files = ref
        .read(courseUnitsInfoProvider.notifier)
        .courseUnitsFiles[widget.courseUnit];

    if (files == null) {
      return const ShimmerCourseFiles();
    }

    if (files.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            height: constraints.maxHeight,
            padding: const EdgeInsets.only(bottom: 120),
            child: Center(
              child: EmptyStateWidget(
                imagePath: 'assets/images/files.svg',
                title: S.of(context).no_files_label,
                subtitle: S.of(context).no_files,
              ),
            ),
          ),
        ),
      );
    }

    return CourseUnitFilesView(files);
  }

  Widget _courseUnitClassesView(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        ref.watch(courseUnitsInfoProvider);
        final provider = ref.read(courseUnitsInfoProvider.notifier);

        final classes = provider.courseUnitsClasses[widget.courseUnit];
        final sheet = provider.courseUnitsSheets[widget.courseUnit];
        final classProfessors =
            provider.courseUnitsClassProfessors[widget.courseUnit];

        if (classes == null) {
          return const Center(child: ShimmerCourseClasses());
        }

        if (classProfessors == null) {
          return const Center(child: ShimmerCourseClasses());
        }

        if (classes.isEmpty) {
          return LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Container(
                height: constraints.maxHeight,
                padding: const EdgeInsets.only(bottom: 120),
                child: Center(
                  child: EmptyStateWidget(
                    imagePath: 'assets/images/classes.png',
                    title: S.of(context).no_class,
                    subtitle: S.of(context).no_course_unit_classes,
                  ),
                ),
              ),
            ),
          );
        }

        return CourseUnitClassesView(
          classes,
          sheet?.professors ?? [],
          widget.courseUnit,
          classProfessors: classProfessors,
        );
      },
    );
  }

  Widget _courseUnitLecturesView(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        ref.watch(courseUnitsInfoProvider);
        final provider = ref.read(courseUnitsInfoProvider.notifier);

        final lectures = provider.courseUnitsLectures[widget.courseUnit];

        if (lectures == null) {
          return const Center(child: ShimmerSchedulePage());
        }

        if (lectures.isEmpty) {
          return Center(
            child: EmptyStateWidget(
              imagePath: 'assets/images/school.png',
              title: S.of(context).no_classes,
            ),
          );
        }

        return CourseUnitLecturesView(lectures, widget.courseUnit);
      },
    );
  }

  @override
  String? getTitle() => widget.courseUnit.name;

  @override
  String? getSubtitle() => widget.courseUnit.schoolYear;

  @override
  Widget? getSubtitleWidget() {
    var occurs = widget.courseUnit.occurences;
    if (occurs == null || occurs.isEmpty) {
      occurs = {widget.courseUnit.schoolYear!: widget.courseUnit.occurrId!};
    }
    final years = occurs.keys.toList();

    final selectedItem = years.indexOf(widget.courseUnit.schoolYear!);
    return Align(
      alignment: Alignment.bottomCenter,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isDense: true,
          style: Theme.of(context).textTheme.bodyLarge,
          dropdownColor: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(8),
          value: years[selectedItem],
          elevation: 16,
          onChanged: (value) {
            if (value == null) {
              return;
            }
            final occurrId = occurs?[value];
            if (occurrId == null) {
              return;
            }
            final nextOccur = CourseUnit(
              abbreviation: widget.courseUnit.abbreviation,
              name: widget.courseUnit.name,
              occurrId: occurrId,
              schoolYear: value,
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute<CourseUnitDetailPageView>(
                builder: (context) => CourseUnitDetailPageView(nextOccur),
              ),
            );
          },
          items: years.map((item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget? getRightContent(BuildContext context) {
    return IconButton(
      icon: UniIcon(
        UniIcons.arrowSquareOut,
        color: Theme.of(context).colorScheme.onSecondary,
      ),
      onPressed: () async {
        final session = await ref.read(sessionProvider.future);
        final occurrId = widget.courseUnit.occurrId;

        if (session == null || occurrId == null) return;

        final url = Uri.parse(
          '${NetworkRouter.getBaseUrl(session.mainFaculty)}'
          'ucurr_geral.ficha_uc_view?pv_ocorrencia_id=$occurrId',
        );

        if (await canLaunchUrl(url)) {
          await launchUrl(url);
        }
      },
    );
  }

  @override
  void dispose() {
    tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }
}
