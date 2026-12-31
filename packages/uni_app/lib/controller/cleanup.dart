import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/background_workers/notifications.dart';
import 'package:uni/controller/local_storage/database/database.dart';
import 'package:uni/controller/local_storage/notification_timeout_storage.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/model/providers/riverpod/calendar_provider.dart';
import 'package:uni/model/providers/riverpod/course_units_info_provider.dart';
import 'package:uni/model/providers/riverpod/exam_provider.dart';
import 'package:uni/model/providers/riverpod/faculty_locations_provider.dart';
import 'package:uni/model/providers/riverpod/lecture_provider.dart';
import 'package:uni/model/providers/riverpod/library_occupation_provider.dart';
import 'package:uni/model/providers/riverpod/profile_provider.dart';
import 'package:uni/model/providers/riverpod/restaurant_provider.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';

Future<void> cleanupStoredData(BuildContext context) async {
  // DEBUG: remove together with the other debug tooling.
  NotificationManager.debugStopPollLoop();
  // Prevent in-flight checks (in this or the Workmanager isolate) from
  // scheduling old-account reminders after logout.
  await NotificationManager.beginLogout();

  Database().clear();
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  await NotificationManager.persistLogoutSuspension();

  // Remove the session before cancelling pending notifications. Suspension and
  // epoch checks re-verified before every write keep late in-flight runs from
  // re-queuing reminders.
  await PreferencesController.removeSavedSession();

  // Drop queued and already-visible notifications for the old account. Logout
  // must still succeed even if the notification plugin misbehaves.
  try {
    await NotificationManager.cancelAllNotifications();
  } catch (err, st) {
    Logger().e(
      'Failed to cancel notifications on logout',
      error: err,
      stackTrace: st,
    );
  }

  try {
    final notificationStorage = await NotificationTimeoutStorage.create();
    await notificationStorage.clearAll();
  } catch (err, st) {
    Logger().e(
      'Failed to clear notification storage on logout',
      error: err,
      stackTrace: st,
    );
  }

  final toCleanDirectory = await getApplicationDocumentsDirectory();
  await cleanDirectory(toCleanDirectory, DateTime.now());

  if (context.mounted) {
    ProviderScope.containerOf(context)
      ..invalidate(sessionProvider)
      ..invalidate(profileProvider)
      ..invalidate(restaurantProvider)
      ..invalidate(lectureProvider)
      ..invalidate(examProvider)
      ..invalidate(courseUnitsInfoProvider)
      ..invalidate(libraryProvider)
      ..invalidate(locationsProvider)
      ..invalidate(calendarProvider);
  }
}

Future<void> cleanupCachedFiles() async {
  final lastCleanupDate = PreferencesController.getLastCleanUpDate();
  final daysSinceLastCleanup = DateTime.now()
      .difference(lastCleanupDate)
      .inDays;

  if (daysSinceLastCleanup < 14) {
    return;
  }

  final toCleanDirectory = await getApplicationDocumentsDirectory();
  final threshold = DateTime.now().subtract(const Duration(days: 30));

  await cleanDirectory(toCleanDirectory, threshold);

  await PreferencesController.setLastCleanUpDate(DateTime.now());
}

Future<void> cleanDirectory(Directory directory, DateTime threshold) async {
  final entities = directory.listSync(recursive: true, followLinks: false);
  final toDeleteEntities = entities.whereType<File>().where((file) {
    try {
      final fileDate = file.lastModifiedSync();
      return fileDate.isBefore(threshold) &&
          path.extension(file.path) != '.mdb';
    } catch (err) {
      return false;
    }
  });

  for (final entity in toDeleteEntities) {
    entity.deleteSync();
  }
}
