import Flutter
import UIKit

public class SecureScreenGuardPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private static let methodChannelName = "com.example.secure_screen_guard/methods"
  private static let eventChannelName = "com.example.secure_screen_guard/events"

  private var eventSink: FlutterEventSink?
  private var protectionEnabled = false
  private var appSwitcherShieldEnabled = false

  private var secureField: UITextField?
  private var privacyBlurView: UIVisualEffectView?
  private var lifecycleObserversRegistered = false

  public static func register(with registrar: FlutterPluginRegistrar) {
    let instance = SecureScreenGuardPlugin()

    let methodChannel = FlutterMethodChannel(
      name: methodChannelName,
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(instance, channel: methodChannel)

    let eventChannel = FlutterEventChannel(
      name: eventChannelName,
      binaryMessenger: registrar.messenger()
    )
    eventChannel.setStreamHandler(instance)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "setEnabled":
      let args = call.arguments as? [String: Any]
      let enabled = args?["enabled"] as? Bool ?? false
      protectionEnabled = enabled
      DispatchQueue.main.async {
        self.applyScreenProtection(enabled: enabled)
      }
      result(nil)

    case "isEnabled":
      result(protectionEnabled)

    case "setAppSwitcherShield":
      let args = call.arguments as? [String: Any]
      let enabled = args?["enabled"] as? Bool ?? false
      appSwitcherShieldEnabled = enabled
      DispatchQueue.main.async {
        self.syncLifecycleObservers()
        if !enabled {
          self.hidePrivacyBlur()
        }
      }
      result(nil)

    case "isScreenBeingRecorded":
      result(UIScreen.main.isCaptured)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  public func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    eventSink = events
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleScreenshotTaken),
      name: UIApplication.userDidTakeScreenshotNotification,
      object: nil
    )
    if #available(iOS 11.0, *) {
      NotificationCenter.default.addObserver(
        self,
        selector: #selector(handleScreenCaptureChanged),
        name: UIScreen.capturedDidChangeNotification,
        object: nil
      )
    }
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    NotificationCenter.default.removeObserver(
      self,
      name: UIApplication.userDidTakeScreenshotNotification,
      object: nil
    )
    if #available(iOS 11.0, *) {
      NotificationCenter.default.removeObserver(
        self,
        name: UIScreen.capturedDidChangeNotification,
        object: nil
      )
    }
    eventSink = nil
    return nil
  }

  @objc private func handleScreenshotTaken() {
    emitEvent(type: "screenshotTaken")
  }

  @objc private func handleScreenCaptureChanged() {
    if #available(iOS 11.0, *) {
      let type = UIScreen.main.isCaptured ? "recordingStarted" : "recordingStopped"
      emitEvent(type: type)
    }
  }

  @objc private func handleWillResignActive() {
    if appSwitcherShieldEnabled {
      showPrivacyBlur()
    }
  }

  @objc private func handleDidBecomeActive() {
    hidePrivacyBlur()
  }

  private func emitEvent(type: String) {
    let timestampMs = Int64(Date().timeIntervalSince1970 * 1000)
    eventSink?([
      "type": type,
      "timestampMs": timestampMs,
    ])
  }

  private func activeWindow() -> UIWindow? {
    if #available(iOS 13.0, *) {
      return UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap { $0.windows }
        .first { $0.isKeyWindow }
    } else {
      return UIApplication.shared.keyWindow
    }
  }

  private func applyScreenProtection(enabled: Bool) {
    guard let window = activeWindow() else { return }

    if secureField == nil {
      let field = UITextField()
      field.isUserInteractionEnabled = false
      window.addSubview(field)
      field.centerYAnchor.constraint(equalTo: window.centerYAnchor).isActive = true
      field.centerXAnchor.constraint(equalTo: window.centerXAnchor).isActive = true
      window.layer.superlayer?.addSublayer(field.layer)
      if #available(iOS 17.0, *) {
        field.layer.sublayers?.last?.addSublayer(window.layer)
      } else {
        field.layer.sublayers?.first?.addSublayer(window.layer)
      }
      secureField = field
    }

    secureField?.isSecureTextEntry = enabled
  }

  private func syncLifecycleObservers() {
    if appSwitcherShieldEnabled && !lifecycleObserversRegistered {
      lifecycleObserversRegistered = true
      NotificationCenter.default.addObserver(
        self,
        selector: #selector(handleWillResignActive),
        name: UIApplication.willResignActiveNotification,
        object: nil
      )
      NotificationCenter.default.addObserver(
        self,
        selector: #selector(handleDidBecomeActive),
        name: UIApplication.didBecomeActiveNotification,
        object: nil
      )
    } else if !appSwitcherShieldEnabled && lifecycleObserversRegistered {
      lifecycleObserversRegistered = false
      NotificationCenter.default.removeObserver(
        self,
        name: UIApplication.willResignActiveNotification,
        object: nil
      )
      NotificationCenter.default.removeObserver(
        self,
        name: UIApplication.didBecomeActiveNotification,
        object: nil
      )
    }
  }

  private func showPrivacyBlur() {
    guard privacyBlurView == nil, let window = activeWindow() else { return }
    let effect = UIBlurEffect(style: .regular)
    let blurView = UIVisualEffectView(effect: effect)
    blurView.frame = window.bounds
    blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(blurView)
    privacyBlurView = blurView
  }

  private func hidePrivacyBlur() {
    privacyBlurView?.removeFromSuperview()
    privacyBlurView = nil
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }
}
