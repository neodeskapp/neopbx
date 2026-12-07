import 'dart:math' as math;

import 'package:call_engine/call_engine.dart';
import 'package:flutter/foundation.dart';

import '../../core/api/generated/neopbx_api.g.dart' as api;

/// Quality tier matching `docs/call-quality.md`.
enum QualityLevel { good, fair, poor }

/// Main impairment reason when quality is [QualityLevel.fair] or [QualityLevel.poor].
enum QualityReason { packetLoss, latency, jitter, noAudio }

/// One two-second stretch of call quality, matching `web-ui/src/lib/softphone/quality.ts`.
@immutable
class QualitySample {
  const QualitySample({
    required this.offsetMs,
    required this.mos,
    required this.level,
    this.reason,
    this.packetsLostPercent,
    this.concealedPercent,
    this.jitterMs,
    this.rttMs,
    this.bitrateKbps,
    this.codec,
    this.relayed = false,
  });

  final int offsetMs;
  final double mos;
  final QualityLevel level;
  final QualityReason? reason;
  final double? packetsLostPercent;
  final double? concealedPercent;
  final double? jitterMs;
  final double? rttMs;
  final double? bitrateKbps;
  final String? codec;
  final bool relayed;

  String get levelWire => level.name;

  String? get reasonWire => switch (reason) {
    QualityReason.packetLoss => 'packet_loss',
    QualityReason.latency => 'latency',
    QualityReason.jitter => 'jitter',
    QualityReason.noAudio => 'no_audio',
    null => null,
  };
}

/// Computes the ITU-T G.107 E-model MOS score, level and primary reason
/// documented in `docs/call-quality.md`.
({double mos, QualityLevel level, QualityReason? reason}) scoreQualityStretch({
  required double? packetsLostPercent,
  required double? concealedPercent,
  required double? jitterMs,
  required double? rttMs,
  required bool noAudio,
}) {
  if (noAudio) {
    return (mos: 1.0, level: QualityLevel.poor, reason: QualityReason.noAudio);
  }
  final rtt = math.max(0.0, rttMs ?? 0.0);
  final jitter = math.max(0.0, jitterMs ?? 0.0);
  final loss = math.max(0.0, math.max(packetsLostPercent ?? 0.0, concealedPercent ?? 0.0));

  final d = rtt / 2.0 + 2.0 * jitter + 10.0;
  final id = d < 160.0 ? d / 40.0 : (d - 120.0) / 10.0;
  final ie = 2.5 * loss;
  final r = (93.2 - id - ie).clamp(0.0, 100.0);
  final rawMos = 1.0 + 0.035 * r + 0.000007 * r * (r - 60.0) * (100.0 - r);
  final mos = (rawMos.clamp(1.0, 4.5) * 100).round() / 100.0;

  final QualityLevel level;
  if (mos >= 4.0) {
    level = QualityLevel.good;
  } else if (mos >= 3.6) {
    level = QualityLevel.fair;
  } else {
    level = QualityLevel.poor;
  }

  if (level == QualityLevel.good) {
    return (mos: mos, level: level, reason: null);
  }

  // Largest contributor among loss, RTT share of delay cost, and jitter share.
  final delayDenominator = rtt / 2.0 + 2.0 * jitter;
  final rttCost = delayDenominator > 0 ? id * ((rtt / 2.0) / delayDenominator) : 0.0;
  final jitterCost = delayDenominator > 0 ? id * ((2.0 * jitter) / delayDenominator) : 0.0;

  final QualityReason reason;
  if (ie >= rttCost && ie >= jitterCost && loss > 0) {
    reason = QualityReason.packetLoss;
  } else if (rttCost >= jitterCost) {
    reason = QualityReason.latency;
  } else {
    reason = QualityReason.jitter;
  }
  return (mos: mos, level: level, reason: reason);
}

/// Tracks 2-second call statistics stretches for one answered call and builds
/// the summary posted to `POST /api/webcaller/quality` when the call ends.
class CallQualityTracker {
  CallQualityTracker({required this.startedAt});

  final DateTime startedAt;
  final List<QualitySample> _samples = <QualitySample>[];

  CallStatistics? _previous;
  QualitySample? _latest;
  String? _lastCodec;
  bool _relayed = false;
  int _recoveries = 0;

