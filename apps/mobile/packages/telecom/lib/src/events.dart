import 'package:meta/meta.dart';

import 'types.dart';

/// Events emitted by the platform call system to Dart.
@immutable
sealed class TelecomEvent {
  const TelecomEvent();
}

final class CallAnsweredEvent extends TelecomEvent {
  const CallAnsweredEvent(this.callId);

  final String callId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallAnsweredEvent && other.callId == callId;

  @override
  int get hashCode => callId.hashCode;
}

final class CallEndedEvent extends TelecomEvent {
  const CallEndedEvent(this.callId, this.reason);

  final String callId;
  final TelecomEndReason reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallEndedEvent &&
          other.callId == callId &&
          other.reason == reason;

  @override
  int get hashCode => Object.hash(callId, reason);
}

final class CallHeldEvent extends TelecomEvent {
  const CallHeldEvent(this.callId, {required this.held});

  final String callId;
  final bool held;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallHeldEvent && other.callId == callId && other.held == held;

  @override
  int get hashCode => Object.hash(callId, held);
}

final class CallMutedEvent extends TelecomEvent {
  const CallMutedEvent(this.callId, {required this.muted});

  final String callId;
  final bool muted;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallMutedEvent && other.callId == callId && other.muted == muted;

  @override
  int get hashCode => Object.hash(callId, muted);
}

final class CallDtmfEvent extends TelecomEvent {
  const CallDtmfEvent(this.callId, this.digits);

  final String callId;
  final String digits;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallDtmfEvent &&
          other.callId == callId &&
          other.digits == digits;

  @override
  int get hashCode => Object.hash(callId, digits);
}

final class CallsGroupedEvent extends TelecomEvent {
  const CallsGroupedEvent(this.callId, {this.groupWithCallId});

  final String callId;
  final String? groupWithCallId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallsGroupedEvent &&
          other.callId == callId &&
          other.groupWithCallId == groupWithCallId;

  @override
  int get hashCode => Object.hash(callId, groupWithCallId);
}

final class CallsSwappedEvent extends TelecomEvent {
  const CallsSwappedEvent({
    required this.activeCallId,
    required this.heldCallId,
  });

  final String activeCallId;
  final String heldCallId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CallsSwappedEvent &&
          other.activeCallId == activeCallId &&
          other.heldCallId == heldCallId;

  @override
  int get hashCode => Object.hash(activeCallId, heldCallId);
}

final class OutgoingCallStartedEvent extends TelecomEvent {
  const OutgoingCallStartedEvent({
    required this.callId,
    required this.handle,
    required this.hasVideo,
  });

  final String callId;
  final String handle;
  final bool hasVideo;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OutgoingCallStartedEvent &&
          other.callId == callId &&
          other.handle == handle &&
          other.hasVideo == hasVideo;

  @override
  int get hashCode => Object.hash(callId, handle, hasVideo);
}

final class AudioSessionStateEvent extends TelecomEvent {
  const AudioSessionStateEvent({required this.active});

  final bool active;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AudioSessionStateEvent && other.active == active;

  @override
  int get hashCode => active.hashCode;
}

final class AudioRoutesChangedEvent extends TelecomEvent {
  const AudioRoutesChangedEvent({
    required this.routes,
    required this.current,
  });

  final List<AudioRoute> routes;
  final AudioRoute? current;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! AudioRoutesChangedEvent ||
        other.current != current ||
        other.routes.length != routes.length) {
      return false;
    }
    for (var i = 0; i < routes.length; i++) {
      if (routes[i] != other.routes[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(routes), current);
}

final class ProximityChangedEvent extends TelecomEvent {
  const ProximityChangedEvent({required this.isNear});

  final bool isNear;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProximityChangedEvent && other.isNear == isNear;

  @override
  int get hashCode => isNear.hashCode;
}

final class PushTokensChangedEvent extends TelecomEvent {
  const PushTokensChangedEvent(this.tokens);

  final PushTokens tokens;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PushTokensChangedEvent && other.tokens == tokens;

  @override
  int get hashCode => tokens.hashCode;
}

final class PushWakeReceivedEvent extends TelecomEvent {
  const PushWakeReceivedEvent({
    required this.payload,
    this.provisionalCallId,
  });

  final PushWakePayload payload;
  final String? provisionalCallId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PushWakeReceivedEvent &&
          other.payload == payload &&
          other.provisionalCallId == provisionalCallId;

  @override
  int get hashCode => Object.hash(payload, provisionalCallId);
}
