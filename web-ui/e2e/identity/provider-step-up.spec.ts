/**
 * The step-up of a provider account in its own window, against the test
 * stack's fake provider (devseed fake-idp): adding a passkey asks for the
 * step-up, the window goes to the provider's page, a wrong person there is
 * said in the dialog, and Try again with the right one adds the passkey
 * with the name typed before. Passkeys need a host name, so the browser
 * opens the server at localhost.
 */
import type { Page } from '@playwright/test';
import { test, expect } from '../fixtures.ts';
import { UI, stackSecret } from '../roles.ts';
import { dialog } from '../people/actions.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.skip(!stackSecret('fake_idp_client_secret'), 'needs the fake provider of the test stack');
test.use({
	role: 'anonymous',
	// Adding a passkey is answered step_up_required until the person proves it is them
	allowProblems: /http 403: POST .*\/api\/me\/passkeys|status of 403/
});

const local = () => {
	const u = new URL(process.env.NEOPBX_URL ?? 'http://localhost:3376');
	if (u.hostname === '127.0.0.1') u.hostname = 'localhost';
	return u.origin + UI;
};

/** A virtual authenticator like a laptop with a fingerprint reader */
async function authenticator(page: Page): Promise<void> {
	const cdp = await page.context().newCDPSession(page);
	await cdp.send('WebAuthn.enable');
	await cdp.send('WebAuthn.addVirtualAuthenticator', {
		options: {
			protocol: 'ctap2',
			transport: 'internal',
			hasResidentKey: true,
			hasUserVerification: true,
			isUserVerified: true,
			automaticPresenceSimulation: true
		}
	});
}

test('a provider account confirms in a window; a wrong person is said, and Try again keeps the change', async ({
	page,
	browserName
}) => {
	test.skip(browserName !== 'chromium', 'the virtual authenticator is Chromium’s');
	await authenticator(page);
	await page.goto(`${local()}/login`);
	await page.getByRole('link', { name: 'Sign in with Fernhill Login' }).click();
	await page.getByRole('button', { name: 'Emil Hartmann' }).click();
	await expect(page).not.toHaveURL(/\/login|\/api\//);

	await page.goto(`${local()}/account#passkeys`);
	const part = page.locator('#passkeys');
	await part.getByRole('button', { name: 'Add a passkey…' }).click();
	const ask = dialog(page, 'Add a passkey');
	await ask.getByLabel(/^Name/).fill('Desk in Berlin');
	await ask.getByRole('button', { name: 'Continue' }).click();

	const step = dialog(page, 'Confirm it is you');
	await expect(step).toContainText(
		'Confirm at Fernhill Login that it is you. It opens in a new window, and your change stays on this page.'
	);
	let popup = page.waitForEvent('popup');
	await step.getByRole('button', { name: 'Continue' }).click();
	await expect(step).toContainText('Sign in at Fernhill Login in the new window.');
	// Someone else at the provider: the dialog says so, the page is as it was
	await (await popup).getByRole('button', { name: 'Nora Vogel' }).click();
	await expect(step.getByRole('alert')).toContainText(
		'You signed in at Fernhill Login as someone else. Sign in there as yourself and try again.'
	);
	await expect(page).toHaveURL(/\/account/);

	popup = page.waitForEvent('popup');
	await step.getByRole('button', { name: 'Try again' }).click();
	const second = await popup;
	await second.getByRole('button', { name: 'Emil Hartmann' }).click();
	// The window closes itself and the passkey is added under the name typed before the step-up
	await expect.poll(() => second.isClosed(), { timeout: 10_000 }).toBe(true);
	await expect(part.getByText('Passkey Desk in Berlin added.')).toBeVisible();
});
