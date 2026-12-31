import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' hide Notification;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:uni/controller/background_workers/notifications/scheduled_test_notification.dart';
import 'package:uni/controller/background_workers/notifications/test_notification.dart';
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
  // DEBUG: the test type must never be polled in release builds.
  if (kDebugMode) ScheduledTestNotification: ScheduledTestNotification.new,
};

/// Every notification type the app can send, in registration order.
///
/// The settings screen uses this to build one toggle per type. A type that
/// isn't in [notificationMap] is never sent, so it doesn't get a toggle.
List<Notification> get registeredNotifications =>
    notificationMap.values.map((factory) => factory()).toList();

// ---------------------------------------------------------------------------
// Shared value types
// ---------------------------------------------------------------------------

/// Android channel + Darwin presentation settings shared by every platform
/// variant of a notification.
class NotificationChannel {
  const NotificationChannel({
    required this.androidId,
    required this.androidName,
    this.androidImportance = Importance.high,
    this.presentAlert = true,
    this.presentBadge = true,
    this.presentSound = true,
    this.interruptionLevel,
  });

  final String androidId;
  final String androidName;
  final Importance androidImportance;
  final bool presentAlert;
  final bool presentBadge;
  final bool presentSound;
  final InterruptionLevel? interruptionLevel;

  /// Notification details shared by both platforms.
  NotificationDetails toDetails() {
    final android = AndroidNotificationDetails(
      androidId,
      androidName,
      importance: androidImportance,
    );

    final darwin = DarwinNotificationDetails(
      presentAlert: presentAlert,
      presentBadge: presentBadge,
      presentSound: presentSound,
      interruptionLevel: interruptionLevel,
    );

    return NotificationDetails(android: android, iOS: darwin);
  }
}

// ---------------------------------------------------------------------------
// Triggers
// ---------------------------------------------------------------------------

/// Decides when a notification pops up.
sealed class NotificationTrigger {
  const NotificationTrigger();
}

/// Checked on every background poll; [throttle] limits how often the check
/// runs (not how often the notification is displayed).
class PollTrigger extends NotificationTrigger {
  const PollTrigger({required this.shouldFire, required this.throttle});

  /// Decides whether the notification should pop up right now.
  final Future<bool> Function(Session session, DateTime now) shouldFire;

  /// Minimum time between two checks.
  final Duration throttle;
}

/// One scheduled reminder produced by a [ScheduledTrigger].
class ScheduledReminder {
  const ScheduledReminder({
    required this.stableKey,
    required this.fireAt,
    required this.content,
  });

  /// Stable key within the notification type (e.g. exam id).
  final String stableKey;

  /// When this reminder should fire.
  final DateTime fireAt;

  /// Notification content to display at fire time.
  final (String, String) content;
}

/// Fires one or more reminders at exact times, without poll-side checks.
class ScheduledTrigger extends NotificationTrigger {
  const ScheduledTrigger({
    required this.nextReminders,
    this.allowWhileIdle = true,
    this.maxAllowedDelay = Duration.zero,
  });

  /// Conservative upper bound for how late an inexact Android alarm can arrive
  /// (Doze / battery-saver maintenance windows can defer inexact alarms by this
  /// much). An inexact fallback is only used when [maxAllowedDelay] is at least
  /// this large.
  static const Duration inexactFallbackDelayBound = Duration(hours: 1);

  /// Reminders to keep scheduled. Returns an empty list when there is nothing
  /// to schedule. Throwing means refresh failed and the last known schedule
  /// must be kept.
  final Future<List<ScheduledReminder>> Function(Session session) nextReminders;

  final bool allowWhileIdle;

  /// Maximum delivery delay tolerated by this reminder type. If exact alarms
  /// are unavailable, an inexact fallback is only used when [maxAllowedDelay]
  /// can absorb [inexactFallbackDelayBound] (i.e. [delayTolerant] is true);
  /// otherwise the reminder is not scheduled late.
  final Duration maxAllowedDelay;

  /// Whether this type can tolerate the worst-case delay of an inexact
  /// fallback. Short/delay-sensitive reminders return `false` and skip the
  /// fallback (and show the exact-alarm warning in settings).
  bool get delayTolerant => maxAllowedDelay >= inexactFallbackDelayBound;
}

// ---------------------------------------------------------------------------
// Notification
// ---------------------------------------------------------------------------

abstract class Notification {
  /// Stable identifier: timeout-storage key, logging, registry.
  String get uniqueID;

