import 'package:meta/meta.dart';

/// Audio statistics sampled every two seconds from the peer connection.
///
/// Mirrors the web caller's `Quality` numbers (`rtt_ms`, `jitter_ms`,
/// `packets_lost_percent`, `codec`) so the app can display or score call
/// quality without depending on WebRTC report internals.
@immutable
class CallStatistics {
  const CallStatistics({
    required this.sampledAt,
    this.rttMs,
    this.jitterMs,
    this.packetsLostPercent,
    this.codec,
    this.packetsReceived,
    this.packetsLost,
    this.concealedSamples,
    this.totalSamplesReceived,
    this.bytesReceived,
    this.relayed,
  });

  /// Round-trip time to Asterisk in milliseconds, or null until known.
  final int? rttMs;

  /// Jitter of received audio in milliseconds, or null until known.
  final int? jitterMs;

  /// Share of received audio packets lost, rounded to 0.1 percent.
  final double? packetsLostPercent;

  /// Lowercase negotiated receive audio codec name (for example `opus`, `pcma`).
  final String? codec;

  /// Total audio packets received on the active inbound stream.
  final int? packetsReceived;

  /// Total audio packets lost on the active inbound stream.
  final int? packetsLost;

  /// Concealed audio samples synthesized to mask missing audio.
  final int? concealedSamples;

  /// Total audio samples received on the active inbound stream.
  final int? totalSamplesReceived;

  /// Total audio payload bytes received on the active inbound stream.
  final int? bytesReceived;

  /// Whether the selected candidate pair uses a TURN relay.
  final bool? relayed;

  /// UTC timestamp when this sample was taken.
  final DateTime sampledAt;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CallStatistics &&
        other.rttMs == rttMs &&
        other.jitterMs == jitterMs &&
        other.packetsLostPercent == packetsLostPercent &&
        other.codec == codec &&
        other.packetsReceived == packetsReceived &&
        other.packetsLost == packetsLost &&
        other.concealedSamples == concealedSamples &&
        other.totalSamplesReceived == totalSamplesReceived &&
        other.bytesReceived == bytesReceived &&
        other.relayed == relayed &&
        other.sampledAt == sampledAt;
  }

  @override
  int get hashCode => Object.hash(
        rttMs,
        jitterMs,
        packetsLostPercent,
        codec,
        packetsReceived,
        packetsLost,
        concealedSamples,
        totalSamplesReceived,
        bytesReceived,
        relayed,
        sampledAt,
      );

  @override
  String toString() =>
      'CallStatistics(rttMs: $rttMs, jitterMs: $jitterMs, '
      'packetsLostPercent: $packetsLostPercent, codec: $codec)';
}
