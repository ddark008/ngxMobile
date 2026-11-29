import Flutter
import UIKit
import UserNotifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Must match `backgroundTaskId` in lib/services/background_service.dart and
  /// BGTaskSchedulerPermittedIdentifiers in Info.plist.
  static let refreshTaskId = "io.github.ngxmobile.refresh"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Show local notifications while the app is in the foreground.
    UNUserNotificationCenter.current().delegate = self

    // Plugins used inside the background isolate.
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // BGAppRefreshTask: iOS decides when (and whether) it runs. 20 minutes is
    // only the earliest begin date, not a schedule.
    WorkmanagerPlugin.registerPeriodicTask(
      withIdentifier: AppDelegate.refreshTaskId,
      frequency: NSNumber(value: 20 * 60)
    )
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
