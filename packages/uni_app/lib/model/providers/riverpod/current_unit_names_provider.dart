import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:uni/controller/fetchers/academics/course_units/current_course_units_fetcher.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/view/locale_notifier.dart';

final currentUnitNamesProvider = FutureProvider<Map<int, String>>((ref) async {
  ref.watch(localeProvider);

  final session = await ref.watch(sessionProvider.future);
  if (session == null) {
    Logger().d('null session in currentUnitNamesProvider...');
    return {};
  }

  final units = await CurrentCourseUnitsFetcher().getCurrentCourseUnits(
    session,
  );

  return {
    for (final uc in units)
      if (uc.occurrId != null) uc.occurrId!: uc.name,
  };
});
