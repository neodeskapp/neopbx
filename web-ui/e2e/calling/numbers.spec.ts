/**
 * Numbers (DIDs) against a seeded server: the list with its filters in
 * the address, a range added in one go, a number pointed at an extension
 * through the destination picker, and deleting after asking. Each test
 * removes the numbers it made; the numbers come from +49 30 23125 7xx.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test calling/numbers
 */
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { write } from '../stack.ts';
import {
	bodyOf,
	confirm,
	dialog,
	listOf,
	nextRequest,
	open,
	ownerApi,
	removeNumbers,
	rowMenu,
	toast,
	trunkId
} from './actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');

test.describe('Numbers', () => {
	test('lists the numbers with trunk and destination; the department filter is in the address', async ({
		page
	}) => {
		await open(page, '/admin/incoming-calls', 'Incoming calls');
		await expect(page.getByRole('row', { name: /\+493023125001/ })).toContainText(
			'Extension 200, Clara Fernhill'
		);
		// The seed points the fax number at the office fax box
		await expect(page.getByRole('row', { name: /\+493023125009/ })).toContainText('Fax box 888, Office fax');
		await expectNoAxeViolations(page);

		await page.getByRole('combobox', { name: 'Department' }).selectOption({ label: 'Sales' });
		await expect(page).toHaveURL(/department=\d+/);
		await expect(page.getByRole('row', { name: /\+493023125100/ })).toBeVisible();
		await expect(page.getByRole('row', { name: /\+493023125001/ })).toHaveCount(0);
		await page.getByRole('button', { name: 'Clear filters' }).click();
		await expect(page.getByRole('row', { name: /\+493023125001/ })).toBeVisible();
	});

	test('adds a range of numbers to a trunk in one go', async ({ page, baseURL }) => {
		const api = await ownerApi(baseURL!);
		await removeNumbers(api, '+49302312570');
		try {
			await open(page, '/admin/incoming-calls', 'Incoming calls');
			await page.getByRole('button', { name: 'Add numbers' }).click();
			const sheet = dialog(page, 'Add numbers');
			await sheet.getByRole('button', { name: 'A range' }).click();
			await sheet.getByLabel(/^From/).fill('+49 30 23125 700');
			await sheet.getByLabel(/^To/).fill('+49 30 23125 702');
			await expect(sheet.getByText('3 numbers will be added.')).toBeVisible();
			await sheet.getByLabel(/^Trunk/).selectOption({ label: 'Fernhill backup line' });
			const sent = nextRequest(page, 'POST', /^\/api\/dids\/range$/);
			await sheet.getByRole('button', { name: 'Add numbers' }).click();
			expect(bodyOf(await sent)).toMatchObject({ first: '+493023125700', last: '+493023125702' });
			await expect(toast(page, '3 numbers added.')).toBeVisible();
			await page.getByRole('searchbox', { name: 'Search numbers' }).fill('2312570');
			await expect(page.getByRole('row', { name: /\+49302312570[0-2]/ })).toHaveCount(3);
		} finally {
			await removeNumbers(api, '+49302312570');
		}
	});

	test('a range the wrong way round is refused before it is sent', async ({ page }) => {
		await open(page, '/admin/incoming-calls', 'Incoming calls');
		await page.getByRole('button', { name: 'Add numbers' }).click();
		const sheet = dialog(page, 'Add numbers');
		await sheet.getByRole('button', { name: 'A range' }).click();
		await sheet.getByLabel(/^From/).fill('+493023125799');
		await sheet.getByLabel(/^To/).fill('+493023125790');
		await sheet.getByRole('button', { name: 'Add numbers' }).click();
		await expect(sheet.getByText('The first number must not be above the last.')).toBeVisible();
	});

	test('points a number at an extension, and deletes it after asking', async ({ page, baseURL }) => {
		const api = await ownerApi(baseURL!);
		await removeNumbers(api, '+493023125710');
		const trunk = await trunkId(api, 'Fernhill backup line');
		await write(api, 'POST', '/api/dids', { number: '+493023125710', trunk_id: trunk });
		try {
			await open(page, '/admin/incoming-calls?q=23125710', 'Incoming calls');
			await rowMenu(page, 'Actions for +493023125710', 'Edit');
			const sheet = dialog(page, 'Edit +493023125710');
			await sheet.getByLabel(/^Calls go to/).selectOption({ label: 'Extension 300, Mira Novak' });
			const sent = nextRequest(page, 'PATCH', /^\/api\/dids\/\d+$/);
			await sheet.getByRole('button', { name: 'Save' }).click();
			expect((bodyOf(await sent).destination as { kind: string }).kind).toBe('extension');
			await expect(page.getByRole('row', { name: /\+493023125710/ })).toContainText(
				'Extension 300, Mira Novak'
			);

			await rowMenu(page, 'Actions for +493023125710', 'Delete…');
			await confirm(page, 'Delete this number?', 'Delete');
			await expect(toast(page, '+493023125710 deleted.')).toBeVisible();
			expect((await listOf(api, '/api/dids?q=23125710')).length).toBe(0);
		} finally {
			await removeNumbers(api, '+493023125710');
		}
	});
});

test.describe('Numbers for a department role', () => {
	test.use({ role: 'group_admin' });

	test('a group admin sees only the numbers of Sales', async ({ page }) => {
		await open(page, '/admin/incoming-calls', 'Incoming calls');
		await expect(page.getByRole('row', { name: /\+493023125100/ })).toBeVisible();
		await expect(page.getByRole('row', { name: /\+493023125001/ })).toHaveCount(0);
	});
});
