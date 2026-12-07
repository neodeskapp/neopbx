/**
 * Call quality for the four bars and the weak connection sentence, from
 * the softphone's numbers (round trip, jitter, loss). The call quality part
 * may replace the thresholds; the bars only take `QualityLevel`.
 */

import type { Quality } from '#lib/softphone/types.ts';

export type QualityLevel = 'unknown' | 'good' | 'weak';

/** Above these a call counts as weak: losing audio, or late enough to talk over each other */
export const WEAK_LOSS_PERCENT = 5;
export const WEAK_RTT_MS = 400;
export const WEAK_JITTER_MS = 60;

export function qualityLevel(q: Quality | null): QualityLevel {
	if (!q || (q.rtt_ms === null && q.jitter_ms === null && q.packets_lost_percent === null)) return 'unknown';
	if ((q.packets_lost_percent ?? 0) > WEAK_LOSS_PERCENT) return 'weak';
	if ((q.rtt_ms ?? 0) > WEAK_RTT_MS || (q.jitter_ms ?? 0) > WEAK_JITTER_MS) return 'weak';
	return 'good';
}

/** Why a weak call is weak, as the key of its sentence */
export function weakReason(q: Quality | null): 'loss' | 'delay' | null {
	if (qualityLevel(q) !== 'weak' || !q) return null;
	return (q.packets_lost_percent ?? 0) > WEAK_LOSS_PERCENT ? 'loss' : 'delay';
}
