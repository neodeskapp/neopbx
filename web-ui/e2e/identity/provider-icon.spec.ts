import type { Page } from '@playwright/test';
import { expect, expectNoAxeViolations, test } from '../fixtures.ts';
import { confirm, dialog, open, rowMenu, stepUp } from '../people/actions.ts';
import { e2ePassword, ROLES, UI } from '../roles.ts';
import { signInApi, uniqueName, write } from '../stack.ts';

const svg =
	'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#9a67d8" d="M12 1 23 12 12 23 1 12Z"/><circle cx="12" cy="12" r="4" fill="white"/></svg>';

test.skip(process.env.NEOPBX_FIXTURES === '1' || !e2ePassword(), 'needs a seeded server');
test.use({
	role: 'anonymous',
	allowProblems: /http 403: (PUT|DELETE) .*\/api\/settings\/oidc\/providers\/\d+\/icon|status of 403/
});

async function signIn(page: Page) {
	await page.getByLabel('Username', { exact: true }).fill(ROLES.owner);
	await page.getByLabel('Password', { exact: true }).fill(e2ePassword());
	await page.getByRole('button', { name: 'Sign in', exact: true }).click();
	await expect(page.getByRole('navigation', { name: 'Main', exact: true })).toBeVisible();
}

async function signOut(page: Page) {
	await page.getByRole('button', { name: /^Clara Fernhill,/ }).click();
	await page.getByRole('menuitem', { name: 'Sign out' }).click();
	await confirm(page, 'Sign out', 'Sign out');
	await expect(page).toHaveURL(/\/login$/);
}

test('uploads, previews, displays and removes the sign-in icon', async ({ page, baseURL }) => {
	test.setTimeout(60_000);
	const owner = await signInApi(baseURL!, ROLES.owner, e2ePassword());
	const name = uniqueName('Icon Login');
	const settings = '/api/settings/oidc/providers';
	await write(owner, 'POST', '/api/auth/step-up', { password: e2ePassword() });
	const provider = await write<{ id: string }>(owner, 'POST', settings, {
		name,
		issuer_url: 'https://login.example.com',
		client_id: 'neopbx',
		enabled: true
	});
	try {
		await page.goto(`${UI}/login`);
		const button = page.getByRole('link', { name: `Sign in with ${name}`, exact: true });
		await expect(button).toBeVisible();
		const originalHeight = (await button.boundingBox())!.height;
		await expect(button.locator('img')).toHaveCount(0);

		await signIn(page);
		await open(page, '/settings?tab=sso', 'Settings');
		await rowMenu(page, `Actions for ${name}`, 'Edit');
		const sheet = dialog(page, 'Edit provider');
		await sheet.getByLabel('Sign-in button icon', { exact: true }).setInputFiles({
			name: 'diamond.svg',
			mimeType: 'image/svg+xml',
			buffer: Buffer.from(svg)
		});
		await stepUp(page, e2ePassword());
		const preview = sheet.getByRole('img', { name: 'Sign-in button icon preview' });
		await expect(preview).toBeVisible();
		await expect.poll(() => preview.evaluate((img: HTMLImageElement) => img.naturalWidth)).toBeGreaterThan(0);
		await sheet.getByRole('button', { name: 'Cancel' }).click();
		await signOut(page);

		const icon = button.locator('img');
		await expect(icon).toBeVisible();
		await expect(icon).toHaveAttribute('alt', '');
		await expect.poll(() => icon.evaluate((img: HTMLImageElement) => img.naturalWidth)).toBeGreaterThan(0);
		expect((await button.boundingBox())!.height).toBe(originalHeight);
		expect((await icon.boundingBox())!.width).toBe(20);
		await expectNoAxeViolations(page);

		await signIn(page);
		await open(page, '/settings?tab=sso', 'Settings');
		await rowMenu(page, `Actions for ${name}`, 'Edit');
		await expect(preview).toBeVisible();
		await sheet.getByRole('button', { name: 'Remove icon…' }).click();
		await confirm(page, 'Remove the icon from this sign-in button?', 'Remove');
		await stepUp(page, e2ePassword());
		await expect(preview).toHaveCount(0);
		await expect(sheet.getByText('Icon removed.')).toBeVisible();
		await sheet.getByRole('button', { name: 'Cancel' }).click();
		await signOut(page);

		await expect(button).toBeVisible();
		await expect(button.locator('img')).toHaveCount(0);
		expect((await button.boundingBox())!.height).toBe(originalHeight);
	} finally {
		await write(owner, 'DELETE', `${settings}/${provider.id}`);
		await owner.ctx.dispose();
	}
});
