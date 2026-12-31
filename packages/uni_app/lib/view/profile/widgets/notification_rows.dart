// `Notification` is hidden because Flutter has one of its own, from
// `NotificationListener`.
import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uni/controller/background_workers/notifications.dart';
import 'package:uni/controller/background_workers/notifications/test_notification.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/generated/l10n.dart';
import 'package:uni/model/providers/riverpod/session_provider.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:uni_ui/cards/profile_list_tile.dart';
import 'package:uni_ui/icons.dart';

/// Notification types listed in the settings.
///
/// The registered types plus the debug one in debug builds. The debug type
/// isn't in `notificationMap`, so the worker never sends it; it's only here so
/// it can be configured while the debug tools exist.
List<Notification> get settingsNotifications => [
  ...registeredNotifications,
  if (kDebugMode) TestNotification(),
];

/// The toggle state of every notification type, keyed by
/// `Notification.prefsToggleKey`, plus the master switch.
class NotificationSettingsState {
  const NotificationSettingsState({
    required this.values,
    required this.masterEnabled,
    this.systemStatus = const NotificationSystemStatus(
      notifications: NotificationPermissionStatus.unknown,
      exactAlarms: NotificationExactAlarmStatus.unknown,
    ),
  });

  final Map<String, bool> values;

  /// Master switch for all notifications.
  ///
  /// Turning a single type on or off doesn't affect it.
  final bool masterEnabled;

  final NotificationSystemStatus systemStatus;

  /// Whether the given notification type is on.
  bool isEnabled(Notification notification) =>
      values[notification.prefsToggleKey] ?? notification.defaultEnabled;

  NotificationSettingsState copyWith({
    Map<String, bool>? values,
    bool? masterEnabled,
    NotificationSystemStatus? systemStatus,
  }) {
    return NotificationSettingsState(
      values: values ?? this.values,
      masterEnabled: masterEnabled ?? this.masterEnabled,
      systemStatus: systemStatus ?? this.systemStatus,
    );
  }
}

/// Reads and writes the notification toggles.
///
/// The master switch pauses delivery but keeps per-type choices.
class NotificationSettingsNotifier
    extends StateNotifier<NotificationSettingsState> {
  NotificationSettingsNotifier({Session? Function()? readSession})
    : _readSession = readSession,
      super(_read()) {
    unawaited(refreshSystemStatus());
  }

  final Session? Function()? _readSession;

  static NotificationSettingsState _read() {
    final values = <String, bool>{};
    for (final notification in settingsNotifications) {
      values[notification.prefsToggleKey] = notification.isEnabled(
        PreferencesController.prefs,
      );
    }
    return NotificationSettingsState(
      values: values,
      masterEnabled: PreferencesController.getNotificationsToggle(),
    );
  }

  Future<void> refreshSystemStatus() async {
    final status = await NotificationManager.getSystemStatus();
    if (!mounted) {
      return;
    }
    state = state.copyWith(systemStatus: status);
  }

  /// Pauses or resumes notifications without changing per-type choices.
  ///
  /// Returns `false` without saving anything when notification permission is
  /// missing and cannot be obtained.
  Future<bool> setMasterEnabled(bool enabled) async {
    if (enabled) {
      final hasPermission = await _requestNotificationPermissionIfNeeded();
      await refreshSystemStatus();
      if (!hasPermission) {
        return false;
      }
    }

    await PreferencesController.setNotificationsToggle(value: enabled);
    state = state.copyWith(masterEnabled: enabled);

    if (!enabled) {
      await _cancelSafely(NotificationManager.cancelAllNotifications);
    } else {
      for (final notification in settingsNotifications) {
        if (state.isEnabled(notification)) {
          await _requestExactAlarmsIfNeeded(notification);
        }
      }
    }

    await _syncSafely();
    return true;
  }

  /// Requests notification permission before notifications are enabled.
  static Future<bool> _requestNotificationPermissionIfNeeded() async {
    try {
      final manager = NotificationManager();
      if (await manager.hasNotificationPermission()) {
        return true;
      }
      return await manager.requestPermission();
    } catch (err, st) {
      Logger().e(
        'Error while requesting notification permission',
        error: err,
        stackTrace: st,
      );
      return false;
    }
  }

  /// Turns a single notification type on or off.
  ///
  /// Leaves the master switch alone.
  Future<bool> setOne(Notification notification, bool enabled) async {
    // While the master switch is off, toggling a type only updates its saved
    // choice; permission and exact-alarm prompts wait until master is enabled.
    if (enabled && state.masterEnabled) {
      final hasPermission = await _requestNotificationPermissionIfNeeded();
      await refreshSystemStatus();
      if (!hasPermission) {
        return false;
      }
    }

    await PreferencesController.prefs.setBool(
      notification.prefsToggleKey,
      enabled,
    );
    state = state.copyWith(
      values: {...state.values, notification.prefsToggleKey: enabled},
    );

    if (!enabled) {
      await _cancelSafely(() => NotificationManager.cancel(notification));
    } else if (state.masterEnabled) {
      await _requestExactAlarmsIfNeeded(notification);
    }
    await _syncSafely();
    return true;
  }

  /// Requests the Android exact-alarm permission for scheduled notifications
  /// that cannot tolerate inexact delivery, so enabling one doesn't silently
  /// fall back to an inexact schedule or lose it under Doze.
  static Future<void> _requestExactAlarmsIfNeeded(
    Notification notification,
  ) async {
    try {
      final trigger = notification.trigger;
      if (trigger is! ScheduledTrigger || trigger.delayTolerant) {
        return;
      }
      final canExact =
          await NotificationManager.canScheduleExactNotifications();
      if (!canExact) {
        await NotificationManager.requestExactAlarmsPermission();
      }
    } catch (err, st) {
      Logger().e(
        'Error while requesting exact alarm permission',
        error: err,
        stackTrace: st,
      );
    }
  }

  /// Cancels the notification, ignoring platform errors.
  ///
  /// The toggle is already saved, so the user still sees the change they made.
  static Future<void> _cancelSafely(Future<void> Function() cancel) async {
    try {
      await cancel();
    } catch (err, st) {
      Logger().e(
        'Error while cancelling the notifications',
        error: err,
        stackTrace: st,
      );
    }
  }

  Future<void> _syncSafely() async {
    try {
      await NotificationManager.updateAndTriggerNotifications(
        session: _readSession?.call(),
      );
    } catch (err, st) {
      Logger().e(
        'Error while syncing notifications',
        error: err,
        stackTrace: st,
      );
    }
  }
}