  /// SharedPreferences key of the user-facing toggle for this type.
  String get prefsToggleKey;

  /// Value used when [prefsToggleKey] was never written.
  bool get defaultEnabled;

  NotificationChannel get channel;

  /// Platform notification id. Showing another notification with the same id
  /// replaces this one.
  int get id;

  NotificationTrigger get trigger;

  /// Time-to-live after firing (`fireAt` for [ScheduledTrigger], display time
  /// for [PollTrigger]); `null` keeps the notification until the user dismisses
  /// it. Expiry is enforced on polls (may be late by up to one poll period).
  Duration? get ttl => null;

  /// Builds the notification text - must be dynamic and locale aware.
  Future<(String, String)> buildContent(Session session);

  /// Name shown in the settings for this notification type.
  ///
  /// Resolved with a `BuildContext`, so it's only available in the UI isolate.
  String userFacingTitle(BuildContext context);

  /// Icon shown in the settings for this notification type.
  IconData get icon;

  /// Whether the user allowed this type in settings.
  bool isEnabled(SharedPreferences prefs) =>
      prefs.getBool(prefsToggleKey) ?? defaultEnabled;

  NotificationDetails get details => channel.toDetails();

  /// Shows (or replaces, for fixed ids) the notification.
  Future<void> display(
    (String, String) content,
    FlutterLocalNotificationsPlugin localNotificationsPlugin,
  ) {
    return localNotificationsPlugin.show(
      id: id,
      title: content.$1,
      body: content.$2,
      notificationDetails: details,
    );
  }
}

// ---------------------------------------------------------------------------
// Manager
// ---------------------------------------------------------------------------

enum NotificationPermissionStatus {
  allowed,
  denied,
  permanentlyDenied,
  unknown,
}

enum NotificationExactAlarmStatus { allowed, denied, notApplicable, unknown }

class NotificationSystemStatus {
  const NotificationSystemStatus({
    required this.notifications,
    required this.exactAlarms,
  });

  final NotificationPermissionStatus notifications;
  final NotificationExactAlarmStatus exactAlarms;

  bool get notificationsAllowed =>
      notifications == NotificationPermissionStatus.allowed;

  /// Whether the OS is blocking notifications (excludes `unknown`/loading so
  /// settings don't flash a permission error while status is still loading).
  bool get notificationsBlocked =>
      notifications == NotificationPermissionStatus.denied ||
      notifications == NotificationPermissionStatus.permanentlyDenied;

  bool get exactAlarmsAllowed =>
      exactAlarms == NotificationExactAlarmStatus.allowed ||
      exactAlarms == NotificationExactAlarmStatus.notApplicable;
}

class NotificationManager {
  factory NotificationManager() {
    return _notificationManager;
  }

  NotificationManager._internal();

  static final _notificationManager = NotificationManager._internal();

  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static var _initialized = false;
  static Future<void>? _initializing;
  static Future<void>? _syncing;
  static var _syncRequested = false;
  static Session? _pendingSession;
  static var _epochCounter = 0;
  static var _pluginInitialized = false;
  static var _timeZonesInitialized = false;
  static int _sessionGeneration = 0;
  static var _notificationsSuspended = false;
  static bool Function()? _canRunNow;
  static Future<void> Function(String label)? _debugPauseHook;

  static const _notificationWorkerPeriod = Duration(hours: 1);
  static const _scheduledIdBase = 100000;
  static const _scheduledIdSpan = 900000;

  /// How often the debug poll loop below checks the notification.
  // DEBUG: remove before merging this PR.
  static const debugPollPeriod = Duration(seconds: 30);

  // DEBUG: remove before merging this PR.
  static Timer? _debugPollTimer;

  /// Whether the debug poll loop is currently running.
  // DEBUG: remove before merging this PR.
  static bool get isDebugPollRunning => _debugPollTimer != null;

  Future<void> initializeNotifications() async {
    // guarantees that the execution is only done once in the lifetime of the
    // app, while allowing concurrent callers to share the same in-flight run.
    if (_initialized) {
      return;
    }
    if (_initializing != null) {
      return _initializing;
    }
    _initializing = () async {
      await _ensurePluginInitialized();
      await _buildNotificationWorker();
      _initialized = true;
    }();
    try {
      await _initializing;
    } finally {
      if (!_initialized) {
        _initializing = null;
      }
    }
  }

