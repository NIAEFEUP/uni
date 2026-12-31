import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide Notification;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/background_workers/notifications.dart';
import 'package:uni/controller/local_storage/notification_timeout_storage.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/session/flows/base/request.dart';
import 'package:uni/session/flows/base/session.dart';

class _FakeRefreshRequest implements SessionRequest {
  _FakeRefreshRequest({required this.onPerform});

  final FutureOr<Session> Function() onPerform;

  @override
  FutureOr<Session> perform([http.Client? httpClient]) => onPerform();
}

class _FakeSession extends Session {
  _FakeSession({this.refreshCount, Future<Session> Function()? onRefresh})
    : _onRefresh = onRefresh,
      super(username: 'u', cookies: const [], faculties: const ['feup']);

  final void Function()? refreshCount;
  final Future<Session> Function()? _onRefresh;

  @override
  SessionRequest createRefreshRequest() => _FakeRefreshRequest(
    onPerform: () {
      refreshCount?.call();
      if (_onRefresh != null) {
        return _onRefresh();
      }
      throw StateError('Unexpected session refresh');
    },
  );

  @override
  Map<String, dynamic> toJson() => {
    'username': username,
    'faculties': faculties,
  };
}

class _FakeScheduledNotification extends Notification {
  _FakeScheduledNotification({
    required this.unique,
    required this.onReminders,
    this.fixedId = 77,
    this.maxAllowedDelay = Duration.zero,
    this.ttl,
  });

  final String unique;
  final Future<List<ScheduledReminder>> Function(Session session) onReminders;
  final int fixedId;
  final Duration maxAllowedDelay;

  @override
  final Duration? ttl;

  @override
  String get uniqueID => unique;

  @override
  String get prefsToggleKey => '${unique}_toggle';

  @override
  bool get defaultEnabled => true;

  @override
  NotificationChannel get channel =>
      const NotificationChannel(androidId: 'fake', androidName: 'fake');

  @override
  int get id => fixedId;

  @override
  String userFacingTitle(BuildContext context) => 'Fake';

  @override
  IconData get icon => Icons.notifications;

  @override
  NotificationTrigger get trigger => ScheduledTrigger(
    nextReminders: onReminders,
    maxAllowedDelay: maxAllowedDelay,
  );

  @override
  Future<(String, String)> buildContent(Session session) async => ('t', 'b');
}

