import Flutter
import UIKit

@MainActor
enum SibAppCheckout {
  private static var channel: FlutterMethodChannel?
  private static let callback = "lexiconrealms-sibapp"

  static func attach(to messenger: FlutterBinaryMessenger) {
    let bridge = FlutterMethodChannel(name: "lexicon_realms/sibapp", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { call, result in
      guard Bundle.main.bundleIdentifier == "com.lexiconrealms.lexiconRealms" else {
        return result(false)
      }
      switch call.method {
      case "available":
        result(UIApplication.shared.canOpenURL(URL(string: "sibapp://package_purchase")!))
      case "open":
        guard let args = call.arguments as? [String: String],
              let package = args["package"], valid(package),
              let nonce = args["nonce"], valid(nonce), nonce.count >= 32 else {
          return result(false)
        }
        var link = URLComponents()
        link.scheme = "sibapp"
        link.host = "package_purchase"
        link.queryItems = [
          URLQueryItem(name: "package", value: package),
          URLQueryItem(name: "developer_payload", value: nonce)
        ]
        guard let url = link.url else { return result(false) }
        UIApplication.shared.open(url, options: [:]) { opened in result(opened) }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func valid(_ text: String) -> Bool {
    text.range(of: #"\A[a-zA-Z0-9_-]{1,128}\z"#, options: .regularExpression) != nil
  }

  // Any app can invoke a URL scheme. Never pass an ID to the entitlement
  // layer. Cold launches also reconcile unconditionally once Dart is ready.
  static func handle(_ url: URL) -> Bool {
    guard url.scheme?.lowercased() == callback else { return false }
    if let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
       (parts.host ?? "").isEmpty, parts.path.isEmpty, parts.fragment == nil,
       parts.user == nil, parts.password == nil, parts.port == nil,
       let items = parts.queryItems, items.count == 1, items[0].name == "purchase_id",
       let id = items[0].value, valid(id) {
      channel?.invokeMethod("returned", arguments: nil)
    }
    return true
  }
}

class SceneDelegate: FlutterSceneDelegate {
  override func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
    let remaining = contexts.filter { !SibAppCheckout.handle($0.url) }
    if !remaining.isEmpty { super.scene(scene, openURLContexts: Set(remaining)) }
  }

  override func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
                      options connectionOptions: UIScene.ConnectionOptions) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    for context in connectionOptions.urlContexts { _ = SibAppCheckout.handle(context.url) }
  }
}
