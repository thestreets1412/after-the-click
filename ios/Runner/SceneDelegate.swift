import Flutter
import UIKit
import UserNotifications

class SceneDelegate: FlutterSceneDelegate {
  private let shield = UIView()

  override func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
                      options connectionOptions: UIScene.ConnectionOptions) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    if let response = connectionOptions.notificationResponse {
      (UIApplication.shared.delegate as? AppDelegate)?.handleReminder(response)
    }
  }

  override init() {
    super.init()
    let events = NotificationCenter.default
    events.addObserver(self, selector: #selector(cover(_:)), name: UIScene.willDeactivateNotification, object: nil)
    events.addObserver(self, selector: #selector(uncover(_:)), name: UIScene.didActivateNotification, object: nil)
  }

  @objc private func cover(_ event: Notification) {
    guard let window, let scene = event.object as? UIWindowScene, scene === window.windowScene else { return }
    shield.backgroundColor = .black
    shield.frame = window.bounds
    shield.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    shield.accessibilityViewIsModal = true
    window.addSubview(shield)
  }

  @objc private func uncover(_ event: Notification) {
    guard let scene = event.object as? UIWindowScene, scene === window?.windowScene else { return }
    shield.removeFromSuperview()
  }
}
