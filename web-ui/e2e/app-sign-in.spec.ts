import { createHash, generateKeyPairSync, randomBytes, sign } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { join } from 'node:path';
import { request } from '@playwright/test';
import { expect, test } from './fixtures.ts';

// The seeded browser test stack runs without an Asterisk SIP socket.
test.use({ allowProblems: /WebSocket connection to .*\/ws\/sip.*Unexpected response code: 503/ });

test('sets up the phone app by QR code and offers the same link as a file', async ({ page, browserName }) => {
	test.skip(process.env.NEOPBX_FIXTURES === '1', 'Needs the real app sign-in routes');
	test.skip(browserName !== 'chromium', 'The test creates the only active enrolment for the kept account');
	const { privateKey, publicKey } = generateKeyPairSync('ec', { namedCurve: 'prime256v1' });
	const proof = (method: string, url: string, token?: string) => {
		const encode = (value: object) => Buffer.from(JSON.stringify(value)).toString('base64url');
		const header = encode({ alg: 'ES256', typ: 'dpop+jwt', jwk: publicKey.export({ format: 'jwk' }) });
		const claims = encode({
			htm: method,
			htu: url,
			iat: Math.floor(Date.now() / 1000),
			jti: randomBytes(16).toString('base64url'),
			...(token ? { ath: createHash('sha256').update(token).digest('base64url') } : {})
		});
		const input = header + '.' + claims;
		return (
			input +
			'.' +
			sign('sha256', Buffer.from(input), { key: privateKey, dsaEncoding: 'ieee-p1363' }).toString('base64url')
		);
	};
	await page.addInitScript(() => localStorage.setItem('neopbx_caller_first_run', 'done'));
	await page.goto('/phone/settings');
	const section = page.getByRole('region', { name: 'Set up the phone app' });
	await section.getByRole('button', { name: 'Show QR code' }).click();
	await expect(section.getByRole('img', { name: 'Phone app setup QR code' })).toBeVisible();
	const link = await section.getByRole('textbox', { name: 'Phone app setup link' }).inputValue();
	const url = new URL(link);
	const params = new URLSearchParams(url.hash.slice(1));
	expect([...params.keys()].sort()).toEqual(['secret', 'server', 'v']);
	expect(params.get('v')).toBe('1');
	const [download] = await Promise.all([
		page.waitForEvent('download'),
		section.getByRole('button', { name: 'Download setup file' }).click()
	]);
	expect(download.suggestedFilename()).toBe('neopbx.enrolment');
	const downloaded = await download.path();
	expect((await readFile(downloaded, 'utf8')).trim()).toBe(link);

	const base = new URL(page.url()).origin;
	expect(params.get('server')).toBe(base);
	const path = '/api/app/sign-in/enrolment';
	const app = await request.newContext({ baseURL: base, storageState: { cookies: [], origins: [] } });
	try {
		const redeem = () =>
			app.post(path, {
				headers: { DPoP: proof('POST', base + path), 'X-NeoPBX-App-Version': '1' },
				data: { secret: params.get('secret'), install: { kind: 'mobile', name: 'NeoPBX on test phone' } }
			});
		const result = await redeem();
		expect(result.status(), result.ok() ? undefined : (await result.json()).code).toBe(200);
		const session = (await result.json()).data;
		expect((await redeem()).status()).toBe(401);

		const screenshots = process.env.APP_SIGN_IN_SCREENSHOT_DIR;
		if (screenshots && browserName === 'chromium') {
			for (const colorScheme of ['light', 'dark'] as const) {
				await page.emulateMedia({ colorScheme });
				await expect(page.locator('html')).toHaveAttribute('data-theme', colorScheme);
				await section.screenshot({ path: join(screenshots, 'phone-app-' + colorScheme + '.png') });
			}
		}

		await page.goto('/account');
		await expect(page.getByRole('region', { name: 'Set up the phone app' })).toBeVisible();
		const row = page
			.getByRole('list', { name: 'App sessions' })
			.getByText('NeoPBX on test phone', { exact: true });
		await expect(row).toBeVisible();
		const remove = '/api/me/app-sessions/' + session.session_id;
		const access = session.access_token;
		expect(
			(
				await app.delete(remove, {
					headers: { Authorization: 'DPoP ' + access, DPoP: proof('DELETE', base + remove, access) }
				})
			).status()
		).toBe(200);
	} finally {
		await app.dispose();
	}
});
