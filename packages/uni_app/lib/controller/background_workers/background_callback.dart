import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uni/controller/background_workers/notifications.dart';
import 'package:uni/controller/local_storage/preferences_controller.dart';
import 'package:uni/observability/telemetry.dart';
import 'package:workmanager/workmanager.dart';

/// This map contains the functions that a certain task type will run.
/// the bool is all functions that are ran by backgroundfetch in iOS
/// (they must not take any arguments, not checked)
const taskMap = {
  'pt.up.fe.ni.uni.notificationworker': (
    NotificationManager.updateAndTriggerNotifications,
    true,
  ),
};

@pragma('vm:entry-point')
// This function is android only and only executes
// when the app is completely terminated
Future<void> workerStartCallback() async {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      PreferencesController.prefs = await SharedPreferences.getInstance();
      await Telemetry.setEnabled(
        await PreferencesController.reloadTelemetryConsent(),
        background: true,
      );
      return await Telemetry.measure(Operation.notifications, () async {
        Logger().d('''[$taskName]: Start executing job...''');

        // iOSBackgroundTask is a special task, that iOS runs whenever
        // it deems necessary and will run all tasks with the flag true
        // NOTE: keep the total execution time under 30s to avoid being punished
        // by the iOS scheduler.
        if (taskName == Workmanager.iOSBackgroundTask) {
          for (final (run, runsOnIos) in taskMap.values) {
            if (runsOnIos) {
              await run();
            }
          }
          return true;
        }
        // try to keep the usage of this function BELOW +-30 seconds
        // to not be punished by the scheduler in future runs.
        await taskMap[taskName]!.$1();
        return true;
      });
    } catch (err, st) {
      Logger().e(
        'Error while running $taskName job:',
        error: err,
        stackTrace: st,
      );
      return false;
    } finally {
      await Telemetry.finishBackground();
    }
  });
}
