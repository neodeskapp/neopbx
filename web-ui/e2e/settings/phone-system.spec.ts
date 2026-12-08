/**
 * The phone system page against a seeded server. The test stack runs
 * without Asterisk, so the page shows that state from the real server.
 * The states with Asterisk (connected and owing a restart, a file changed
 * by hand) come from answers recorded next to a real Asterisk
 * (tests/fixtures/settings), routed in for GET /api/pbx/status only; the
 * actions still go to the real server, which answers that Asterisk is off.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test phone-system
 */
import fs from 'node:fs';
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { UI } from '../roles.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');

const recorded = (name: string) => fs.readFileSync(`tests/fixtures/settings/${name}.json`, 'utf8');

test('Asterisk switched off: the state says so, and there is nothing to apply', async ({ page }) => {
	await page.goto(`${UI}/admin/settings/network/phone-engine`);
	await expect(page.getByRole('heading', { level: 1, name: 'Settings' })).toBeVisible();
	await expect(page.getByRole('heading', { level: 2, name: 'Phone engine' })).toBeVisible();
	await expect(page.getByText('Asterisk is switched off on this server')).toBeVisible();
	await expect(page.getByText(/NEOPBX_ASTERISK is off/)).toBeVisible();
	await expect(page.getByRole('button', { name: 'Apply now' })).toHaveCount(0);
	await expectNoAxeViolations(page);
});

test.describe('with Asterisk', () => {
	// The real server answers the actions: Asterisk is off on the test stack
	test.use({ allowProblems: /409|Conflict/ });

	test('owing a restart with a file changed by hand: the why, the files and the actions', async ({
		page
	}) => {
		await page.route('**/api/pbx/status', (r) =>
			r.fulfill({ contentType: 'application/json', body: recorded('pbx-status-restart') })
		);
		await page.goto(`${UI}/admin/settings/network/phone-engine`);
		await expect(page.getByText('Connected', { exact: true })).toBeVisible();
		await expect(page.getByText('24.0.0')).toBeVisible();
		// SIP over TLS comes from the certificate's state (GET /api/certificates)
		await expect(page.getByText('SIP over TLS', { exact: true })).toBeVisible();
		await expect(page.getByText(/^On \(.?5061.?\)$/)).toBeVisible();
		await expect(page.getByRole('heading', { name: 'Restart of Asterisk' })).toBeVisible();
		await expect(page.getByText('pjsip_transports.conf')).toBeVisible();
		await expect(page.getByRole('heading', { name: 'Changed by hand' })).toBeVisible();
		await expect(page.getByText('rtp.conf', { exact: true })).toBeVisible();
		await expect(page.getByText('changed since the server wrote them')).toBeVisible();
		await expectNoAxeViolations(page);

		await page.getByRole('button', { name: 'Restart when no call is up' }).click();
		await expect(page.getByText('This server runs without Asterisk.')).toBeVisible();

		await page.getByRole('button', { name: 'Apply now' }).click();
		await expect(page.getByText('This server runs without Asterisk.').nth(1)).toBeVisible();

		await page.getByRole('button', { name: 'Restart now…' }).click();
		const ask = page.getByRole('dialog', { name: 'Restart Asterisk now?' });
		await expect(ask.getByText(/Every call that is up ends/)).toBeVisible();
		await ask.getByRole('button', { name: 'Cancel' }).click();
		await expect(ask).toBeHidden();
	});

	test('not reachable: the reason, and the page asks again', async ({ page }) => {
		const down = JSON.parse(recorded('pbx-status-up')) as {
			data: { link: { connected: boolean; error: string | null } };
		};
		down.data.link.connected = false;
		down.data.link.error = 'dial tcp 127.0.0.1:8088: connect: connection refused';
		let asked = 0;
		await page.route('**/api/pbx/status', (r) => {
			asked++;
			return r.fulfill({ contentType: 'application/json', body: JSON.stringify(down) });
		});
		await page.goto(`${UI}/admin/settings/network/phone-engine`);
		await expect(page.getByText('Not reachable', { exact: true })).toBeVisible();
		await expect(page.getByText('Asterisk does not answer')).toBeVisible();
		await expect(page.getByText(/connection refused/)).toBeVisible();
		await expect.poll(() => asked, { timeout: 10_000 }).toBeGreaterThan(1);
	});
});
