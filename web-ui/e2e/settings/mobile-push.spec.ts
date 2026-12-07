import path from 'node:path';
import { test, expect, expectNoAxeViolations } from '../fixtures.ts';
import { UI } from '../roles.ts';
import { keepSettings, openTab, ownerSteppedUp } from './actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');

test('mobile push settings save and delivery is visible on the phone system page', async ({
	page,
	baseURL
}, info) => {
	await ownerSteppedUp(baseURL!);
	await keepSettings(
		baseURL!,
		'/api/settings/push-relay',
		(v: { mode: string; url: string }) => ({ mode: v.mode, url: v.url }),
		async () => {
			await openTab(page, 'general');
			const section = page.getByRole('region', { name: 'Mobile push' });
			const relay = section.getByLabel('Push relay');
			await relay.selectOption('own');
			await expect(section.getByLabel('Relay address')).toBeVisible();
			await section.getByLabel('Relay address').fill('https://relay.example.com');
			await section.getByLabel('Register this server').check();
			await expect(section.getByLabel('Registration key (optional)')).toHaveAttribute('type', 'password');
			await section.getByLabel('Register this server').uncheck();
			await section.getByRole('button', { name: 'Save mobile push' }).click();
			await expect(section.getByRole('status')).toHaveText('Mobile push settings saved.');
			await page.reload();
			await expect(relay).toHaveValue('own');
			await expect(section.getByLabel('Relay address')).toHaveValue('https://relay.example.com');
			await expectNoAxeViolations(page, '#mobile-push');

			const screenshots = process.env.PUSH_RELAY_SCREENSHOTS_DIR;
			if (screenshots && info.project.name === 'chromium') {
				for (const width of [1440, 768, 390]) {
					await page.setViewportSize({ width, height: 900 });
					for (const theme of ['light', 'dark'] as const) {
						await page.emulateMedia({ colorScheme: theme });
						await expect(page.locator('html')).toHaveAttribute('data-theme', theme);
						await section.screenshot({ path: path.join(screenshots, `mobile-push-${theme}-${width}.png`) });
					}
				}
			}
			await relay.selectOption('off');
			await section.getByRole('button', { name: 'Save mobile push' }).click();
			await expect(section.getByRole('status')).toHaveText('Mobile push settings saved.');
			await page.goto(`${UI}/phone-system`);
			const status = page.getByRole('region', { name: 'Mobile push' });
			await expect(status.getByText('Off', { exact: true })).toBeVisible();
			await expect(status.getByText('Wakes failed or dropped')).toBeVisible();
		}
	);
});
