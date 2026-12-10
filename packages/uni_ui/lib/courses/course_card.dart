import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:uni_ui/cards/generic_card.dart';
import 'package:uni_ui/courses/course_info.dart';
import 'package:uni_ui/icons.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.courseInfo,
    required this.selected,
    required this.nowText,
    required this.onTap,
  });

  final CourseInfo courseInfo;
  final bool selected;
  final String nowText;
  final void Function() onTap;

  String _getYearText() {
    if (courseInfo.enrollmentYear == null) {
      return '';
    }

    if (courseInfo.conclusionYear == null) {
      return nowText;
    }

    return '${courseInfo.enrollmentYear!}/${courseInfo.conclusionYear!}';
  }

  @override
  Widget build(BuildContext context) {
    return GenericCard(
      key: key,
      onClick: onTap,
      color: selected
          ? null
          : Theme.of(context).colorScheme.secondary.withAlpha(120),
      shadowColor: Theme.of(context).colorScheme.shadow.withAlpha(0x25),
      tooltip: '',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 55),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              UniIcon(
                _getIconData(courseInfo.abbreviation, selected),
                size: 32,
                color: selected
                    ? Theme.of(context).colorScheme.onSecondary
                    : Theme.of(context).colorScheme.onSecondary,
              ),
              Text(
                courseInfo.abbreviation,
                style: Theme.of(context).textTheme.titleLarge?.apply(
                  color: selected
                      ? Theme.of(context).colorScheme.onSecondary
                      : Theme.of(context).colorScheme.onSecondary,
                ),
              ),
              Text(
                _getYearText(),
                style: Theme.of(context).textTheme.bodyMedium?.apply(
                  color: selected
                      ? Theme.of(context).colorScheme.onSecondary
                      : Theme.of(context).colorScheme.onSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
      blurRadius: 2,
    );
  }

  static Object _getIconData(String abbreviation, bool selected) {
    switch (abbreviation[0]) {
      case 'L':
        return selected
            ? PhosphorIconsDuotone.graduationCap
            : PhosphorIconsRegular.graduationCap;
      case 'P':
        return selected
            ? PhosphorIconsDuotone.student
            : PhosphorIconsRegular.student;
      default:
        return selected
            ? PhosphorIconsDuotone.certificate
            : PhosphorIconsRegular.certificate;
    }
  }
}
