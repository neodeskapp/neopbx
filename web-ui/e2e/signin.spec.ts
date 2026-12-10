/**
 * The sign-in page against a seeded server (.github/test-stack/up.sh):
 * password, lockout, second factor, recovery code, the way back to the
 * page one came from, the language menu, right to left, keyboard only,
 * forced colours, and axe on every step.
 *
 *   NEOPBX_URL=http://127.0.0.1:<port> E2E_SECRETS_DIR=<secrets> npx playwright test signin
 */
import type { Page } from '@playwright/test';
import { test, expect, expectNoAxeViolations } from './fixtures.ts';
import { LOCKOUT_USER, ROLES, SECOND_FACTOR_USER, UI, authFile, e2ePassword, stackSecret } from './roles.ts';
import { enrolTotp, freshTotp, keptSession, makeAccount, signInApi, uniqueName } from './stack.ts';
import { consoleDrawn } from './shell/frame.ts';

test.skip(process.env.NEOPBX_FIXTURES === '1', 'needs a real server');
test.use({ role: 'anonymous', allowProblems: /\/ws\/sip|WebSocket connection/ });

const signInPage = (u: URL) => u.pathname === `${UI}/login`;

async function fillPassword(page: Page, username: string, password: string) {
	await page.getByLabel('Username').fill(username);
	await page.getByLabel('Password', { exact: false }).first().fill(password);
}

async function signInAs(page: Page, username: string, password = e2ePassword()) {
	await fillPassword(page, username, password);
	await page.getByRole('button', { name: 'Sign in', exact: true }).click();
}

/** The console's start page has drawn and finished redirecting past "/" */
async function expectConsole(page: Page) {
	await expect(consoleDrawn(page)).toBeVisible({ timeout: 15_000 });
	await expect
		.poll(() => new URL(page.url()).pathname, { timeout: 15_000 })
		.not.toMatch(new RegExp(`^(${UI})?/$`));
}

