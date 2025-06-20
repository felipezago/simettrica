import UIKit
import Flutter
import FirebaseCore
import BranchSDK

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // Branch.setUseTestBranchKey(true)

    if #available(iOS 15.0, *) {
      Branch.getInstance().checkPasteboardOnInstall()
    }

    // Inicializa Branch
    Branch.getInstance().initSession(launchOptions: launchOptions) { (params, error) in
      print(params as? [String: AnyObject] ?? [:])
    }

    self.window.makeSecure()
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Previne screenshot
  override func applicationWillResignActive(_ application: UIApplication) {
    self.window.isHidden = true
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    self.window.isHidden = false
  }
}

extension UIWindow {
  func makeSecure() {
    let field = UITextField()
    field.isSecureTextEntry = true
    self.addSubview(field)
    field.centerYAnchor.constraint(equalTo: self.centerYAnchor).isActive = true
    field.centerXAnchor.constraint(equalTo: self.centerXAnchor).isActive = true
    self.layer.superlayer?.addSublayer(field.layer)
    field.layer.sublayers?.first?.addSublayer(self.layer)
  }
}
