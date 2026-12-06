import { describe, expect, it, vi } from 'vitest';
import { clientName, pair, pollSecret, type PairingDeps } from '../../src/pairing.ts';

function server(statuses: string[]) {
	const polls: string[] = [];
	const f = vi.fn(async (url: string, init?: RequestInit) => {
		const auth = (init?.headers as Record<string, string>).Authorization;
		if (url.endsWith('/api/clicktocall/pairings'))
			return Response.json({
				success: true,
				data: {
					id: 'p1',
					code: 'WDJB-MJHT',
					verification_path: '/click-to-call',
					expires_at: '2026-12-06T09:10:00.000Z',
					interval_seconds: 3
				}
			});
		polls.push(auth ?? '');
		const status = statuses.shift() ?? 'pending';
		return Response.json({
			success: true,
			data:
				status === 'delivered'
					? {
							status,
							token: 'npt_abcdefghijkm_' + 'A'.repeat(40),
							token_id: 'abcdefghijkm',
							expires_at: null,
							account: { username: 'e2e_user', name: 'Ben Schulz' }
						}
					: { status, token: null, token_id: null, expires_at: null, account: null }
		});
	});
	return { f, polls };
}

function deps(f: typeof fetch, now = () => Date.parse('2026-12-06T09:00:00.000Z')) {
	const shown: string[][] = [];
	const d: PairingDeps = {
		fetch: f,
		random: (n) => new Uint8Array(n).fill(7),
		sleep: vi.fn(async () => undefined),
		now,
		onCode: (code, url) => shown.push([code, url])
	};
	return { d, shown };
}

describe('the pairing', () => {
	it('shows the code with the approval page and polls with its secret until the token comes', async () => {
		const { f, polls } = server(['pending', 'pending', 'delivered']);
		const { d, shown } = deps(f as unknown as typeof fetch);
		const r = await pair('https://pbx', 'Firefox (Linux)', d);
		expect(shown).toEqual([['WDJB-MJHT', 'https://pbx/click-to-call']]);
		expect(r).toMatchObject({ status: 'paired', token_id: 'abcdefghijkm', account: { name: 'Ben Schulz' } });
		expect(polls).toHaveLength(3);
		expect(new Set(polls).size).toBe(1);
		expect(d.sleep).toHaveBeenCalledWith(3000, undefined);
	});

	it('ends when the person denies, when the code runs out, and when stopped', async () => {
		expect(
			(await pair('https://pbx', 'x', deps(server(['denied']).f as unknown as typeof fetch).d)).status
		).toBe('denied');
		let t = Date.parse('2026-12-06T09:00:00.000Z');
		const late = deps(server([]).f as unknown as typeof fetch, () => (t += 60_000)).d;
		expect((await pair('https://pbx', 'x', late)).status).toBe('expired');
		const ac = new AbortController();
		ac.abort();
		expect(
			(await pair('https://pbx', 'x', deps(server([]).f as unknown as typeof fetch).d, ac.signal)).status
		).toBe('stopped');
	});

	it('makes a poll secret the server takes', () => {
		expect(pollSecret((n) => new Uint8Array(n).fill(255))).toMatch(/^[A-Za-z0-9_-]{43}$/);
	});

	it('names the browser for the approval page', () => {
		expect(clientName('Mozilla/5.0 (X11; Linux x86_64; rv:146.0) Gecko/20100101 Firefox/146.0')).toBe(
			'Firefox (Linux)'
		);
		expect(
			clientName(
				'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0 Safari/537.36 Edg/143.0'
			)
		).toBe('Edge (Windows)');
		expect(
			clientName(
				'Mozilla/5.0 (Macintosh; Intel Mac OS X 15_1) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0 Safari/537.36'
			)
		).toBe('Chrome (macOS)');
	});
});
