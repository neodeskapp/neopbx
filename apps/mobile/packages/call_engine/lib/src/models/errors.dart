/// Typed error codes reported by the call engine.
enum CallEngineErrorCode {
  /// Account has no extension configured on the server.
  noExtension,

  /// Device or extension is disabled (HTTP 409 or socket close 4403).
  deviceDisabled,

  /// Device was removed under Your devices or by an admin (socket close 4404).
  deviceRemoved,

  /// Person already reached the maximum number of client devices (`device_limit`).
  deviceLimit,

  /// Session expired or signed out (HTTP 401/403 or socket close 4401).
  signedOut,

  /// Another WebSocket connection for the same device took over (close 4000).
  replaced,

  /// Registrar rejected SIP credentials after refresh.
  registrationRefused,

  /// Microphone permission was denied.
  microphoneDenied,

  /// No microphone is available or capture failed.
  microphoneUnavailable,

  /// Server could not be reached or network dropped.
  network,

  /// Unexpected server response or WebSocket policy close (1008 or 1009).
  server,
}

/// Exception thrown by call engine operations and credential providers.
class CallEngineException implements Exception {
  const CallEngineException(
    this.code, [
    this.message,
    this.httpStatus,
  ]);

  final CallEngineErrorCode code;
  final String? message;
  final int? httpStatus;

  @override
  String toString() {
    final detail = message ?? code.name;
    if (httpStatus != null) {
      return 'CallEngineException(${code.name}, status: $httpStatus): $detail';
    }
    return 'CallEngineException(${code.name}): $detail';
  }
}
