/**
 * Call quality for the four bars and the weak connection sentence, from
 * the softphone's quality reading (lib/softphone/quality.ts, docs/call-quality.md).
 */

import type { Quality } from '#lib/softphone/types.ts';

export type QualityLevel = 'unknown' | 'good' | 'weak';

export function qualityLevel(q: Quality | null): QualityLevel {
	if (!q) return 'unknown';
	return q.level === 'good' ? 'good' : 'weak';
}

/** Why a weak call is weak, as the key of its sentence */
export function weakReason(q: Quality | null): 'loss' | 'delay' | null {
	if (qualityLevel(q) !== 'weak' || !q) return null;
	return q.reason === 'packet_loss' || q.reason === 'no_audio' ? 'loss' : 'delay';
}