test.describe('the page', () => {
	test('draws in light and dark without axe violations, focus in the username', async ({ page }) => {
		await page.goto(`${UI}/login`);
		await expect(page.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();
		await expect(page.getByLabel('Username')).toBeFocused();
		await expect(page).toHaveTitle('Sign in - NeoPBX');
		await expectNoAxeViolations(page);
		await page.emulateMedia({ colorScheme: 'dark' });
		await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
		await expectNoAxeViolations(page);
	});

	test('a signed-in browser goes on to the console', async ({ page, browser }) => {
		const ctx = await browser.newContext({ storageState: authFile('user') });
		const signed = await ctx.newPage();
		await signed.goto(`${UI}/login`);
		await expectConsole(signed);
		expect(signInPage(new URL(signed.url()))).toBe(false);
		await ctx.close();
		// Without a session the page stays
		await page.goto(`${UI}/login`);
		await expect(page.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();
	});
});

test.describe('the password', () => {
	// The refusals are the point; Chromium logs each one as a console error too
	test.use({ allowProblems: /http 4(01|29): POST .*\/api\/auth\/login$|status of 4(01|29)/ });

	test("a wrong password says the server's sentence and keeps the username", async ({ page }) => {
		await page.goto(`${UI}/login`);
		const nobody = uniqueName('nobody');
		await signInAs(page, nobody, 'not-the-password');
		await expect(page.getByRole('alert')).toHaveText(/Wrong username or password\./);
		await expect(page.getByLabel('Username')).toHaveValue(nobody);
		await expect(page.getByLabel('Password', { exact: false }).first()).toBeFocused();
		await expectNoAxeViolations(page);
	});

	test('too many failures lock the account for this address and say so', async ({ page, baseURL }) => {
		// Failures through the API until the server locks the account (a run
		// shortly after another finds it locked already)
		const { request } = await import('@playwright/test');
		const api = await request.newContext({ baseURL, extraHTTPHeaders: { Accept: 'application/json' } });
		const csrf = ((await (await api.get('/api/auth/state')).json()) as { data: { csrf_token: string } }).data
			.csrf_token;
		let status = 0;
		for (let i = 0; i < 12 && status !== 429; i++) {
			const r = await api.post('/api/auth/login', {
				data: { username: LOCKOUT_USER, password: `wrong-${i}-password` },
				headers: { 'X-CSRF-Token': csrf }
			});
			status = r.status();
		}
		await api.dispose();
		expect(status, 'the account was not locked after 12 failures').toBe(429);
		// Even the right password is refused now, with the lockout's sentence
		await page.goto(`${UI}/login`);
		await signInAs(page, LOCKOUT_USER);
		await expect(page.getByRole('alert')).toHaveText(
			/Too many failed sign-ins for this account from your address\. Wait and try again\./
		);
		expect(signInPage(new URL(page.url()))).toBe(true);
	});
});

test.describe('the second factor', () => {
	test('the code from the app signs in', async ({ page }) => {
		const secret = stackSecret('second_factor_totp_secret');
		test.skip(!secret, 'no TOTP secret in E2E_SECRETS_DIR');
		await page.goto(`${UI}/login`);
		await signInAs(page, SECOND_FACTOR_USER);
		await expect(page.getByRole('heading', { level: 1, name: 'Enter your code' })).toBeVisible();
		await expect(page.getByLabel('Code', { exact: true })).toBeFocused();
		await expectNoAxeViolations(page);
		// The sixth digit sends it
		await page.getByLabel('Code', { exact: true }).pressSequentially(await freshTotp(secret));
		await expectConsole(page);
	});
});

test.describe('a recovery code', () => {
	// The fresh test user has no extension, so landing on /phone gets 409/403 from the caller endpoints
	test.use({
		allowProblems:
			/http 401: (POST .*\/api\/auth\/login\/second-factor|GET .*\/api\/console\/bootstrap)$|status of 401|http 409: GET .*\/api\/me\/calls|status of 409|http 40[39]: POST .*\/api\/webcaller\/credentials|status of 403|\/ws\/sip|WebSocket connection/
	});

	test('signs in, and works once', async ({ page, baseURL }) => {
		const owner = await keptSession(baseURL!, authFile('owner'));
		const username = uniqueName('rc');
		const password = 'recovery-test-1';
		await makeAccount(owner, { username, first_name: 'Rita', last_name: 'Code', password });
		const own = await signInApi(baseURL!, username, password);
		const { codes } = await enrolTotp(own);
		await own.ctx.dispose();
		await owner.ctx.dispose();

		await page.goto(`${UI}/login`);
		await signInAs(page, username, password);
		await page.getByRole('button', { name: 'Use a recovery code instead' }).click();
		await expect(page.getByLabel('Recovery code')).toBeFocused();
		await expectNoAxeViolations(page);
		await page.getByLabel('Recovery code').fill(codes[0]!);
		await page.getByRole('button', { name: 'Verify' }).click();
		await expectConsole(page);

		// The same code a second time is refused
		// Leave the caller first, so its open page does not ask with the cookie gone
		await page.goto('about:blank');
		await page.context().clearCookies();
		await page.goto(`${UI}/login`);
		await signInAs(page, username, password);
		await page.getByRole('button', { name: 'Use a recovery code instead' }).click();
		await page.getByLabel('Recovery code').fill(codes[0]!);
		await page.getByRole('button', { name: 'Verify' }).click();
		await expect(page.getByRole('alert')).toHaveText(/The code is wrong or was used already\./);
	});
});

test.describe('the way back', () => {
	// Without a session the console's first request is refused
	test.use({
		allowProblems: /http 401: GET .*\/api\/console\/bootstrap$|status of 401|\/ws\/sip|WebSocket connection/
	});

	test('a page opened without a session returns there after the sign-in', async ({ page }) => {
		await page.goto(`${UI}/?from=e2e`);
		await page.waitForURL(signInPage);
		const url = new URL(page.url());
		expect(url.searchParams.get('return')).toBe('/?from=e2e');
		// Nobody was signed in: no sentence about an ended session
		await expect(page.getByRole('status').filter({ hasText: /signed out|session/i })).toHaveCount(0);
		await signInAs(page, ROLES.receptionist);
		await expectConsole(page);
		expect(new URL(page.url()).search).toBe('?from=e2e');
	});

	test('a return path to another site goes to the start page', async ({ page }) => {
		await page.goto(`${UI}/login?return=${encodeURIComponent('//evil.example/x')}`);
		await signInAs(page, ROLES.receptionist);
		await expectConsole(page);
		await expect
			.poll(() => new URL(page.url()).pathname)
			.toMatch(new RegExp(`^${UI}/(admin|supervisor/live|phone)$`));
	});

	test('the reason a session ended is said once and leaves the address', async ({ page }) => {
		await page.goto(`${UI}/login?expired=1&reason=session_signed_out&return=%2F`);
		await expect(
			page.getByRole('status').filter({ hasText: 'You were signed out. Sign in again.' })
		).toBeVisible();
		await expect.poll(() => new URL(page.url()).search).toBe('?return=%2F');
		await page.reload();
		await expect(page.getByRole('heading', { level: 1, name: 'Sign in' })).toBeVisible();
		await expect(page.getByText('You were signed out. Sign in again.')).toHaveCount(0);
	});
});

test.describe('languages', () => {
	test('the language menu switches the page and the choice stays', async ({ page }) => {
		await page.goto(`${UI}/login`);
		await page.getByRole('button', { name: /^Language: / }).click();
		await page.getByRole('menuitemradio', { name: 'Deutsch' }).click();
		await expect(page.getByRole('heading', { level: 1, name: 'Anmelden' })).toBeVisible();
		await expect(page.locator('html')).toHaveAttribute('lang', 'de');
		await page.reload();
		await expect(page.getByRole('heading', { level: 1, name: 'Anmelden' })).toBeVisible();
		await expect(page.getByLabel('Benutzername')).toBeVisible();
		await expectNoAxeViolations(page);
	});

	test('right to left in Arabic', async ({ page }) => {
		await page.goto(`${UI}/login`);
		await page.getByRole('button', { name: /^Language: / }).click();
		await page.getByRole('menuitemradio', { name: 'العربية' }).click();
		await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
		await expect(page.getByRole('heading', { level: 1, name: 'تسجيل الدخول' })).toBeVisible();
		// The column starts on the right: the label's right edge is the field's
		const label = await page.getByText('اسم المستخدم', { exact: true }).boundingBox();
		const input = await page.getByLabel('اسم المستخدم').boundingBox();
		expect(Math.abs(label!.x + label!.width - (input!.x + input!.width))).toBeLessThan(2);
		// Show sits at the field's start, which is its left in right to left
		const password = await page.getByLabel('كلمة المرور', { exact: false }).first().boundingBox();
		const show = await page.getByRole('button', { name: 'إظهار كلمة المرور' }).boundingBox();
		expect(show!.x - password!.x).toBeLessThan(password!.width / 2);
		await expectNoAxeViolations(page);
	});
});

test.describe('without a mouse', () => {
	test('signs in and changes the language with the keyboard alone', async ({ page }) => {
		await page.goto(`${UI}/login`);
		// The language menu: Tab to it from the end of the page, open with the arrow key
		const menu = page.getByRole('button', { name: /^Language: / });
		await menu.focus();
		await page.keyboard.press('ArrowDown');
		await expect(page.getByRole('menuitemradio', { name: 'English' })).toBeFocused();
		await page.keyboard.press('Escape');
		await expect(menu).toBeFocused();

		await page.getByLabel('Username').focus();
		await page.keyboard.type(ROLES.manager);
		await page.keyboard.press('Tab');
		await expect(page.getByLabel('Password', { exact: false }).first()).toBeFocused();
		await page.keyboard.type(e2ePassword());
		await page.keyboard.press('Tab');
		await expect(page.getByRole('button', { name: 'Show password' })).toBeFocused();
		await page.keyboard.press('Tab');
		await expect(page.getByRole('checkbox', { name: 'Keep me signed in' })).toBeFocused();
		await page.keyboard.press('Tab');
		await expect(page.getByRole('button', { name: 'Sign in', exact: true })).toBeFocused();
		await page.keyboard.press('Enter');
		await expectConsole(page);
	});

	test('forced colours keep the fields, the button and the focus visible', async ({ page }) => {
		await page.emulateMedia({ forcedColors: 'active', colorScheme: 'dark' });
		await page.goto(`${UI}/login`);
		const field = page.getByLabel('Username');
		await expect(field).toBeFocused();
		const look = await field.evaluate((el) => {
			const cs = getComputedStyle(el);
			return { border: parseFloat(cs.borderTopWidth), style: cs.borderTopStyle, outline: cs.outlineStyle };
		});
		expect(look.border).toBeGreaterThan(0);
		expect(look.style).not.toBe('none');
		expect(look.outline).not.toBe('none');
		const button = await page.getByRole('button', { name: 'Sign in', exact: true }).evaluate((el) => {
			const cs = getComputedStyle(el);
			return { border: cs.borderTopStyle, color: cs.color, background: cs.backgroundColor };
		});
		expect(button.border).not.toBe('none');
		// The system colours of the button's text and face differ
		expect(button.color).not.toBe(button.background);
		await expectNoAxeViolations(page, undefined, ['color-contrast']);
	});
});
