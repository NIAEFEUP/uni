import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/generated/l10n/l10n.dart';
import 'package:uni/model/providers/riverpod/lecture_provider.dart';
import 'package:uni_ui/icons.dart';

/// Warns that the schedule on the home page may not have all the lectures.
class MissingLecturesWarning extends ConsumerWidget {
  const MissingLecturesWarning({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(scheduleStatusProvider) != ScheduleStatus.missingLectures) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        spacing: 8,
        children: [
          UniIcon(
            UniIcons.warning,
            size: 20,
            color: Theme.of(context).colorScheme.onSecondary,
          ),
          Expanded(
            child: Text(
              S.of(context).schedule_missing_lectures_short,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
