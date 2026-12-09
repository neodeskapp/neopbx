/**
 * The rows of a list keep one shape on a phone (#896): when a row's state
 * does not fit next to its title it wraps under the title, and the row
 * menu stays at the row's end, in the same place in every row. Checked on
 * Settings' lists with row menus against a seeded server: the backups
 * and the identity providers.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test settings/row-menus
 */
import type { Page } from '@playwright/test';
import { test, expect } from '../fixtures.ts';
import { UI } from '../roles.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.use({ viewport: { width: 390, height: 844 } });

/** Per row of the list: how far its menu button's end is from the row's end, in px */
async function menuGaps(page: Page, list: string): Promise<number[]> {
	const rows = page.getByRole('list', { name: list }).locator(':scope > li');
	await expect(rows.first()).toBeVisible();
	return rows.evaluateAll((items) =>
		items
			.map((li) => {
				const button = li.querySelector('.row-actions button');
				if (!button) return null;
				return Math.round(li.getBoundingClientRect().right - button.getBoundingClientRect().right);
			})
			.filter((x): x is number => x !== null)
	);
}

for (const [path, list] of [
	['/admin/settings/backup', 'Backups'],
	['/admin/settings/security', 'Identity providers']
] as const) {
	test(`${list}: every row menu sits at the row's end at 390 px`, async ({ page }) => {
		await page.goto(`${UI}${path}`);
		const gaps = await menuGaps(page, list);
		expect(gaps.length, 'rows with a menu').toBeGreaterThan(0);
		for (const gap of gaps) expect(gap).toBeLessThan(24);
	});
}
