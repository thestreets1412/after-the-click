import Flutter
import AVFoundation
import AVKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let reminders = LabReminders()
  private let files = FileManager.default
  private var captureInteraction: UIInteraction?
  private var shutter: FlutterMethodChannel?
  private var clips: [String: AVAudioPlayer] = [:]

  private func armShutter(_ enabled: Bool) {
    if let previous = captureInteraction {
      previous.view?.removeInteraction(previous)
      captureInteraction = nil
    }
    guard enabled, #available(iOS 17.2, *),
          let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
          let view = scene.keyWindow?.rootViewController?.view else { return }
    let interaction = AVCaptureEventInteraction { [weak self, weak view] event in
      guard event.phase == .ended, view?.window?.isKeyWindow == true,
            view?.window?.windowScene?.activationState == .foregroundActive else { return }
      self?.shutter?.invokeMethod("press", arguments: nil)
    }
    view.addInteraction(interaction)
    captureInteraction = interaction
  }

  private func connectShutter(_ messenger: FlutterBinaryMessenger) {
    armShutter(false)
    let bridge = FlutterMethodChannel(name: "after_the_click/shutter", binaryMessenger: messenger)
    shutter = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      guard let self else { return reply(FlutterMethodNotImplemented) }
      switch call.method {
      case "arm":
        self.armShutter(call.arguments as? Bool == true)
      case "feedback":
        guard UIApplication.shared.applicationState == .active,
              let args = call.arguments as? [String: Bool] else { return reply(nil) }
        let wind = args["wind"] == true
        if args["vibration"] == true {
          UIImpactFeedbackGenerator(style: wind ? .light : .medium).impactOccurred()
        }
        if args["sound"] == true {
          let name = wind ? "wind" : "shutter"
          if self.clips[name] == nil {
            let key = FlutterDartProject.lookupKey(forAsset: "assets/sounds/\(name).wav")
            if let url = Bundle.main.url(forResource: key, withExtension: nil) {
              self.clips[name] = try? AVAudioPlayer(contentsOf: url)
            }
          }
          self.clips[name]?.currentTime = 0
          self.clips[name]?.play()
        }
      default: return reply(FlutterMethodNotImplemented)
      }
      reply(nil)
    }
  }

  func handleReminder(_ response: UNNotificationResponse) {
    reminders.handle(response)
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = reminders
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    reminders.connect(messenger)
    connectShutter(messenger)
    let host = FlutterMethodChannel(name: "after_the_click/host", binaryMessenger: messenger)
    host.setMethodCallHandler { [weak self] call, reply in
      guard let self else { return reply(FlutterMethodNotImplemented) }
      do {
        switch call.method {
        case "hasFlash":
          guard let args = call.arguments as? [String: Any], let id = args["id"] as? String
          else { return reply(false) }
          reply(AVCaptureDevice(uniqueID: id)?.hasFlash == true)
        case "focusLens":
          guard let args = call.arguments as? [String: Any],
                let id = args["id"] as? String,
                let device = AVCaptureDevice(uniqueID: id),
                device.isLockingFocusWithCustomLensPositionSupported else { return reply(false) }
          if args["probe"] as? Bool == true { return reply(true) }
          try device.lockForConfiguration()
          defer { device.unlockForConfiguration() }
          if let position = args["position"] as? NSNumber {
            device.setFocusModeLocked(lensPosition: max(0, min(1, position.floatValue))) { _ in
              DispatchQueue.main.async { reply(true) }
            }
          } else if device.isFocusModeSupported(.continuousAutoFocus) {
            device.focusMode = .continuousAutoFocus
            reply(true)
          } else { reply(false) }
        case "prepareStorage":
          reply(try self.prepareStorage().path)
        case "availableBytes":
          let volume = try self.storageRoot().resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
          reply(volume.volumeAvailableCapacityForImportantUsage ?? 0)
        case "openSettings":
          guard let url = URL(string: UIApplication.openSettingsURLString) else {
            return reply(FlutterError(code: "settings", message: nil, details: nil))
          }
          UIApplication.shared.open(url) { opened in
            if opened {
              reply(nil)
            } else {
              reply(FlutterError(code: "settings", message: nil, details: nil))
            }
          }
        default: reply(FlutterMethodNotImplemented)
        }
      } catch {
        reply(FlutterError(code: "host_unavailable", message: "Storage unavailable", details: nil))
      }
    }
  }

  private func storageRoot() throws -> URL {
    try files.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil,
                  create: true).appendingPathComponent("lab", isDirectory: true)
  }

  private func prepareStorage() throws -> URL {
    var root = try storageRoot()
    try files.createDirectory(at: root, withIntermediateDirectories: true)
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try root.setResourceValues(values)
    guard try root.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true else {
      throw CocoaError(.fileWriteUnknown)
    }
    // camera_avfoundation can leave a CAP_<UUID>.jpg after a failed or interrupted shot.
    let shots = files.temporaryDirectory.appendingPathComponent("camera/pictures", isDirectory: true)
    if files.fileExists(atPath: shots.path) {
      for url in try files.contentsOfDirectory(at: shots, includingPropertiesForKeys: [.isRegularFileKey]) {
        let name = url.deletingPathExtension().lastPathComponent
        guard name.hasPrefix("CAP_"), UUID(uuidString: String(name.dropFirst(4))) != nil,
              ["jpg", "heif"].contains(url.pathExtension),
              try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else { continue }
        try files.removeItem(at: url)
      }
    }
    return root
  }
}