final notificationSettingsProvider =
    StateNotifierProvider<
      NotificationSettingsNotifier,
      NotificationSettingsState
    >(
      (ref) => NotificationSettingsNotifier(
        readSession: () => ref.read(sessionProvider).value,
      ),
    );

/// Applies the master switch and offers a recovery action when the OS denied
/// notification permission.
Future<void> _setAllNotifications(
  BuildContext context,
  WidgetRef ref,
  bool enabled,
) async {
  final success = await ref
      .read(notificationSettingsProvider.notifier)
      .setMasterEnabled(enabled);
  if (success || !context.mounted) {
    return;
  }

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(S.of(context).notifications_permission_denied),
        action: SnackBarAction(
          label: S.of(context).open_app_settings,
          onPressed: () async {
            await openAppSettings();
          },
        ),
      ),
    );
}

/// Switch shared by every notification row, so the styling lives in one place.
class _NotificationSwitch extends StatelessWidget {
  const _NotificationSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: colors.onSecondary,
      activeThumbColor: colors.secondary,
      inactiveTrackColor: colors.onSecondaryFixed,
      inactiveThumbColor: colors.onSecondary,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

/// Master switch. Pauses/resumes every notification type.
class NotificationMasterSwitch extends ConsumerWidget {
  const NotificationMasterSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);

    return _NotificationSwitch(
      value: settings.masterEnabled,
      onChanged: (value) => _setAllNotifications(context, ref, value),
    );
  }
}

/// Switch for a single notification type.
class NotificationTypeSwitch extends ConsumerWidget {
  const NotificationTypeSwitch({super.key, required this.notification});

  final Notification notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);

    return _NotificationSwitch(
      value: settings.isEnabled(notification),
      onChanged: (value) async {
        final success = await ref
            .read(notificationSettingsProvider.notifier)
            .setOne(notification, value);
        if (success || !context.mounted || !value) {
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(S.of(context).notifications_permission_denied),
              action: SnackBarAction(
                label: S.of(context).open_app_settings,
                onPressed: () async {
                  await openAppSettings();
                },
              ),
            ),
          );
      },
    );
  }
}

String? notificationStatusMessage(
  BuildContext context,
  NotificationSettingsState settings,
  Notification notification,
) {
  final enabled = settings.isEnabled(notification);
  if (!settings.masterEnabled || !enabled) {
    return null;
  }
  if (settings.systemStatus.notificationsBlocked) {
    return S.of(context).notifications_permission_denied;
  }
  final trigger = notification.trigger;
  if (trigger is ScheduledTrigger &&
      !trigger.delayTolerant &&
      settings.systemStatus.exactAlarms ==
          NotificationExactAlarmStatus.denied) {
    return S.of(context).notifications_exact_alarms_unavailable;
  }
  return null;
}

/// Notification settings: the master switch, then one switch per type.
class NotificationRows extends ConsumerStatefulWidget {
  const NotificationRows({super.key});

  @override
  ConsumerState<NotificationRows> createState() => _NotificationRowsState();
}

class _NotificationRowsState extends ConsumerState<NotificationRows>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // `ApplicationState` already runs `updateAndTriggerNotifications` on
      // resume; only permission status needs refreshing for these rows.
      unawaited(
        ref.read(notificationSettingsProvider.notifier).refreshSystemStatus(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = settingsNotifications;
    final settings = ref.watch(notificationSettingsProvider);

    return Column(
      children: [
        ProfileListTile(
          icon: UniIcons.notification,
          title: S.of(context).enable_notifications,
          subtitle: settings.systemStatus.notificationsBlocked
              ? S.of(context).notifications_permission_denied
              : null,
          trailing: const NotificationMasterSwitch(),
          onTap: () =>
              _setAllNotifications(context, ref, !settings.masterEnabled),
        ),
        for (final notification in notifications)
          ProfileListTile(
            icon: notification.icon,
            title: notification.userFacingTitle(context),
            subtitle: notificationStatusMessage(
              context,
              settings,
              notification,
            ),
            trailing: NotificationTypeSwitch(notification: notification),
          ),
      ],
    );
  }
}
