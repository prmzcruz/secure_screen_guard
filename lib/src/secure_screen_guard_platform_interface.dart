import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'models/screen_capture_event.dart';
import 'secure_screen_guard_method_channel.dart';

/// Platform interface that all implementations of `secure_screen_guard` extend.
abstract class SecureScreenGuardPlatform extends PlatformInterface {
  /// Constructs a [SecureScreenGuardPlatform].
  SecureScreenGuardPlatform() : super(token: _token);

  static final Object _token = Object();

  static SecureScreenGuardPlatform _instance = MethodChannelSecureScreenGuard();

  /// The active platform implementation.
  static SecureScreenGuardPlatform get instance => _instance;

  /// Replaces the active platform implementation (for tests or federated
  /// platform packages).
  static set instance(SecureScreenGuardPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Enables or disables screenshot and screen-recording blocking.
  Future<void> setEnabled(bool enabled) {
    throw UnimplementedError('setEnabled() has not been implemented.');
  }

  /// Returns whether screenshot and screen-recording blocking is active.
  Future<bool> isEnabled() {
    throw UnimplementedError('isEnabled() has not been implemented.');
  }

  /// Enables or disables the app-switcher privacy blur/shield.
  Future<void> setAppSwitcherShield(bool enabled) {
    throw UnimplementedError(
      'setAppSwitcherShield() has not been implemented.',
    );
  }

  /// Returns whether the screen is currently being recorded or mirrored.
  Future<bool> isScreenBeingRecorded() {
    throw UnimplementedError(
      'isScreenBeingRecorded() has not been implemented.',
    );
  }

  /// Broadcast stream of native screen-capture events.
  Stream<ScreenCaptureEvent> get onCaptureEvent {
    throw UnimplementedError('onCaptureEvent has not been implemented.');
  }
}