private final class LabReminders: NSObject, UNUserNotificationCenterDelegate {
  private let center = UNUserNotificationCenter.current()
  private let prefix = "lab."
  private let preference = "lab.notificationOptIn"
  private var channel: FlutterMethodChannel?
  private var pending: String?
  private var lastTap: (id: String, date: Date)?
  private var listening = false

  func connect(_ messenger: FlutterBinaryMessenger) {
    listening = false
    let bridge = FlutterMethodChannel(name: "after_the_click/reminders", binaryMessenger: messenger)
    channel = bridge
    bridge.setMethodCallHandler { [weak self] call, reply in
      guard let self else { return reply(FlutterMethodNotImplemented) }
      Task { @MainActor in
        do {
          switch call.method {
          case "initialRoll":
            self.listening = true
            reply(self.pending)
            self.pending = nil
          case "enabled": reply(await self.enabled())
          case "setEnabled":
            var accepted = false
            if call.arguments as? Bool == true {
              accepted = try await self.center.requestAuthorization(options: [.alert, .sound])
            }
            UserDefaults.standard.set(accepted, forKey: self.preference)
            if !accepted {
              try await self.sync([:])
              let delivered = await self.center.deliveredNotifications()
              let ids = delivered.map { $0.request.identifier }.filter { $0.hasPrefix(self.prefix) }
              self.center.removeDeliveredNotifications(withIdentifiers: ids)
            }
            reply(await self.enabled())
          case "sync":
            guard let deadlines = call.arguments as? [String: NSNumber] else {
              return reply(FlutterError(code: "invalid_deadlines", message: nil, details: nil))
            }
            try await self.sync(deadlines)
            reply(nil)
          default: reply(FlutterMethodNotImplemented)
          }
        } catch {
          reply(FlutterError(code: "reminder_unavailable", message: nil, details: nil))
        }
      }
    }
  }

  private func enabled() async -> Bool {
    guard UserDefaults.standard.bool(forKey: preference) else { return false }
    let settings = await center.notificationSettings()
    return settings.authorizationStatus == .authorized && settings.alertSetting == .enabled
  }

  private func sync(_ deadlines: [String: NSNumber]) async throws {
    let active = await enabled()
    var wanted = active ? deadlines : [:]
    let english = wanted.removeValue(forKey: "_english") != nil
    let message = english
      ? "Your envelope is ready. Open the Lab to collect it."
      : "ซองพร้อมรับแล้ว เปิดแล็บเพื่อตรวจสถานะ"
    let requests = await center.pendingNotificationRequests()
    var retained = Set<String>()
    var obsolete = [String]()
    for request in requests where request.identifier.hasPrefix(prefix) {
      let id = String(request.identifier.dropFirst(prefix.count))
      if let deadline = wanted[id], request.content.userInfo["due"] as? NSNumber == deadline,
         request.content.body == message {
        retained.insert(id)
      } else if !active || (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate() != nil {
        obsolete.append(request.identifier)
      }
    }
    center.removePendingNotificationRequests(withIdentifiers: obsolete)
    for (id, milliseconds) in wanted.sorted(by: { $0.value.int64Value < $1.value.int64Value })
      where !retained.contains(id) {
      let date = Date(timeIntervalSince1970: milliseconds.doubleValue / 1000)
      guard date > Date() else { continue }
      var calendar = Calendar(identifier: .gregorian)
      calendar.timeZone = TimeZone(secondsFromGMT: 0)!
      let due = calendar.dateComponents(
        [.timeZone, .year, .month, .day, .hour, .minute, .second],
        from: Date(timeIntervalSince1970: ceil(date.timeIntervalSince1970)))
      let content = UNMutableNotificationContent()
      content.title = "After the Click"
      content.body = message
      content.userInfo = ["due": milliseconds]
      content.sound = .default
      let trigger = UNCalendarNotificationTrigger(dateMatching: due, repeats: false)
      try await center.add(UNNotificationRequest(identifier: prefix + id, content: content, trigger: trigger))
    }
  }

  func userNotificationCenter(_ center: UNUserNotificationCenter,
                              willPresent notification: UNNotification,
                              withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    completionHandler([.banner, .sound])
  }

  func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                              withCompletionHandler completionHandler: @escaping () -> Void) {
    DispatchQueue.main.async {
      self.handle(response)
      completionHandler()
    }
  }

  func handle(_ response: UNNotificationResponse) {
    let identifier = response.notification.request.identifier
    guard response.actionIdentifier == UNNotificationDefaultActionIdentifier,
          identifier.hasPrefix(prefix) else { return }
    let id = String(identifier.dropFirst(prefix.count))
    // Both scene connection and the notification delegate can report a cold tap.
    let date = response.notification.date
    if lastTap?.id == id && lastTap?.date == date { return }
    lastTap = (id, date)
    if listening {
      channel?.invokeMethod("tap", arguments: id)
    } else {
      pending = id
    }
  }
}
