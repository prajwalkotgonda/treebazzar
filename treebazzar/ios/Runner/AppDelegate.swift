import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var privacyProtectionView: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  // Prevent app switcher preview / snapshot when app moves to background
  override func applicationWillResignActive(_ application: UIApplication) {
    guard let window = self.window else { return }
    let blurEffect = UIBlurEffect(style: .light)
    let blurView = UIVisualEffectView(effect: blurEffect)
    blurView.frame = window.bounds
    blurView.tag = 9999
    window.addSubview(blurView)
    self.privacyProtectionView = blurView
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    self.window?.viewWithTag(9999)?.removeFromSuperview()
    self.privacyProtectionView?.removeFromSuperview()
    self.privacyProtectionView = nil
  }
}
