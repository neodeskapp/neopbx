import 'dart:async';

import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

import '../models/errors.dart';
import '../models/ice_server.dart';
import 'media_engine.dart';
import 'quality_stats.dart';
import 'sdp.dart';

/// [LocalAudioTrack] backed by a `flutter_webrtc` audio stream and track.
class FlutterWebRtcLocalAudioTrack implements LocalAudioTrack {
  FlutterWebRtcLocalAudioTrack({
    required this.nativeStream,
    required this.nativeTrack,
  });

  final rtc.MediaStream nativeStream;
  final rtc.MediaStreamTrack nativeTrack;
  bool _disposed = false;

  @override
  String get id => nativeTrack.id ?? '';

  @override
  bool get enabled => nativeTrack.enabled;

  @override
  set enabled(bool value) {
    if (!_disposed) {
      nativeTrack.enabled = value;
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    try {
      await nativeTrack.stop();
    } catch (_) {
      // Ignore stop failures on already-stopped tracks.
    }
    try {
      await nativeStream.dispose();
    } catch (_) {
      // Ignore stream disposal failures during teardown.
    }
  }
}

/// [CallPeerConnection] backed by `flutter_webrtc` (`RTCPeerConnection`).
class FlutterWebRtcPeerConnection implements CallPeerConnection {
  FlutterWebRtcPeerConnection._({
    required rtc.RTCPeerConnection peerConnection,
    required bool hasIceServers,
    required Duration iceGatheringTimeout,
  })  : _pc = peerConnection,
        _hasIceServers = hasIceServers,
        _iceGatheringTimeout = iceGatheringTimeout {
    _pc.onIceConnectionState = (rtc.RTCIceConnectionState state) {
      _iceState = _mapIceState(state);
      if (!_iceStateChanges.isClosed) {
        _iceStateChanges.add(_iceState);
      }
    };
    _pc.onTrack = (rtc.RTCTrackEvent event) {
      if (event.track.kind == 'audio') {
        _remoteAudioTracks.add(event.track);
        event.track.enabled = _remoteAudioEnabled;
      }
    };
  }

  final rtc.RTCPeerConnection _pc;
  final bool _hasIceServers;
  final Duration _iceGatheringTimeout;

  final StreamController<PeerIceState> _iceStateChanges =
      StreamController<PeerIceState>.broadcast();
  final List<rtc.MediaStreamTrack> _remoteAudioTracks =
      <rtc.MediaStreamTrack>[];

  bool _hasAudioTransceiver = false;
  PeerIceState _iceState = PeerIceState.newState;
  bool _remoteAudioEnabled = false;
  bool _closed = false;

  /// Creates and configures a Unified Plan, DTLS-SRTP peer connection.
  static Future<FlutterWebRtcPeerConnection> create({
    required List<IceServer> iceServers,
    Duration iceGatheringTimeout = const Duration(seconds: 3),
  }) async {
    final config = <String, Object?>{
      'iceServers': iceServers.map((s) => s.toRtcMap()).toList(),
      'sdpSemantics': 'unified-plan',
      'rtcpMuxPolicy': 'require',
      'bundlePolicy': 'max-bundle',
    };
    final pc = await rtc.createPeerConnection(config);
    return FlutterWebRtcPeerConnection._(
      peerConnection: pc,
      hasIceServers: iceServers.isNotEmpty,
      iceGatheringTimeout: iceGatheringTimeout,
    );
  }

  @override
  PeerIceState get iceState => _iceState;

  @override
  Stream<PeerIceState> get iceStateChanges => _iceStateChanges.stream;

  @override
  Future<void> addAudioTransceiver() async {
    if (_hasAudioTransceiver) {
      return;
    }
    final transceiver = await _pc.addTransceiver(
      kind: rtc.RTCRtpMediaType.RTCRtpMediaTypeAudio,
      init: rtc.RTCRtpTransceiverInit(
        direction: rtc.TransceiverDirection.SendRecv,
      ),
    );
    _hasAudioTransceiver = true;
    transceiver.receiver.track?.enabled = _remoteAudioEnabled;
  }

