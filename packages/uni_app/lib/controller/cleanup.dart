import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uni/controller/background_workers/notifications.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/local_storage/private_files.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/model/providers/riverpod/calendar_provider.dart';
import 'package:uni/model/providers/riverpod/course_units_info_provider.dart';
import 'package:uni/model/providers/riverpod/current_account_provider.dart';
import 'package:uni/model/providers/riverpod/exam_provider.dart';
import 'package:uni/model/providers/riverpod/faculty_locations_provider.dart';
import 'package:uni/model/providers/riverpod/lecture_provider.dart';
import 'package:uni/model/providers/riverpod/library_occupation_provider.dart';
import 'package:uni/model/providers/riverpod/news_provider.dart';
import 'package:uni/model/providers/riverpod/profile_info_provider.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/model/providers/riverpod/restaurant_provider.dart';
import 'package:uni/model/providers/riverpod/selected_account_faculty_provider.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/model/providers/riverpod/theme_provider.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:uni/view/locale_notifier.dart';

Future<void> cleanupStoredData(BuildContext context) async {
  await eraseLocalData();
  if (!context.mounted) {
    return;
  }
  ProviderScope.containerOf(context)
    ..invalidate(sessionProvider)
    ..invalidate(profileProvider)
    ..invalidate(profileInfoProvider)
    ..invalidate(currentAccountProvider)
    ..invalidate(restaurantProvider)
    ..invalidate(lectureProvider)
    ..invalidate(examProvider)
    ..invalidate(courseUnitsInfoProvider)
    ..invalidate(libraryProvider)
    ..invalidate(locationsProvider)
    ..invalidate(indoorFloorPlansProvider)
    ..invalidate(calendarProvider)
    ..invalidate(newsProvider)
    ..invalidate(selectedAccountFacultyProvider)
    ..invalidate(themeProvider)
    ..invalidate(localeProvider);
}

Future<void> eraseLocalData() => LocalDataLifetime.erase(() async {
  await PreferencesController.beginLocalDataReset();
  await Telemetry.setEnabled(false);
  await PreferencesController.setUsageStatsToggle(value: false);
  Telemetry.clearDiagnostics();
  NetworkRouter.authenticationController = null;
  await PreferencesController.removeSavedSession();
  await NotificationManager().cancelLocalWork();
  await Database().erase();
  await PrivateFiles().erase();
  await removeLegacySentryCache();
  final documents = await getApplicationDocumentsDirectory();
  await for (final item in documents.list(followLinks: false)) {
    if (item is File) {
      await item.delete();
    }
  }
  await DefaultCacheManager().emptyCache();
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  await PreferencesController.clearLocalPreferences();
  await PreferencesController.finishLocalDataReset();
});

Future<void> cleanupCachedFiles() async {
  await PrivateFiles().clearViewerCopies();
  final lastCleanupDate = PreferencesController.getLastCleanUpDate();
  final age = DateTime.now().difference(lastCleanupDate);
  if (age.inDays < 14) {
    return;
  }
  await PrivateFiles().removeOlderThan(
    DateTime.now().subtract(const Duration(days: 30)),
  );
  await PreferencesController.setLastCleanUpDate(DateTime.now());
}

Future<void> removeLegacySentryCache() async {
  final cache = await getTemporaryDirectory();
  final directory = Directory(
    path.join(cache.path, Platform.isIOS ? 'io.sentry' : 'sentry'),
  );
  if (directory.existsSync()) {
    await directory.delete(recursive: true);
  }
}
