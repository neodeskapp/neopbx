/**
 * What a call's connection looks like, for the log when its audio stops
 * or ICE fails: the connection's states, the DTLS and ICE state of the
 * transport, and every candidate pair with its candidates. It stays in the
 * browser's console (and so in the browser call tests' output); nothing
 * of it is sent to the server.
 */

import { statsList } from './quality.ts';

type Stat = Record<string, unknown> & { type: string; id: string };

export interface PairInfo {
	state: string;
	nominated: boolean;
	selected: boolean;
	local: string;
	remote: string;
	requests_sent: number;
	responses_received: number;
	bytes_sent: number;
	bytes_received: number;
}

export interface ConnectionInfo {
	ice: string;
	connection: string;
	signaling: string;
	dtls: string;
	ice_transport: string;
	packets_received: number | null;
	pairs: PairInfo[];
}

const text = (v: unknown, or = '') => (typeof v === 'string' ? v : or);
const count = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? v : 0);

/** "host udp 172.18.0.5:51000", or "?" for a candidate the report lacks. */
function candidate(c: Stat | undefined): string {
	if (!c) return '?';
	const addr = text(c.address) || text(c.ip);
	return `${text(c.candidateType, '?')} ${text(c.protocol, '?')} ${addr}:${count(c.port)}`;
}

export function connectionInfo(
	pc: Pick<RTCPeerConnection, 'iceConnectionState' | 'connectionState' | 'signalingState'>,
	report: Iterable<Stat> | Map<string, Stat>
): ConnectionInfo {
	const stats = statsList(report);
	const byId = new Map(stats.map((s) => [s.id, s]));
	const transport = stats.find((s) => s.type === 'transport');
	const selected = text(transport?.selectedCandidatePairId);
	const inbound = stats.find((s) => s.type === 'inbound-rtp' && (s.kind ?? s.mediaType) === 'audio');
	return {
		ice: pc.iceConnectionState,
		connection: pc.connectionState,
		signaling: pc.signalingState,
		dtls: text(transport?.dtlsState, 'unknown'),
		ice_transport: text(transport?.iceState, 'unknown'),
		packets_received: typeof inbound?.packetsReceived === 'number' ? inbound.packetsReceived : null,
		pairs: stats
			.filter((s) => s.type === 'candidate-pair')
			.map((p) => ({
				state: text(p.state, '?'),
				nominated: p.nominated === true,
				selected: p.id === selected || p.selected === true,
				local: candidate(byId.get(text(p.localCandidateId))),
				remote: candidate(byId.get(text(p.remoteCandidateId))),
				requests_sent: count(p.requestsSent),
				responses_received: count(p.responsesReceived),
				bytes_sent: count(p.bytesSent),
				bytes_received: count(p.bytesReceived)
			}))
	};
}