  @override
  Future<void> attachLocalTrack(LocalAudioTrack? track) async {
    if (_closed) {
      return;
    }
    final native = track is FlutterWebRtcLocalAudioTrack ? track : null;
    final sender = await _findAudioSender();
    if (sender != null) {
      await sender.replaceTrack(native?.nativeTrack);
      return;
    }
    if (native != null) {
      await _pc.addTrack(native.nativeTrack, native.nativeStream);
    }
  }

  @override
  Future<String> createOffer({bool iceRestart = false}) {
    return _createOfferWithDirection(iceRestart: iceRestart);
  }

  Future<String> _createOfferWithDirection({
    SdpDirection? direction,
    bool iceRestart = false,
  }) async {
    if (iceRestart) {
      await _pc.restartIce();
    }
    final receiveAudio = direction == null ||
        direction == SdpDirection.sendrecv ||
        direction == SdpDirection.recvonly;
    final offer = await _pc.createOffer(<String, Object?>{
      'iceRestart': iceRestart,
      'offerToReceiveAudio': receiveAudio,
      'offerToReceiveVideo': false,
    });
    final preferred = prioritizeAudioCodecs(offer.sdp ?? '');
    return _setLocalAndGatherIce(
      rtc.RTCSessionDescription(preferred, offer.type),
    );
  }

  @override
  Future<void> setRemoteOffer(String sdp) async {
    await _pc.setRemoteDescription(rtc.RTCSessionDescription(sdp, 'offer'));
  }

  @override
  Future<void> setRemoteAnswer(String sdp, {bool provisional = false}) async {
    await _pc.setRemoteDescription(
      rtc.RTCSessionDescription(sdp, provisional ? 'pranswer' : 'answer'),
    );
  }

  @override
  Future<String> createAnswer({SdpDirection? direction}) async {
    if (direction != null) {
      await _setAudioTransceiverDirection(direction);
    }
    final receiveAudio = direction == null ||
        direction == SdpDirection.sendrecv ||
        direction == SdpDirection.recvonly;
    final answer = await _pc.createAnswer(<String, Object?>{
      'offerToReceiveAudio': receiveAudio,
      'offerToReceiveVideo': false,
    });
    final preferred = prioritizeAudioCodecs(answer.sdp ?? '');
    return _setLocalAndGatherIce(
      rtc.RTCSessionDescription(preferred, answer.type),
    );
  }

  @override
  Future<String> createReInviteOffer({
    required SdpDirection direction,
    bool iceRestart = false,
  }) async {
    await _setAudioTransceiverDirection(direction);
    return _createOfferWithDirection(
      direction: direction,
      iceRestart: iceRestart,
    );
  }

  @override
  Future<void> setRemoteAudioEnabled({required bool enabled}) async {
    _remoteAudioEnabled = enabled;
    for (final track in _remoteAudioTracks) {
      track.enabled = enabled;
    }
    if (_remoteAudioTracks.isNotEmpty) {
      return;
    }
    final receivers = await _pc.getReceivers();
    for (final receiver in receivers) {
      final track = receiver.track;
      if (track != null && track.kind == 'audio') {
        track.enabled = enabled;
      }
    }
  }

