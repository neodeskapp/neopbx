/**
 * Call quality from RTCPeerConnection.getStats(): round trip time, jitter
 * and loss of the audio we receive, and its codec.
 */

import type { Quality } from './types.ts';

type Stat = Record<string, unknown> & { type: string; id: string };

const num = (v: unknown): number | null => (typeof v === 'number' && Number.isFinite(v) ? v : null);

/** Reads the numbers of one report. Values the browser does not give stay null. */
export function qualityOf(report: Iterable<Stat> | Map<string, Stat>): Quality {
	const stats: Stat[] = report instanceof Map ? [...report.values()] : [...report];
	const byId = new Map(stats.map((s) => [s.id, s]));
	const inbound = stats.find((s) => s.type === 'inbound-rtp' && (s.kind ?? s.mediaType) === 'audio');
	const pair =
		stats.find((s) => s.type === 'candidate-pair' && s.nominated === true && s.state === 'succeeded') ??
		stats.find((s) => s.type === 'candidate-pair' && s.selected === true);
	let rtt = num(pair?.currentRoundTripTime);
	if (rtt === null) {
		const remote = stats.find((s) => s.type === 'remote-inbound-rtp' && (s.kind ?? s.mediaType) === 'audio');
		rtt = num(remote?.roundTripTime);
	}
	const jitter = num(inbound?.jitter);
	const lost = num(inbound?.packetsLost);
	const received = num(inbound?.packetsReceived);
	let lossPercent: number | null = null;
	if (lost !== null && received !== null && lost + received > 0) {
		lossPercent = Math.round((Math.max(lost, 0) / (lost + received)) * 1000) / 10;
	}
	const codec = inbound?.codecId ? byId.get(String(inbound.codecId)) : undefined;
	const mime = typeof codec?.mimeType === 'string' ? codec.mimeType : null;
	return {
		rtt_ms: rtt === null ? null : Math.round(rtt * 1000),
		jitter_ms: jitter === null ? null : Math.round(jitter * 1000),
		packets_lost_percent: lossPercent,
		codec: mime ? (mime.split('/')[1] ?? mime).toLowerCase() : null
	};
}