  static void resetForTesting() {
    _initialized = false;
    _initializing = null;
    _syncing = null;
    _syncRequested = false;
    _pendingSession = null;
    _pluginInitialized = false;
    _timeZonesInitialized = false;
    _sessionGeneration = 0;
    _notificationsSuspended = false;
    _canRunNow = null;
    _debugPauseHook = null;
    debugStopPollLoop();
  }

  @visibleForTesting
  static int get debugSessionGeneration => _sessionGeneration;

  @visibleForTesting
  static void debugSetTestHooks({
    bool Function()? canRunNow,
    Future<void> Function(String label)? pauseHook,
  }) {
    _canRunNow = canRunNow;
    _debugPauseHook = pauseHook;
  }

  static bool _isCurrentRunAllowed(int generation) {
    if (_notificationsSuspended || generation != _sessionGeneration) {
      return false;
    }
    return _canRunNow?.call() ?? true;
  }

  /// Cross-isolate + post-await check. Reloads `SharedPreferences` from disk so
  /// background isolates see logout suspension, epoch rotation and toggle
  /// changes made by the UI isolate.
  static Future<bool> _isRunAllowed(
    int generation,
    String expectedEpoch,
  ) async {
    if (!_isCurrentRunAllowed(generation)) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    PreferencesController.prefs = prefs;
    if (PreferencesController.getNotificationsSuspended()) {
      return false;
    }
    if (PreferencesController.getNotificationsEpoch() != expectedEpoch) {
      return false;
    }
    return _isCurrentRunAllowed(generation);
  }

  /// Whether master and per-type toggles still allow [notification], after a
  /// reload of persisted preferences.
  static Future<bool> _isStillEnabled(
    Notification notification,
    int generation,
    String expectedEpoch,
  ) async {
    if (!await _isRunAllowed(generation, expectedEpoch)) {
      return false;
    }
    return PreferencesController.getNotificationsToggle() &&
        notification.isEnabled(PreferencesController.prefs);
  }

  static String _nextEpoch() {
    return '${DateTime.now().microsecondsSinceEpoch}-${_epochCounter++}';
  }

  static Future<void> _debugPause(String label) async {
    await _debugPauseHook?.call(label);
  }

  /// Prevents in-flight notification work (in this and other isolates) from
  /// scheduling old-account alerts.
  static Future<void> beginLogout() async {
    _notificationsSuspended = true;
    _sessionGeneration++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    PreferencesController.prefs = prefs;
    await PreferencesController.setNotificationsEpoch(_nextEpoch());
    await PreferencesController.setNotificationsSuspended(value: true);
  }

  /// Re-applies suspension after `SharedPreferences.clear()` during logout,
  /// rotating the epoch again so runs that read the epoch mid-clear still bail.
  static Future<void> persistLogoutSuspension() async {
    final prefs = await SharedPreferences.getInstance();
    PreferencesController.prefs = prefs;
    await PreferencesController.setNotificationsEpoch(_nextEpoch());
    await PreferencesController.setNotificationsSuspended(value: true);
  }

  /// Allows notification work for a newly active session and rotates the epoch
  /// so runs from a previous session stay invalid.
  static Future<void> endLogout() async {
    _notificationsSuspended = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    PreferencesController.prefs = prefs;
    await PreferencesController.setNotificationsSuspended(value: false);
    await PreferencesController.setNotificationsEpoch(_nextEpoch());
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

  static Future<bool> canScheduleExactNotifications() async {
    if (!Platform.isAndroid) {
      return true;
    }
    final androidPlugin = _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await androidPlugin?.canScheduleExactNotifications() ?? false;
  }

  static Future<bool> requestExactAlarmsPermission() async {
    if (!Platform.isAndroid) {
      return true;
    }
    final androidPlugin = _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await androidPlugin?.requestExactAlarmsPermission() ?? false;
  }

  static Future<void> _ensurePluginInitialized() async {
    if (_pluginInitialized) {
      return;
    }

    const initializationSettingsAndroid = AndroidInitializationSettings(
      'ic_launcher_monochrome',
    );

    // iOS
    const darwinInitializationSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: darwinInitializationSettings,
    );

    await _localNotificationsPlugin.initialize(
      settings: initializationSettings,
    );
    _pluginInitialized = true;
  }

