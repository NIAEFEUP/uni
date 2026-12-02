// `Notification` is hidden because Flutter has one of its own, from
// `NotificationListener`.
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
  });

  final Map<String, bool> values;

  /// Master switch for all notifications.
  ///
  /// Turning a single type on or off doesn't affect it.
  final bool masterEnabled;

  /// Whether the given notification type is on.
  bool isEnabled(Notification notification) =>
      values[notification.prefsToggleKey] ?? notification.defaultEnabled;
}

/// Reads and writes the notification toggles.
///
/// The master switch only changes when it's pressed; per-type switches never
/// touch it.
class NotificationSettingsNotifier
    extends StateNotifier<NotificationSettingsState> {
  NotificationSettingsNotifier() : super(_read());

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

  /// Turns every notification type on or off, including the master switch.
  ///
  /// Turning them off also cancels anything already shown, so reminders don't
  /// linger after the user disables them. Returns `false` without saving
  /// anything when notification permission is missing and cannot be obtained.
  Future<bool> setAll(bool enabled) async {
    if (enabled) {
      final hasPermission = await _requestNotificationPermissionIfNeeded();
      if (!hasPermission) {
        return false;
      }
    }

    final notifications = settingsNotifications;
    final values = <String, bool>{};
    for (final notification in notifications) {
      await PreferencesController.prefs.setBool(
        notification.prefsToggleKey,
        enabled,
      );
      values[notification.prefsToggleKey] = enabled;
    }
    await PreferencesController.setNotificationsToggle(value: enabled);
    state = NotificationSettingsState(values: values, masterEnabled: enabled);

    if (!enabled) {
      for (final notification in notifications) {
        await _cancelSafely(() => NotificationManager.cancel(notification));
      }
    } else {
      for (final notification in notifications) {
        await _requestExactAlarmsIfNeeded(notification);
      }
    }
    return true;
  }

  /// Requests notification permission before the master switch is enabled.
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
  Future<void> setOne(Notification notification, bool enabled) async {
    await PreferencesController.prefs.setBool(
      notification.prefsToggleKey,
      enabled,
    );
    state = NotificationSettingsState(
      values: {...state.values, notification.prefsToggleKey: enabled},
      masterEnabled: state.masterEnabled,
    );

    if (!enabled) {
      await _cancelSafely(() => NotificationManager.cancel(notification));
    } else {
      await _requestExactAlarmsIfNeeded(notification);
    }
  }

  /// Requests the Android exact-alarm permission for scheduled notifications,
  /// so enabling one doesn't silently fall back to an inexact schedule.
  static Future<void> _requestExactAlarmsIfNeeded(
    Notification notification,
  ) async {
    if (notification.trigger is! ScheduledTrigger) {
      return;
    }
    final canExact = await NotificationManager.canScheduleExactNotifications();
    if (!canExact) {
      await NotificationManager.requestExactAlarmsPermission();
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
}

final notificationSettingsProvider =
    StateNotifierProvider<
      NotificationSettingsNotifier,
      NotificationSettingsState
    >((ref) => NotificationSettingsNotifier());

/// Applies the master switch and offers a recovery action when the OS denied
/// notification permission.
Future<void> _setAllNotifications(
  BuildContext context,
  WidgetRef ref,
  bool enabled,
) async {
  final success = await ref
      .read(notificationSettingsProvider.notifier)
      .setAll(enabled);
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

/// Master switch. Turns every notification type on or off at once.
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
      onChanged: (value) => ref
          .read(notificationSettingsProvider.notifier)
          .setOne(notification, value),
    );
  }
}

/// Notification settings: the master switch, then one switch per type.
class NotificationRows extends ConsumerWidget {
  const NotificationRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = settingsNotifications;
    final settings = ref.watch(notificationSettingsProvider);

    return Column(
      children: [
        ProfileListTile(
          icon: UniIcons.notification,
          title: S.of(context).enable_notifications,
          trailing: const NotificationMasterSwitch(),
          onTap: () =>
              _setAllNotifications(context, ref, !settings.masterEnabled),
        ),
        for (final notification in notifications)
          ProfileListTile(
            icon: notification.icon,
            title: notification.userFacingTitle(context),
            trailing: NotificationTypeSwitch(notification: notification),
          ),
      ],
    );
  }
}
