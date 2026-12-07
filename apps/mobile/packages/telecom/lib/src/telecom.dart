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

  Future<void> dispose();
}
