import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:uni/controller/background_workers/notifications.dart';
import 'package:uni/controller/fetchers/core/terms_and_conditions_fetcher.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/controller/networking/network_router.dart';
import 'package:uni/model/providers/riverpod/cached_async_notifier.dart';
import 'package:uni/session/authentication_controller.dart';
import 'package:uni/session/flows/base/initiator.dart';
import 'package:uni/session/flows/base/session.dart';
import 'package:uni/session/logout/uni_logout_handler.dart';

final sessionProvider = AsyncNotifierProvider<SessionNotifier, Session?>(
  SessionNotifier.new,
);

class SessionNotifier extends CachedAsyncNotifier<Session?> {
  @override
  Duration? get cacheDuration => null;

  AuthenticationController get controller =>
      NetworkRouter.authenticationController!;

  void _initController(Session session) {
    NetworkRouter.authenticationController = AuthenticationController(
      session,
      logoutHandler: UniLogoutHandler(),
    );
  }

  Future<void> _startNotifications(Session session) async {
    try {
      await NotificationManager.endLogout();
      await NotificationManager().initializeNotifications();
      await NotificationManager.updateAndTriggerNotifications(session: session);
    } catch (err, st) {
      Logger().e(
        'Failed to initialize and sync notifications',
        error: err,
        stackTrace: st,
      );
    }
  }

  @override
  Future<Session?> loadFromStorage() async {
    final session = await PreferencesController.getSavedSession();
    if (session != null) {
      _initController(session);
      // A restored saved login should also refresh notification schedules.
      unawaited(_startNotifications(session));
    }

    return session;
  }

  @override
  Future<Session?> loadFromRemote() async {
    if (state.value == null) {
      return null;
    }

    final oldSnapshot = await controller.snapshot;
    await oldSnapshot.invalidate();

    final newSnapshot = await controller.snapshot;
    final newSession = newSnapshot.session;

    if (await PreferencesController.isSessionPersistent()) {
      await PreferencesController.saveSession(newSession);
    }

    return newSession;
  }

  Future<Session?> refreshSilently() async {
    if (state.value == null) {
      return null;
    }

    final oldSnapshot = await controller.snapshot;
    await oldSnapshot.invalidate();

    final newSnapshot = await controller.snapshot;
    final newSession = newSnapshot.session;

    if (await PreferencesController.isSessionPersistent()) {
      await PreferencesController.saveSession(newSession);
    }

    updateState(newSession);
    return newSession;
  }

  Future<void> login(
    SessionInitiator initiator, {
    required bool persistentSession,
  }) async {
    final request = await initiator.initiate();
    final session = await request.perform();

    _initController(session);
    updateState(session);

    if (persistentSession) {
      await PreferencesController.saveSession(session);
    }

    // Schedule reminders right away for both persistent and non-persistent
    // logins instead of waiting up to one Workmanager period.
    unawaited(_startNotifications(session));

    await acceptTermsAndConditions();
  }
}
