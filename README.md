# secure_screen_guard

A lightweight, zero-dependency Flutter plugin for **Android** and **iOS** that protects sensitive screens from screenshots and screen recording, hides app previews in the recent-apps switcher, and emits real-time capture events.

## Features

- **Per-screen protection:** Wrap any route or widget with `SecureScreenScope` — automatically enables protection on mount and safely disables it on dispose (reference-counted so nested scopes never disable protection early).
- **Screenshot & recording blocking:** Uses `FLAG_SECURE` on Android and a secure `UITextField` layer on iOS.
- **App-switcher privacy shield:** Blurs the app preview in the iOS App Switcher (`UIVisualEffectView`) and secures the Android Recents thumbnail.
- **Real-time capture events:** Listen to `SecureScreenGuard.onCaptureEvent` for screenshot and recording start/stop notifications.
- **Recording state check:** Query `SecureScreenGuard.isScreenBeingRecorded()` on demand (iOS).

## Platform Support

| Feature | Android | iOS |
| :--- | :---: | :---: |
| Block screenshots & recording | ✅ (`FLAG_SECURE`) | ✅ (Secure layer) |
| App-switcher privacy shield | ✅ (via `FLAG_SECURE`) | ✅ (Blur overlay) |
| Screenshot detected event | ✅ (Android 14 / API 34+) | ✅ |
| Screen recording started/stopped | ⚠️ Best effort | ✅ (`UIScreen`) |
| `isScreenBeingRecorded()` | Returns `false` | ✅ (`UIScreen.isCaptured`) |

> **Note:** On Android 14 (API 34+), add `<uses-permission android:name="android.permission.DETECT_SCREEN_CAPTURE" />` to your app's `AndroidManifest.xml` to receive `screenshotTaken` events. It is an install-time normal permission (no runtime prompt).

## Installation

Add `secure_screen_guard` to your `pubspec.yaml`:

```yaml
dependencies:
  secure_screen_guard: ^1.0.0
```

Then run:

```bash
flutter pub get
```

## Quick Start

### 1. Protect a specific screen declaratively (recommended)

```dart
import 'package:flutter/material.dart';
import 'package:secure_screen_guard/secure_screen_guard.dart';

class AccountBalanceScreen extends StatelessWidget {
  const AccountBalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SecureScreenScope(
      onCaptureEvent: (event) {
        debugPrint('Capture event: ${event.type.name}');
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Account Balance')),
        body: const Center(child: Text('Sensitive information')),
      ),
    );
  }
}
```

### 2. Toggle protection imperatively

```dart
await SecureScreenGuard.enable();
await SecureScreenGuard.setAppSwitcherShield(true);

final active = await SecureScreenGuard.isEnabled();
final recording = await SecureScreenGuard.isScreenBeingRecorded();

await SecureScreenGuard.disable();
```

### 3. Listen to capture events globally

```dart
final sub = SecureScreenGuard.onCaptureEvent.listen((event) {
  switch (event.type) {
    case ScreenCaptureEventType.screenshotTaken:
      // Show warning banner or log audit event
      break;
    case ScreenCaptureEventType.recordingStarted:
      // Pause sensitive playback
      break;
    case ScreenCaptureEventType.recordingStopped:
      // Resume playback
      break;
    case ScreenCaptureEventType.unknown:
      break;
  }
});

// Cancel when no longer needed:
await sub.cancel();
```

## API Reference

- `SecureScreenScope` — Stateful widget with reference-counted `enable`/`disable` lifecycle and optional `onCaptureEvent` callback.
- `SecureScreenGuard.enable()` / `disable()` / `setEnabled(bool)`
- `SecureScreenGuard.isEnabled()` -> `Future<bool>`
- `SecureScreenGuard.setAppSwitcherShield(bool)` -> `Future<void>`
- `SecureScreenGuard.isScreenBeingRecorded()` -> `Future<bool>`
- `SecureScreenGuard.onCaptureEvent` -> `Stream<ScreenCaptureEvent>`
- `ScreenCaptureEventType`: `screenshotTaken`, `recordingStarted`, `recordingStopped`, `unknown`

## Publishing Checklist

Before publishing this template to pub.dev, update `YOUR_GITHUB_USERNAME` in `pubspec.yaml` and `ios/secure_screen_guard.podspec`, update `[Your Name or Organization]` in `LICENSE`, and run:

```bash
dart format .
dart analyze
flutter test
dart pub publish --dry-run
```

## License

MIT License. See [LICENSE](LICENSE) for details.
