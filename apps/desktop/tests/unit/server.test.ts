import { describe, expect, it, vi } from 'vitest';
import { checkServer, serverOrigin } from '../../src/server.ts';

const json = (body: unknown) => vi.fn(async () => Response.json(body));

describe('the server address', () => {
	it('gets https and keeps the origin only', () => {
		expect(serverOrigin('pbx.fernhill.example')).toBe('https://pbx.fernhill.example');
		expect(serverOrigin('https://pbx.fernhill.example:8443/phone')).toBe('https://pbx.fernhill.example:8443');
		expect(serverOrigin('http://127.0.0.1:3376')).toBe('http://127.0.0.1:3376');
		expect(serverOrigin('http://127.0.0.1.fernhill.example')).toBeNull();
		expect(serverOrigin('http://pbx.fernhill.example')).toBeNull();
		expect(serverOrigin('https://admin:pw@pbx.fernhill.example')).toBeNull();
	});

	it('is a NeoPBX server only when its health answer says so', async () => {
		const ok = json({ success: true, data: { status: 'ok', product: 'neopbx', version: '0.0.66' } });
		expect(await checkServer('pbx.fernhill.example', ok)).toEqual({
			ok: true,
			origin: 'https://pbx.fernhill.example',
			version: '0.0.66'
		});
		expect((ok.mock.calls[0] as unknown as [string])[0]).toBe('https://pbx.fernhill.example/api/health');
		expect(
			await checkServer('pbx.fernhill.example', json({ success: true, data: { status: 'ok' } }))
		).toEqual({ ok: false, error: 'not_neopbx' });
		expect(
			await checkServer(
				'pbx.fernhill.example',
				vi.fn(async () => new Response('<html>'))
			)
		).toEqual({ ok: false, error: 'not_neopbx' });
		const down = vi.fn(async () => {
			throw new TypeError('connection refused');
		});
		expect(await checkServer('pbx.fernhill.example', down)).toEqual({ ok: false, error: 'unreachable' });
		expect(await checkServer('ftp://x', ok)).toEqual({ ok: false, error: 'address' });
	});
});
