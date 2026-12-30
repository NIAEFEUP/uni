import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uni/generated/l10n/l10n.dart';
import 'package:uni/model/providers/riverpod/lecture_provider.dart';
import 'package:uni_ui/cards/generic_card.dart';
import 'package:uni_ui/icons.dart';

/// Tells the user when the schedule being shown is outdated or incomplete.
class ScheduleStatusBanner extends ConsumerWidget {
  const ScheduleStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = switch (ref.watch(scheduleStatusProvider)) {
      null || ScheduleStatus.complete => null,
      ScheduleStatus.outdated => S.of(context).schedule_outdated,
      ScheduleStatus.missingLectures => S.of(context).schedule_missing_lectures,
    };
    if (message == null) {
      return const SizedBox.shrink();
    }

    return GenericCard(
      tooltip: '',
      margin: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 10),
      child: Row(
        spacing: 12,
        children: [
          UniIcon(
            UniIcons.warning,
            color: Theme.of(context).colorScheme.onSecondary,
          ),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
