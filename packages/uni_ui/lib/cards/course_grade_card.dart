import 'package:flutter/material.dart';
import 'package:uni_ui/cards/generic_card.dart';
import 'package:uni_ui/common_widgets/fade_in.dart';
import 'package:uni_ui/icons.dart';

class CourseGradeCard extends StatelessWidget {
  const CourseGradeCard({
    required this.courseName,
    required this.ects,
    required this.grade,
    required this.tooltip,
    required this.onTap,
    this.hideGrade = false,
    this.hiddenGradeLabel,
    super.key,
  });

  final String courseName;
  final double ects;
  final String? grade;
  final bool hideGrade;
  final String? hiddenGradeLabel;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasGrade = grade != null && grade!.isNotEmpty;
    final numericGrade = double.tryParse(grade ?? '');
    final isFailed = numericGrade != null && numericGrade < 10;

    return GenericCard(
      shadowColor: Theme.of(context).colorScheme.shadow.withAlpha(0x25),
      blurRadius: 1,
      key: key,
      tooltip: tooltip,
      onClick: onTap,
      margin: EdgeInsets.zero,
      color: !hideGrade && isFailed
          ? Theme.of(context).colorScheme.secondary.withAlpha(120)
          : null,
      child: SizedBox(
        height: 75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              courseName,
              style: Theme.of(context).textTheme.titleLarge,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${ects == ects.toInt() ? ects.toInt() : ects} ECTS',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (hasGrade)
                  hideGrade
                      ? Semantics(
                          label: hiddenGradeLabel,
                          child: UniIcon(
                            UniIcons.eyeHidden,
                            size: 18,
                            color: Theme.of(context).colorScheme.onSecondary,
                          ),
                        )
                      : FadeIn(
                          child: Text(
                            grade!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
