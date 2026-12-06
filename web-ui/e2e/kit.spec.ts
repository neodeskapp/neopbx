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

test.skip(process.env.NEOPBX_FIXTURES !== '1', 'runs against the fixture server only');

test('the start page: the shell from the bootstrap, the overview, no axe violations', async ({ page }) => {
	await page.goto(`${UI}/`);
	await expect(page.getByRole('heading', { level: 1, name: 'Overview' })).toBeVisible();
	await expect(page.getByRole('heading', { level: 2, name: 'Devices' })).toBeVisible();
	await expect(page.getByRole('navigation', { name: 'Main', exact: true })).toBeVisible();
	await expect(page.getByRole('link', { name: 'Extensions' })).toHaveAttribute('href', '/extensions');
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

test('the sidebar width handle is at least 24 px wide', async ({ page }) => {
	await page.setViewportSize({ width: 1400, height: 900 });
	await page.goto(`${UI}/`);
	const handle = page.getByRole('separator', { name: 'Resize sidebar' });
	await expect(handle).toBeVisible();
	const box = await handle.boundingBox();
	expect(box?.width ?? 0).toBeGreaterThanOrEqual(24);
});
