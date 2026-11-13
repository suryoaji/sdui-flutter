import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Plugins are registered by SceneDelegate, on the engine of the scene's
    // Flutter view, since the app delegate has no window under UIScene.
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

/// iOS 27 requires the UIScene lifecycle, which the Flutter 3.29 template
/// predates. Main.storyboard still creates the FlutterViewController; this
/// keeps its window and registers the plugins on its engine.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let controller = window?.rootViewController as? FlutterViewController else { return }
    GeneratedPluginRegistrant.register(with: controller.engine)
  }
}
