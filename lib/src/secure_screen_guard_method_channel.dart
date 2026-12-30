import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'models/screen_capture_event.dart';
import 'secure_screen_guard_platform_interface.dart';

/// Default [SecureScreenGuardPlatform] backed by method and event channels.
class MethodChannelSecureScreenGuard extends SecureScreenGuardPlatform {
  /// Method channel for imperative commands and queries.
  @visibleForTesting
  final MethodChannel methodChannel = const MethodChannel(
    'com.example.secure_screen_guard/methods',
  );

  /// Event channel for screenshot and screen-recording notifications.
  @visibleForTesting
  final EventChannel captureEventChannel = const EventChannel(
    'com.example.secure_screen_guard/events',
  );

  Stream<ScreenCaptureEvent>? _captureStream;

  @override
  Future<void> setEnabled(bool enabled) async {
    await methodChannel.invokeMethod<void>(
      'setEnabled',
      <String, Object>{'enabled': enabled},
    );
  }

  @override
  Future<bool> isEnabled() async {
    final result = await methodChannel.invokeMethod<bool>('isEnabled');
    return result ?? false;
  }

  @override
  Future<void> setAppSwitcherShield(bool enabled) async {
    await methodChannel.invokeMethod<void>(
      'setAppSwitcherShield',
      <String, Object>{'enabled': enabled},
    );
  }

  @override
  Future<bool> isScreenBeingRecorded() async {
    final result = await methodChannel.invokeMethod<bool>(
      'isScreenBeingRecorded',
    );
    return result ?? false;
  }

  @override
  Stream<ScreenCaptureEvent> get onCaptureEvent {
    _captureStream ??= captureEventChannel
        .receiveBroadcastStream()
        .where((event) => event is Map<Object?, Object?>)
        .map(
          (event) => ScreenCaptureEvent.fromMap(
            event as Map<Object?, Object?>,
          ),
        );
    return _captureStream!;
  }
}