  QualitySample? get latest => _latest;
  List<QualitySample> get samples => List<QualitySample>.unmodifiable(_samples);
  int get recoveries => _recoveries;
  bool get relayed => _relayed;

  void recordRecovery() {
    _recoveries++;
  }

  /// Resets the baseline delta after a hold so the stretch after resume starts fresh.
  void resetBaseline() {
    _previous = null;
  }

  /// Processes a new [CallStatistics] reading. Returns the scored stretch once
  /// a previous baseline exists (or when the first sample already has enough data).
  QualitySample? addReading(CallStatistics reading) {
    if (reading.codec != null && reading.codec!.isNotEmpty) {
      _lastCodec = reading.codec;
    }
    if (reading.relayed == true) {
      _relayed = true;
    }
    final prev = _previous;
    _previous = reading;

    if (prev == null) {
      // Wait for a second reading so packet loss / bitrate reflect the stretch,
      // unless no previous reading is needed (use instantaneous metrics only on subsequent readings).
      return null;
    }

    final dtMs = reading.sampledAt.difference(prev.sampledAt).inMilliseconds;
    if (dtMs <= 0) return null;

    double? lossPercent;
    bool noAudio = false;
    if (reading.packetsReceived != null && prev.packetsReceived != null) {
      final dRecv = math.max(0, reading.packetsReceived! - prev.packetsReceived!);
      final dLost = (reading.packetsLost != null && prev.packetsLost != null)
          ? math.max(0, reading.packetsLost! - prev.packetsLost!)
          : 0;
      if (dRecv == 0) {
        noAudio = true;
      } else if (dRecv + dLost > 0) {
        lossPercent = ((dLost / (dRecv + dLost)) * 1000).round() / 10.0;
      }
    } else if (reading.packetsLostPercent != null) {
      lossPercent = reading.packetsLostPercent;
    }

    double? concealedPercent;
    if (reading.concealedSamples != null &&
        prev.concealedSamples != null &&
        reading.totalSamplesReceived != null &&
        prev.totalSamplesReceived != null) {
      final dConc = math.max(0, reading.concealedSamples! - prev.concealedSamples!);
      final dTot = math.max(0, reading.totalSamplesReceived! - prev.totalSamplesReceived!);
      if (dTot > 0) {
        concealedPercent = ((dConc / dTot) * 1000).round() / 10.0;
      }
    }

    double? bitrateKbps;
    if (reading.bytesReceived != null && prev.bytesReceived != null) {
      final dBytes = math.max(0, reading.bytesReceived! - prev.bytesReceived!);
      bitrateKbps = (((dBytes * 8.0) / dtMs) * 10).round() / 10.0;
    }

    final rttMs = reading.rttMs?.toDouble();
    final jitterMs = reading.jitterMs?.toDouble();
    final scored = scoreQualityStretch(
      packetsLostPercent: lossPercent,
      concealedPercent: concealedPercent,
      jitterMs: jitterMs,
      rttMs: rttMs,
      noAudio: noAudio,
    );

    final offsetMs = math.max(0, reading.sampledAt.difference(startedAt).inMilliseconds);
    final sample = QualitySample(
      offsetMs: offsetMs,
      mos: scored.mos,
      level: scored.level,
      reason: scored.reason,
      packetsLostPercent: lossPercent,
      concealedPercent: concealedPercent,
      jitterMs: jitterMs,
      rttMs: rttMs,
      bitrateKbps: bitrateKbps,
      codec: _lastCodec,
      relayed: reading.relayed ?? false,
    );
    _samples.add(sample);
    _latest = sample;
    return sample;
  }

