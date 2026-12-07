import 'package:meta/meta.dart';

import 'audio_route.dart';
import 'call_snapshot.dart';
import 'call_state.dart';
import 'errors.dart';

/// Immutable snapshot of the whole call engine state.
@immutable
class CallEngineState {
  CallEngineState({
    this.registration = RegistrationState.off,
    this.error,
    this.deviceId,
    this.extension,
    this.displayName,
    this.muted = false,
    this.noiseSuppressionEnabled = true,
    this.audioRoute = AudioRoute.earpiece,
    List<CallSnapshot> calls = const <CallSnapshot>[],
    this.activeCallId,
  }) : calls = List<CallSnapshot>.unmodifiable(calls);

  final RegistrationState registration;
  final CallEngineErrorCode? error;
  final String? deviceId;
  final String? extension;
  final String? displayName;
  final bool muted;
  final bool noiseSuppressionEnabled;
  final AudioRoute audioRoute;
  final List<CallSnapshot> calls;
  final String? activeCallId;

  /// Current active call matching [activeCallId], or null when none is selected.
  CallSnapshot? get activeCall {
    if (activeCallId == null) {
      return null;
    }
    for (final call in calls) {
      if (call.id == activeCallId) {
        return call;
      }
    }
    return null;
  }

  /// All calls that have not ended.
  List<CallSnapshot> get liveCalls =>
      calls.where((c) => c.isLive).toList(growable: false);

  /// Incoming calls currently ringing.
  List<CallSnapshot> get ringingCalls => calls
      .where((c) => c.state == CallState.ringingIn)
      .toList(growable: false);

  bool get hasLiveCalls => calls.any((c) => c.isLive);

  CallSnapshot? callById(String id) {
    for (final call in calls) {
      if (call.id == id) {
        return call;
      }
    }
    return null;
  }

  CallEngineState copyWith({
    RegistrationState? registration,
    CallEngineErrorCode? error,
    bool clearError = false,
    String? deviceId,
    String? extension,
    String? displayName,
    bool? muted,
    bool? noiseSuppressionEnabled,
    AudioRoute? audioRoute,
    List<CallSnapshot>? calls,
    String? activeCallId,
    bool clearActiveCallId = false,
  }) {
    return CallEngineState(
      registration: registration ?? this.registration,
      error: clearError ? null : (error ?? this.error),
      deviceId: deviceId ?? this.deviceId,
      extension: extension ?? this.extension,
      displayName: displayName ?? this.displayName,
      muted: muted ?? this.muted,
      noiseSuppressionEnabled:
          noiseSuppressionEnabled ?? this.noiseSuppressionEnabled,
      audioRoute: audioRoute ?? this.audioRoute,
      calls: calls ?? this.calls,
      activeCallId:
          clearActiveCallId ? null : (activeCallId ?? this.activeCallId),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! CallEngineState) {
      return false;
    }
    if (calls.length != other.calls.length) {
      return false;
    }
    for (var i = 0; i < calls.length; i++) {
      if (calls[i] != other.calls[i]) {
        return false;
      }
    }
    return registration == other.registration &&
        error == other.error &&
        deviceId == other.deviceId &&
        extension == other.extension &&
        displayName == other.displayName &&
        muted == other.muted &&
        noiseSuppressionEnabled == other.noiseSuppressionEnabled &&
        audioRoute == other.audioRoute &&
        activeCallId == other.activeCallId;
  }

  @override
  int get hashCode => Object.hash(
        registration,
        error,
        deviceId,
        extension,
        displayName,
        muted,
        noiseSuppressionEnabled,
        audioRoute,
        Object.hashAll(calls),
        activeCallId,
      );

  @override
  String toString() =>
      'CallEngineState(registration: $registration, error: $error, '
      'calls: ${calls.length}, activeCallId: $activeCallId, muted: $muted)';
}