class _FakeSecondaryScheduledNotification extends _FakeScheduledNotification {
  _FakeSecondaryScheduledNotification({
    required super.unique,
    required super.onReminders,
    super.fixedId,
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

  late Directory tempDir;
  late Map<Type, Notification Function()> originalNotificationMap;
  late List<Map<dynamic, dynamic>> scheduled;
  late List<int> canceledIds;
  late List<int> shownIds;
  late Set<int> deliveredIds;
  late Map<int, Map<dynamic, dynamic>> pendingNotifications;
  late int cancelAllCount;
  late bool canExact;

  void clearTempDir() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  }

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('uni_notifications_test_');
    SharedPreferences.setMockInitialValues({'notifications_enabled': true});
    PreferencesController.prefs = await SharedPreferences.getInstance();
    FlutterSecureStorage.setMockInitialValues({});

    scheduled = [];
    canceledIds = [];
    shownIds = [];
    deliveredIds = {};
    pendingNotifications = {};
    cancelAllCount = 0;
    canExact = true;

    NotificationManager.resetForTesting();
    originalNotificationMap = Map<Type, Notification Function()>.of(
      notificationMap,
    );
    notificationMap.clear();
    FlutterLocalNotificationsPlatform.instance =
        AndroidFlutterLocalNotificationsPlugin();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
          return tempDir.path;
        });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'cancelAllPendingNotifications':
              pendingNotifications.clear();
              return true;
            case 'cancelAll':
              cancelAllCount++;
              pendingNotifications.clear();
              shownIds.clear();
              deliveredIds.clear();
              return true;
            case 'cancel':
              final args = Map<dynamic, dynamic>.from(call.arguments as Map);
              final id = args['id'] as int;
              canceledIds.add(id);
              pendingNotifications.remove(id);
              shownIds.remove(id);
              deliveredIds.remove(id);
              return true;
            case 'pendingNotificationRequests':
              return [
                for (final entry in pendingNotifications.entries)
                  <String, Object?>{
                    'id': entry.key,
                    'title': entry.value['title'],
                    'body': entry.value['body'],
                    'payload': '',
                  },
              ];
            case 'zonedSchedule':
              final args = Map<dynamic, dynamic>.from(call.arguments as Map);
              scheduled.add(args);
              pendingNotifications[args['id'] as int] = args;
              return true;
            case 'show':
              final args = Map<dynamic, dynamic>.from(call.arguments as Map);
              shownIds.add(args['id'] as int);
              return true;
            case 'getNotificationAppLaunchDetails':
              return <String, Object?>{'notificationLaunchedApp': false};
            case 'canScheduleExactNotifications':
              return canExact;
            default:
              return true;
          }
        });
  });

  tearDown(() {
    notificationMap
      ..clear()
      ..addAll(originalNotificationMap);
    NotificationManager.resetForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(channel, null)
      ..setMockMethodCallHandler(pathProviderChannel, null);
    clearTempDir();
  });

  test('schedules multiple reminders and cancels removed ones', () async {
    final storage = await NotificationTimeoutStorage.create();
    final session = _FakeSession();

    final aTime = DateTime.now().add(const Duration(hours: 1));
    final n1 = _FakeScheduledNotification(
      unique: 'fake-scheduled',
      onReminders: (_) async => [
        ScheduledReminder(
          stableKey: 'a',
          fireAt: aTime,
          content: const ('A', 'A'),
        ),
        ScheduledReminder(
          stableKey: 'b',
          fireAt: DateTime.now().add(const Duration(hours: 2)),
          content: const ('B', 'B'),
        ),
      ],
    );
    await NotificationManager.debugProcessNotification(
      n1,
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.allowed,
    );
    expect(scheduled.length, 2);
    expect(pendingNotifications.length, 2);

    scheduled.clear();
    final n2 = _FakeScheduledNotification(
      unique: 'fake-scheduled',
      onReminders: (_) async => [
        ScheduledReminder(
          stableKey: 'a',
          fireAt: aTime,
          content: const ('A', 'A'),
        ),
      ],
    );
    await NotificationManager.debugProcessNotification(
      n2,
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.allowed,
    );
    // Unchanged 'a' is still pending so not rescheduled; removed 'b' cancelled.
    expect(scheduled, isEmpty);
    expect(canceledIds, isNotEmpty);
    expect(pendingNotifications.length, 1);
  });

  test(
    'reschedules unchanged reminders missing from OS pending list',
    () async {
      final storage = await NotificationTimeoutStorage.create();
      final session = _FakeSession();

      _FakeScheduledNotification build() {
        return _FakeScheduledNotification(
          unique: 'fake-scheduled',
          onReminders: (_) async => [
            ScheduledReminder(
              stableKey: 'a',
              fireAt: DateTime.now().add(const Duration(hours: 1)),
              content: const ('A', 'A'),
            ),
          ],
        );
      }

      await NotificationManager.debugProcessNotification(
        build(),
        session,
        storage: storage,
        exactAlarmStatus: NotificationExactAlarmStatus.allowed,
      );
      expect(scheduled, hasLength(1));

      // Simulate OS dropping pending alarms (e.g. exact-alarm revocation).
      scheduled.clear();
      pendingNotifications.clear();

      await NotificationManager.debugProcessNotification(
        build(),
        session,
        storage: storage,
        exactAlarmStatus: NotificationExactAlarmStatus.allowed,
      );
      expect(scheduled, hasLength(1));
      expect(pendingNotifications, hasLength(1));
    },
  );

  test('keeps last known schedule when refresh fails', () async {
    final storage = await NotificationTimeoutStorage.create();
    final session = _FakeSession();
    final ok = _FakeScheduledNotification(
      unique: 'fake-scheduled',
      onReminders: (_) async => [
        ScheduledReminder(
          stableKey: 'a',
          fireAt: DateTime.now().add(const Duration(hours: 1)),
          content: const ('A', 'A'),
        ),
      ],
    );
    await NotificationManager.debugProcessNotification(
      ok,
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.allowed,
    );
    expect(
      storage.getScheduledReminders('fake-scheduled').containsKey('a'),
      isTrue,
    );

    scheduled.clear();
    canceledIds.clear();
    final failing = _FakeScheduledNotification(
      unique: 'fake-scheduled',
      onReminders: (_) async => throw Exception('boom'),
    );
    await NotificationManager.debugProcessNotification(
      failing,
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.allowed,
    );
    expect(scheduled, isEmpty);
    expect(canceledIds, isEmpty);
    expect(
      storage.getScheduledReminders('fake-scheduled').containsKey('a'),
      isTrue,
    );
  });

  test('keeps last schedule when exact-alarm status is unknown', () async {
    final storage = await NotificationTimeoutStorage.create();
    final session = _FakeSession();
    final reminders = <ScheduledReminder>[
      ScheduledReminder(
        stableKey: 'a',
        fireAt: DateTime.now().add(const Duration(hours: 1)),
        content: const ('A', 'A'),
      ),
    ];
    await NotificationManager.debugProcessNotification(
      _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async => reminders,
      ),
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.allowed,
    );

    canceledIds.clear();
    await NotificationManager.debugProcessNotification(
      _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async => const [],
      ),
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.unknown,
    );

    expect(canceledIds, isEmpty);
    expect(
      storage.getScheduledReminders('fake-scheduled').containsKey('a'),
      isTrue,
    );
  });

  test('maxAllowedDelay gates inexact fallback and delayTolerant', () async {
    final storage = await NotificationTimeoutStorage.create();
    final session = _FakeSession();

    // Small non-zero tolerance is still delay-sensitive: no inexact fallback.
    final shortTolerant = _FakeScheduledNotification(
      unique: 'fake-scheduled',
      maxAllowedDelay: const Duration(minutes: 5),
      onReminders: (_) async => [
        ScheduledReminder(
          stableKey: 'soon',
          fireAt: DateTime.now().add(const Duration(minutes: 5)),
          content: const ('Soon', 'Soon'),
        ),
      ],
    );
    expect((shortTolerant.trigger as ScheduledTrigger).delayTolerant, isFalse);
    await NotificationManager.debugProcessNotification(
      shortTolerant,
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.denied,
    );
    expect(scheduled, isEmpty);

    // Tolerance covering worst-case inexact delay allows inexact fallback.
    final tolerant = _FakeScheduledNotification(
      unique: 'fake-scheduled',
      maxAllowedDelay: ScheduledTrigger.inexactFallbackDelayBound,
      onReminders: (_) async => [
        ScheduledReminder(
          stableKey: 'flexible',
          fireAt: DateTime.now().add(const Duration(minutes: 5)),
          content: const ('Flex', 'Flex'),
        ),
      ],
    );
    expect((tolerant.trigger as ScheduledTrigger).delayTolerant, isTrue);
    await NotificationManager.debugProcessNotification(
      tolerant,
      session,
      storage: storage,
      exactAlarmStatus: NotificationExactAlarmStatus.denied,
    );
    expect(scheduled, hasLength(1));
    final specifics = Map<dynamic, dynamic>.from(
      scheduled.single['platformSpecifics'] as Map,
    );
    expect(specifics['scheduleMode'], 'inexactAllowWhileIdle');
  });

  test(
    'scheduled TTL keeps recently fired reminders then dismisses them',
    () async {
      final storage = await NotificationTimeoutStorage.create();
      final session = _FakeSession();

      final futureFireAt = DateTime.now().add(const Duration(hours: 1));
      await NotificationManager.debugProcessNotification(
        _FakeScheduledNotification(
          unique: 'fake-scheduled',
          ttl: const Duration(hours: 1),
          onReminders: (_) async => [
            ScheduledReminder(
              stableKey: 'k',
              fireAt: futureFireAt,
              content: const ('K', 'K'),
            ),
          ],
        ),
        session,
        storage: storage,
        exactAlarmStatus: NotificationExactAlarmStatus.allowed,
      );
      final scheduledId = pendingNotifications.keys.single;

      // Simulate the OS delivering the reminder: pending is removed, alert shown.
      pendingNotifications.remove(scheduledId);
      deliveredIds.add(scheduledId);
      canceledIds.clear();

      final pastFireAt = DateTime.now().subtract(const Duration(minutes: 10));
      // Still within TTL (fireAt + 1h in the future): visible alert not cancelled.
      await NotificationManager.debugProcessNotification(
        _FakeScheduledNotification(
          unique: 'fake-scheduled',
          ttl: const Duration(hours: 1),
          onReminders: (_) async => [
            ScheduledReminder(
              stableKey: 'k',
              fireAt: pastFireAt,
              content: const ('K', 'K'),
            ),
          ],
        ),
        session,
        storage: storage,
        exactAlarmStatus: NotificationExactAlarmStatus.allowed,
      );
      expect(canceledIds, isEmpty);
      expect(deliveredIds, contains(scheduledId));

      // Removed from `nextReminders` while still within TTL: kept until TTL.
      await NotificationManager.debugProcessNotification(
        _FakeScheduledNotification(
          unique: 'fake-scheduled',
          ttl: const Duration(hours: 1),
          onReminders: (_) async => const [],
        ),
        session,
        storage: storage,
        exactAlarmStatus: NotificationExactAlarmStatus.allowed,
      );
      expect(canceledIds, isEmpty);
      expect(
        storage.getScheduledReminders('fake-scheduled').containsKey('k'),
        isTrue,
      );

      // Once fireAt + ttl has elapsed, dismiss the visible notification.
      await storage.setScheduledReminders('fake-scheduled', {
        'k': {
          'id': scheduledId,
          'fireAt': DateTime.now()
              .subtract(const Duration(hours: 2))
              .toIso8601String(),
          'title': 'K',
          'body': 'K',
          'mode': 'exactAllowWhileIdle',
        },
      });
      await NotificationManager.debugProcessNotification(
        _FakeScheduledNotification(
          unique: 'fake-scheduled',
          ttl: const Duration(hours: 1),
          onReminders: (_) async => const [],
        ),
        session,
        storage: storage,
        exactAlarmStatus: NotificationExactAlarmStatus.allowed,
      );
      expect(canceledIds, contains(scheduledId));
      expect(deliveredIds, isNot(contains(scheduledId)));
      expect(storage.getScheduledReminders('fake-scheduled'), isEmpty);
    },
  );

  test(
    'updateAndTriggerNotifications uses passed session without refresh',
    () async {
      var refreshCalls = 0;
      final session = _FakeSession(refreshCount: () => refreshCalls++);
      final fake = _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async => [
          ScheduledReminder(
            stableKey: 'a',
            fireAt: DateTime.now().add(const Duration(hours: 1)),
            content: const ('A', 'A'),
          ),
        ],
      );
      notificationMap[_FakeScheduledNotification] = () => fake;

      // Non-persistent login: no saved session in secure storage.
      await NotificationManager.updateAndTriggerNotifications(session: session);

      expect(refreshCalls, 0);
      expect(pendingNotifications, hasLength(1));
    },
  );

  test(
    'updateAndTriggerNotifications with master off cancels stale reminders',
    () async {
      var nextRemindersCalls = 0;
      final fake = _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async {
          nextRemindersCalls++;
          return [
            ScheduledReminder(
              stableKey: 'a',
              fireAt: DateTime.now().add(const Duration(hours: 1)),
              content: const ('A', 'A'),
            ),
          ];
        },
      );
      notificationMap[_FakeScheduledNotification] = () => fake;
      final session = _FakeSession();

      await NotificationManager.updateAndTriggerNotifications(session: session);
      expect(pendingNotifications, hasLength(1));
      expect(nextRemindersCalls, 1);

      // Pause via master switch, keeping per-type choice enabled.
      await PreferencesController.setNotificationsToggle(value: false);
      await NotificationManager.updateAndTriggerNotifications(session: session);

      expect(nextRemindersCalls, 1, reason: 'must skip session reminders');
      expect(pendingNotifications, isEmpty);
      final storage = await NotificationTimeoutStorage.create();
      expect(storage.getScheduledReminders('fake-scheduled'), isEmpty);
    },
  );

  test(
    'background sync without saved session cancels disabled types cleanly',
    () async {
      final fake = _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async => [
          ScheduledReminder(
            stableKey: 'a',
            fireAt: DateTime.now().add(const Duration(hours: 1)),
            content: const ('A', 'A'),
          ),
        ],
      );
      notificationMap[_FakeScheduledNotification] = () => fake;

      await NotificationManager.updateAndTriggerNotifications(
        session: _FakeSession(),
      );
      expect(pendingNotifications, hasLength(1));

      // Per-type disabled, and no saved session and no session passed.
      await PreferencesController.prefs.setBool('fake-scheduled_toggle', false);
      await NotificationManager.updateAndTriggerNotifications();

      expect(pendingNotifications, isEmpty);
      final storage = await NotificationTimeoutStorage.create();
      expect(storage.getScheduledReminders('fake-scheduled'), isEmpty);
    },
  );

  test(
    'session refresh failure keeps last schedule, still cancels disabled types',
    () async {
      // Persist a saved session so background sync attempts a real refresh.
      FlutterSecureStorage.setMockInitialValues({
        'user_session': jsonEncode({
          'username': 'u',
          'password': 'pw',
          'cookies': <String>[],
          'faculties': ['feup'],
        }),
      });

      var enabledRemindersCalls = 0;
      final enabledFake = _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async {
          enabledRemindersCalls++;
          return [
            ScheduledReminder(
              stableKey: 'a',
              fireAt: DateTime.now().add(const Duration(hours: 1)),
              content: const ('A', 'A'),
            ),
          ];
        },
      );
      final disabledFake = _FakeSecondaryScheduledNotification(
        unique: 'fake-disabled',
        fixedId: 78,
        onReminders: (_) async => [
          ScheduledReminder(
            stableKey: 'b',
            fireAt: DateTime.now().add(const Duration(hours: 1)),
            content: const ('B', 'B'),
          ),
        ],
      );
      notificationMap[_FakeScheduledNotification] = () => enabledFake;
      notificationMap[_FakeSecondaryScheduledNotification] = () => disabledFake;

      final session = _FakeSession();
      await NotificationManager.updateAndTriggerNotifications(session: session);
      expect(pendingNotifications, hasLength(2));
      expect(enabledRemindersCalls, 1);

      // Disable the second type before going offline.
      await PreferencesController.prefs.setBool('fake-disabled_toggle', false);
      canceledIds.clear();

      // No session passed: sync refreshes from secure storage, which hits
      // `http.Client()` -> offline `HttpClient` and throws `SocketException`.
      await HttpOverrides.runZoned(
        NotificationManager.updateAndTriggerNotifications,
        createHttpClient: (_) => throw const SocketException('offline'),
      );

      // Enabled type kept its last known schedule (no reminder computation on
      // failed session refresh), disabled type was cancelled.
      expect(enabledRemindersCalls, 1);
      expect(pendingNotifications, hasLength(1));
      expect(canceledIds, hasLength(2)); // scheduled id + fixed id of disabled
      final storage = await NotificationTimeoutStorage.create();
      expect(
        storage.getScheduledReminders('fake-scheduled').containsKey('a'),
        isTrue,
      );
      expect(storage.getScheduledReminders('fake-disabled'), isEmpty);
    },
  );

  test(
    'toggle disabled mid-sync is respected and queued follow-up completes',
    () async {
      final session = _FakeSession();

      // Seed an already-scheduled reminder and snapshot for the type.
      await NotificationManager.debugProcessNotification(
        _FakeScheduledNotification(
          unique: 'fake-scheduled',
          onReminders: (_) async => [
            ScheduledReminder(
              stableKey: 'a',
              fireAt: DateTime.now().add(const Duration(hours: 1)),
              content: const ('A', 'A'),
            ),
          ],
        ),
        session,
        storage: await NotificationTimeoutStorage.create(),
        exactAlarmStatus: NotificationExactAlarmStatus.allowed,
      );
      expect(pendingNotifications, hasLength(1));
      scheduled.clear();
      canceledIds.clear();

      var nextRemindersCalls = 0;
      final blockingEntered = Completer<void>();
      final blockingRelease = Completer<void>();
      final blockingFake = _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async {
          nextRemindersCalls++;
          blockingEntered.complete();
          await blockingRelease.future;
          return [
            ScheduledReminder(
              stableKey: 'a',
              fireAt: DateTime.now().add(const Duration(hours: 2)),
              content: const ('A2', 'A2'),
            ),
          ];
        },
      );
      notificationMap[_FakeScheduledNotification] = () => blockingFake;

      final firstSync = NotificationManager.updateAndTriggerNotifications(
        session: session,
      );
      await blockingEntered.future;

      // User turns the type off while `nextReminders` is in flight.
      await PreferencesController.prefs.setBool('fake-scheduled_toggle', false);
      await NotificationManager.cancel(blockingFake);
      final secondSync = NotificationManager.updateAndTriggerNotifications(
        session: session,
      );

      expect(identical(firstSync, secondSync), isTrue);
      blockingRelease.complete();
      await Future.wait([firstSync, secondSync]);

      // Must not reschedule the disabled reminder, must clean old pending
      // alarms, and the queued follow-up pass must run to completion.
      expect(nextRemindersCalls, 1);
      expect(scheduled, isEmpty);
      expect(pendingNotifications, isEmpty);
      expect(canceledIds, isNotEmpty);
      final storage = await NotificationTimeoutStorage.create();
      expect(storage.getScheduledReminders('fake-scheduled'), isEmpty);
    },
  );

  test('toggle disabled between pause and schedule is not scheduled', () async {
    final session = _FakeSession();
    final fake = _FakeScheduledNotification(
      unique: 'fake-scheduled',
      onReminders: (_) async => [
        ScheduledReminder(
          stableKey: 'a',
          fireAt: DateTime.now().add(const Duration(hours: 1)),
          content: const ('A', 'A'),
        ),
      ],
    );
    notificationMap[_FakeScheduledNotification] = () => fake;

    NotificationManager.debugSetTestHooks(
      pauseHook: (label) async {
        if (label.startsWith('before-schedule:')) {
          await PreferencesController.prefs.setBool(
            'fake-scheduled_toggle',
            false,
          );
        }
      },
    );

    await NotificationManager.updateAndTriggerNotifications(session: session);

    expect(scheduled, isEmpty);
    expect(pendingNotifications, isEmpty);
  });

  test(
    'persisted suspension and epoch changes from another isolate block writes',
    () async {
      final session = _FakeSession();
      final fake = _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async {
          // Simulate logout from another isolate (e.g. main isolate while a
          // Workmanager isolate is computing reminders): only persisted prefs
          // change, not this isolate's in-memory generation.
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('notifications_epoch', 'rotated-elsewhere');
          await prefs.setBool('notifications_suspended', true);
          return [
            ScheduledReminder(
              stableKey: 'a',
              fireAt: DateTime.now().add(const Duration(hours: 1)),
              content: const ('A', 'A'),
            ),
          ];
        },
      );
      notificationMap[_FakeScheduledNotification] = () => fake;

      await NotificationManager.updateAndTriggerNotifications(session: session);

      expect(scheduled, isEmpty);
      expect(pendingNotifications, isEmpty);
      final storage = await NotificationTimeoutStorage.create();
      expect(storage.getScheduledReminders('fake-scheduled'), isEmpty);
    },
  );

  test(
    'logout lifecycle persists across prefs.clear until next login',
    () async {
      final session = _FakeSession();
      final fake = _FakeScheduledNotification(
        unique: 'fake-scheduled',
        onReminders: (_) async => [
          ScheduledReminder(
            stableKey: 'a',
            fireAt: DateTime.now().add(const Duration(hours: 1)),
            content: const ('A', 'A'),
          ),
        ],
      );
      notificationMap[_FakeScheduledNotification] = () => fake;

      await NotificationManager.updateAndTriggerNotifications(session: session);
      expect(pendingNotifications, hasLength(1));
      deliveredIds.add(77);

      // Mirror `cleanupStoredData` logout sequence.
      await NotificationManager.beginLogout();
      await PreferencesController.prefs.clear();
      await NotificationManager.persistLogoutSuspension();
      await NotificationManager.cancelAllNotifications();

      expect(pendingNotifications, isEmpty);
      expect(deliveredIds, isEmpty);
      expect(cancelAllCount, 1);

      // While logged out, background syncs stay suspended even after clear.
      await NotificationManager.updateAndTriggerNotifications(session: session);
      expect(pendingNotifications, isEmpty);

      // New login re-enables notification work with a fresh epoch.
      await NotificationManager.endLogout();
      await NotificationManager.updateAndTriggerNotifications(session: session);
      expect(pendingNotifications, hasLength(1));
    },
  );
}