  @override
  Future<bool> sendDtmf(
    String tones, {
    int durationMs = 100,
    int interToneGapMs = 70,
  }) async {
    if (_closed) {
      return false;
    }
    final sender = await _findAudioSender();
    if (sender == null) {
      return false;
    }
    try {
      final canInsert = await sender.dtmfSender.canInsertDtmf();
      if (!canInsert) {
        return false;
      }
      await sender.dtmfSender.insertDTMF(
        tones,
        duration: durationMs,
        interToneGap: interToneGapMs,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<RtcStatEntry>> getStats() async {
    if (_closed) {
      return const <RtcStatEntry>[];
    }
    final reports = await _pc.getStats();
    return <RtcStatEntry>[
      for (final report in reports)
        RtcStatEntry(
          id: report.id,
          type: report.type,
          values: <String, Object?>{
            for (final entry in report.values.entries)
              entry.key.toString(): entry.value,
          },
        ),
    ];
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _iceState = PeerIceState.closed;
    _pc.onIceCandidate = null;
    _pc.onIceGatheringState = null;
    _pc.onIceConnectionState = null;
    _pc.onTrack = null;
    try {
      await _pc.dispose();
    } catch (_) {
      // Ignore errors when disposing an already-disposed peer connection.
    }
    try {
      await _pc.close();
    } catch (_) {
      // Ignore errors when closing an already-closed peer connection.
    }
    if (!_iceStateChanges.isClosed) {
      await _iceStateChanges.close();
    }
  }

  Future<rtc.RTCRtpSender?> _findAudioSender() async {
    final senders = await _pc.getSenders();
    for (final sender in senders) {
      if (sender.track?.kind == 'audio') {
        return sender;
      }
    }
    final transceivers = await _pc.getTransceivers();
    for (final transceiver in transceivers) {
      final kind = transceiver.sender.track?.kind ??
          transceiver.receiver.track?.kind;
      if (kind == 'audio') {
        return transceiver.sender;
      }
    }
    return senders.isNotEmpty ? senders.first : null;
  }

  Future<void> _setAudioTransceiverDirection(SdpDirection direction) async {
    final transceivers = await _pc.getTransceivers();
    rtc.RTCRtpTransceiver? transceiver;
    for (final item in transceivers) {
      final kind = item.sender.track?.kind ?? item.receiver.track?.kind;
      if (kind == 'audio') {
        transceiver = item;
        break;
      }
    }
    transceiver ??= transceivers.isNotEmpty ? transceivers.first : null;
    if (transceiver == null) {
      return;
    }
    final rtcDir = switch (direction) {
      SdpDirection.sendrecv => rtc.TransceiverDirection.SendRecv,
      SdpDirection.sendonly => rtc.TransceiverDirection.SendOnly,
      SdpDirection.recvonly => rtc.TransceiverDirection.RecvOnly,
      SdpDirection.inactive => rtc.TransceiverDirection.Inactive,
    };
    await transceiver.setDirection(rtcDir);
  }

  Future<String> _setLocalAndGatherIce(
    rtc.RTCSessionDescription description,
  ) async {
    final completer = Completer<void>();
    Timer? hardTimer;
    Timer? settleTimer;

    void finish() {
      hardTimer?.cancel();
      settleTimer?.cancel();
      _pc.onIceCandidate = null;
      _pc.onIceGatheringState = null;
      if (!completer.isCompleted) {
        completer.complete();
      }
    }

    _pc.onIceGatheringState = (rtc.RTCIceGatheringState state) {
      if (state == rtc.RTCIceGatheringState.RTCIceGatheringStateComplete) {
        finish();
      }
    };

    final settleAfterFirst = _hasIceServers
        ? const Duration(milliseconds: 1500)
        : const Duration(milliseconds: 500);

    _pc.onIceCandidate = (rtc.RTCIceCandidate candidate) {
      if (candidate.candidate == null || candidate.candidate!.isEmpty) {
        finish();
        return;
      }
      settleTimer ??= Timer(settleAfterFirst, finish);
    };

    hardTimer = Timer(_iceGatheringTimeout, finish);

    await _pc.setLocalDescription(description);
    if (_pc.iceGatheringState ==
        rtc.RTCIceGatheringState.RTCIceGatheringStateComplete) {
      finish();
    } else {
      await completer.future;
    }

    final gathered = await _pc.getLocalDescription();
    final raw = gathered?.sdp ?? description.sdp ?? '';
    return prioritizeAudioCodecs(raw);
  }

  static PeerIceState _mapIceState(rtc.RTCIceConnectionState state) {
    return switch (state) {
      rtc.RTCIceConnectionState.RTCIceConnectionStateNew =>
        PeerIceState.newState,
      rtc.RTCIceConnectionState.RTCIceConnectionStateChecking =>
        PeerIceState.checking,
      rtc.RTCIceConnectionState.RTCIceConnectionStateConnected =>
        PeerIceState.connected,
      rtc.RTCIceConnectionState.RTCIceConnectionStateCompleted =>
        PeerIceState.completed,
      rtc.RTCIceConnectionState.RTCIceConnectionStateDisconnected =>
        PeerIceState.disconnected,
      rtc.RTCIceConnectionState.RTCIceConnectionStateFailed =>
        PeerIceState.failed,
      rtc.RTCIceConnectionState.RTCIceConnectionStateClosed =>
        PeerIceState.closed,
      rtc.RTCIceConnectionState.RTCIceConnectionStateCount =>
        PeerIceState.newState,
    };
  }
}

/// Production [MediaEngine] powered by `flutter_webrtc`.
class FlutterWebRtcMediaEngine implements MediaEngine {
  const FlutterWebRtcMediaEngine({
    this.defaultIceGatheringTimeout = const Duration(seconds: 3),
    this.disableHardwareAudioProcessing = false,
  });

  final Duration defaultIceGatheringTimeout;
  final bool disableHardwareAudioProcessing;

  Future<void> _ensureInitialized({required bool disableHardware}) async {
    if (!disableHardware || rtc.WebRTC.initialized) {
      return;
    }
    try {
      await rtc.WebRTC.initialize(
        options: <String, dynamic>{
          'androidUseHardwareAudioProcessing': false,
        },
      );
    } catch (_) {
      // Safe fallback on platforms that do not expose initialize options.
    }
  }

  @override
  Future<LocalAudioTrack> openMicrophone(AudioCaptureConfig config) async {
    await _ensureInitialized(
      disableHardware: disableHardwareAudioProcessing ||
          (!config.echoCancellation &&
              !config.noiseSuppression &&
              !config.autoGainControl),
    );
    try {
      final stream = await rtc.navigator.mediaDevices.getUserMedia(
        <String, Object?>{
          'audio': <String, Object?>{
            'echoCancellation': config.echoCancellation,
            'noiseSuppression': config.noiseSuppression,
            'autoGainControl': config.autoGainControl,
            'optional': <Map<String, Object?>>[
              <String, Object?>{'echoCancellation': config.echoCancellation},
              <String, Object?>{
                'googEchoCancellation': config.echoCancellation,
              },
              <String, Object?>{'noiseSuppression': config.noiseSuppression},
              <String, Object?>{
                'googNoiseSuppression': config.noiseSuppression,
              },
              <String, Object?>{'autoGainControl': config.autoGainControl},
              <String, Object?>{'googAutoGainControl': config.autoGainControl},
            ],
          },
          'video': false,
        },
      );
      final tracks = stream.getAudioTracks();
      if (tracks.isEmpty) {
        await stream.dispose();
        throw const CallEngineException(
          CallEngineErrorCode.microphoneUnavailable,
          'No audio track returned by microphone',
        );
      }
      return FlutterWebRtcLocalAudioTrack(
        nativeStream: stream,
        nativeTrack: tracks.first,
      );
    } on CallEngineException {
      rethrow;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('notallowed') ||
          msg.contains('permission') ||
          msg.contains('denied')) {
        throw CallEngineException(
          CallEngineErrorCode.microphoneDenied,
          e.toString(),
        );
      }
      throw CallEngineException(
        CallEngineErrorCode.microphoneUnavailable,
        e.toString(),
      );
    }
  }

  @override
  Future<CallPeerConnection> createPeerConnection({
    required List<IceServer> iceServers,
    Duration? iceGatheringTimeout,
  }) async {
    await _ensureInitialized(disableHardware: disableHardwareAudioProcessing);
    return FlutterWebRtcPeerConnection.create(
      iceServers: iceServers,
      iceGatheringTimeout: iceGatheringTimeout ?? defaultIceGatheringTimeout,
    );
  }
}
