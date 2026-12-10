/**
 * Profile pictures from the sign-in provider, against a seeded server
 * (.github/test-stack/up.sh). Emil Hartmann of the stack's fake provider
 * has a picture claim (a plain colour field as a data: address): his first
 * sign-in through the provider gives him the server's own copy, which his
 * account menu shows, and which a colleague sees in the web caller's team.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test pictures
 */
import type { Locator, Page } from '@playwright/test';
import { test, expect } from '../fixtures.ts';
import { UI, stackSecret } from '../roles.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.skip(!stackSecret('fake_idp_client_secret'), 'needs the fake provider of the test stack');

/** The picture in a box is the server's copy and has loaded over the initials */
async function expectPicture(box: Locator) {
	const img = box.locator('img');
	await expect(img).toHaveAttribute('src', /^\/api\/users\/\d+\/avatar\?v=[0-9a-f]+/, { timeout: 15_000 });
	await expect
		.poll(() => img.evaluate((el: HTMLImageElement) => el.complete && el.naturalWidth > 0), {
			timeout: 15_000
		})
		.toBe(true);
	await expect(img).toHaveCSS('opacity', '1');
}

async function signInAsEmil(page: Page) {
	await page.goto(`${UI}/login?return=%2Faccount`);
	await page.getByRole('link', { name: 'Sign in with Fernhill Login' }).click();
	await page.getByRole('button', { name: 'Emil Hartmann' }).click();
	await expect(page).toHaveURL(/\/account$/, { timeout: 15_000 });
}

test.describe('a picture from the provider', () => {
	test.describe.configure({ mode: 'serial' });

	test.describe('the person', () => {
		test.use({ role: 'anonymous' });

		test('sees it in the account menu once the sign-in took it', async ({ page }) => {
			await signInAsEmil(page);
			// Taken beside the sign-in: a reload shows it
			await expect
				.poll(
					async () => {
						const me = (await (await page.request.get(`${UI}/api/me`)).json()) as {
							data: { avatar_source: string };
						};
						return me.data.avatar_source;
					},
					{ timeout: 15_000 }
				)
				.toBe('provider');
			await page.reload();
			const menu = page.getByRole('button', { name: /Emil Hartmann/ });
			await expectPicture(menu.locator('.avatar'));
		});
	});

	test.describe('a colleague', () => {
		test.use({ allowProblems: /\/ws\/sip|WebSocket connection/ });

		test('sees it in the web caller team list', async ({ page }) => {
			const boot = (await (await page.request.get(`${UI}/api/console/bootstrap`)).json()) as {
				data: { csrf_token: string };
			};
			const headers = { 'X-CSRF-Token': boot.data.csrf_token };
			const users = (await (await page.request.get(`${UI}/api/users?limit=500`)).json()) as {
				data: { items: { id: string; username: string; memberships: { department_id: string }[] }[] };
			};
			const emil = users.data.items.find((u) => u.username === 'emil.hartmann')!;
			expect(emil, 'Emil signed in before').toBeTruthy();
			const made = await page.request.post(`${UI}/api/extensions`, {
				headers,
				data: {
					number: '389',
					name: 'Emil Hartmann',
					account_id: emil.id,
					department_id: emil.memberships[0]?.department_id
				}
			});
			expect(made.status()).toBe(201);
			const ext = ((await made.json()) as { data: { id: string } }).data.id;
			try {
				await page.addInitScript(() => localStorage.setItem('neopbx_caller_first_run', 'done'));
				const row = page.locator('.np-row').filter({ hasText: 'Emil Hartmann' });
				// The list of who has a picture is read once a minute: a page
				// opened right after the extension was added may read it before
				await expect(async () => {
					await page.goto(`${UI}/phone/team`);
					await expect(row.locator('.np-avatar img')).toHaveCount(1, { timeout: 3_000 });
				}).toPass({ timeout: 30_000 });
				await expectPicture(row.locator('.np-avatar'));
			} finally {
				await page.request.delete(`${UI}/api/extensions/${ext}`, { headers });
			}
		});
	});
});
