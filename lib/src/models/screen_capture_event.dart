/// Types of native screen-capture events emitted by the host platform.
enum ScreenCaptureEventType {
  /// The user captured a screenshot.
  screenshotTaken,

  /// Screen recording or mirroring started.
  recordingStarted,

  /// Screen recording or mirroring stopped.
  recordingStopped,

  /// An unrecognized event type was received from the platform channel.
  unknown;

  /// Parses a native string into a [ScreenCaptureEventType].
  static ScreenCaptureEventType fromString(String? value) {
    switch (value) {
      case 'screenshotTaken':
        return ScreenCaptureEventType.screenshotTaken;
      case 'recordingStarted':
        return ScreenCaptureEventType.recordingStarted;
      case 'recordingStopped':
        return ScreenCaptureEventType.recordingStopped;
      default:
        return ScreenCaptureEventType.unknown;
    }
  }
}

/// Immutable event emitted when a screenshot or recording state change occurs.
class ScreenCaptureEvent {
  /// Creates a [ScreenCaptureEvent].
  const ScreenCaptureEvent({
    required this.type,
    required this.timestamp,
  });

  /// Constructs a [ScreenCaptureEvent] from a platform channel payload map.
  factory ScreenCaptureEvent.fromMap(Map<Object?, Object?> map) {
    final type = ScreenCaptureEventType.fromString(map['type'] as String?);
    final rawTimestamp = map['timestampMs'];
    final timestamp = rawTimestamp is num
        ? DateTime.fromMillisecondsSinceEpoch(rawTimestamp.toInt())
        : DateTime.now();

    return ScreenCaptureEvent(
      type: type,
      timestamp: timestamp,
    );
  }

  /// The kind of capture event that occurred.
  final ScreenCaptureEventType type;

  /// Timestamp when the event was recorded.
  final DateTime timestamp;

  /// Serializes this event to a map.
  Map<String, Object> toMap() {
    return <String, Object>{
      'type': type.name,
      'timestampMs': timestamp.millisecondsSinceEpoch,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScreenCaptureEvent &&
        other.type == type &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode => Object.hash(type, timestamp);

  @override
  String toString() {
    return 'ScreenCaptureEvent(type: ${type.name}, timestamp: $timestamp)';
  }
}
