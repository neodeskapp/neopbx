/// Registration state of the call engine against the server.
enum RegistrationState {
  /// Not started or stopped.
  off,

  /// Requesting short-lived SIP credentials from the app.
  fetchingCredentials,

  /// Opening the SIP WebSocket to the server.
  connecting,

  /// The WebSocket is open and REGISTER is in flight.
  registering,

  /// Registered and ready to place and receive calls.
  registered,

  /// Connection lost; waiting for backoff or network recovery.
  reconnecting,

  /// Stopped after a fatal error; see [CallEngineState.error].
  failed,
}

/// Direction of a call relative to this device.
enum CallDirection {
  incoming,
  outgoing,
}

/// State of one call in the engine.
enum CallState {
  /// Outgoing INVITE sent, waiting for provisional or final response.
  dialing,

  /// Remote side is ringing without early media (SIP 180).
  ringingOut,

  /// Remote side sent early media (SIP 183 with SDP).
  earlyMedia,

  /// Incoming INVITE arrived; audio has not started yet.
  ringingIn,

  /// Answer sent or received; finishing SIP ACK and media setup.
  connecting,

  /// Call is active with two-way audio.
  answered,

  /// Held locally through a re-INVITE (sendonly or inactive).
  heldByMe,

  /// Held only by the remote party.
  heldByRemote,

  /// Signalling or ICE dropped during the call; attempting recovery.
  reconnecting,

  /// Call has ended; see [CallSnapshot.endReason] and [CallSnapshot.sipStatusCode].
  ended,
}

/// Fixed list of reasons why a call ended.
enum CallEndReason {
  /// Hung up or cancelled locally.
  localHangup,

  /// Ended by the remote party (BYE or CANCEL).
  remoteHangup,

  /// Remote party is busy (SIP 486 or 600).
  busy,

  /// Call was declined (SIP 603 or local decline).
  declined,

  /// Dialled number does not exist (SIP 404, 484 or 604).
  notFound,

  /// Remote party could not be reached (SIP 480, 410 or 503).
  unavailable,

  /// Remote party did not answer (SIP 408 or 487).
  noAnswer,

  /// Another device of the user answered first (CANCEL Reason cause=200).
  answeredElsewhere,

  /// Handed over through a blind or attended transfer.
  transferred,

  /// Network or ICE recovery timed out or failed.
  lostNetwork,

  /// Microphone access failed when starting or answering the call.
  microphoneError,

  /// Any other SIP or media failure; check [CallSnapshot.sipStatusCode].
  failed,
}
