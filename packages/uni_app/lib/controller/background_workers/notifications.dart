import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/background_workers/notifications/tuition_notification.dart';
import 'package:uni/controller/local_storage/local_data_lifetime.dart';
import 'package:uni/controller/local_storage/notification_timeout_storage.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:workmanager/workmanager.dart';

///
/// Stores notifications that will be checked and displayed in the background.
/// Add your custom notification here, because it will NOT be added at runtime.
/// (due to background worker limitations).
///
Map<Type, Notification Function()> notificationMap = {
  TuitionNotification: TuitionNotification.new,
};

abstract class Notification {
  Notification(this.uniqueID, this.timeout);

  String uniqueID;
  Duration timeout;

  Future<(String, String)> buildNotificationContent(Session session);

  Future<bool> shouldDisplay(Session session);

  Future<void> displayNotification(
    (String, String) content,
    FlutterLocalNotificationsPlugin localNotificationsPlugin,
  );

  Future<void> displayNotificationIfPossible(
    Session session,
    FlutterLocalNotificationsPlugin localNotificationsPlugin,
    Future<bool> Function() canDisplay,
  ) async {
    if (await shouldDisplay(session)) {
      final content = await buildNotificationContent(session);
      if (!await canDisplay()) {
        return;
      }
      await displayNotification(content, localNotificationsPlugin);
    }
  }
}

class NotificationManager {
  factory NotificationManager() {
    return _notificationManager;
  }

  NotificationManager._internal();

  static final _notificationManager = NotificationManager._internal();

  static final _localNotificationsPlugin = FlutterLocalNotificationsPlugin();

  static var _initialized = false;
  static Timer? _timer;

  static const _notificationWorkerPeriod = Duration(hours: 1);

  Future<void> initializeNotifications() async {
    // guarantees that the execution is only done
    // once in the lifetime of the app.
    if (_initialized || !LocalDataLifetime.acceptsWrites) {
      return;
    }
    _initialized = true;
    await _initFlutterNotificationsPlugin();
    if (LocalDataLifetime.acceptsWrites) {
      await _buildNotificationWorker();
    }
  }

  Future<void> cancelLocalWork() async {
    _timer?.cancel();
    _timer = null;
    _initialized = false;
    if (Platform.isAndroid) {
      await Workmanager().cancelByUniqueName(
        'pt.up.fe.ni.uni.notificationworker',
      );
    }
    await _initFlutterNotificationsPlugin();
    await _localNotificationsPlugin.cancelAll();
  }

  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }
    return status.isGranted;
  }

  Future<bool> hasNotificationPermission() async {
    try {
      final status = await Permission.notification.status;
      if (status.isGranted || status.isProvisional) {
        return true;
      }

      if (Platform.isAndroid) {
        final androidPlugin = _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final bool? enabled = await androidPlugin?.areNotificationsEnabled();
        return enabled ?? true;
      }

      if (Platform.isIOS) {
        final iosPlugin = _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final settings = await iosPlugin?.checkPermissions();
        return settings?.isAlertEnabled ?? false;
      }

      if (status.isDenied ||
          status.isPermanentlyDenied ||
          status.isRestricted) {
        return false;
      }
    } catch (_) {}
    return false;
  }

  static Future<void> _initFlutterNotificationsPlugin() async {
    const initializationSettingsAndroid = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );

    // iOS and macOS
    const darwinInitializationSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: darwinInitializationSettings,
      macOS: darwinInitializationSettings,
    );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  static Future<void> _buildNotificationWorker() async {
    if (Platform.isAndroid) {
      await Workmanager().cancelByUniqueName(
        'pt.up.fe.ni.uni.notificationworker',
      ); // stop task if it's already running
      await Workmanager().registerPeriodicTask(
        'pt.up.fe.ni.uni.notificationworker',
        'pt.up.fe.ni.uni.notificationworker',
        constraints: Constraints(networkType: NetworkType.connected),
        frequency: _notificationWorkerPeriod,
      );
    } else if (Platform.isIOS || kIsWeb) {
      // This is to guarantee that the notification
      // will be run at least once the app starts.
      // NOTE (luisd): This is not an isolate because we can't register plugins
      // in a isolate, in the current version of flutter
      // so we just do it after login
      Logger().d('Running notification worker on main isolate...');
      await updateAndTriggerNotifications();
      _timer = Timer.periodic(_notificationWorkerPeriod, (timer) {
        Logger().d('Running notification worker on periodic timer...');
        updateAndTriggerNotifications();
      });
    } else {
      throw PlatformException(
        code: 'WorkerManager is only supported in iOS and android...',
      );
    }
  }

  static Future<void> updateAndTriggerNotifications() async {
    PreferencesController.prefs = await SharedPreferences.getInstance();
    final epoch = await PreferencesController.readLocalDataEpoch();
    Future<bool> canDisplay() async =>
        await PreferencesController.readLocalDataEpoch() == epoch &&
        !PreferencesController.localDataResetPending;

    if (PreferencesController.localDataResetPending) {
      return;
    }
    final savedSession = await PreferencesController.getSavedSession();

    if (savedSession == null) {
      return;
    }

    final request = savedSession.createRefreshRequest();
    final session = await request.perform();

    if (!await canDisplay()) {
      return;
    }

    // Get the .json file that contains the last time that the
    // notification has ran
    await _initFlutterNotificationsPlugin();
    final notificationStorage = await NotificationTimeoutStorage.create();

    for (final value in notificationMap.values) {
      final notification = value();
      final lastRan = notificationStorage.getLastTimeNotificationExecuted(
        notification.uniqueID,
      );
      if (lastRan.add(notification.timeout).isBefore(DateTime.now())) {
        try {
          await notification.displayNotificationIfPossible(
            session,
            _localNotificationsPlugin,
            canDisplay,
          );
        } catch (err, st) {
          Logger().e(
            'Error while checking notification ${notification.uniqueID}',
            error: err,
            stackTrace: st,
          );
        }
        if (!await canDisplay()) {
          await _localNotificationsPlugin.cancelAll();
          return;
        }
        await notificationStorage.addLastTimeNotificationExecuted(
          notification.uniqueID,
          DateTime.now(),
        );
      }
    }
  }
}
