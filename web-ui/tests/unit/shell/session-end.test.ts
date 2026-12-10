/**
 * The session guard warns before a session's fixed end (under 20 hours
 * after sign-in), with time to save; the kit's IdleWarning shows it.
 */
import { afterEach, beforeEach, describe, expect, test, vi } from 'vitest';
import { END_WARN_MS, guard, startGuard, stopGuard } from '#lib/shell/session-guard.svelte.ts';

beforeEach(() => vi.useFakeTimers({ shouldAdvanceTime: true }));
afterEach(() => {
	stopGuard();
	guard.warning = null;
	guard.deadline = null;
	guard.ending = null;
	vi.useRealTimers();
	vi.unstubAllGlobals();
});

describe('end of the session', () => {
	function verifyAnswer(now: number, maxAgeMs: number) {
		return () =>
			Promise.resolve(
				Response.json({
					success: true,
					data: {
						last_activity_at: new Date(now).toISOString(),
						idle_timeout_ms: 3 * 3_600_000,
						max_age_ms: maxAgeMs,
						warn_before_ms: 60_000,
						absolute_expires_at: new Date(now + maxAgeMs).toISOString(),
						// The server's clock at the time of the answer
						server_now: new Date().toISOString()
					}
				})
			);
	}

	test('a session that ends after 2 hours warns before the end, with time to save', async () => {
		const now = Date.now();
		vi.stubGlobal('fetch', vi.fn().mockImplementation(verifyAnswer(now, 2 * 3_600_000)));
		startGuard({ idle_timeout_ms: 3 * 3_600_000, warn_before_ms: 60_000, max_age_ms: 2 * 3_600_000 });
		await vi.advanceTimersByTimeAsync(2 * 3_600_000 - END_WARN_MS - 1000);
		expect(guard.ending).toBeNull();
		await vi.advanceTimersByTimeAsync(2000);
		expect(guard.ending).toBe(now + 2 * 3_600_000);
		expect(END_WARN_MS).toBeGreaterThanOrEqual(2 * 60_000);
	});

	test('a session of 20 hours or more gets no such warning', async () => {
		const now = Date.now();
		vi.stubGlobal('fetch', vi.fn().mockImplementation(verifyAnswer(now, 24 * 3_600_000)));
		startGuard({ idle_timeout_ms: 30 * 3_600_000, warn_before_ms: 60_000, max_age_ms: 24 * 3_600_000 });
		await vi.advanceTimersByTimeAsync(24 * 3_600_000 - END_WARN_MS + 1000);
		expect(guard.ending).toBeNull();
	});
});
