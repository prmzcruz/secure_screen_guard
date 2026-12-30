import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:secure_screen_guard/secure_screen_guard.dart';
import 'package:secure_screen_guard/src/secure_screen_guard_method_channel.dart';

class _FakeSecureScreenGuardPlatform
    with MockPlatformInterfaceMixin
    implements SecureScreenGuardPlatform {
  bool enabled = false;
  bool shieldEnabled = false;
  bool recording = false;
  int enableCalls = 0;
  int disableCalls = 0;

  @override
  Future<void> setEnabled(bool value) async {
    enabled = value;
    if (value) {
      enableCalls += 1;
    } else {
      disableCalls += 1;
    }
  }

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> setAppSwitcherShield(bool value) async {
    shieldEnabled = value;
  }

  @override
  Future<bool> isScreenBeingRecorded() async => recording;

  @override
  Stream<ScreenCaptureEvent> get onCaptureEvent => Stream.value(
        ScreenCaptureEvent(
          type: ScreenCaptureEventType.screenshotTaken,
          timestamp: DateTime.fromMillisecondsSinceEpoch(1700000000000),
        ),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SecureScreenGuard API', () {
    final initialPlatform = SecureScreenGuardPlatform.instance;
    late _FakeSecureScreenGuardPlatform fake;

    setUp(() {
      fake = _FakeSecureScreenGuardPlatform();
      SecureScreenGuardPlatform.instance = fake;
      SecureScreenScope.resetCountersForTesting();
    });

    tearDown(() {
      SecureScreenGuardPlatform.instance = initialPlatform;
    });

    test('uses MethodChannelSecureScreenGuard by default', () {
      expect(initialPlatform, isInstanceOf<MethodChannelSecureScreenGuard>());
    });

    test('enable and disable delegate to platform instance', () async {
      await SecureScreenGuard.enable();
      expect(await SecureScreenGuard.isEnabled(), isTrue);

      await SecureScreenGuard.disable();
      expect(await SecureScreenGuard.isEnabled(), isFalse);
    });

    test('setAppSwitcherShield delegates to platform instance', () async {
      await SecureScreenGuard.setAppSwitcherShield(true);
      expect(fake.shieldEnabled, isTrue);

      await SecureScreenGuard.setAppSwitcherShield(false);
      expect(fake.shieldEnabled, isFalse);
    });

    test('onCaptureEvent emits parsed ScreenCaptureEvent', () async {
      final event = await SecureScreenGuard.onCaptureEvent.first;
      expect(event.type, ScreenCaptureEventType.screenshotTaken);
      expect(event.timestamp.millisecondsSinceEpoch, 1700000000000);
    });

    testWidgets(
        'nested SecureScreenScope keeps protection active until outer disposes',
        (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SecureScreenScope(
            child: SecureScreenScope(
              child: Text('Protected'),
            ),
          ),
        ),
      );

      expect(fake.enabled, isTrue);
      expect(fake.shieldEnabled, isTrue);
      expect(fake.enableCalls, 1);

      // Remove only the inner scope; outer scope should keep protection active.
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: SecureScreenScope(
            child: Text('Still protected'),
          ),
        ),
      );

      expect(fake.enabled, isTrue);
      expect(fake.disableCalls, 0);

      // Remove the outer scope; protection should now disable.
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Text('Unprotected'),
        ),
      );

      expect(fake.enabled, isFalse);
      expect(fake.shieldEnabled, isFalse);
      expect(fake.disableCalls, 1);
    });
  });

  group('MethodChannelSecureScreenGuard', () {
    final platform = MethodChannelSecureScreenGuard();
    const channel = MethodChannel('com.example.secure_screen_guard/methods');

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('invokes setEnabled and isEnabled on method channel', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'isEnabled') return true;
        return null;
      });

      await platform.setEnabled(true);
      final enabled = await platform.isEnabled();

      expect(calls.first.method, 'setEnabled');
      expect(calls.first.arguments, <String, Object>{'enabled': true});
      expect(enabled, isTrue);
    });

    test('maps unknown event types safely', () {
      final event = ScreenCaptureEvent.fromMap(const <Object?, Object?>{
        'type': 'future_event',
        'timestampMs': 1700000000000,
      });

      expect(event.type, ScreenCaptureEventType.unknown);
    });
  });
}
