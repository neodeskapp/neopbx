/**
 * The console kit in a real browser, against the fixture server
 * (NEOPBX_FIXTURES=1, a build made with NEOPBX_KIT=1): the shell starts
 * from the server's answers, the start page and the component kit draw,
 * and axe finds nothing on the start page.
 *
 *   NEOPBX_KIT=1 npm run build && NEOPBX_FIXTURES=1 npx playwright test --project chromium
 */
import { test, expect, expectNoAxeViolations } from './fixtures.ts';
import { UI } from './roles.ts';
import { areaRail } from './shell/frame.ts';

test.skip(process.env.NEOPBX_FIXTURES !== '1', 'runs against the fixture server only');

test('the start page: the shell from the bootstrap, the overview, no axe violations', async ({ page }) => {
	await page.goto(`${UI}/`);
	await expect(page).toHaveURL(/\/admin$/);
	await expect(page.getByRole('heading', { level: 1, name: 'Home' })).toBeVisible();
	await expect(page.getByRole('heading', { level: 2, name: 'Needs attention' })).toBeVisible();
	await expect(page.getByRole('heading', { level: 2, name: 'Recent activity' })).toBeVisible();
	await expect(page.getByRole('navigation', { name: 'Areas', exact: true })).toBeVisible();
	await expect(page.getByRole('navigation', { name: 'Admin', exact: true })).toBeVisible();
	await expect(page.getByRole('link', { name: 'People', exact: true })).toHaveAttribute(
		'href',
		'/admin/people'
	);
	await expect(page.getByRole('link', { name: 'NeoPBX' }).first()).toBeVisible();
	await expectNoAxeViolations(page);
});

test('the bell shows the notifications the server sent', async ({ page }) => {
	await page.goto(`${UI}/`);
	await page.getByRole('button', { name: /Notifications/ }).click();
	await expect(page.getByRole('menuitem', { name: /New voicemail from/ })).toBeVisible();
});

test('the component kit draws its sections', async ({ page }) => {
	await page.goto(`${UI}/kit`);
	await expect(page.getByRole('heading', { level: 1, name: 'Component kit' })).toBeVisible();
	for (const name of ['Buttons', 'Fields', 'Table', 'Data display', 'Charts'])
		await expect(page.getByRole('heading', { level: 2, name, exact: true })).toBeVisible();
});

test('the far-left rail is 76 px wide and area links have generous hit targets', async ({ page }) => {
	await page.setViewportSize({ width: 1400, height: 900 });
	await page.goto(`${UI}/`);
	const rail = areaRail(page);
	await expect(rail).toBeVisible();
	const railBox = await rail.boundingBox();
	expect(Math.round(railBox?.width ?? 0)).toBe(76);
	const adminBox = await rail.getByRole('link', { name: 'Admin' }).boundingBox();
	expect(adminBox?.height ?? 0).toBeGreaterThanOrEqual(44);
});
