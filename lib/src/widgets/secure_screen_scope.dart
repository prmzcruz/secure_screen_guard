import 'dart:async';

import 'package:flutter/widgets.dart';

import '../models/screen_capture_event.dart';
import '../../secure_screen_guard.dart';

/// Declaratively enables screenshot and screen-recording protection while its
/// [child] is mounted.
///
/// Multiple nested [SecureScreenScope] widgets are reference-counted so that
/// disposing an inner scope keeps protection active until the outermost scope
/// is also disposed.
class SecureScreenScope extends StatefulWidget {
  /// Creates a [SecureScreenScope].
  const SecureScreenScope({
    super.key,
    required this.child,
    this.enabled = true,
    this.shieldAppSwitcher = true,
    this.onCaptureEvent,
  });

  /// The protected widget subtree.
  final Widget child;

  /// Whether protection is enabled for this scope.
  final bool enabled;

  /// Whether the app-switcher privacy shield should also be enabled for this
  /// scope.
  final bool shieldAppSwitcher;

  /// Optional callback invoked whenever a screenshot or screen-recording event
  /// is reported while this scope is active.
  final ValueChanged<ScreenCaptureEvent>? onCaptureEvent;

  /// Resets internal scope counters. Intended for unit tests only.
  @visibleForTesting
  static void resetCountersForTesting() {
    _SecureScreenScopeState._activeScopes = 0;
    _SecureScreenScopeState._activeShieldScopes = 0;
  }

  @override
  State<SecureScreenScope> createState() => _SecureScreenScopeState();
}

class _SecureScreenScopeState extends State<SecureScreenScope> {
  static int _activeScopes = 0;
  static int _activeShieldScopes = 0;

  bool _isRegistered = false;
  bool _isShieldRegistered = false;
  StreamSubscription<ScreenCaptureEvent>? _eventSubscription;

  @override
  void initState() {
    super.initState();
    _syncScope();
    _syncEventSubscription();
  }

  @override
  void didUpdateWidget(covariant SecureScreenScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled ||
        oldWidget.shieldAppSwitcher != widget.shieldAppSwitcher) {
      _syncScope();
    }
    if (oldWidget.onCaptureEvent != widget.onCaptureEvent) {
      _syncEventSubscription();
    }
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _releaseScope();
    super.dispose();
  }

  void _syncScope() {
    if (widget.enabled && !_isRegistered) {
      _isRegistered = true;
      _activeScopes += 1;
      if (_activeScopes == 1) {
        unawaited(SecureScreenGuard.enable());
      }
    } else if (!widget.enabled && _isRegistered) {
      _releaseProtection();
    }

    final shouldShield = widget.enabled && widget.shieldAppSwitcher;
    if (shouldShield && !_isShieldRegistered) {
      _isShieldRegistered = true;
      _activeShieldScopes += 1;
      if (_activeShieldScopes == 1) {
        unawaited(SecureScreenGuard.setAppSwitcherShield(true));
      }
    } else if (!shouldShield && _isShieldRegistered) {
      _releaseShield();
    }
  }

  void _releaseScope() {
    if (_isRegistered) {
      _releaseProtection();
    }
    if (_isShieldRegistered) {
      _releaseShield();
    }
  }

  void _releaseProtection() {
    _isRegistered = false;
    _activeScopes = (_activeScopes - 1).clamp(0, 1 << 30);
    if (_activeScopes == 0) {
      unawaited(SecureScreenGuard.disable());
    }
  }

  void _releaseShield() {
    _isShieldRegistered = false;
    _activeShieldScopes = (_activeShieldScopes - 1).clamp(0, 1 << 30);
    if (_activeShieldScopes == 0) {
      unawaited(SecureScreenGuard.setAppSwitcherShield(false));
    }
  }

  void _syncEventSubscription() {
    _eventSubscription?.cancel();
    _eventSubscription = null;

    final callback = widget.onCaptureEvent;
    if (callback != null) {
      _eventSubscription = SecureScreenGuard.onCaptureEvent.listen(callback);
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