  static Future<void> _ensureTimeZonesInitialized() async {
    if (_timeZonesInitialized) {
      return;
    }
    _timeZonesInitialized = true;
    tz_data.initializeTimeZones();
    // NOTE: `tz.local` defaults to UTC. For one-shot schedules this is fine
    // (only the instant matters); revisit when repeating schedules land.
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
      Timer.periodic(_notificationWorkerPeriod, (timer) {
        Logger().d('Running notification worker on periodic timer...');
        updateAndTriggerNotifications();
      });
    } else {
      throw PlatformException(
        code: 'WorkerManager is only supported in iOS and android...',
      );
    }
  }

  /// Cancels [notification] if it's currently shown.
  ///
  /// Called when the user turns a type off, so it disappears right away instead
  /// of hanging around until its TTL expires.
  static Future<void> cancel(Notification notification) async {
    await _ensurePluginInitialized();
    await _localNotificationsPlugin.cancel(id: notification.id);
    if (notification.trigger is ScheduledTrigger) {
      final storage = await NotificationTimeoutStorage.create();
      final previous = storage.getScheduledReminders(notification.uniqueID);
      for (final value in previous.values) {
        if (value is Map && value['id'] is int) {
          await _localNotificationsPlugin.cancel(id: value['id'] as int);
        }
      }
      await storage.clearScheduledReminders(notification.uniqueID);
    }
  }

  /// Cancels every notification the OS still has queued to deliver.
  ///
  /// Used on logout: a reminder scheduled for the old account must not fire
  /// after the session that created it is gone.
  static Future<void> cancelAllPendingNotifications() async {
    await _ensurePluginInitialized();
    await _localNotificationsPlugin.cancelAllPendingNotifications();
  }

  /// Cancels queued and already-delivered notifications.
  static Future<void> cancelAllNotifications() async {
    await _ensurePluginInitialized();
    await _localNotificationsPlugin.cancelAll();
  }

  static Future<NotificationSystemStatus> getSystemStatus() async {
    final notifications = await _getNotificationPermissionStatus();
    final exactAlarms = await _getExactAlarmStatus();
    return NotificationSystemStatus(
      notifications: notifications,
      exactAlarms: exactAlarms,
    );
  }

  static Future<NotificationPermissionStatus>
  _getNotificationPermissionStatus() async {
    try {
      final status = await Permission.notification.status;
      if (status.isGranted || status.isProvisional || status.isLimited) {
        return NotificationPermissionStatus.allowed;
      }
      if (status.isPermanentlyDenied) {
        return NotificationPermissionStatus.permanentlyDenied;
      }

      if (Platform.isAndroid) {
        final androidPlugin = _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final enabled = await androidPlugin?.areNotificationsEnabled();
        if (enabled ?? false) {
          return NotificationPermissionStatus.allowed;
        }
      }

      if (Platform.isIOS) {
        final iosPlugin = _localNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final settings = await iosPlugin?.checkPermissions();
        final enabled = settings?.isEnabled ?? settings?.isAlertEnabled;
        if (enabled ?? false) {
          return NotificationPermissionStatus.allowed;
        }
      }

      if (status.isDenied || status.isRestricted) {
        return NotificationPermissionStatus.denied;
      }
    } catch (_) {}
    return NotificationPermissionStatus.unknown;
  }

  static Future<NotificationExactAlarmStatus> _getExactAlarmStatus() async {
    if (!Platform.isAndroid) {
      return NotificationExactAlarmStatus.notApplicable;
    }
    try {
      final canExact = await canScheduleExactNotifications();
      return canExact
          ? NotificationExactAlarmStatus.allowed
          : NotificationExactAlarmStatus.denied;
    } catch (_) {
      return NotificationExactAlarmStatus.unknown;
    }
  }

  static Set<int> _pendingIds(List<PendingNotificationRequest> pending) {
    return pending.map((request) => request.id).toSet();
  }

  static int _scheduledPlatformId(String uniqueID, String stableKey) {
    // Stable deterministic id in a reserved range, disjoint from fixed ids.
    const fnvOffset = 0x811c9dc5;
    const fnvPrime = 0x01000193;
    var hash = fnvOffset;
    final input = '$uniqueID::$stableKey';
    for (final codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * fnvPrime) & 0xffffffff;
    }
    return _scheduledIdBase + (hash % _scheduledIdSpan);
  }

  /// Shows [notification] immediately, ignoring its trigger, throttle and the
  /// settings toggle. Only for debugging the notification pipeline.
  // DEBUG: remove before merging this PR.
  static Future<void> debugDisplayNotification(
    Notification notification,
  ) async {
    await _ensurePluginInitialized();

    final session = await PreferencesController.getSavedSession();
    if (session == null) {
      throw StateError(
        'Cannot build the content of ${notification.uniqueID}: no saved '
        'session.',
      );
    }

    await notification.display(
      await notification.buildContent(session),
      _localNotificationsPlugin,
    );
  }

  /// Runs the normal poll every [debugPollPeriod] instead of hourly, so
  /// triggers and throttles can be tested without waiting an hour.
  ///
  /// [buildNotification] is called on every tick, so stateful notifications
  /// keep their state across polls.
  // DEBUG: remove before merging this PR.
  static void startDebugPollLoop({
    required Notification Function() buildNotification,
  }) {
    debugStopPollLoop();
    _debugPollTimer = Timer.periodic(debugPollPeriod, (_) async {
      try {
        await debugPollOnce(buildNotification());
      } catch (err, st) {
        Logger().e(
          'Error while running the debug notification poll',
          error: err,
          stackTrace: st,
        );
      }
    });
  }

  @visibleForTesting
  static Future<void> debugProcessNotification(
    Notification notification,
    Session session, {
    required NotificationTimeoutStorage storage,
    int? generation,
    NotificationExactAlarmStatus? exactAlarmStatus,
  }) async {
    await _ensurePluginInitialized();
    PreferencesController.prefs = await SharedPreferences.getInstance();
    _assertIdSpacesAreDisjoint();
    final resolvedExactAlarmStatus =
        exactAlarmStatus ?? await _getExactAlarmStatus();
    final pendingIds = _pendingIds(
      await _localNotificationsPlugin.pendingNotificationRequests(),
    );
    await _processNotification(
      notification,
      session,
      storage,
      exactAlarmStatus: resolvedExactAlarmStatus,
      pendingIds: pendingIds,
      generation: generation ?? _sessionGeneration,
      epoch: PreferencesController.getNotificationsEpoch(),
    );
  }

  /// Runs one poll of [notification] through the normal pipeline, so the
  /// settings toggle, TTL, throttle and trigger all apply. This is unlike
  /// [debugDisplayNotification], which skips them.
  // DEBUG: remove before merging this PR.
  static Future<void> debugPollOnce(Notification notification) async {
    PreferencesController.prefs = await SharedPreferences.getInstance();

    final savedSession = await PreferencesController.getSavedSession();
    if (savedSession == null) {
      throw StateError('Cannot poll ${notification.uniqueID}: no session.');
    }

    final session = await savedSession.createRefreshRequest().perform();

    await _ensurePluginInitialized();
    final notificationStorage = await NotificationTimeoutStorage.create();

    _assertIdSpacesAreDisjoint();
    final exactAlarmStatus = await _getExactAlarmStatus();
    final pendingIds = _pendingIds(
      await _localNotificationsPlugin.pendingNotificationRequests(),
    );

    await _processNotification(
      notification,
      session,
      notificationStorage,
      exactAlarmStatus: exactAlarmStatus,
      pendingIds: pendingIds,
      generation: _sessionGeneration,
      epoch: PreferencesController.getNotificationsEpoch(),
    );
  }

  // DEBUG: remove before merging this PR.
  static void debugStopPollLoop() {
    _debugPollTimer?.cancel();
    _debugPollTimer = null;
  }

  static bool get _hasEnabledNotifications {
    if (!PreferencesController.getNotificationsToggle()) {
      return false;
    }
    for (final notification in registeredNotifications) {
      if (notification.isEnabled(PreferencesController.prefs)) {
        return true;
      }
    }
    return false;
  }

  /// Runs a notification sync. Concurrent calls while a sync is running queue
  /// exactly one follow-up pass (with fresh preferences/session) rather than
  /// being dropped, and complete once a pass after their request has finished.
  static Future<void> updateAndTriggerNotifications({Session? session}) {
    _syncRequested = true;
    if (session != null) {
      _pendingSession = session;
    }
    return _syncing ??= _drainSyncRequests();
  }

  static Future<void> _drainSyncRequests() async {
    try {
      while (_syncRequested) {
        _syncRequested = false;
        final passSession = _pendingSession;
        _pendingSession = null;
        try {
          await _updateAndTriggerNotifications(session: passSession);
        } catch (err, st) {
          Logger().e(
            'Error while syncing notifications',
            error: err,
            stackTrace: st,
          );
        }
      }
    } finally {
      _syncing = null;
    }
  }

  static Future<void> _updateAndTriggerNotifications({Session? session}) async {
    final generation = _sessionGeneration;
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    PreferencesController.prefs = prefs;
    final epoch = PreferencesController.getNotificationsEpoch();
    if (!await _isRunAllowed(generation, epoch)) {
      return;
    }

    // Skip session refresh when nothing is enabled or when the foreground
    // caller already supplied the active session (which also covers
    // non-persistent logins that have no saved session). Even when nothing is
    // enabled, still run below so disabled/master-off state can cancel stale
    // queued notifications. Trigger branches that need session data skip when
    // no session is available, keeping the last known schedule.
    Session? activeSession;
    if (_hasEnabledNotifications) {
      if (session != null) {
        activeSession = session;
      } else {
        final savedSession = await PreferencesController.getSavedSession();
        if (savedSession != null) {
          await _debugPause('before-session-refresh');
          if (!await _isRunAllowed(generation, epoch)) {
            return;
          }
          try {
            activeSession = await savedSession.createRefreshRequest().perform();
          } catch (err, st) {
            // Offline/auth failure: keep last known scheduled reminders and still
            // allow disabled/master-off cancellations below.
            Logger().e(
              'Failed to refresh session for notification check; keeping last '
              'known schedules',
              error: err,
              stackTrace: st,
            );
            activeSession = null;
          }
          await _debugPause('after-session-refresh');
          if (!await _isRunAllowed(generation, epoch)) {
            return;
          }
        }
      }
    }

    // The plugin must be initialized in every isolate that may run this
    // (Android Workmanager runs it in a fresh isolate when the app is
    // terminated, where `initializeNotifications` never ran).
    await _ensurePluginInitialized();
    final notificationStorage = await NotificationTimeoutStorage.create();

    _assertIdSpacesAreDisjoint();

    if (!await _isRunAllowed(generation, epoch)) {
      return;
    }
    final exactAlarmStatus = await _getExactAlarmStatus();
    final pendingIds = _pendingIds(
      await _localNotificationsPlugin.pendingNotificationRequests(),
    );

    for (final value in notificationMap.values) {
      final notification = value();
      try {
        if (!await _isRunAllowed(generation, epoch)) {
          return;
        }
        await _processNotification(
          notification,
          activeSession,
          notificationStorage,
          exactAlarmStatus: exactAlarmStatus,
          pendingIds: pendingIds,
          generation: generation,
          epoch: epoch,
        );
      } catch (err, st) {
        Logger().e(
          'Error while checking notification ${notification.uniqueID}',
          error: err,
          stackTrace: st,
        );
      }
    }
  }

  static Future<void> _processNotification(
    Notification notification,
    Session? session,
    NotificationTimeoutStorage notificationStorage, {
    required NotificationExactAlarmStatus exactAlarmStatus,
    required Set<int> pendingIds,
    required int generation,
    required String epoch,
  }) async {
    if (!await _isRunAllowed(generation, epoch)) {
      return;
    }

    // The master switch pauses every type on top of its own toggle. Turning it
    // off keeps per-type choices saved.
    if (!PreferencesController.getNotificationsToggle()) {
      await _cancelNotificationReminders(
        notification,
        notificationStorage,
        pendingIds: pendingIds,
        cancelDelivered: true,
      );
      return;
    }

    final now = DateTime.now();
    final ttl = notification.ttl;

    // TTL expiry for poll-shown notifications (scheduled reminders enforce TTL
    // per reminder id below).
    if (ttl != null && notification.trigger is PollTrigger) {
      final firedAt = notificationStorage.getLastTimeNotificationFired(
        notification.uniqueID,
      );
      if (firedAt != null && firedAt.add(ttl).isBefore(now)) {
        await _localNotificationsPlugin.cancel(id: notification.id);
        await notificationStorage.clearLastTimeNotificationFired(
          notification.uniqueID,
        );
      }
    }

    // Disabled via the settings toggle: nothing to fire, and any pending
    // scheduled notification must be cancelled.
    if (!notification.isEnabled(PreferencesController.prefs)) {
      await _cancelNotificationReminders(
        notification,
        notificationStorage,
        pendingIds: pendingIds,
        cancelDelivered: true,
      );
      return;
    }

    switch (notification.trigger) {
      case PollTrigger(:final shouldFire, :final throttle):
        if (session == null) {
          return;
        }
        final lastRan = notificationStorage.getLastTimeNotificationExecuted(
          notification.uniqueID,
        );
        if (!lastRan.add(throttle).isBefore(now)) {
          return;
        }
        try {
          if (await shouldFire(session, now)) {
            final content = await notification.buildContent(session);
            await _debugPause('before-show:${notification.uniqueID}');
            if (!await _isStillEnabled(notification, generation, epoch)) {
              return;
            }
            await notification.display(content, _localNotificationsPlugin);
            if (ttl != null && await _isRunAllowed(generation, epoch)) {
              await notificationStorage.setLastTimeNotificationFired(
                notification.uniqueID,
                now,
              );
            }
          }
        } finally {
          // Record the check even when it failed or was suppressed, matching
          // the previous behaviour (avoids hammering the API on errors).
          if (await _isRunAllowed(generation, epoch)) {
            await notificationStorage.addLastTimeNotificationExecuted(
              notification.uniqueID,
              now,
            );
          }
        }
      case ScheduledTrigger(
        :final nextReminders,
        :final allowWhileIdle,
        :final delayTolerant,
      ):
        if (session == null) {
          return;
        }
        await _ensureTimeZonesInitialized();
        final List<ScheduledReminder> reminders;
        try {
          reminders = await nextReminders(session);
        } catch (err, st) {
          Logger().e(
            'Failed to compute reminders for ${notification.uniqueID}; keeping '
            'last known schedule',
            error: err,
            stackTrace: st,
          );
          return;
        }
        if (!await _isRunAllowed(generation, epoch)) {
          return;
        }

        // Status check failed transiently: keep last known schedule rather
        // than cancelling reminders on an unknown permission state.
        if (exactAlarmStatus == NotificationExactAlarmStatus.unknown) {
          return;
        }

        final canExact =
            exactAlarmStatus == NotificationExactAlarmStatus.allowed ||
            exactAlarmStatus == NotificationExactAlarmStatus.notApplicable;
        final previous = notificationStorage.getScheduledReminders(
          notification.uniqueID,
        );
        final nextSnapshot = <String, dynamic>{};

        // Cancel removed reminders that have not fired yet. Ones whose time
        // already passed are only dismissed once their TTL elapses (or kept
        // briefly in the snapshot until TTL expiry).
        for (final entry in previous.entries) {
          if (!await _isRunAllowed(generation, epoch)) {
            return;
          }
          final key = entry.key;
          if (reminders.any((r) => r.stableKey == key)) {
            continue;
          }
          final value = entry.value;
          if (value is! Map || value['id'] is! int) {
            continue;
          }
          final entryId = value['id'] as int;
          final rawFireAt = value['fireAt'];
          final fireAt = rawFireAt is String
              ? DateTime.tryParse(rawFireAt)
              : null;
          if (fireAt != null && fireAt.isBefore(now)) {
            if (ttl != null && fireAt.add(ttl).isAfter(now)) {
              nextSnapshot[key] = Map<String, dynamic>.from(value);
            } else if (ttl != null) {
              await _localNotificationsPlugin.cancel(id: entryId);
              pendingIds.remove(entryId);
            }
            continue;
          }
          await _localNotificationsPlugin.cancel(id: entryId);
          pendingIds.remove(entryId);
        }

        for (final reminder in reminders) {
          // Re-check after `nextReminders` (and on every iteration) so a master
          // or per-type toggle flipped mid-sync cancels instead of re-queuing.
          if (!await _isStillEnabled(notification, generation, epoch)) {
            if (!await _isRunAllowed(generation, epoch)) {
              return;
            }
            await _cancelNotificationReminders(
              notification,
              notificationStorage,
              pendingIds: pendingIds,
              cancelDelivered: true,
            );
            return;
          }

          final id = _scheduledPlatformId(
            notification.uniqueID,
            reminder.stableKey,
          );
          final fireAt = reminder.fireAt;
          final scheduleMode = _resolveScheduleMode(
            allowWhileIdle: allowWhileIdle,
            canExact: canExact,
          );
          final scheduleModeName = scheduleMode.name;
          final snapshotEntry = <String, dynamic>{
            'id': id,
            'fireAt': fireAt.toIso8601String(),
            'title': reminder.content.$1,
            'body': reminder.content.$2,
            'mode': scheduleModeName,
          };

          if (fireAt.isBefore(now)) {
            if (pendingIds.contains(id)) {
              await _localNotificationsPlugin.cancel(id: id);
              pendingIds.remove(id);
            }
            if (ttl != null && fireAt.add(ttl).isAfter(now)) {
              nextSnapshot[reminder.stableKey] = snapshotEntry;
            } else if (ttl != null) {
              await _localNotificationsPlugin.cancel(id: id);
            }
            continue;
          }

          if (!canExact && !delayTolerant) {
            // Delay-sensitive reminder: do not schedule a late inexact one.
            if (pendingIds.contains(id)) {
              await _localNotificationsPlugin.cancel(id: id);
              pendingIds.remove(id);
            }
            continue;
          }

          final previousEntry = previous[reminder.stableKey];
          final same =
              pendingIds.contains(id) &&
              previousEntry is Map &&
              previousEntry['id'] == id &&
              previousEntry['fireAt'] == fireAt.toIso8601String() &&
              previousEntry['title'] == reminder.content.$1 &&
              previousEntry['body'] == reminder.content.$2 &&
              previousEntry['mode'] == scheduleModeName;

          if (!same) {
            await _debugPause(
              'before-schedule:${notification.uniqueID}:${reminder.stableKey}',
            );
            if (!await _isStillEnabled(notification, generation, epoch)) {
              if (!await _isRunAllowed(generation, epoch)) {
                return;
              }
              await _cancelNotificationReminders(
                notification,
                notificationStorage,
                pendingIds: pendingIds,
                cancelDelivered: true,
              );
              return;
            }
            try {
              await _localNotificationsPlugin.zonedSchedule(
                id: id,
                scheduledDate: tz.TZDateTime.from(fireAt, tz.local),
                notificationDetails: notification.details,
                androidScheduleMode: scheduleMode,
                title: reminder.content.$1,
                body: reminder.content.$2,
              );
            } catch (err, st) {
              Logger().e(
                'Failed to schedule reminder ${reminder.stableKey} for '
                '${notification.uniqueID}',
                error: err,
                stackTrace: st,
              );
              continue;
            }
            pendingIds.add(id);
          }

          nextSnapshot[reminder.stableKey] = snapshotEntry;
        }

        // Only persist the snapshot after processing, so failed refreshes keep
        // the last known schedule. Clear legacy fired-at anchors left by older
        // builds.
        if (await _isRunAllowed(generation, epoch)) {
          await notificationStorage.setScheduledReminders(
            notification.uniqueID,
            nextSnapshot,
          );
          await notificationStorage.clearLastTimeNotificationFired(
            notification.uniqueID,
          );
        }
    }
  }

  static AndroidScheduleMode _resolveScheduleMode({
    required bool allowWhileIdle,
    required bool canExact,
  }) {
    if (canExact) {
      return allowWhileIdle
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.exact;
    }
    return allowWhileIdle
        ? AndroidScheduleMode.inexactAllowWhileIdle
        : AndroidScheduleMode.inexact;
  }

  static Future<void> _cancelNotificationReminders(
    Notification notification,
    NotificationTimeoutStorage notificationStorage, {
    required Set<int> pendingIds,
    required bool cancelDelivered,
  }) async {
    if (notification.trigger is ScheduledTrigger) {
      final previous = notificationStorage.getScheduledReminders(
        notification.uniqueID,
      );
      for (final entry in previous.entries) {
        final value = entry.value;
        if (value is Map && value['id'] is int) {
          await _localNotificationsPlugin.cancel(id: value['id'] as int);
          pendingIds.remove(value['id'] as int);
        }
      }
      await notificationStorage.clearScheduledReminders(notification.uniqueID);
    }
    if (cancelDelivered) {
      await _localNotificationsPlugin.cancel(id: notification.id);
    }
  }

  /// Debug-only check for duplicate platform notification ids.
  ///
  /// Ids are assigned by hand, so a typo could make one notification silently
  /// replace another. Settings-only types are included because they still use
  /// their id.
  static void _assertIdSpacesAreDisjoint() {
    assert(() {
      final fixedIds = <int, String>{};

      // DEBUG: remove the debug entry before merging this PR.
      final notifications = [...registeredNotifications, TestNotification()];

      for (final notification in notifications) {
        assert(
          !fixedIds.containsKey(notification.id),
          'The notification id ${notification.id} is used by both '
          '${fixedIds[notification.id]} and ${notification.uniqueID}.',
        );
        fixedIds[notification.id] = notification.uniqueID;
      }

      return true;
    }());
  }
}
