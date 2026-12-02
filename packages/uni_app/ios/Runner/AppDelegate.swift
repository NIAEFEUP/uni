import UIKit
import Flutter
import workmanager_apple
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Offline records and their legacy plaintext source are device-local.
    for location in [FileManager.SearchPathDirectory.documentDirectory, .applicationSupportDirectory] {
      do {
        var url = try FileManager.default.url(for: location, in: .userDomainMask,
                                              appropriateFor: nil, create: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try url.setResourceValues(values)
      } catch {
        NSLog("Uni could not exclude offline storage from backup")
      }
    }

    // Notifications
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: "pt.up.fe.ni.uni.notificationworker")
    UIApplication.shared.setMinimumBackgroundFetchInterval(TimeInterval(60*15))

    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // Register plugins for notification actions.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
        GeneratedPluginRegistrant.register(with: registry)
    }
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
