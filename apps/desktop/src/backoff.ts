/**
 * Exponential backoff for reconnecting to an unreachable phone system.
 * Starts at 2 s and doubles up to 30 s.
 */

export const INITIAL_RETRY_MS = 2_000;
export const MAX_RETRY_MS = 30_000;

/** Milliseconds to wait before attempt (0-based: 2 s, 4 s, 8 s, 16 s, 30 s...). */
export function retryDelayMs(attempt: number): number {
	const n = Math.max(0, Math.min(10, Math.trunc(attempt)));
	return Math.min(MAX_RETRY_MS, INITIAL_RETRY_MS * 2 ** n);
}

/** Whole seconds remaining until a scheduled retry, at least 1 while waiting. */
export function retrySecondsRemaining(nextAtMs: number, nowMs: number): number {
	const diff = nextAtMs - nowMs;
	if (diff <= 0) return 0;
	return Math.ceil(diff / 1_000);
}
