/**
 * Call flows against a seeded server (.github/test-stack/up.sh): the list,
 * the designer of the seeded order line with the keyboard (moving between
 * nodes, opening the settings, moving a node, undo), the outline view, a
 * component added and connected in the settings panel, the server's check
 * on the canvas, a test run with a scripted caller and answer, publishing,
 * rolling back, secrets, a new flow from a ready-made one deleted again,
 * and the page closed to a user. The tests change the seeded flows, so
 * they run in order.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test callflows
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { bodyOf, confirm, dialog, nextRequest, open } from '../people/actions.ts';
import { addComponent, more, node, openFlow, saveDraft } from './actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.describe.configure({ mode: 'serial' });

test.describe('call flows as the owner', () => {
	test('lists the seeded flows with what calls run, and axe finds nothing', async ({ page }) => {
		await open(page, '/admin/incoming-calls/call-flows', /^(Incoming calls|Call flows)$/);
		await expect(page.getByRole('row', { name: /680.*Order line/ })).toContainText('Version 1');
		await expect(page.getByRole('row', { name: /680.*Order line/ })).toContainText('Changes not published');
		await expect(page.getByRole('row', { name: /681.*After hours messages/ })).toContainText('Version 2');
		await expect(page.getByRole('row', { name: /682.*Support triage/ })).toContainText('Not published');
		await page.getByRole('searchbox', { name: 'Search call flows' }).fill('triage');
		await expect(page.getByRole('row', { name: /680/ })).toHaveCount(0);
		await expect(page.getByRole('row', { name: /682.*Support triage/ })).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test('the keyboard moves between nodes, opens settings, moves a node and undoes it', async ({ page }) => {
		await openFlow(page, 'Order line');
		await node(page, 'Start').focus();
		await page.keyboard.press('ArrowDown');
		await expect(node(page, 'Input')).toBeFocused();
		await page.keyboard.press('Enter');
		await expect(page.getByRole('heading', { level: 2, name: 'Input' })).toBeVisible();
		await expect(page.getByRole('textbox', { name: 'Label' })).toBeFocused();
		await node(page, 'Input').focus();
		const save = page.getByRole('button', { name: 'Save draft' });
		await expect(save).toBeDisabled();
		await page.keyboard.press('Shift+ArrowRight');
		await expect(save).toBeEnabled();
		await page.keyboard.press('Control+z');
		await expect(save).toBeDisabled();
		await expectNoAxeViolations(page);
	});

	test('in Arabic the canvas still opens at the start of the flow', async ({ page, browser }) => {
		await openFlow(page, 'Order line');
		const url = page.url();
		const ctx = await browser.newContext({
			storageState: await page.context().storageState(),
			viewport: { width: 390, height: 844 }
		});
		try {
			await ctx.addCookies([{ name: 'neopbx_lang', value: 'ar', url: new URL(url).origin }]);
			const p = await ctx.newPage();
			await p.goto(url);
			const canvas = p.locator('.canvas');
			await expect(canvas).toBeVisible();
			await canvas.scrollIntoViewIfNeeded();
			const frame = (await canvas.boundingBox())!;
			const start = (await p.locator('[data-node="start"] rect').first().boundingBox())!;
			expect(start.x).toBeGreaterThanOrEqual(frame.x);
			expect(start.x + start.width).toBeLessThanOrEqual(frame.x + frame.width);
		} finally {
			await ctx.close();
		}
	});

	test('the outline lists the nodes in the order a call meets them', async ({ page }) => {
		await openFlow(page, 'Order line');
		await page.getByRole('tab', { name: 'Outline' }).click();
		const outline = page.getByRole('list', { name: 'The flow in the order a call meets it' });
		const items = outline.locator(':scope > li');
		await expect(items.first()).toContainText('Start');
		await expect(items.nth(1)).toContainText('Input');
		await expect(items.nth(1)).toContainText('Reached from Start by Next.');
		await outline
			.getByRole('button', { name: /Looking it up/ })
			.first()
			.click();
		await expect(page.getByRole('heading', { level: 2, name: 'Looking it up' })).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test('a new component is connected in the panel, and the check marks what is open', async ({ page }) => {
		await openFlow(page, 'Order line');
		await addComponent(page, 'Log');
		await expect(page.getByRole('heading', { level: 2, name: 'Log' })).toBeVisible();
		// The check runs on the server and names the open output and the empty message
		await expect(page.getByRole('heading', { level: 2, name: /problems?$/ })).toBeVisible();
		await expect(page.getByText('The output Next leads nowhere.').first()).toBeVisible();
		await page.getByRole('textbox', { name: 'Message' }).fill('order {{order}}');
		await page
			.getByRole('combobox', { name: 'Where Next leads' })
			.selectOption({ label: 'Hang up (goodbye)' });
		await expect(page.getByText('The output Next leads nowhere.')).toHaveCount(0);
		await expect(page.getByText('No call can reach this component.').first()).toBeVisible();
		await page.getByRole('button', { name: 'Delete component…' }).click();
		await confirm(page, 'Delete Log?', 'Delete');
		await expect(page.getByRole('heading', { level: 2, name: 'Settings' })).toBeVisible();
		await expect(node(page, 'Log')).toHaveCount(0);
	});

	test('a test run follows the scripted caller and draws its path', async ({ page }) => {
		await openFlow(page, 'Order line');
		await page.getByRole('button', { name: 'Test run' }).click();
		const sheet = dialog(page, 'Test run');
		await sheet.getByRole('textbox', { name: 'Keys the caller presses' }).fill('4711#');
		await sheet.getByRole('textbox', { name: 'Body' }).fill('{"state":"shipped"}');
		const req = nextRequest(page, 'POST', /\/api\/call-flows\/\d+\/test$/);
		await sheet.getByRole('button', { name: 'Run' }).click();
		const body = bodyOf(await req);
		expect((body.script as { inputs: string[] }).inputs).toEqual(['4711#']);
		await expect(sheet.getByText('Ended the call')).toBeVisible();
		await expect(sheet.getByRole('list').filter({ hasText: 'Looking it up' }).first()).toBeVisible();
		await expectNoAxeViolations(page);
		await sheet.getByRole('button', { name: 'Close' }).first().click();
		await expect(page.getByText(/The canvas shows the path of the last test run/)).toBeVisible();
	});

	test('publishing makes the draft the next version, and a rollback publishes an old one again', async ({
		page
	}) => {
		await openFlow(page, 'Order line');
		await page.getByRole('button', { name: 'Publish…' }).click();
		const d = dialog(page, 'Publish the draft?');
		await d.getByRole('textbox', { name: 'Note' }).fill('Label of the wait');
		await d.getByRole('button', { name: 'Publish' }).click();
		await expect(page.getByText('Version 2 published. Calls run it from now on.').first()).toBeVisible();
		await expect(page.getByText('Calls run version 2.')).toBeVisible();
		await more(page, 'Versions');
		const sheet = dialog(page, 'Versions');
		await expect(sheet.getByRole('row', { name: /Label of the wait/ })).toContainText('Calls run it');
		await sheet
			.getByRole('row', { name: /First version/ })
			.getByRole('button', { name: 'Publish again…' })
			.click();
		await confirm(page, 'Publish version 1 again?', 'Publish again');
		await expect(sheet.getByText('Version 3 published, the same as version 1.')).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test.describe('a secret', () => {
		/** A secret no request names needs its host: the server says so with a 400 (#587) */
		test.use({ allowProblems: /http 400: PUT .*\/secrets\/token$|status of 400/ });

		test('a secret is kept without showing its value, and removed', async ({ page }) => {
			await openFlow(page, 'Order line');
			await more(page, 'Secrets');
			const sheet = dialog(page, 'Secrets');
			// The seeded key goes only to the shop's host (#587)
			await expect(sheet.getByRole('row', { name: /api_key/ })).toContainText('shop.example');
			await sheet.getByRole('textbox', { name: 'Name' }).fill('token');
			await sheet.getByLabel('Value').fill('e2e-only-value');
			// No request names it yet, so the server needs its host
			await sheet.getByRole('button', { name: 'Keep secret' }).click();
			await expect(sheet.getByText(/Name the host this secret may go to/)).toBeVisible();
			await sheet.getByRole('textbox', { name: 'Host' }).fill('crm.fernhill.example');
			await sheet.getByRole('button', { name: 'Keep secret' }).click();
			await expect(sheet.getByText('Secret token kept.')).toBeVisible();
			await expect(sheet.getByRole('row', { name: /token/ })).toContainText('crm.fernhill.example');
			await expect(page.getByText('e2e-only-value')).toHaveCount(0);
			await sheet.getByRole('row', { name: /token/ }).getByRole('button', { name: 'Remove…' }).click();
			await confirm(page, 'Remove the secret token?', 'Remove');
			await expect(sheet.getByRole('row', { name: /token/ })).toHaveCount(0);
		});
	});

	test('a new flow from the ready-made menu opens in the designer and is deleted', async ({ page }) => {
		await open(page, '/admin/incoming-calls/call-flows', /^(Incoming calls|Call flows)$/);
		await page.getByRole('button', { name: 'Add call flow' }).click();
		const sheet = dialog(page, 'Add a call flow');
		await sheet.getByRole('textbox', { name: 'Name' }).fill('E2E menu');
		await sheet.getByRole('textbox', { name: 'Number' }).fill('879');
		await sheet.getByRole('radio', { name: /^Menu/ }).check();
		await sheet.getByRole('button', { name: 'Add call flow' }).click();
		await expect(page.getByRole('heading', { level: 1, name: 'E2E menu' })).toBeVisible();
		await expect(node(page, 'Menu')).toBeVisible();
		await expect(
			page.getByText('Calls hear that the service is not available until you publish.')
		).toBeVisible();
		await more(page, 'Delete call flow…');
		await confirm(page, 'Delete E2E menu?', 'Delete');
		await expect(
			page.getByRole('heading', { level: 1, name: /^(Incoming calls|Call flows)$/ })
		).toBeVisible();
		await expect(page.getByRole('row', { name: /E2E menu/ })).toHaveCount(0);
	});

	test('saving a draft with problems says so, and publishing waits for a fix', async ({ page }) => {
		await openFlow(page, 'Support triage');
		await expect(page.getByText('The output Invalid leads nowhere.').first()).toBeVisible();
		await page.getByRole('button', { name: 'Publish…' }).click();
		const d = dialog(page, 'Publish the draft?');
		await expect(d.getByText(/Fix the error first/)).toBeVisible();
		await d.getByRole('button', { name: 'Cancel' }).click();
		await node(page, 'Menu').click();
		await page
			.getByRole('combobox', { name: 'Where Invalid leads' })
			.selectOption({ label: 'Hang up (goodbye)' });
		await saveDraft(page);
		await expect(page.getByRole('heading', { level: 2, name: 'No problems' })).toBeVisible();
	});
});

test.describe('call flows as a user', () => {
	test.use({ role: 'user' });

	test('the page is closed', async ({ page }) => {
		await page.goto('/call-flows');
		await expect(page.getByRole('heading', { level: 1, name: 'Call flows' })).toHaveCount(0);
	});
});
