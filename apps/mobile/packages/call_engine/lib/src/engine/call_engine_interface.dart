import '../models/audio_route.dart';
import '../models/call_engine_state.dart';
import '../models/ice_server.dart';
import 'call_engine.dart';

/// What the app drives a phone line through: registration, calls and their
/// controls, and the state it shows.
///
/// [WebRtcCallEngine] speaks SIP over WebSocket with WebRTC media to a NeoPBX
/// server; `NativeCallEngine` (package `native_call_engine`) runs one SIP
/// account on the native engine. [CallEngine.new] builds the WebRTC one.
abstract interface class CallEngine {
  factory CallEngine(CallEngineConfig config) = WebRtcCallEngine;

  /// Current immutable state snapshot.
  CallEngineState get state;

  /// Broadcast stream emitting every state transition.
  Stream<CallEngineState> get states;

  /// Emits [state] immediately, then every subsequent [CallEngineState].
  Stream<CallEngineState> watchState();

  /// Replaces the STUN and TURN servers used for subsequent calls.
  void setIceServers(List<IceServer> servers);

  /// Connects and registers.
  Future<void> start();

  /// Ends live calls and unregisters.
  Future<void> stop();

  /// Stops the engine and closes its state stream permanently.
  Future<void> dispose();

  /// Places an outgoing call to [input] and returns its call ID.
  ///
  /// With [microphoneOptional] (an emergency number) the call goes on when
  /// the microphone cannot be opened.
  ///
  /// Throws [ArgumentError] if [input] is not dialable, or a
  /// `CallEngineException` when not registered.
  Future<String> dial(String input, {bool microphoneOptional = false});

  /// Answers a ringing incoming call; holds any currently active call.
  Future<void> answer(String callId);

  /// Declines a ringing incoming call with SIP [statusCode].
  Future<void> decline(
    String callId, {
    int statusCode = 603,
    String reasonPhrase = 'Decline',
  });

  /// Cancels a dialling or ringing call, declines an incoming one, or hangs up.
  Future<void> hangup(String callId);

  /// Puts a talking call on hold.
  Future<void> hold(String callId);

  /// Resumes a locally held call, holding the other calls.
  Future<void> resume(String callId);

  /// Switches the active call to [callId], holding all other live calls.
  Future<void> switchTo(String callId);

  /// Swaps between the active call and another held live call.
  Future<void> swap();

  /// Sends keys (`0-9`, `*`, `#`, `A-D`) as RFC 4733 events.
  Future<void> sendDtmf(String callId, String tones);

  /// Hands [callId] to [target] (blind transfer).
  Future<void> blindTransfer(String callId, String target);

  /// Connects the other parties of [callId] and [consultCallId].
  Future<void> attendedTransfer(String callId, String consultCallId);

  /// Joins two calls into a three-way call.
  Future<void> mergeCalls(String firstCallId, String secondCallId);

  /// Mutes or unmutes the microphone across calls.
  Future<void> setMuted({required bool muted});

  /// Moves the call's sound to [route].
  Future<void> setAudioRoute(AudioRoute route);

  /// Switches noise suppression on or off.
  Future<void> setNoiseSuppression({required bool enabled});

  /// Reconnects or registers again at once, after the network came back or
  /// the app resumed.
  Future<void> reconnectNow();

  /// Tries the microphone again for a call that runs without one. True when
  /// the call has it now.
  Future<bool> retryMicrophone(String callId);
}
