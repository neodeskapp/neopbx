/**
 * The call log and the overview against the seeded server (Asterisk off):
 * the journal holds a week of sample calls of every kind (cmd/devseed,
 * step call-log). Filters in the address, a call's details with its
 * timeline, the CSV export, what a person without call.view sees, and the
 * overview's sentences when the server runs without Asterisk.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test e2e/call-pages/calllog
 */
import fs from 'node:fs';
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { main, open, rows } from './actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');

test('the call log filters by direction and shows a call with its timeline', async ({ page }) => {
	await open(page, '/supervisor/calls', /^(Calls|Call log)$/);
	await expect(main(page).getByText(/^\d+ calls$/)).toBeVisible();
	await expect(rows(page).first()).toBeVisible();
	await expectNoAxeViolations(page);

	await page.getByRole('combobox', { name: 'Direction' }).selectOption({ label: 'Inbound' });
	await expect(page).toHaveURL(/direction=inbound/);
	await expect(rows(page).first()).toContainText('Inbound');
	const directions = await rows(page).locator('td:nth-child(4)').allTextContents();
	expect(directions.length).toBeGreaterThan(1);
	expect(new Set(directions.map((d) => d.trim()))).toEqual(new Set(['Inbound']));

	await page.getByRole('combobox', { name: 'How it ended' }).selectOption({ label: 'Answered' });
	await expect(page).toHaveURL(/outcome=answered/);
	// A call of the sample week, which has its legs
	await page.getByRole('searchbox', { name: 'Search by number' }).fill('23125010');
	await expect(page).toHaveURL(/number=23125010/);
	await expect(rows(page).first()).toContainText('+493023125010');
	await rows(page).first().getByRole('button').first().click();
	const sheet = page.getByRole('dialog', { name: / to / });
	await expect(sheet).toBeVisible();
	await expect(sheet.getByText('Talk time')).toBeVisible();
	const steps = sheet.getByRole('list', { name: 'Steps' });
	await expect(steps.getByText('Ringing')).toBeVisible();
	await expect(steps.getByText('Talking')).toBeVisible();
	await expect(sheet.getByRole('list', { name: 'Legs' }).getByText('Caller')).toBeVisible();
	await expect(sheet.getByText(/The call lasted/)).toBeVisible();
	await expectNoAxeViolations(page);
	await sheet.getByRole('button', { name: 'Close' }).last().click();
	await expect(sheet).toBeHidden();

	// Back to the plain list: the filters go
	await page.getByRole('button', { name: 'Clear filters' }).click();
	await expect(page).toHaveURL(/\/calls$/);
});

test("a web caller's call shows the quality its browser measured", async ({ page }) => {
	// Extension 302 calls only from its web caller; the seed put quality
	// summaries on the newest web caller legs (cmd/devseed, step call-quality),
	// the newest one fair for packet loss.
	await open(page, '/supervisor/calls', /^(Calls|Call log)$/);
	const filters = (await (await page.request.get('/api/calls/filters')).json()) as {
		data: { extensions: { id: string; number: string }[] };
	};
	const ext = filters.data.extensions.find((x) => x.number === '302');
	expect(ext, 'extension 302 of the seed').toBeTruthy();
	await open(page, `/supervisor/calls?extension=${ext!.id}&outcome=answered`, /^(Calls|Call log)$/);
	await rows(page).first().getByRole('button').first().click();
	const sheet = page.getByRole('dialog', { name: / to / });
	await expect(sheet.getByRole('heading', { name: 'Call quality' })).toBeVisible();
	await expect(sheet.getByTestId('leg-quality')).toHaveAttribute('data-level', 'fair');
	await expect(sheet.getByTestId('leg-quality')).toContainText('Fair connection: high packet loss');
	await expect(sheet.getByText('Worst 10 seconds')).toBeVisible();
	await expectNoAxeViolations(page);
});

test('a number finds its calls and a day without calls says so', async ({ page }) => {
	await open(page, '/supervisor/calls?number=23125991', /^(Calls|Call log)$/);
	await expect(rows(page)).toHaveCount(1);
	await expect(rows(page).first()).toContainText('+493023125991');
	await open(page, '/supervisor/calls?from=2020-01-01&to=2020-01-01', /^(Calls|Call log)$/);
	await expect(main(page).getByText('No calls match these filters.')).toBeVisible();
});

test('the export writes the filtered calls into a CSV file and says how many', async ({ page }) => {
	await open(page, '/supervisor/calls?direction=outbound', /^(Calls|Call log)$/);
	await expect(rows(page).first()).toBeVisible();
	const download = page.waitForEvent('download');
	await page.getByRole('button', { name: 'Export CSV' }).click();
	const file = await download;
	expect(file.suggestedFilename()).toMatch(/^calls.*\.csv$/);
	const text = fs.readFileSync(await file.path(), 'utf8');
	const lines = text
		.replace(/^\uFEFF/, '')
		.trim()
		.split('\r\n');
	expect(lines[0]).toContain('started_at');
	expect(lines.slice(1).every((l) => l.includes(',outbound,'))).toBe(true);
	await expect(main(page).getByText(`Exported ${lines.length - 1} calls into a CSV file.`)).toBeVisible();
});

test.describe('a user without call.view', () => {
	test.use({ role: 'user', allowProblems: /\/ws\/sip|WebSocket connection/ });

	test('sees only the calls of their own extension', async ({ page }) => {
		await open(page, '/phone/calls', 'Call log');
		await expect(rows(page).first()).toBeVisible();
		const texts = await rows(page).allTextContents();
		expect(texts.length).toBeGreaterThan(0);
		expect(texts.every((r) => r.includes('Ben Schulz') || r.includes('301'))).toBe(true);
		await expect(page.getByRole('combobox', { name: 'Department' })).toHaveCount(0);
	});

	test('lands on Phone and cannot open Admin Home', async ({ page }) => {
		await page.addInitScript(() => localStorage.setItem('neopbx_caller_first_run', 'done'));
		await page.goto('/');
		await expect(page).toHaveURL(/\/phone$/);
		await expect(page.locator('.np-app')).toBeVisible();
		await page.goto('/admin');
		await expect(
			page.getByRole('heading', { level: 1, name: "You don't have access to this page" })
		).toBeVisible();
	});
});

test('Admin Home says that the phone engine is switched off without Asterisk', async ({ page }) => {
	await open(page, '/admin', 'Home');
	await expect(main(page).getByText('Phone engine is switched off')).toBeVisible();
	await expect(
		main(page).getByText('This server runs without Asterisk, so it cannot place or receive calls.')
	).toBeVisible();
	await expect(main(page).getByRole('link', { name: 'Open phone engine' })).toHaveAttribute(
		'href',
		/\/admin\/settings\/network\/phone-engine$/
	);
	const summary = main(page).getByRole('navigation', { name: 'System summary' });
	// Without the engine nobody's reach is known (the People page's rule): no figure
	await expect(summary.getByText('People reachable')).toHaveCount(0);
	await expect(summary.getByText('Lines registered')).toBeVisible();
	await expect(summary.getByText('Live calls now')).toBeVisible();
	await expect(summary.getByRole('link', { name: /Live calls now/ })).toHaveAttribute(
		'href',
		/\/supervisor\/live$/
	);
	await expect(main(page).locator('table')).toHaveCount(0);
	await expectNoAxeViolations(page);
});
