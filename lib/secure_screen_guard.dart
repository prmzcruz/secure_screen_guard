/// Protect sensitive Flutter screens from screenshots, screen recording, and
/// recent-apps switcher leaks on Android and iOS.
library;

import 'src/models/screen_capture_event.dart';
import 'src/secure_screen_guard_platform_interface.dart';

export 'src/models/screen_capture_event.dart'
    show ScreenCaptureEvent, ScreenCaptureEventType;
export 'src/secure_screen_guard_platform_interface.dart'
    show SecureScreenGuardPlatform;
export 'src/widgets/secure_screen_scope.dart' show SecureScreenScope;

/// Controls screen-capture protection, app-switcher shielding, and capture
/// event monitoring across Android and iOS.
class SecureScreenGuard {
  const SecureScreenGuard._();

  /// Enables screenshot and screen-recording blocking on the active window.
  static Future<void> enable() {
    return SecureScreenGuardPlatform.instance.setEnabled(true);
  }

  /// Disables screenshot and screen-recording blocking on the active window.
  static Future<void> disable() {
    return SecureScreenGuardPlatform.instance.setEnabled(false);
  }

  /// Explicitly enables or disables screenshot and screen-recording blocking.
  static Future<void> setEnabled(bool enabled) {
    return SecureScreenGuardPlatform.instance.setEnabled(enabled);
  }

  /// Returns whether screenshot and screen-recording blocking is currently
  /// active on the host platform.
  static Future<bool> isEnabled() {
    return SecureScreenGuardPlatform.instance.isEnabled();
  }

  /// Enables or disables the privacy blur/shield shown in the OS app switcher
  /// when the app moves into the background.
  static Future<void> setAppSwitcherShield(bool enabled) {
    return SecureScreenGuardPlatform.instance.setAppSwitcherShield(enabled);
  }

  /// Returns `true` if the screen is currently being recorded or mirrored.
  ///
  /// Supported on iOS (`UIScreen.isCaptured`); returns `false` on Android.
  static Future<bool> isScreenBeingRecorded() {
    return SecureScreenGuardPlatform.instance.isScreenBeingRecorded();
  }

  /// Broadcast stream emitting events when a screenshot is taken or screen
  /// recording starts or stops.
  static Stream<ScreenCaptureEvent> get onCaptureEvent {
    return SecureScreenGuardPlatform.instance.onCaptureEvent;
  }
}
