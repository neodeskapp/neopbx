/**
 * Recordings, recording rules and the recording settings against a
 * seeded server (.github/test-stack/up.sh): the five seeded recordings of
 * Fernhill IT (devseed's recordings step), the player and download of
 * one, a delete, who sees which recording, the seeded rules, a rule made,
 * turned off and deleted, and the settings tab. The tests change the
 * server's data, so they run in order.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test recordings
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { bodyOf, confirm, dialog, nextRequest, open, rowMenu, stepUp } from '../people/actions.ts';
import { e2ePassword } from '../roles.ts';
import { expectToast, sheet } from './actions.ts';
import { openMore } from '../settings/actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.describe.configure({ mode: 'serial' });

test.use({ allowProblems: /http 40[34]: (GET|PATCH|POST|DELETE) .*\/api\/recording|status of 40[34]/ });

test.describe('Recordings', () => {
	test('lists the seeded recordings with direction, length and state; axe finds nothing', async ({
		page
	}) => {
		await open(page, '/supervisor/calls/recordings', /^(Calls|Recordings)$/);
		await expect(page.getByText('5 recordings')).toBeVisible();
		const hotline = page.getByRole('row', { name: /Caller from Berlin \(\+493023125992\)/ });
		await expect(hotline).toContainText('Mira Novak (+493023125003)');
		await expect(hotline).toContainText('Inbound');
		await expect(hotline).toContainText('0:32');
		await expect(hotline).toContainText('Ready');
		await expect(page.getByRole('row', { name: /\+493023125995/ })).toContainText('Failed');
		await expectNoAxeViolations(page);
	});

	test('filters by direction and searches by number, kept in the address', async ({ page }) => {
		await open(page, '/supervisor/calls/recordings', /^(Calls|Recordings)$/);
		await page.locator('select.direction-filter').selectOption('outbound');
		await expect(page).toHaveURL(/direction=outbound/);
		await expect(page.getByText('1 recording')).toBeVisible();
		await expect(page.getByRole('row', { name: /Tobias Lang/ })).toBeVisible();
		await page.locator('select.direction-filter').selectOption('');
		await page.getByRole('searchbox', { name: 'Search number or name' }).fill('23125994');
		await expect(page).toHaveURL(/number=23125994/);
		await expect(page.getByRole('row', { name: /Hausverwaltung Kranich/ })).toBeVisible();
		await expect(page.getByText('1 recording')).toBeVisible();
	});

	test('opens a stereo recording with its player, its paused span and a download', async ({ page }) => {
		await open(page, '/supervisor/calls/recordings', /^(Calls|Recordings)$/);
		await page.getByRole('row', { name: /Tobias Lang/ }).click();
		const s = sheet(page, /Tobias Lang \(400\) to Spreeblick GmbH/);
		const audio = s.locator('audio');
		await expect(audio).toHaveAttribute('src', /\/api\/recordings\/5eed000000000002\/audio$/);
		await expect(s.getByText(/^Stereo: Tobias Lang \(400\) on the left/)).toBeVisible();
		await expect(s.getByRole('list', { name: 'Paused spans' })).toContainText(
			'Paused from 0:08 to 0:14: no audio'
		);
		await expect(s.getByText('On demand, started by 400 Tobias Lang')).toBeVisible();
		const download = s.getByRole('link', { name: 'Download' });
		await expect(download).toHaveAttribute('href', /\/api\/recordings\/5eed000000000002\/download$/);
		// The audio route answers ranges, as the player asks for them
		const part = await page.request.get('/api/recordings/5eed000000000002/audio', {
			headers: { Range: 'bytes=0-43' }
		});
		expect(part.status()).toBe(206);
		expect((await part.body()).subarray(0, 4).toString()).toBe('RIFF');
		await expectNoAxeViolations(page);
	});

	test('an encrypted recording plays through the server', async ({ page }) => {
		const res = await page.request.get('/api/recordings/5eed000000000004/audio', {
			headers: { Range: 'bytes=0-11' }
		});
		expect(res.status()).toBe(206);
		const head = (await res.body()).toString('latin1');
		expect(head.startsWith('RIFF') && head.endsWith('WAVE')).toBe(true);
	});

	test('deletes the failed recording after asking', async ({ page }) => {
		await open(page, '/supervisor/calls/recordings', /^(Calls|Recordings)$/);
		await rowMenu(page, /Actions for the recording \+493023125995/, 'Delete…');
		const sent = nextRequest(page, 'DELETE', /^\/api\/recordings\/5eed000000000005$/);
		await confirm(page, 'Delete this recording?', 'Delete');
		await sent;
		await expectToast(page, 'The recording is deleted.');
		await expect(page.getByText('4 recordings')).toBeVisible();
	});
});

test.describe('as a user', () => {
	test.use({ role: 'user' });

	test('sees only the recordings of calls of their own extension, and cannot delete', async ({ page }) => {
		await open(page, '/phone/recordings', 'Recordings');
		await expect(page.getByText('1 recording')).toBeVisible();
		await expect(page.getByRole('row', { name: /Ben Schulz \(301\)/ })).toBeVisible();
		await page.getByRole('button', { name: /Actions for the recording Ben Schulz/ }).click();
		await expect(page.getByRole('menuitem', { name: 'Delete…' })).toHaveCount(0);
		await expect(page.getByRole('menuitem', { name: 'Open and play' })).toBeVisible();
		await page.keyboard.press('Escape');
		const other = await page.request.get('/api/recordings/5eed000000000004');
		expect(other.status()).toBe(404);
	});

	test('has no recording rules page', async ({ page }) => {
		await page.goto('/recording-rules');
		await expect(page.getByRole('button', { name: 'Add rule' })).toHaveCount(0);
	});
});

test.describe('Recording rules', () => {
	test('lists the seeded rules in the order they are tried; axe finds nothing', async ({ page }) => {
		await open(page, '/admin/settings/recording/rules', 'Settings');
		await expect(page.getByText('6 rules')).toBeVisible();
		const rows = page.getByRole('row');
		await expect(rows.nth(1)).toContainText('Works council');
		await expect(rows.nth(1)).toContainText('Protected from others');
		const hotline = page.getByRole('row', { name: /Support hotline/ });
		await expect(hotline).toContainText('A department');
		await expect(hotline).toContainText('Support');
		await expect(hotline).toContainText('External calls only');
		await expect(hotline).toContainText('Notice with objection');
		await expect(page.getByRole('row', { name: /Telekom line/ })).toContainText('Off');
		await expectNoAxeViolations(page);
	});

	test('adds a rule for an extension, turns it off and deletes it', async ({ page }) => {
		await open(page, '/admin/settings/recording/rules', 'Settings');
		await page.getByRole('button', { name: 'Add rule' }).click();
		const s = sheet(page, 'Add a recording rule');
		await s.getByRole('textbox', { name: 'Name' }).fill('Reception desk');
		await s.getByRole('combobox', { name: 'Applies to' }).selectOption({ label: 'An extension' });
		await s.getByRole('combobox', { name: 'Extension' }).selectOption({ label: '202 Lea Brandt' });
		await s.getByRole('combobox', { name: 'Calls' }).selectOption({ label: 'Inbound calls' });
		await s.getByRole('radio', { name: /^On demand/ }).check();
		await s.getByRole('radio', { name: /^Notice with objection/ }).check();
		await s.getByRole('textbox', { name: 'Key to object' }).fill('9');
		await s.getByRole('textbox', { name: 'Keep recordings for (days)' }).fill('x');
		await s.getByRole('button', { name: 'Add rule' }).click();
		await expect(s.getByText('Enter whole days from 0 to 36500.')).toBeVisible();
		await s.getByRole('textbox', { name: 'Keep recordings for (days)' }).fill('14');
		await expectNoAxeViolations(page);
		const sent = nextRequest(page, 'POST', /^\/api\/recording-rules$/);
		await s.getByRole('button', { name: 'Add rule' }).click();
		expect(bodyOf(await sent)).toMatchObject({
			name: 'Reception desk',
			applies_to: 'extension',
			direction: 'inbound',
			mode: 'on_demand',
			announcement: 'notice_key',
			objection_key: '9',
			retention_days: 14,
			allow_control: false
		});
		await expectToast(page, 'The rule Reception desk is added.');
		await rowMenu(page, 'Actions for Reception desk', 'Turn off');
		await expectToast(page, 'The rule Reception desk is off.');
		await rowMenu(page, 'Actions for Reception desk', 'Delete…');
		await confirm(page, 'Delete this rule?', 'Delete');
		await expectToast(page, 'The rule Reception desk is deleted.');
		await expect(page.getByText('6 rules')).toBeVisible();
	});
});

test.describe('as a manager of Support', () => {
	test.use({ role: 'manager' });

	test('reads the rules of the whole server and changes those of Support only', async ({ page }) => {
		await open(page, '/admin/settings/recording/rules', 'Settings');
		await expect(page.getByRole('row', { name: /Emergency calls/ })).toBeVisible();
		await expect(page.getByRole('button', { name: 'Actions for Emergency calls' })).toHaveCount(0);
		await expect(page.getByRole('button', { name: 'Actions for Support hotline' })).toBeVisible();
		await expect(page.getByRole('row', { name: /Sales on demand/ })).toHaveCount(0);
		await open(page, '/supervisor/calls/recordings', /^(Calls|Recordings)$/);
		await expect(page.getByRole('row', { name: /Mira Novak/ }).first()).toBeVisible();
		await expect(page.getByRole('row', { name: /Tobias Lang/ })).toHaveCount(0);
	});
});

test.describe('Settings › Recordings', () => {
	test('shows the storage and saves the retention after the password again', async ({ page }) => {
		await open(page, '/settings?tab=recordings', 'Settings');
		await openMore(page, 'More recording settings');
		await expect(page.getByText(/^\d+ recordings take .* on the server\./)).toBeVisible();
		const retention = page.getByRole('textbox', { name: 'Keep recordings for (days)' });
		await expect(retention).toHaveValue('90');
		await retention.fill('30');
		const sent = nextRequest(page, 'PATCH', /^\/api\/recordings\/settings$/);
		await page.getByRole('button', { name: /^Save/ }).click();
		expect(bodyOf(await sent)).toEqual({ retention_days: 30 });
		// A browser session proves the password before a settings change,
		// unless a step-up of an earlier test still counts
		const saved = page.locator('.toast-message', { hasText: /Saved: Keep recordings for \(days\) 30/ });
		const asked = dialog(page, 'Confirm it is you');
		await expect(asked.or(saved).first()).toBeVisible();
		if (await asked.isVisible()) await stepUp(page, e2ePassword());
		// The saved values replace the form when the save ends, so type the
		// next change only after the bar of unsaved changes is gone
		await expect(page.getByRole('region', { name: 'Unsaved changes' })).toBeHidden();
		await expect(retention).toHaveValue('30');
		await retention.fill('90');
		await page.getByRole('button', { name: /^Save/ }).click();
		await expect(retention).toHaveValue('90');
		await expectNoAxeViolations(page);
	});
});