  /// Builds the `POST /api/webcaller/quality` summary payload, or null if no
  /// stretches were measured.
  api.CallQualityReport? buildSummary({
    required String deviceId,
    required CallDirection direction,
    required DateTime endedAt,
  }) {
    if (_samples.isEmpty) return null;
    final durationMs = math.max(0, endedAt.difference(startedAt).inMilliseconds);
    final meanMos = _round2(_mean(_samples.map((s) => s.mos)) ?? 4.0);
    final level = meanMos >= 4.0
        ? QualityLevel.good
        : meanMos >= 3.6
        ? QualityLevel.fair
        : QualityLevel.poor;
    final reason = level == QualityLevel.good ? null : _dominantReason(_samples);

    final goodCount = _samples.where((s) => s.level == QualityLevel.good).length;
    final fairCount = _samples.where((s) => s.level == QualityLevel.fair).length;
    final poorCount = _samples.where((s) => s.level == QualityLevel.poor).length;
    final n = _samples.length;

    final worst = _computeWorstWindow();

    return api.CallQualityReport(
      deviceId: deviceId,
      direction: direction == CallDirection.incoming ? 'incoming' : 'outgoing',
      durationMs: durationMs,
      samples: n,
      codec: _lastCodec,
      mos: meanMos,
      level: level.name,
      reason: _reasonWire(reason),
      average: api.CallQualityReportAverage(
        packetsLostPercent: _round1OrNull(_mean(_samples.map((s) => s.packetsLostPercent).whereType<double>())),
        jitterMs: _round1OrNull(_mean(_samples.map((s) => s.jitterMs).whereType<double>())),
        rttMs: _round1OrNull(_mean(_samples.map((s) => s.rttMs).whereType<double>())),
        bitrateKbps: _round1OrNull(_mean(_samples.map((s) => s.bitrateKbps).whereType<double>())),
        concealedPercent: _round1OrNull(_mean(_samples.map((s) => s.concealedPercent).whereType<double>())),
      ),
      worst: worst,
      levelsPercent: api.CallQualityReportLevelsPercent(
        good: _round1(goodCount * 100.0 / n),
        fair: _round1(fairCount * 100.0 / n),
        poor: _round1(poorCount * 100.0 / n),
      ),
      recoveries: _recoveries,
      relayed: _relayed,
    );
  }

  api.CallQualityReportWorst _computeWorstWindow() {
    // 5 stretches = 10 seconds at 2 seconds per stretch.
    final windowSize = math.min(5, _samples.length);
    var bestStart = 0;
    var lowestMos = double.infinity;
    for (var i = 0; i <= _samples.length - windowSize; i++) {
      final slice = _samples.sublist(i, i + windowSize);
      final m = _mean(slice.map((s) => s.mos)) ?? 4.5;
      if (m < lowestMos) {
        lowestMos = m;
        bestStart = i;
      }
    }
    final slice = _samples.sublist(bestStart, bestStart + windowSize);
    final mos = _round2(_mean(slice.map((s) => s.mos)) ?? 4.0);
    final reason = mos >= 4.0 ? null : _dominantReason(slice);
    return api.CallQualityReportWorst(
      offsetMs: slice.first.offsetMs,
      durationMs: windowSize * 2000,
      mos: mos,
      reason: _reasonWire(reason),
      packetsLostPercent: _round1OrNull(_mean(slice.map((s) => s.packetsLostPercent).whereType<double>())),
      jitterMs: _round1OrNull(_mean(slice.map((s) => s.jitterMs).whereType<double>())),
      rttMs: _round1OrNull(_mean(slice.map((s) => s.rttMs).whereType<double>())),
    );
  }

  static QualityReason? _dominantReason(Iterable<QualitySample> list) {
    final counts = <QualityReason, int>{};
    for (final s in list) {
      final r = s.reason;
      if (r != null) counts[r] = (counts[r] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    QualityReason? top;
    var best = -1;
    for (final e in counts.entries) {
      if (e.value > best) {
        best = e.value;
        top = e.key;
      }
    }
    return top;
  }

  static String? _reasonWire(QualityReason? r) => switch (r) {
    QualityReason.packetLoss => 'packet_loss',
    QualityReason.latency => 'latency',
    QualityReason.jitter => 'jitter',
    QualityReason.noAudio => 'no_audio',
    null => null,
  };

  static double? _mean(Iterable<double> values) {
    var sum = 0.0;
    var count = 0;
    for (final v in values) {
      sum += v;
      count++;
    }
    return count == 0 ? null : sum / count;
  }

  static double _round1(double v) => (v * 10).round() / 10.0;
  static double? _round1OrNull(double? v) => v == null ? null : _round1(v);
  static double _round2(double v) => (v * 100).round() / 100.0;
}
