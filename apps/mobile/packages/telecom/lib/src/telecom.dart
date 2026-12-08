import 'events.dart';
import 'types.dart';

/// Unified Dart interface over iOS CallKit/PushKit and Android Telecom.
abstract interface class Telecom {
  Stream<TelecomEvent> get events;

  Future<void> configure(TelecomConfig config);

  Future<void> reportIncomingCall(IncomingCallRequest request);

  Future<void> startOutgoingCall(OutgoingCallRequest request);

  Future<void> updateCall(CallUpdate update);

  Future<void> reportOutgoingCallConnecting(String callId);

  Future<void> reportCallConnected(String callId);

  Future<void> setHeld(String callId, {required bool held});

  Future<void> setMuted(String callId, {required bool muted});

  Future<void> swapCalls({
    required String activeCallId,
    required String heldCallId,
  });

  Future<void> groupCalls({
    required String callId,
    required String groupWithCallId,
  });

  Future<void> endCall(String callId, {required TelecomEndReason reason});

  Future<List<AudioRoute>> getAudioRoutes();

  Future<AudioRoute?> getCurrentAudioRoute();

  Future<void> setAudioRoute(String routeId);

  Future<void> setProximityEnabled(bool enabled);

  Future<PushTokens> registerForPush();

  Future<void> simulatePush(PushWakePayload payload);

  Future<TelecomPermissionsStatus> getPermissionsStatus();

  Future<TelecomPermissionsStatus> requestPermissions();

  Future<void> openBatteryOptimizationSettings();

  Future<void> openFullScreenIntentSettings();

  /// Android: the ring tone file for incoming calls (null for the phone's own
  /// ring tone) and whether the app may vibrate. The phone's ring volume,
  /// silent and vibrate mode and Do Not Disturb apply on top. Elsewhere it
  /// does nothing.
  Future<void> setRingPreferences({String? soundPath, required bool vibrate});

  /// Plays [tone] on the call's own stream, where the call's audio plays.
  /// Returns false where the platform has no such player (iOS).
  Future<bool> playCallTone(CallTone tone);

  /// Stops the call tone that plays.
  Future<void> stopCallTone();

  /// The platform's log of call audio and call life events (Telecom
  /// callbacks, focus, routes, the foreground service, the ringer), one
  /// line each starting with an RFC 3339 time. Empty where there is none.
  Future<List<String>> callDiagnostics();

  /// Android: the wakes of the last two minutes that the platform handled,
  /// each handed out once. A wake that starts the app can reach the engine
  /// before Dart listens to [events]; Dart takes them when it starts. Empty
  /// on iOS, which reports through [events] only.
  Future<List<PushWakeReceivedEvent>> takeRecentWakes();

  /// Android: the texts the phone shows itself (the screen over the lock
  /// screen, the call notifications and their channels), in the person's
  /// language. Keys: answer, decline, incomingCall, incomingVideoCall,
  /// inCall, onHold, muted, onHoldMuted, channelIncoming, channelOngoing.
  Future<void> setLabels(Map<String, String> labels);

  /// Android: plays the local tone of a key pressed on the in-call keypad,
  /// when the phone's dial pad tones are on.
  Future<void> playDtmf(String key);

  Future<void> dispose();
}
