import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let preview = FilePreview()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let files = FlutterMethodChannel(
      name: "hopline/files",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    files.setMethodCallHandler { [weak self] call, result in
      guard let path = call.arguments as? String else {
        return result(FlutterMethodNotImplemented)
      }
      if call.method == "openFile" {
        return result(self?.preview.show(path) ?? false)
      }
      guard call.method == "openFolder",
        let folder = URL(
          string: "shareddocuments://"
            + URL(fileURLWithPath: path).deletingLastPathComponent().path
            .addingPercentEncoding(withAllowedCharacters: .urlPathAllowed)!)
      else { return result(FlutterMethodNotImplemented) }
      UIApplication.shared.open(folder) { result($0) }
    }
  }
}

final class FilePreview: NSObject, UIDocumentInteractionControllerDelegate {
  private var controller: UIDocumentInteractionController?

  func show(_ path: String) -> Bool {
    guard FileManager.default.fileExists(atPath: path) else { return false }
    let controller = UIDocumentInteractionController(url: URL(fileURLWithPath: path))
    controller.delegate = self
    self.controller = controller
    return controller.presentPreview(animated: true)
  }

  func documentInteractionControllerViewControllerForPreview(
    _ controller: UIDocumentInteractionController
  ) -> UIViewController {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    var top = scenes.flatMap(\.windows).first(where: \.isKeyWindow)?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top ?? UIViewController()
  }
}
