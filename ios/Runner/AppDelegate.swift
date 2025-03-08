import UIKit
import Flutter
import FirebaseCore

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    if #available(iOS 16.0, *) {
      Branch.getInstance().passPaste(itemProviders)
    } else if #available(iOS 15.0, *) {
      // Call `checkPasteboardOnInstall()` before Branch initialization
      branch.checkPasteboardOnInstall()
    }

    // Check if pasteboard toast will show
    if Branch.getInstance().willShowPasteboardToast(){
      // You can notify the user of what just occurred here
    }

    // Branch initialization (listener for Branch Deep Link data)
    Branch.getInstance().initSession(launchOptions: launchOptions) { (params, error) in
      // Do stuff with Branch Deep Link data (nav to page, display content, etc)
      print(params as? [String: AnyObject] ?? {})
    }

    self.window.makeSecure()
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  // Screenshot Prevent Functions

  override func applicationWillResignActive(
    _ application: UIApplication
  ) {
    self.window.isHidden = true;
  }
  override func applicationDidBecomeActive(
    _ application: UIApplication
  ) {
    self.window.isHidden = false;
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