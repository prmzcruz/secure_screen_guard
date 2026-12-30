## 1.0.1

* Updated package README documentation.

## 1.0.0

* Initial release of `secure_screen_guard`.
* Added `SecureScreenScope` widget with reference-counted nested scope support for declarative per-screen protection.
* Added `SecureScreenGuard.enable()`, `disable()`, `setEnabled(bool)`, and `isEnabled()`.
* Added `SecureScreenGuard.setAppSwitcherShield(bool)` to blur/hide app previews in the OS recent-apps switcher.
* Added `SecureScreenGuard.isScreenBeingRecorded()` and `SecureScreenGuard.onCaptureEvent` `EventChannel` stream for screenshot and screen-recording notifications.
* Implemented native Android (`FLAG_SECURE` + Android 14+ `ScreenCaptureCallback`) and iOS (secure `UITextField` layer + `UIVisualEffectView` app-switcher blur + `UIScreen` notifications) backends.
* Added runnable example app and unit/widget test suite.
